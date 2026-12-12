import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class LabelResult {
  final String title, setId, published;
  const LabelResult(this.title,this.setId,this.published);
  Uri get url=>Uri.https('dailymed.nlm.nih.gov','/dailymed/drugInfo.cfm',{'setid':setId});
}
List<LabelResult> parseLabels(String body) {
  final decoded=jsonDecode(body) as Map<String,dynamic>;
  final rows=decoded['data'] as List;
  return rows.whereType<Map<String,dynamic>>().where((r)=>r['title'] is String && r['setid'] is String && RegExp(r'^[a-fA-F0-9-]{36}$').hasMatch(r['setid'] as String)).map((r)=>LabelResult(r['title'] as String,r['setid'] as String,r['published_date']?.toString()??'Not supplied')).toList();
}
Future<List<LabelResult>> searchLabels(String name) async {
  final http=HttpClient()..connectionTimeout=const Duration(seconds:12);
  try {
    final uri=Uri.https('dailymed.nlm.nih.gov','/dailymed/services/v2/spls.json',{'drug_name':name,'pagesize':'20'});
    final req=await http.getUrl(uri).timeout(const Duration(seconds:15));
    req.followRedirects=false;
    final res=await req.close().timeout(const Duration(seconds:15));
    if(res.statusCode!=200)throw HttpException('Reference service unavailable');
    final bytes=await res.transform(utf8.decoder).join().timeout(const Duration(seconds:15));
    return parseLabels(bytes);
  }finally{http.close(force:true);}
}

class KnowledgeSearch extends StatefulWidget {
  const KnowledgeSearch({super.key});
  @override State<KnowledgeSearch> createState()=>_KnowledgeSearchState();
}
class _KnowledgeSearchState extends State<KnowledgeSearch>{
  final query=TextEditingController();
  bool loading=false, searched=false;
  String? error;
  List<LabelResult> results=[];
  int generation=0;
  @override void dispose(){query.dispose();super.dispose();}
  Future<void> search()async{
    final value=query.text.trim();
    if(value.length<2)return;
    final ticket=++generation;
    setState((){loading=true;searched=true;error=null;results=[];});
    try{final found=await searchLabels(value);if(mounted&&generation==ticket)setState(()=>results=found);}
    catch(_){if(mounted&&generation==ticket)setState(()=>error='Could not retrieve labels. Check your connection and try again.');}
    finally{if(mounted&&generation==ticket)setState(()=>loading=false);}
  }
  @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text('Medicine label explorer',style:Theme.of(context).textTheme.titleLarge),
    const SizedBox(height:8),const Text('Search US DailyMed labels by generic or brand name. Only your search text is sent to DailyMed; do not enter personal information. Results may not match Philippine formulations.'),
    const SizedBox(height:12),
    TextField(controller:query,maxLength:100,textInputAction:TextInputAction.search,onSubmitted:(_)=>search(),decoration:InputDecoration(labelText:'Medicine name',prefixIcon:const Icon(Icons.search),suffixIcon:IconButton(tooltip:'Clear search',icon:const Icon(Icons.close),onPressed:(){query.clear();generation++;setState((){results=[];loading=false;searched=false;error=null;});}),border:const OutlineInputBorder())),
    FilledButton.icon(onPressed:loading?null:search,icon:const Icon(Icons.travel_explore),label:const Text('Search official labels')),
    if(loading)const Padding(padding:EdgeInsets.symmetric(vertical:12),child:LinearProgressIndicator()),
    if(error!=null)Text(error!),
    if(searched&&!loading&&error==null&&results.isEmpty)const Text('No matching labels returned. This is not proof the medicine is unavailable.'),
    ...results.map((r)=>ListTile(contentPadding:EdgeInsets.zero,title:Text(r.title),subtitle:Text('DailyMed • ${r.published}'),trailing:const Icon(Icons.open_in_new),onTap:()async{try{if(!await launchUrl(r.url,mode:LaunchMode.externalApplication))throw StateError('Cannot open');}catch(_){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not open label.')));}})),
    if(results.isNotEmpty)const Text('Up to 20 results. Verify the exact product, strength and formulation with a pharmacist. This search is not an interaction checker.')
  ])));
}
