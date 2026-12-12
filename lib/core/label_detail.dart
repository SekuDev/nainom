import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'design.dart';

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
};
class OfficialLabel {
  final String effective;
  final Map<String,List<String>> sections;
  const OfficialLabel(this.effective,this.sections);
}
OfficialLabel parseOfficialLabel(String body,String expected){
  final j=jsonDecode(body) as Map<String,dynamic>;
  final rows=j['results'] as List;
  final matches=rows.whereType<Map<String,dynamic>>().where((r)=>r['set_id']?.toString().toLowerCase()==expected.toLowerCase()).toList();
  if(matches.isEmpty)throw const FormatException('No exact label match');
  final row=matches.first;
  final result=<String,List<String>>{};
  for(final key in labelSections.keys){
    final value=row[key];
    if(value is List){final strings=value.whereType<String>().where((v)=>v.trim().isNotEmpty).toList();if(strings.isNotEmpty)result[key]=strings;}
  }
  return OfficialLabel(row['effective_time']?.toString()??'Not supplied',result);
}
Future<OfficialLabel> loadOfficialLabel(String id)async{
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

class LabelDetailPage extends StatefulWidget{
  final String title,setId,published;final Uri source;
  const LabelDetailPage({super.key,required this.title,required this.setId,required this.published,required this.source});
  @override State<LabelDetailPage> createState()=>_LabelDetailPageState();
}
class _LabelDetailPageState extends State<LabelDetailPage>{
  late Future<OfficialLabel> request;
  @override void initState(){super.initState();request=loadOfficialLabel(widget.setId);}
  Future<void> openSource()async{try{if(!await launchUrl(widget.source,mode:LaunchMode.externalApplication))throw StateError('Unavailable');}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not open full label.')));}}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Official label reader')),body:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
    SectionHero(eyebrow:'KNOWLEDGECORE',title:widget.title,subtitle:'DailyMed search result • ${widget.published}',icon:Icons.menu_book_outlined),
    const SizedBox(height:14),
    const Text('US product labeling for education only. Confirm the exact product, route, strength and local instructions with a pharmacist. Do not use this reader to choose or change a dose.'),
    const SizedBox(height:10),FilledButton.icon(onPressed:openSource,icon:const Icon(Icons.open_in_new),label:const Text('Open complete DailyMed label')),
    const SizedBox(height:14),
    FutureBuilder<OfficialLabel>(future:request,builder:(context,snapshot){
      if(snapshot.connectionState!=ConnectionState.done)return const Card(child:Padding(padding:EdgeInsets.all(20),child:Column(children:[LinearProgressIndicator(),SizedBox(height:10),Text('Retrieving official label sections…')])));
      if(snapshot.hasError||!snapshot.hasData)return Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(children:[const Text('An exact openFDA label was not retrieved. This does not establish safety or mean the information is absent. Open the original DailyMed label.'),TextButton(onPressed:()=>setState(()=>request=loadOfficialLabel(widget.setId)),child:const Text('Retry'))])));
      final data=snapshot.data!;
      return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Text('Source: openFDA drug labeling • effective date ${data.effective}',style:Theme.of(context).textTheme.labelMedium),
        const SizedBox(height:8),
        if(data.sections.containsKey('boxed_warning'))Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Icon(Icons.warning_amber_rounded,color:Theme.of(context).colorScheme.error),const SizedBox(width:8),const Expanded(child:Text('Boxed warning',style:TextStyle(fontWeight:FontWeight.bold)))]),const SizedBox(height:8),SelectableText(data.sections['boxed_warning']!.join('\n\n'))]))),
        for(final e in labelSections.entries.where((e)=>e.key!='boxed_warning'))Padding(padding:const EdgeInsets.only(top:8),child:Card(child:ExpansionTile(title:Text(e.value),subtitle:Text(data.sections.containsKey(e.key)?'Official label text':'Section not returned'),children:[Padding(padding:const EdgeInsets.fromLTRB(16,0,16,16),child:SelectableText(data.sections[e.key]?.join('\n\n')??'Not available in this response. Consult the full label and pharmacist.'))]))),
        const SizedBox(height:12),const Text('This is a partial reader, not a comprehensive encyclopedia or interaction assessment. Tables, figures and other information may only be available in the complete label.')
      ]);
    })
  ])));
}
