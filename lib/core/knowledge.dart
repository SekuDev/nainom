import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'language.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'label_detail.dart';
import 'experience.dart';
import 'privacy.dart';
import 'motion.dart';
import 'reference_names.dart';
import 'offline_library.dart';
import 'glass.dart';

class LabelResult {
 final String title,setId,published;
 const LabelResult(this.title,this.setId,this.published);
 Uri get url=>Uri.https('dailymed.nlm.nih.gov','/dailymed/drugInfo.cfm',{'setid':setId});
 Map<String,dynamic> toJson()=>{'title':title,'setid':setId,'published_date':published};
}
List<LabelResult> parseLabels(String body){
 final decoded=jsonDecode(body) as Map<String,dynamic>;
 final rows=decoded['data'] as List;
 return rows.whereType<Map<String,dynamic>>().where((r)=>r['title'] is String&&r['setid'] is String&&RegExp(r'^[a-fA-F0-9-]{36}$').hasMatch(r['setid'] as String)).map((r)=>LabelResult(r['title'] as String,r['setid'] as String,r['published_date']?.toString()??'Not supplied')).toList();
}
class IndexName{
 final String name,type;
 const IndexName(this.name,this.type);
}
class IndexPageData{
 final List<IndexName> names;final List<LabelResult> labels;final int total,pages;
 const IndexPageData({this.names=const [],this.labels=const [],required this.total,required this.pages});
}
IndexPageData parseIndex(String body,{required bool names}){
 final j=jsonDecode(body) as Map<String,dynamic>;
 final meta=j['metadata'] as Map<String,dynamic>;
 final total=int.parse(meta['total_elements'].toString()),pages=int.parse(meta['total_pages'].toString());
 final rows=j['data'] as List;
 return IndexPageData(total:total,pages:pages,names:names?rows.whereType<Map<String,dynamic>>().where((r)=>r['drug_name'] is String).map((r)=>IndexName(r['drug_name'] as String,r['name_type']?.toString()??'')).toList():const [],labels:names?const []:parseLabels(body));
}
Future<IndexPageData> fetchIndex(String term,{required int page,required bool names,String type='both'})async{
 final http=HttpClient()..connectionTimeout=const Duration(seconds:12);
 try{
 final uri=Uri.https('dailymed.nlm.nih.gov','/dailymed/services/v2/${names?'drugnames':'spls'}.json',{'pagesize':'30','page':'$page',if(term.isNotEmpty)'drug_name':term,'name_type':type});
 final req=await http.getUrl(uri).timeout(const Duration(seconds:15));req.followRedirects=false;
 final res=await req.close().timeout(const Duration(seconds:15));
 if(res.statusCode!=200)throw HttpException('Reference service unavailable');
 final bytes=<int>[];
 await for(final chunk in res.timeout(const Duration(seconds:15))){bytes.addAll(chunk);if(bytes.length>3000000)throw const FormatException('Response too large');}
 return parseIndex(utf8.decode(bytes),names:names);
 }finally{http.close(force:true);}
}
Future<List<LabelResult>> searchLabels(String name)async=>(await fetchIndex(name,page:1,names:false)).labels;

class KnowledgeSearch extends StatefulWidget{
 const KnowledgeSearch({super.key});
 @override State<KnowledgeSearch> createState()=>_KnowledgeSearchState();
}
class _KnowledgeSearchState extends State<KnowledgeSearch>{
 final query=TextEditingController();
 final saved=<String,LabelResult>{};
 bool loading=false,showSaved=false,names=true,saving=false,savedError=false,savedReady=false;
 String type='both',term='',activeType='both';
 String? error;IndexPageData? data;
 int page=1,generation=0;
 @override void initState(){super.initState();loadSaved();}
 @override void dispose(){query.dispose();super.dispose();}
 Future<void> loadSaved()async{
 try{final prefs=await SharedPreferences.getInstance();final raw=await RecordStore.readTool(prefs,'saved_labels_v2');final list=parseLabels(jsonEncode({'data':jsonDecode(raw)}));if(mounted)setState((){for(final r in list){saved[r.setId]=r;}savedReady=true;});}
 catch(_){if(mounted)setState(()=>savedError=true);}
 }
 Future<void> favorite(LabelResult r)async{
 if(saving||!savedReady)return;
 setState(()=>saving=true);
 final next={...saved};if(next.containsKey(r.setId)){next.remove(r.setId);}else{if(next.length>=250){setState(()=>saving=false);careToast(context,'Remove a saved reference before adding more.');return;}next[r.setId]=r;}
 try{await RecordStore.writeTool('saved_labels_v2',jsonEncode(next.values.map((r)=>r.toJson()).toList()));if(mounted)setState(()=>saved..clear()..addAll(next));}
 catch(_){if(mounted)careToast(context,'Could not save this reference.',error:true);}
 finally{if(mounted)setState(()=>saving=false);}
 }
 Future<void> search({int requested=1,bool? browseNames,String? name})async{
 final useNames=browseNames??names;
 final value=name??(requested==1?query.text.trim():term);
 final filter=requested==1?type:activeType;
 if(value.length>150)return;
 final ticket=++generation;
 setState((){loading=true;error=null;showSaved=false;names=useNames;data=null;term=value;activeType=filter;page=requested;});
 try{final result=await fetchIndex(value,page:requested,names:useNames,type:filter);if(mounted&&ticket==generation)setState(()=>data=result);}
 catch(_){if(mounted&&ticket==generation)setState(()=>error='Could not connect to DailyMed. Try again when online.');}
 finally{if(mounted&&ticket==generation)setState(()=>loading=false);}
 }
 void clear(){query.clear();generation++;setState((){data=null;error=null;loading=false;showSaved=false;term='';page=1;});}
 Future<void> localPortal()async{try{if(!await launchUrl(Uri.parse('https://verification.fda.gov.ph/'),mode:LaunchMode.externalApplication))throw StateError('Unavailable');}catch(_){if(mounted)careToast(context,'Could not open the registration portal.',error:true);}}
 @override Widget build(BuildContext context){
 final c=Theme.of(context).colorScheme;
 final rows=showSaved?saved.values.toList():data?.labels??const <LabelResult>[];
 return GlassPanel(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 CareText('Medicine index',style:Theme.of(context).textTheme.headlineSmall),
 const SizedBox(height:5),const Text('Browse official US medicine names and product labels. Search terms are sent to DailyMed; do not enter personal details.'),
 const SizedBox(height:12),
 TextField(controller:query,maxLength:150,textInputAction:TextInputAction.search,onSubmitted:(_)=>search(),decoration:InputDecoration(labelText:'Generic or brand name',prefixIcon:const Icon(Icons.search),suffixIcon:ClearAction(controller:query,onClear:clear))),
 AnimatedSize(duration:MotionCore.duration(context),child:Wrap(spacing:7,runSpacing:6,children:[for(final e in [('both','All names'),('g','Generic'),('b','Brand')])ChoiceChip(label:CareText(e.$2),selected:type==e.$1,onSelected:loading?null:(v){if(v)setState(()=>type=e.$1);})])),
 const SizedBox(height:10),
 Wrap(spacing:8,runSpacing:8,children:[FilledButton.icon(onPressed:loading?null:()=>search(browseNames:true),icon:const Icon(Icons.search),label:const CareText('Find names')),OutlinedButton(onPressed:loading?null:()=>search(browseNames:false),child:const CareText('Find labels')),TextButton(onPressed:loading?null:(){query.clear();search(browseNames:true,name:'');},child:const CareText('Browse all'))]),
 const SizedBox(height:8),
 OutlinedButton.icon(onPressed:loading?null:()async{final name=await showModalBottomSheet<String>(context:context,isScrollControlled:true,useSafeArea:true,builder:(_)=>const ReferenceNames());if(name!=null&&mounted){query.text=name;setState(()=>type='both');await search(browseNames:true,name:name);}},icon:const Icon(Icons.list_alt_rounded),label:const Text('139 quick-search names')),
 OutlinedButton.icon(onPressed:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const OfflineLibrary())),icon:const Icon(Icons.offline_pin_outlined),label:const Text('Offline library')),
 TextButton.icon(onPressed:()=>setState(()=>showSaved=!showSaved),icon:Icon(showSaved?Icons.search:Icons.bookmark_outline),label:Text(showSaved?'Back to results':'Saved references (${saved.length})')),
 if(savedError)const Text('Saved references could not be loaded. Saving is disabled.'),
 if(loading&&!showSaved)const LoadingSkeleton(),
 if(!showSaved&&error!=null)GlassPanel(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(error!,style:TextStyle(color:c.error)),TextButton.icon(onPressed:()=>search(requested:page,browseNames:names,name:term),icon:const Icon(Icons.refresh),label:const Text('Retry search'))])),
 if(showSaved&&saved.isEmpty)const CareText('No saved references.'),
 if(!showSaved&&data!=null)...[
 Text('${data!.total} source records • Page $page of ${data!.pages}',style:Theme.of(context).textTheme.labelLarge),
 if(data!.total==0)const Text('No results returned. Try another spelling or verify the local product.'),
 if(names)for(final n in data!.names)ListTile(contentPadding:EdgeInsets.zero,leading:Icon(n.type=='G'?Icons.medication_outlined:Icons.inventory_2_outlined,color:c.primary),title:Text(n.name),subtitle:Text(n.type=='G'?'Generic name':n.type=='B'?'Brand name':'Medicine name'),trailing:const Icon(Icons.chevron_right),onTap:(){query.text=n.name;setState(()=>type=n.type=='G'?'g':n.type=='B'?'b':'both');search(browseNames:false,name:n.name);}),
 ],
 for(final r in rows)Padding(key:ValueKey(r.setId),padding:const EdgeInsets.only(bottom:7),child:GlassPanel(radius:18,child:ListTile(contentPadding:EdgeInsets.zero,title:Text(r.title),subtitle:Text('DailyMed · ${r.published}'),trailing:IconButton(tooltip:saved.containsKey(r.setId)?'Remove saved reference':'Save reference',onPressed:saving||!savedReady?null:()=>favorite(r),icon:AnimatedSwitcher(duration:MotionCore.duration(context,180),child:Icon(saved.containsKey(r.setId)?Icons.favorite:Icons.favorite_border,key:ValueKey(saved.containsKey(r.setId)),color:c.primary))),onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>LabelDetailPage(title:r.title,setId:r.setId,published:r.published,source:r.url)))))),
 if(!showSaved&&data!=null&&data!.pages>1)Wrap(alignment:WrapAlignment.spaceBetween,crossAxisAlignment:WrapCrossAlignment.center,spacing:8,runSpacing:6,children:[OutlinedButton.icon(onPressed:page>1&&!loading?()=>search(requested:page-1):null,icon:const Icon(Icons.chevron_left),label:const CareText('Previous')),Text('$page / ${data!.pages}'),OutlinedButton(onPressed:page<data!.pages&&!loading?()=>search(requested:page+1):null,child:const CareText('Next page'))]),
 const Divider(height:24),
 CareText('Philippine product verification',style:Theme.of(context).textTheme.titleMedium),
 const Text('US labeling does not establish Philippine registration, availability or equivalence. Verify the exact local medicine.'),
 TextButton.icon(onPressed:localPortal,icon:const Icon(Icons.open_in_new),label:const CareText('Philippine FDA portal')),
 const Text('References are not prescriptions or a complete drug-interaction assessment.')
 ])));
 }
}
