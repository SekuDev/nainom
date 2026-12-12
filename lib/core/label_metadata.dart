import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'glass.dart';

bool validSetId(String id)=>RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$').hasMatch(id);
class LabelMetaRow{
 final String value,detail;
 const LabelMetaRow(this.value,this.detail);
}
class LabelMetaPage{
 final List<LabelMetaRow> rows;final int pages;
 const LabelMetaPage(this.rows,this.pages);
}
LabelMetaPage parseLabelMeta(String body,String id,{required bool history}){
 final root=jsonDecode(body) as Map<String,dynamic>;
 final data=root['data'] as Map<String,dynamic>;
 final meta=root['metadata'] as Map<String,dynamic>;
 final set=history?(data['spl'] as Map)['setid']:data['setid'];
 if(set is! String||set.toLowerCase()!=id.toLowerCase())throw const FormatException('Unrelated label');
 final raw=data[history?'history':'ndcs'] as List;
 final rows=<LabelMetaRow>[];
 for(final row in raw.whereType<Map<String,dynamic>>()){
  final value=row[history?'spl_version':'ndc']?.toString()??'';
  if(value.isEmpty)continue;
  rows.add(LabelMetaRow(value,history?row['published_date']?.toString()??'Date not supplied':'US product code'));
 }
 return LabelMetaPage(rows,int.tryParse(meta['total_pages'].toString())??1);
}
Future<LabelMetaPage> getLabelMeta(String id,{required bool history,required int page})async{
 if(!validSetId(id)||page<1)throw const FormatException('Invalid reference');
 final client=HttpClient()..connectionTimeout=const Duration(seconds:10);
 try{
  final uri=Uri.https('dailymed.nlm.nih.gov','/dailymed/services/v2/spls/$id/${history?'history':'ndcs'}.json',{'pagesize':'30','page':'$page'});
  final req=await client.getUrl(uri).timeout(const Duration(seconds:12));req.followRedirects=false;
  final res=await req.close().timeout(const Duration(seconds:12));
  if(res.statusCode!=200)throw HttpException('Reference unavailable');
  final bytes=<int>[];
  await for(final chunk in res.timeout(const Duration(seconds:12))){bytes.addAll(chunk);if(bytes.length>2000000)throw const FormatException('Response too large');}
  return parseLabelMeta(utf8.decode(bytes),id,history:history);
 }finally{client.close(force:true);}
}
class LabelMetadataPage extends StatefulWidget{
 final String id;
 const LabelMetadataPage({super.key,required this.id});
 @override State<LabelMetadataPage> createState()=>_LabelMetadataPageState();
}
class _LabelMetadataPageState extends State<LabelMetadataPage>{
 bool history=true;int page=1;
 late Future<LabelMetaPage> request=getLabelMeta(widget.id,history:true,page:1);
 void load(bool h,int p)=>setState((){history=h;page=p;request=getLabelMeta(widget.id,history:h,page:p);});
 Future<void> pdf([String? version])async{
  if(!validSetId(widget.id))return;
  final url=version==null?Uri.https('dailymed.nlm.nih.gov','/dailymed/downloadpdffile.cfm',{'setId':widget.id}):Uri.https('dailymed.nlm.nih.gov','/dailymed/getFile.cfm',{'setid':widget.id,'type':'pdf','version':version});
  try{if(!await launchUrl(url,mode:LaunchMode.externalApplication))throw StateError('Unavailable');}
  catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not open source document.')));}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Product reference')),body:GlassBackdrop(child:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
 const Text('US DailyMed records for the selected label only. Product codes do not verify Philippine registration or authenticity. Older versions may be outdated.'),
 const SizedBox(height:12),OutlinedButton.icon(onPressed:()=>pdf(),icon:const Icon(Icons.picture_as_pdf_outlined),label:const Text('Open current full label PDF')),
 const SizedBox(height:10),
 Wrap(spacing:8,children:[ChoiceChip(label:const Text('Revision history'),selected:history,onSelected:(_)=>load(true,1)),ChoiceChip(label:const Text('Product codes'),selected:!history,onSelected:(_)=>load(false,1))]),
 const SizedBox(height:12),
 FutureBuilder<LabelMetaPage>(future:request,builder:(context,s){
 if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
 if(s.hasError||!s.hasData)return GlassPanel(padding:const EdgeInsets.all(14),child:Column(children:[const Text('Source details unavailable.'),TextButton(onPressed:()=>load(history,page),child:const Text('Retry'))]));
 final data=s.data!;
 return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 if(data.rows.isEmpty)const Text('No records returned by the source.'),
 for(final row in data.rows)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:ListTile(leading:Icon(history?Icons.history:Icons.numbers),title:Text(history?'Version ${row.value}':row.value),subtitle:Text(row.detail),trailing:history&&RegExp(r'^\d+$').hasMatch(row.value)?const Icon(Icons.open_in_new):null,onTap:history&&RegExp(r'^\d+$').hasMatch(row.value)?()=>pdf(row.value):null))),
 Wrap(alignment:WrapAlignment.spaceBetween,crossAxisAlignment:WrapCrossAlignment.center,children:[OutlinedButton(onPressed:page>1?()=>load(history,page-1):null,child:const Text('Previous')),Text('Page $page of ${data.pages}'),OutlinedButton(onPressed:page<data.pages?()=>load(history,page+1):null,child:const Text('Next'))])
 ]);
 })
 ]))));
}
