import 'dart:convert';
import 'dart:io';
import 'package:xml/xml.dart';
import 'glass.dart';
import 'label_metadata.dart';
import 'package:flutter/material.dart';
import 'language.dart';
import 'package:url_launcher/url_launcher.dart';
import 'design.dart';
import 'experience.dart';
import 'privacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

const labelSections=<String,String>{
  'boxed_warning':'Boxed warning',
  'indications_and_usage':'Uses and indications',
  'purpose':'Purpose',
  'dosage_and_administration':'Label directions',
  'dosage_forms_and_strengths':'Forms and strengths',
  'contraindications':'Contraindications',
  'warnings_and_precautions':'Warnings and precautions',
  'warnings':'Warnings',
  'do_not_use':'Do not use',
  'ask_doctor':'Ask a doctor',
  'ask_doctor_or_pharmacist':'Ask a doctor or pharmacist',
  'drug_interactions':'Documented drug interactions',
  'adverse_reactions':'Adverse reactions',
  'pregnancy':'Pregnancy',
  'pregnancy_or_breast_feeding':'Pregnancy or breastfeeding',
  'nursing_mothers':'Nursing mothers',
  'use_in_specific_populations':'Specific populations',
  'overdosage':'Overdose information',
  'stop_use':'When to stop use and seek advice',
  'storage_and_handling':'Storage and handling',
  'information_for_patients':'Patient information',
  'patient_medication_information':'Patient medication information',
  'spl_medguide':'Medication guide',
  'spl_patient_package_insert':'Patient package insert',
  'instructions_for_use':'Instructions for use',
  'active_ingredient':'Active ingredients',
  'inactive_ingredient':'Inactive ingredients',
  'description':'Description',
  'clinical_pharmacology':'Clinical pharmacology',
  'mechanism_of_action':'Mechanism of action',
  'pharmacokinetics':'Pharmacokinetics',
  'clinical_studies':'Clinical studies',
  'nonclinical_toxicology':'Nonclinical toxicology',
  'how_supplied':'How supplied',
  'keep_out_of_reach_of_children':'Keep out of reach of children',
  'other_safety_information':'Other safety information',
};
class OfficialLabel {
  final String effective;
  final Map<String,List<String>> sections;
  final String? savedAt;final String sourceName;final Map<String,String> titles;final String? documentTitle,version;
  const OfficialLabel(this.effective,this.sections,{this.savedAt,this.sourceName='openFDA',this.titles=const {},this.documentTitle,this.version});
  String titleFor(String key)=>titles[key]??labelSections[key]??key;
}
OfficialLabel parseOfficialLabel(String body,String expected){
  final j=jsonDecode(body) as Map<String,dynamic>;
  final rows=j['results'] as List;
  final matches=rows.whereType<Map<String,dynamic>>().where((r)=>r['set_id']?.toString().toLowerCase()==expected.toLowerCase()).toList();
  if(matches.isEmpty)throw const FormatException('No exact label match');
  matches.sort((a,b)=>(b['effective_time']?.toString()??'').compareTo(a['effective_time']?.toString()??''));
  final row=matches.first;
  final result=<String,List<String>>{};
  for(final key in labelSections.keys){
    final value=row[key];
    if(value is List){final strings=value.whereType<String>().where((v)=>v.trim().isNotEmpty).toList();if(strings.isNotEmpty)result[key]=strings;}
  }
  if(result.isEmpty)throw const FormatException('No narrative sections');
  return OfficialLabel(row['effective_time']?.toString()??'Not supplied',result);
}
Future<OfficialLabel> loadOpenFda(String id)async{
  if(!RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$').hasMatch(id))throw const FormatException('Invalid label id');
  final client=HttpClient()..connectionTimeout=const Duration(seconds:12);
  try{
    final uri=Uri.https('api.fda.gov','/drug/label.json',{'search':'set_id:"$id"','sort':'effective_time:desc','limit':'1'});
    final req=await client.getUrl(uri).timeout(const Duration(seconds:15));req.followRedirects=false;
    final response=await req.close().timeout(const Duration(seconds:15));
    if(response.statusCode!=200)throw HttpException('Label not available');
    final bytes=<int>[];
    await for(final chunk in response.timeout(const Duration(seconds:15))){bytes.addAll(chunk);if(bytes.length>4000000)throw const FormatException('Label exceeds reader limit');}
    return parseOfficialLabel(utf8.decode(bytes),id);
  }finally{client.close(force:true);}
}

// Read the original structured label, not a synthesized drug monograph.
// Tables and figures are flagged for review in the original, never flattened into dosing instructions.
String _clean(String value)=>value.replaceAll(RegExp(r'[ \t\r]+'),' ').replaceAll(RegExp(r'\n\s*\n\s*\n+'),'\n\n').trim();
String _narrative(XmlNode node){
 if(node is XmlText)return node.value;
 if(node is XmlElement){
 final name=node.name.local;
 if(name=='table')return '\n[Table: consult the original label for all rows, columns and dosing details.]\n';
 if(name=='renderMultiMedia')return '\n[Figure: consult original label.]\n';
 final content=node.children.map(_narrative).join();
 if(name=='paragraph'||name=='item'||name=='br'||name=='caption')return '\n$content\n';
 return content;
 }
 return node.children.map(_narrative).join();
}
OfficialLabel parseSplLabel(String body,String expected){
 if(RegExp(r'<!DOCTYPE|<!ENTITY',caseSensitive:false).hasMatch(body))throw const FormatException('Unsupported XML declaration');
 final root=XmlDocument.parse(body).rootElement;
 XmlElement? direct(XmlElement parent,String name){for(final child in parent.childElements){if(child.name.local==name)return child;}return null;}
 if(root.name.local!='document'||direct(root,'setId')?.getAttribute('root')?.toLowerCase()!=expected.toLowerCase())throw const FormatException('No exact SPL match');
 final effective=direct(root,'effectiveTime')?.getAttribute('value')??'Not supplied';
 final sections=<String,List<String>>{},titles=<String,String>{};
 const codeMap={'34066-1':'boxed_warning','34067-9':'indications_and_usage','34068-7':'dosage_and_administration','43678-2':'dosage_forms_and_strengths','34070-3':'contraindications','43685-7':'warnings_and_precautions','34071-1':'warnings','34084-4':'adverse_reactions','34073-7':'drug_interactions','43683-2':'use_in_specific_populations','34088-5':'overdosage','34089-3':'description','34090-1':'clinical_pharmacology','34092-7':'clinical_studies','34069-5':'how_supplied','34076-0':'information_for_patients'};
 for(final section in root.descendants.whereType<XmlElement>().where((e)=>e.name.local=='section')){
 final narrative=direct(section,'text');
 if(narrative==null)continue;
 final value=_clean(_narrative(narrative));if(value.isEmpty)continue;
 final code=direct(section,'code')?.getAttribute('code')??'';
 final heading=_clean(direct(section,'title')?.innerText??direct(section,'code')?.getAttribute('displayName')??'Label section');
 final base=codeMap[code]??'spl_${sections.length}';
 final key=sections.containsKey(base)?'${base}_${sections.length}':base;
 sections[key]=[value];titles[key]=heading.isEmpty?(labelSections[base]??'Label section'):heading;
 }
 if(sections.isEmpty)throw const FormatException('No narrative sections');
 return OfficialLabel(effective,sections,sourceName:'DailyMed SPL',titles:titles,documentTitle:direct(root,'title')?.innerText.trim(),version:direct(root,'versionNumber')?.getAttribute('value'));
}
Future<OfficialLabel> loadOfficialLabel(String id)async{
 if(!RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$').hasMatch(id))throw const FormatException('Invalid label id');
 final client=HttpClient()..connectionTimeout=const Duration(seconds:12);
 try{
 final uri=Uri.https('dailymed.nlm.nih.gov','/dailymed/services/v2/spls/$id.xml');
 final req=await client.getUrl(uri).timeout(const Duration(seconds:15));req.followRedirects=false;
 final res=await req.close().timeout(const Duration(seconds:15));
 if(res.statusCode!=200)throw HttpException('SPL unavailable');
 final bytes=<int>[];
 await for(final chunk in res.timeout(const Duration(seconds:15))){bytes.addAll(chunk);if(bytes.length>6000000)throw const FormatException('Label too large');}
 return parseSplLabel(utf8.decode(bytes),id);
 }catch(_){return loadOpenFda(id);}finally{client.close(force:true);}
}

class LabelDetailPage extends StatefulWidget{
  final String title,setId,published,discoverySource;final Uri source;final bool startOffline;
  const LabelDetailPage({super.key,required this.title,required this.setId,required this.published,required this.source,this.startOffline=false,this.discoverySource='DailyMed'});
  @override State<LabelDetailPage> createState()=>_LabelDetailPageState();
}
class _LabelDetailPageState extends State<LabelDetailPage>{
  late Future<OfficialLabel> request;bool cacheBusy=false;String filter='';
  final search=TextEditingController();double readingScale=1;int expandEpoch=0;bool expanded=false;String category='All';
  @override void dispose(){search.dispose();super.dispose();}
  static const cacheKey='offline_labels_v1';
  Future<List<Map<String,dynamic>>> cache()async{final prefs=await SharedPreferences.getInstance();final raw=await RecordStore.readTool(prefs,cacheKey);return (jsonDecode(raw) as List).map((v)=>Map<String,dynamic>.from(v as Map)).toList();}
  Future<OfficialLabel> offline()async{final rows=await cache();final row=rows.firstWhere((r)=>r['setid']==widget.setId);final sections=(row['sections'] as Map).map((k,v)=>MapEntry(k as String,List<String>.from(v as List)));return OfficialLabel(row['effective'] as String,sections,savedAt:row['savedAt'] as String,sourceName:row['sourceName'] as String? ?? 'openFDA',titles:Map<String,String>.from(row['titles'] as Map? ?? {}),documentTitle:row['documentTitle'] as String?,version:row['version'] as String?);}
  Future<void> saveOffline(OfficialLabel data)async{if(cacheBusy)return;setState(()=>cacheBusy=true);try{final rows=await cache();rows.removeWhere((r)=>r['setid']==widget.setId);rows.insert(0,{'setid':widget.setId,'title':widget.title,'published':widget.published,'discoverySource':widget.discoverySource,'effective':data.effective,'sections':data.sections,'sourceName':data.sourceName,'titles':data.titles,'documentTitle':data.documentTitle,'version':data.version,'savedAt':DateTime.now().toIso8601String()});if(rows.length>8)rows.removeRange(8,rows.length);final raw=jsonEncode(rows);if(utf8.encode(raw).length>900000)throw StateError('Cache full');await RecordStore.writeTool(cacheKey,raw);if(mounted)careToast(context,'Offline copy saved');}catch(_){if(mounted)careToast(context,'Could not save offline copy. Storage limit may be reached.',error:true);}finally{if(mounted)setState(()=>cacheBusy=false);}}
  Future<void> removeOffline()async{if(cacheBusy)return;setState(()=>cacheBusy=true);try{final rows=await cache();rows.removeWhere((r)=>r['setid']==widget.setId);await RecordStore.writeTool(cacheKey,jsonEncode(rows));if(mounted){careToast(context,'Offline copy removed');setState(()=>request=loadOfficialLabel(widget.setId));}}catch(_){if(mounted)careToast(context,'Could not remove copy.',error:true);}finally{if(mounted)setState(()=>cacheBusy=false);}}
  @override void initState(){super.initState();request=widget.startOffline?offline():loadOfficialLabel(widget.setId);}
  Future<void> openSource()async{try{if(!await launchUrl(widget.source,mode:LaunchMode.externalApplication))throw StateError('Unavailable');}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not open full label.')));}}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const CareText('Official label reader')),body:GlassBackdrop(child:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
    SectionHero(eyebrow:'MEDICINE REFERENCE',title:widget.title,subtitle:'${widget.discoverySource} · ${widget.published}',icon:Icons.menu_book_outlined),
    const SizedBox(height:14),
    const Text('US product labeling for education only. Confirm the exact product, route, strength and local instructions with a pharmacist. Do not use this reader to choose or change a dose.'),
    const SizedBox(height:10),FilledButton.icon(onPressed:openSource,icon:const Icon(Icons.open_in_new),label:const CareText('Open complete DailyMed label')),
    Wrap(spacing:8,children:[OutlinedButton.icon(onPressed:cacheBusy?null:()=>setState(()=>request=offline()),icon:const Icon(Icons.offline_pin_outlined),label:const CareText('View offline copy')),TextButton(onPressed:cacheBusy?null:()=>setState(()=>request=loadOfficialLabel(widget.setId)),child:const CareText('Refresh from source'))]),
    OutlinedButton.icon(onPressed:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>LabelMetadataPage(id:widget.setId))),icon:const Icon(Icons.history),label:const Text('Product codes and label history')),
    const SizedBox(height:14),
    FutureBuilder<OfficialLabel>(future:request,builder:(context,snapshot){
      if(snapshot.connectionState!=ConnectionState.done)return const Card(child:Padding(padding:EdgeInsets.all(20),child:LoadingSkeleton(label:'Retrieving official label sections')));
      if(snapshot.hasError||!snapshot.hasData)return GlassPanel(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Text('Reference unavailable',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),const Text('The requested online label or offline copy is unavailable. This does not mean information is absent.'),FilledButton.icon(onPressed:()=>setState(()=>request=loadOfficialLabel(widget.setId)),icon:const Icon(Icons.refresh),label:const Text('Retry online')),OutlinedButton.icon(onPressed:()=>setState(()=>request=offline()),icon:const Icon(Icons.offline_pin_outlined),label:const Text('Try stored copy')),TextButton(onPressed:openSource,child:const Text('Open official website'))]));
      final data=snapshot.data!;
      final visible=data.sections.entries.where((e)=>!e.key.startsWith('boxed_warning')&&(category=='All'||labelCategory(e.key)==category)&&(filter.isEmpty||data.titleFor(e.key).toLowerCase().contains(filter)||e.value.any((s)=>s.toLowerCase().contains(filter)))).toList();
      return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        GlassPanel(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${data.sections.length} available sections',style:Theme.of(context).textTheme.headlineSmall),Text('Source: ${data.sourceName} · effective date ${data.effective}'),if(data.documentTitle!=null&&data.documentTitle!.isNotEmpty)Text(data.documentTitle!,style:Theme.of(context).textTheme.bodyMedium),if(data.version!=null)Text('Label version ${data.version}'),const Text('Only information supplied by this exact product label is displayed. Missing sections are not evidence of safety.'),const SizedBox(height:6),SelectableText('Label ID: ${widget.setId}',style:Theme.of(context).textTheme.bodySmall)])),
        if(data.savedAt!=null)...[Text('Offline snapshot saved ${data.savedAt}. It may be outdated. Verify the current source before relying on it.',style:TextStyle(color:Theme.of(context).colorScheme.error)),TextButton(onPressed:cacheBusy?null:removeOffline,child:const CareText('Remove offline copy'))]else OutlinedButton.icon(onPressed:cacheBusy?null:()=>saveOffline(data),icon:const Icon(Icons.download_outlined),label:const CareText('Save offline copy')),
        const Text('Up to eight selected snapshots can be saved; older copies are removed when the limit is reached.'),
        const SizedBox(height:8),
        for(final warning in data.sections.entries.where((e)=>e.key.startsWith('boxed_warning')))Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Icon(Icons.warning_amber_rounded,color:Theme.of(context).colorScheme.error),const SizedBox(width:8),const Expanded(child:Text('Boxed warning',style:TextStyle(fontWeight:FontWeight.bold)))]),const SizedBox(height:8),SelectableText(warning.value.join('\n\n'),style:TextStyle(fontSize:14*readingScale,height:1.55))]))),
        const SizedBox(height:10),
        TextField(controller:search,onChanged:(v)=>setState((){filter=v.trim().toLowerCase();category='All';}),decoration:InputDecoration(prefixIcon:const Icon(Icons.search),labelText:'Find in this label',suffixIcon:ClearAction(controller:search,onClear:(){search.clear();setState(()=>filter='');}))),
        Wrap(spacing:8,runSpacing:6,crossAxisAlignment:WrapCrossAlignment.center,children:[OutlinedButton.icon(onPressed:readingScale<=1?null:()=>setState(()=>readingScale=(readingScale-.15).clamp(1.0,1.45).toDouble()),icon:const Icon(Icons.text_decrease),label:const Text('Smaller')),OutlinedButton.icon(onPressed:readingScale>=1.45?null:()=>setState(()=>readingScale=(readingScale+.15).clamp(1.0,1.45).toDouble()),icon:const Icon(Icons.text_increase),label:const Text('Larger')),TextButton(onPressed:()=>setState((){expanded=!expanded;expandEpoch++;}),child:Text(expanded?'Collapse sections':'Expand sections'))]),
        Wrap(spacing:6,runSpacing:4,children:[for(final group in ['All',...data.sections.keys.where((k)=>!k.startsWith('boxed_warning')).map(labelCategory).toSet()])ChoiceChip(label:Text(group),selected:category==group,onSelected:(_)=>setState(()=>category=group))]),
        Text('${visible.length} matching sections',style:Theme.of(context).textTheme.labelLarge),
        if(visible.isNotEmpty)ExpansionTile(tilePadding:EdgeInsets.zero,title:const Text('Section contents'),children:[for(final entry in visible)ListTile(dense:true,title:Text(data.titleFor(entry.key)),trailing:const Icon(Icons.search),onTap:(){final title=data.titleFor(entry.key);search.text=title;setState((){filter=title.toLowerCase();expanded=true;expandEpoch++;});})]),
        const SizedBox(height:8),
        if(visible.isEmpty)const Text('No matching sections. Clear the search or consult the full source.'),
        for(final e in visible)Padding(key:ValueKey('${e.key}-$expandEpoch-${filter.isNotEmpty}'),padding:const EdgeInsets.only(top:9),child:GlassSection(title:data.titleFor(e.key),subtitle:'Official source text',initiallyOpen:expanded||filter.isNotEmpty,child:SelectableText(e.value.join('\n\n'),style:TextStyle(fontSize:14*readingScale,height:1.55)))),
        ExpansionTile(title:const Text('Information not returned as separate fields'),children:[Padding(padding:const EdgeInsets.all(12),child:Text('Some information may appear under different headings or only in the original. Missing fields: ${labelSections.entries.where((e)=>!data.sections.containsKey(e.key)).map((e)=>e.value).join(', ')}'))]),
        const SizedBox(height:12),const Text('This is a partial reader, not a comprehensive encyclopedia or interaction assessment. Tables, figures and other information may only be available in the complete label.')
      ]);
    })
  ]))));
}

// Group only known source section identifiers; unknown headings stay accessible.
String labelCategory(String key){
 final base=key.replaceFirst(RegExp(r'_\d+$'),'');
 if(const ['purpose','indications_and_usage','active_ingredient','inactive_ingredient','description','dosage_forms_and_strengths','how_supplied','storage_and_handling'].contains(base))return 'Product';
 if(const ['warnings','warnings_and_precautions','contraindications','drug_interactions','adverse_reactions','overdosage','stop_use','do_not_use','ask_doctor','ask_doctor_or_pharmacist','other_safety_information','keep_out_of_reach_of_children','pregnancy','pregnancy_or_breast_feeding','nursing_mothers','use_in_specific_populations'].contains(base))return 'Safety';
 if(const ['dosage_and_administration','information_for_patients','patient_medication_information','spl_medguide','spl_patient_package_insert','instructions_for_use'].contains(base))return 'Label instructions';
 if(const ['clinical_pharmacology','mechanism_of_action','pharmacokinetics','clinical_studies','nonclinical_toxicology'].contains(base))return 'Clinical reference';
 return 'Other sections';
}
