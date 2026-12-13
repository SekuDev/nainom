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
import 'medicine_query.dart';
import 'design.dart';

class LabelResult {
 final String title,setId,published,sourceName;final List<String> ingredients;
 const LabelResult(this.title,this.setId,this.published,{this.sourceName='DailyMed',this.ingredients=const []});
 Uri get url=>Uri.https('dailymed.nlm.nih.gov','/dailymed/drugInfo.cfm',{'setid':setId});
 Map<String,dynamic> toJson()=>{'title':title,'setid':setId,'published_date':published,'source_name':sourceName,'ingredients':ingredients};
}
List<LabelResult> parseLabels(String body){
 final decoded=jsonDecode(body) as Map<String,dynamic>;
 final rows=decoded['data'] as List;
 final seen=<String>{};
 return rows.whereType<Map<String,dynamic>>().where((r)=>r['title'] is String&&r['setid'] is String&&exactSetId(r['setid'] as String)&&seen.add((r['setid'] as String).toLowerCase())).map((r)=>LabelResult(r['title'] as String,r['setid'] as String,r['published_date']?.toString()??'Not supplied',sourceName:r['source_name']?.toString()??'DailyMed',ingredients:strings(r['ingredients']))).toList();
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
Future<IndexPageData> fetchIndex(String term,{required int page,required bool names,String type='both',String? rxcui,String? ndc,String? setId})async{
 final http=HttpClient()..connectionTimeout=const Duration(seconds:12);
 try{
 final uri=Uri.https('dailymed.nlm.nih.gov','/dailymed/services/v2/${names?'drugnames':'spls'}.json',{'pagesize':'30','page':'$page',if(term.isNotEmpty)'drug_name':term,if(rxcui!=null)'rxcui':rxcui,if(ndc!=null)'ndc':ndc,if(setId!=null)'setid':setId,if(term.isNotEmpty)'name_type':type});
 final req=await http.getUrl(uri).timeout(const Duration(seconds:15));req.followRedirects=false;
 final res=await req.close().timeout(const Duration(seconds:15));
 if(res.statusCode==404)return const IndexPageData(total:0,pages:0);
 if(res.statusCode!=200)throw HttpException('Reference service unavailable');
 final bytes=<int>[];
 await for(final chunk in res.timeout(const Duration(seconds:15))){bytes.addAll(chunk);if(bytes.length>3000000)throw const FormatException('Response too large');}
 return parseIndex(utf8.decode(bytes),names:names);
 }finally{http.close(force:true);}
}
Future<List<LabelResult>> searchLabels(String name)async=>(await fetchIndex(name,page:1,names:false)).labels;

typedef IndexLoader=Future<IndexPageData> Function(String term,{required int page,required bool names,String type,String? rxcui});
typedef CombinationLoader=Future<CombinationPage> Function(MedicineQuery query,int page);
typedef RxLoader=Future<List<RxName>> Function(String term);

class KnowledgeSearch extends StatefulWidget{
 final IndexLoader indexLoader;final CombinationLoader combinationLoader;final RxLoader rxLoader;
 final Future<List<LabelResult>> Function()? savedLoader;final String? initialQuery;
 const KnowledgeSearch({super.key,this.indexLoader=fetchIndex,this.combinationLoader=fetchCombination,this.rxLoader=fetchRxNames,this.savedLoader,this.initialQuery});
 @override State<KnowledgeSearch> createState()=>_KnowledgeSearchState();
}
class _KnowledgeSearchState extends State<KnowledgeSearch>{
 final query=TextEditingController();
 final saved=<String,LabelResult>{};
 bool inputEdited=false;
 DateTime? retrievedAt;
 bool loading=false,showSaved=false,names=false,saving=false,savedError=false,savedReady=false;
 bool combinationMode=false,rxLoading=false,rxAttempted=false;
 String? rxError,activeRxcui,activeLiteral;
 List<RxName> rxRows=[];
 List<String> recent=[];
 MedicineQuery? parsed;
 String type='both',term='',activeType='both';
 String? error;IndexPageData? data;
 int page=1,generation=0;
 @override void initState(){super.initState();query.text=widget.initialQuery??'';loadSaved();}
 // Search history is session-only: never persist typed medical search terms.
 @override void dispose(){query.dispose();super.dispose();}
 Future<void> loadSaved()async{
 try{final list=widget.savedLoader!=null?await widget.savedLoader!():await readSaved();if(mounted)setState((){for(final r in list){saved[r.setId]=r;}savedReady=true;});}
 catch(_){if(mounted)setState(()=>savedError=true);}
 }
 Future<List<LabelResult>> readSaved()async{final prefs=await SharedPreferences.getInstance();final raw=await RecordStore.readTool(prefs,'saved_labels_v2');return parseLabels(jsonEncode({'data':jsonDecode(raw)}));}
 Future<void> favorite(LabelResult r)async{
 if(saving||!savedReady)return;
 setState(()=>saving=true);
 final next={...saved};if(next.containsKey(r.setId)){next.remove(r.setId);}else{if(next.length>=250){setState(()=>saving=false);careToast(context,'Remove a saved reference before adding more.');return;}next[r.setId]=r;}
 try{await RecordStore.writeTool('saved_labels_v2',jsonEncode(next.values.map((r)=>r.toJson()).toList()));if(mounted)setState(()=>saved..clear()..addAll(next));}
 catch(_){if(mounted)careToast(context,'Could not save this reference.',error:true);}
 finally{if(mounted)setState(()=>saving=false);}
 }
 Future<void> search({int requested=1,bool? browseNames,String? name,String? rxcui,String? literal})async{
 final value=name??(requested==1?query.text.trim():term);
 if(value.isEmpty&&browseNames!=true&&rxcui==null){generation++;setState((){loading=false;data=null;parsed=null;error='Enter a medicine name, or use Browse source index under Advanced search.';});return;}
 final q=literal==null?MedicineQuery.parse(value):MedicineQuery(value,[cleanMedicineName(literal)]);
 final useNames=!q.combination&&(browseNames??names);
 final filter=requested==1?type:activeType;
 final code=rxcui;
 if(value.length>150||literal==null&&value.isNotEmpty&&!q.valid){generation++;setState((){loading=false;data=null;parsed=null;showSaved=false;rxRows=[];rxLoading=false;error='Enter up to five medicine names, separated by +, or use literal search for a printed brand name.';});return;}
 FocusScope.of(context).unfocus();
 final ticket=++generation;
 setState((){inputEdited=false;retrievedAt=null;loading=true;error=null;showSaved=false;names=useNames;data=null;term=value;activeType=filter;page=requested;parsed=q;combinationMode=q.combination&&code==null;activeRxcui=code;activeLiteral=literal;rxRows=[];rxError=null;rxLoading=false;rxAttempted=false;if(value.isNotEmpty){recent.remove(value);recent.insert(0,value);if(recent.length>5)recent.removeLast();}});
 try{
  IndexPageData result;
  if(q.combination&&code==null){
   final found=await widget.combinationLoader(q,requested);
   result=IndexPageData(total:found.sourceTotal,pages:((found.sourceTotal+24)~/25).clamp(0,40).toInt(),labels:found.candidates.map((r)=>LabelResult(r.title,r.id,r.effective,sourceName:'openFDA',ingredients:r.substances)).toList());
  }else{
   result=await widget.indexLoader(code!=null?'':literal??q.sourceTerm,page:requested,names:useNames,type:filter,rxcui:code);
  }
  if(mounted&&ticket==generation)setState((){data=result;retrievedAt=DateTime.now();});
 }catch(_){if(mounted&&ticket==generation)setState(()=>error='Could not retrieve source records. Check your connection and retry.');}
 finally{if(mounted&&ticket==generation)setState(()=>loading=false);}
 }
 Future<void> lookupRx()async{
  final q=parsed;if(q==null||!q.valid||rxLoading)return;
  final ticket=generation;
  setState((){rxLoading=true;rxAttempted=true;rxError=null;rxRows=[];});
  try{final rows=await widget.rxLoader(q.rxTerm);if(mounted&&ticket==generation)setState(()=>rxRows=rows);}
  catch(_){if(mounted&&ticket==generation)setState(()=>rxError='RxNorm lookup unavailable. Try again later.');}
  finally{if(mounted&&ticket==generation)setState(()=>rxLoading=false);}
 }
 void clear(){query.clear();generation++;setState((){inputEdited=false;retrievedAt=null;data=null;error=null;loading=false;showSaved=false;term='';page=1;parsed=null;combinationMode=false;activeRxcui=null;activeLiteral=null;rxRows=[];rxError=null;rxLoading=false;rxAttempted=false;});}
 void chooseTerm(String name){query.text=name;setState(()=>type='both');search(browseNames:false,name:name);}
 void editQuery(String value){if(value.trim()==term)return;generation++;setState((){inputEdited=true;loading=false;rxLoading=false;data=null;parsed=null;error=null;retrievedAt=null;rxRows=[];rxAttempted=false;rxError=null;showSaved=false;});}
 Future<void> localPortal()async{try{if(!await launchUrl(Uri.parse('https://verification.fda.gov.ph/'),mode:LaunchMode.externalApplication))throw StateError('Unavailable');}catch(_){if(mounted)careToast(context,'Could not open the registration portal.',error:true);}}
 @override Widget build(BuildContext context){
 final c=Theme.of(context).colorScheme,q=parsed;
 final rows=showSaved?saved.values.toList():data?.labels??const <LabelResult>[];
 final hasResults=data!=null||loading||error!=null||showSaved;
 final knownCombination=q!=null&&q.combination&&q.ingredients.length==2&&q.ingredients.toSet().containsAll(['ibuprofen','acetaminophen']);
 final showKnown=!showSaved&&knownCombination&&activeRxcui==null&&!rows.any((r)=>r.setId.toLowerCase()=='55cd65fc-91bf-4979-e063-6294a90ab9b7');
 return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  GlassPanel(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Text('Find a medicine',style:Theme.of(context).textTheme.headlineSmall),
   const SizedBox(height:5),const Text('Search a brand, generic name or ingredients joined with +.'),
   const SizedBox(height:12),
   TextField(controller:query,maxLength:150,textInputAction:TextInputAction.search,onChanged:editQuery,onSubmitted:(_)=>search(browseNames:false),decoration:InputDecoration(hintText:'e.g. paracetamol + ibuprofen',labelText:'Medicine name or ingredients',prefixIcon:const Icon(Icons.search),suffixIcon:ClearAction(controller:query,onClear:clear),counterText:'')),
   if(inputEdited)ValueListenableBuilder<TextEditingValue>(valueListenable:query,builder:(context,value,_){final suggestions=localMedicineSuggestions(value.text,referenceNames);return suggestions.isEmpty?const SizedBox.shrink():Padding(padding:const EdgeInsets.only(top:8),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Local name suggestions'),Wrap(spacing:6,runSpacing:4,children:[for(final name in suggestions)ActionChip(label:Text(name),onPressed:()=>chooseTerm(name))])]));}),
   const SizedBox(height:9),
   FilledButton.icon(onPressed:loading?null:()=>search(browseNames:false),icon:const Icon(Icons.search),label:const Text('Search official labels')),
   if(!hasResults&&!inputEdited)...[
    const SizedBox(height:8),Text('Try a search',style:Theme.of(context).textTheme.labelLarge),
    Wrap(spacing:6,runSpacing:4,children:[for(final name in ['Paracetamol','Ibuprofen + Paracetamol','Amoxicillin','Salbutamol'])ActionChip(label:Text(name),onPressed:()=>chooseTerm(name))]),
   ],
   const SizedBox(height:5),ExpansionTile(tilePadding:EdgeInsets.zero,childrenPadding:EdgeInsets.zero,title:const Text('Advanced search'),subtitle:const Text('Browse names or narrow a single name'),children:[
    Wrap(spacing:7,runSpacing:6,children:[for(final e in [('both','All names'),('g','Generic'),('b','Brand')])ChoiceChip(label:Text(e.$2),selected:type==e.$1,onSelected:loading?null:(v){if(v)setState(()=>type=e.$1);})]),
    Wrap(spacing:8,runSpacing:6,children:[OutlinedButton(onPressed:loading?null:()=>search(browseNames:true),child:const Text('Find names')),TextButton(onPressed:loading?null:(){query.clear();search(browseNames:true,name:'');},child:const Text('Browse source index')),TextButton(onPressed:loading?null:(){final value=query.text.trim();if(value.isNotEmpty)search(browseNames:false,name:value,literal:value);},child:const Text('Search exact printed name'))]),
    const Text('Name-type filters apply to single-name searches. Ingredient combinations use a separate source search.')
   ]),
   const Text('Search terms go to public US reference services. Do not enter personal details.',style:TextStyle(fontSize:12)),
   const SizedBox(height:8),Wrap(spacing:6,runSpacing:4,children:[ActionChip(avatar:const Icon(Icons.bookmark_outline,size:18),label:Text('Saved (${saved.length})'),onPressed:()=>setState(()=>showSaved=true)),ActionChip(avatar:const Icon(Icons.offline_pin_outlined,size:18),label:const Text('Offline'),onPressed:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const OfflineLibrary()))),ActionChip(avatar:const Icon(Icons.verified_outlined,size:18),label:const Text('PH registration'),onPressed:localPortal)])
  ])),
  const SizedBox(height:12),
  if(showSaved)Row(children:[Expanded(child:Text('Saved references',style:Theme.of(context).textTheme.titleLarge)),TextButton(onPressed:()=>setState(()=>showSaved=false),child:const Text('Back to search'))]),
  if(!showSaved&&q!=null&&q.original.isNotEmpty&&q.renamed)GlassPanel(padding:const EdgeInsets.all(13),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Text(combinationMode?'Ingredient combination':'Source search term',style:Theme.of(context).textTheme.titleMedium),
   const SizedBox(height:6),Wrap(spacing:6,runSpacing:5,children:[for(final part in q.ingredients)Chip(label:Text(part))]),
   const Text('US names may differ from local naming. This is a search normalization, not product equivalence.')
  ])),
  if(!showSaved&&loading)const GlassPanel(padding:EdgeInsets.all(16),child:LoadingSkeleton(label:'Searching official sources')),
  if(!showSaved&&error!=null)GlassPanel(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(error!,style:TextStyle(color:c.error)),TextButton.icon(onPressed:()=>search(requested:page,browseNames:names,name:term,rxcui:activeRxcui,literal:activeLiteral),icon:const Icon(Icons.refresh),label:const Text('Retry'))])),
  if(showSaved&&saved.isEmpty)const GlassPanel(padding:EdgeInsets.all(16),child:Text('No saved references yet. Save a product label from search results.')),
  if(!showSaved&&data!=null)...[
   const SizedBox(height:8),
   GlassPanel(padding:const EdgeInsets.all(12),child:Row(children:[Icon(Icons.cloud_done_outlined,color:c.primary),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(combinationMode?'openFDA response':'DailyMed response',style:Theme.of(context).textTheme.titleMedium),Text('Query: ${term.isEmpty?'Source index':term}',style:Theme.of(context).textTheme.bodySmall),if(retrievedAt!=null)Text('Retrieved ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(retrievedAt!))}',style:Theme.of(context).textTheme.bodySmall)]))])),
   const SizedBox(height:8),Text(combinationMode?'Combination label candidates':names?'Medicine names':'Official product labels',style:Theme.of(context).textTheme.titleLarge),
   const SizedBox(height:5),
   Text(data!.total==0?'No source records returned':combinationMode?'${rows.length} exact ingredient-set candidates on this page · ${data!.total} source records before filtering':'${data!.total} source records · Page $page of ${data!.pages}',style:Theme.of(context).textTheme.labelLarge),
   if(combinationMode)const Text('Candidates contain the requested ingredient names in openFDA metadata. Verify the full label, strength, route, manufacturer and local registration. This is not advice to take medicines together.'),
   if(data!.total==0||(names?data!.names.isEmpty:rows.isEmpty))GlassPanel(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text('No matching candidates on this page',style:Theme.of(context).textTheme.titleMedium),const SizedBox(height:5),
    const Text('The source may use a different name or lack matching metadata. No result does not mean a product does not exist.'),
    if(q!=null&&q.combination)Wrap(spacing:6,children:[for(final name in q.ingredients)ActionChip(label:Text('Search $name'),onPressed:()=>chooseTerm(name))]),
    if(q!=null&&q.original.isNotEmpty&&activeRxcui==null)TextButton.icon(onPressed:rxLoading?null:lookupRx,icon:const Icon(Icons.manage_search),label:const Text('Try RxNorm product names'))
   ])),
   if(names)for(final n in data!.names)Padding(padding:const EdgeInsets.only(top:7),child:GlassPanel(child:ListTile(leading:Icon(n.type=='G'?Icons.medication_outlined:Icons.inventory_2_outlined,color:c.primary),title:Text(n.name),subtitle:Text(n.type=='G'?'Generic name':n.type=='B'?'Brand name':'Medicine name'),trailing:const Icon(Icons.chevron_right),onTap:(){query.text=n.name;setState(()=>type=n.type=='G'?'g':n.type=='B'?'b':'both');search(browseNames:false,name:n.name,literal:n.name);}))),
  ],
  for(final r in rows)Padding(key:ValueKey(r.setId),padding:const EdgeInsets.only(top:8),child:GlassPanel(radius:20,padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Container(width:40,height:40,decoration:BoxDecoration(color:c.primaryContainer,borderRadius:BorderRadius.circular(12)),child:Icon(Icons.medication_liquid_outlined,color:c.onPrimaryContainer)),const SizedBox(width:10),Expanded(child:Text(r.title,style:Theme.of(context).textTheme.titleMedium)),IconButton(tooltip:saved.containsKey(r.setId)?'Remove saved reference':'Save reference',onPressed:saving||!savedReady?null:()=>favorite(r),icon:Icon(saved.containsKey(r.setId)?Icons.bookmark:Icons.bookmark_outline,color:c.primary))]),
   const SizedBox(height:5),Text('${r.sourceName} · ${r.sourceName=='openFDA'?'Effective date':'Published'}: ${r.published}',style:Theme.of(context).textTheme.bodySmall),
   if(r.ingredients.isNotEmpty)...[const SizedBox(height:5),Wrap(spacing:5,runSpacing:4,children:[for(final ingredient in r.ingredients)Chip(label:Text(ingredient),visualDensity:VisualDensity.compact)])],
   const SizedBox(height:6),OutlinedButton.icon(onPressed:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>LabelDetailPage(title:r.title,setId:r.setId,published:r.published,source:r.url,discoverySource:r.sourceName))),icon:const Icon(Icons.article_outlined),label:const Text('Read official label'))
  ]))),
  if(!showSaved&&data!=null&&data!.pages>1)Wrap(alignment:WrapAlignment.spaceBetween,crossAxisAlignment:WrapCrossAlignment.center,spacing:8,runSpacing:6,children:[OutlinedButton.icon(onPressed:page>1&&!loading?()=>search(requested:page-1,name:term,rxcui:activeRxcui,literal:activeLiteral):null,icon:const Icon(Icons.chevron_left),label:const Text('Previous')),Text('$page / ${data!.pages}'),OutlinedButton(onPressed:page<data!.pages&&!loading?()=>search(requested:page+1,name:term,rxcui:activeRxcui,literal:activeLiteral):null,child:const Text('Next page'))]),
  if(showKnown)...[
   const SizedBox(height:8),GlassPanel(padding:const EdgeInsets.all(13),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Known US reference',style:TextStyle(fontWeight:FontWeight.bold)),const Text('Advil Dual Action with Acetaminophen: an independently located DailyMed label for these ingredient names. Not a search result or a local brand match. The current label is fetched when opened.'),TextButton.icon(onPressed:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>LabelDetailPage(title:'Advil Dual Action with Acetaminophen',setId:'55cd65fc-91bf-4979-e063-6294a90ab9b7',published:'Reference link',source:Uri.https('dailymed.nlm.nih.gov','/dailymed/drugInfo.cfm',{'setid':'55cd65fc-91bf-4979-e063-6294a90ab9b7'}),discoverySource:'Curated DailyMed reference'))),icon:const Icon(Icons.article_outlined),label:const Text('Open reference label'))]))
  ],
  if(!showSaved&&q!=null&&q.valid&&activeRxcui==null&&error!=null)TextButton.icon(onPressed:rxLoading?null:lookupRx,icon:const Icon(Icons.manage_search),label:const Text('Try RxNorm instead')),
  if(!showSaved&&data!=null&&q!=null&&q.valid&&activeRxcui==null&&rows.isNotEmpty)TextButton.icon(onPressed:rxLoading?null:lookupRx,icon:const Icon(Icons.manage_search),label:const Text('Explore RxNorm product names')),
  if(!showSaved&&rxLoading)const LinearProgressIndicator(),
  if(!showSaved&&rxError!=null)Text(rxError!),
  if(!showSaved&&rxAttempted&&!rxLoading&&rxError==null)...[
   Text('RxNorm product names',style:Theme.of(context).textTheme.titleLarge),
   const Text('US nomenclature candidates, not a clinical assessment. Choose a product to look up its associated DailyMed labels.'),
   if(rxRows.isEmpty)const Text('No RxNorm product names returned.'),
   for(final r in rxRows.take(20))ListTile(title:Text(r.name),subtitle:Text('RxNorm ID ${r.id}'),trailing:const Icon(Icons.chevron_right),onTap:()=>search(browseNames:false,name:term,rxcui:r.id))
  ],
  const SizedBox(height:16),Text('Your reference tools',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),
  ToolTile(icon:Icons.list_alt_rounded,title:'Browse medicine names',subtitle:'${referenceNames.length} local search shortcuts',onTap:()async{final name=await showModalBottomSheet<String>(context:context,isScrollControlled:true,useSafeArea:true,builder:(_)=>const ReferenceNames());if(name!=null&&mounted)chooseTerm(name);}),
  const SizedBox(height:8),ToolTile(icon:Icons.bookmark_outline,title:'Saved references',subtitle:'${saved.length} bookmarked product labels',onTap:(){setState(()=>showSaved=!showSaved);}),
  const SizedBox(height:8),ToolTile(icon:Icons.offline_pin_outlined,title:'Offline library',subtitle:'Open stored source snapshots',onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const OfflineLibrary()))),
  if(savedError)const Text('Saved references could not be loaded. Saving is disabled.'),
  if(recent.isNotEmpty)...[const SizedBox(height:12),Row(children:[Expanded(child:Text('Recent searches (this session)',style:Theme.of(context).textTheme.titleMedium)),TextButton(onPressed:()=>setState(()=>recent=[]),child:const Text('Clear'))]),Wrap(spacing:6,runSpacing:5,children:[for(final name in recent)ActionChip(label:Text(name),onPressed:()=>chooseTerm(name))])],
  const SizedBox(height:14),ToolTile(icon:Icons.verified_outlined,title:'Philippine FDA verification',subtitle:'Check the exact local product in the official portal',onTap:localPortal),
  const SizedBox(height:8),const Text('US labels do not establish Philippine registration or product equivalence. These references are not prescriptions or a complete interaction assessment.')
 ]);
 }
}
