import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'privacy.dart';
import 'label_detail.dart';
import 'label_metadata.dart';
import 'glass.dart';

class OfflineLibrary extends StatefulWidget{
 const OfflineLibrary({super.key});
 @override State<OfflineLibrary> createState()=>_OfflineLibraryState();
}
class _OfflineLibraryState extends State<OfflineLibrary>{
 late Future<List<Map<String,dynamic>>> request=load();
 String query='';bool newest=true;
 final controller=TextEditingController();
 @override void dispose(){controller.dispose();super.dispose();}
 Future<List<Map<String,dynamic>>> load()async{
  final prefs=await SharedPreferences.getInstance();
  final raw=await RecordStore.readTool(prefs,'offline_labels_v1');
  return (jsonDecode(raw) as List).whereType<Map<String,dynamic>>().where((r)=>r['setid'] is String&&validSetId(r['setid'] as String)).toList();
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Offline library')),body:GlassBackdrop(child:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
 const Text('Stored reference snapshots may be outdated. They are not a complete drug index. Open the current official source when online.'),
 const SizedBox(height:12),
 FutureBuilder<List<Map<String,dynamic>>>(future:request,builder:(context,s){
 if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
 if(s.hasError||!s.hasData)return Column(children:[const Text('Could not load offline records.'),TextButton(onPressed:()=>setState(()=>request=load()),child:const Text('Retry'))]);
 final all=s.data!;
 final rows=all.where((row)=>'${row['title']??''} ${row['setid']} ${row['sourceName']??''}'.toLowerCase().contains(query)).toList()..sort((a,b){if(newest)return (b['savedAt']??'').toString().compareTo((a['savedAt']??'').toString());return (a['title']??'').toString().toLowerCase().compareTo((b['title']??'').toString().toLowerCase());});
 if(all.isEmpty)return const GlassPanel(padding:EdgeInsets.all(18),child:Text('No copies yet. Open a medicine label and choose Save offline copy.'));
 return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[TextField(controller:controller,onChanged:(value)=>setState(()=>query=value.trim().toLowerCase()),decoration:InputDecoration(labelText:'Find stored label',prefixIcon:const Icon(Icons.search),suffixIcon:IconButton(tooltip:'Clear stored label search',onPressed:(){controller.clear();setState(()=>query='');},icon:const Icon(Icons.clear)))),const SizedBox(height:8),Wrap(spacing:8,runSpacing:6,children:[ChoiceChip(label:const Text('Newest first'),selected:newest,onSelected:(_)=>setState(()=>newest=true)),ChoiceChip(label:const Text('Name A–Z'),selected:!newest,onSelected:(_)=>setState(()=>newest=false))]),const SizedBox(height:8),Text('${rows.length} of ${all.length} stored labels'),const SizedBox(height:8),if(rows.isEmpty)const Text('No stored labels match this search.'),for(final row in rows)Padding(padding:const EdgeInsets.only(bottom:9),child:GlassPanel(child:ListTile(leading:const Icon(Icons.offline_pin_outlined),title:Text(row['title']?.toString()??'Saved label ${row['setid']}'),subtitle:Text('${row['sourceName']??'openFDA'} · saved ${row['savedAt']??'unknown'}'),trailing:const Icon(Icons.chevron_right),onTap:()async{
 final id=row['setid'] as String;
 await Navigator.of(context).push(MaterialPageRoute(builder:(_)=>LabelDetailPage(title:row['title']?.toString()??'Saved label',setId:id,published:row['published']?.toString()??'Not supplied',source:Uri.https('dailymed.nlm.nih.gov','/dailymed/drugInfo.cfm',{'setid':id}),startOffline:true,discoverySource:row['discoverySource']?.toString()??'Stored reference')));
 if(mounted)setState(()=>request=load());
 })))]);
 })
 ]))));
}
