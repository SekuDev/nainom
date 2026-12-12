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
 final rows=s.data!;
 if(rows.isEmpty)return const GlassPanel(padding:EdgeInsets.all(18),child:Text('No copies yet. Open a medicine label and choose Save offline copy.'));
 return Column(children:[for(final row in rows)Padding(padding:const EdgeInsets.only(bottom:9),child:GlassPanel(child:ListTile(leading:const Icon(Icons.offline_pin_outlined),title:Text(row['title']?.toString()??'Saved label ${row['setid']}'),subtitle:Text('${row['sourceName']??'openFDA'} · saved ${row['savedAt']??'unknown'}'),trailing:const Icon(Icons.chevron_right),onTap:()async{
 final id=row['setid'] as String;
 await Navigator.of(context).push(MaterialPageRoute(builder:(_)=>LabelDetailPage(title:row['title']?.toString()??'Saved label',setId:id,published:row['published']?.toString()??'Not supplied',source:Uri.https('dailymed.nlm.nih.gov','/dailymed/drugInfo.cfm',{'setid':id}),startOffline:true)));
 if(mounted)setState(()=>request=load());
 })))]);
 })
 ]))));
}
