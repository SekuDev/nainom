import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'glass.dart';

class DocumentVaultPage extends StatefulWidget{
 const DocumentVaultPage({super.key});
 @override State<DocumentVaultPage> createState()=>_DocumentVaultPageState();
}
class _DocumentVaultPageState extends State<DocumentVaultPage>{
 static const channel=MethodChannel('com.nainom.app/vault');
 List<Map<String,dynamic>> rows=[];
 bool busy=true,failed=false;
 @override void initState(){super.initState();channel.invokeMethod<bool>('protect',true).catchError((_)=>false);reload();}
 @override void dispose(){channel.invokeMethod<bool>('protect',false).catchError((_)=>false);super.dispose();}
 Future<void> reload()async{
  try{final data=await channel.invokeListMethod<dynamic>('list');if(mounted)setState((){rows=(data??[]).map((r)=>Map<String,dynamic>.from(r as Map)).toList();failed=false;});}
  catch(_){if(mounted)setState(()=>failed=true);}
  finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> add()async{
  String title='';
  final selected=await showDialog<String>(context:context,builder:(c)=>AlertDialog(title:const Text('Sample document'),content:TextField(maxLength:80,onChanged:(v)=>title=v,decoration:const InputDecoration(labelText:'Document title')),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,title.trim()),child:const Text('Choose file'))]));
  if(!mounted||selected==null||selected.isEmpty)return;
  setState(()=>busy=true);
  try{await channel.invokeMethod<String>('pick',selected);}
  catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not import. Choose a local JPEG, PNG or PDF under 5 MB.')));}
  if(mounted)await reload();
 }
 Future<void> remove(Map<String,dynamic> row)async{
  final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Remove document?'),content:const Text('The app copy will be removed. Your original file is not changed.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Remove'))]));
  if(yes!=true||!mounted)return;
  setState(()=>busy=true);
  try{await channel.invokeMethod<bool>('remove',row['id']);}
  catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not remove document.')));}
  if(mounted)await reload();
 }
 @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 Text('Document vault',style:Theme.of(context).textTheme.headlineMedium),
 const SizedBox(height:8),const Text('For sample files only. Copies are encrypted using the Android Keystore. PDF rendering uses a temporary app-private file; it is removed after rendering. No cloud sync or independent security validation.'),
 const SizedBox(height:12),
 FilledButton.icon(onPressed:busy||failed||rows.length>=20?null:add,icon:const Icon(Icons.add),label:const Text('Import sample document')),
 const SizedBox(height:8),Text('${rows.length}/20 files · maximum 5 MB each'),
 if(busy)const LinearProgressIndicator(),
 if(failed)TextButton(onPressed:busy?null:(){setState(()=>busy=true);reload();},child:const Text('Storage unavailable. Retry')),
 if(!busy&&!failed&&rows.isEmpty)const Padding(padding:EdgeInsets.all(20),child:Text('No imported files.')),
 for(final r in rows)Padding(padding:const EdgeInsets.only(top:8),child:GlassPanel(child:ListTile(leading:Icon(r['mime']=='application/pdf'?Icons.picture_as_pdf_outlined:Icons.image_outlined),title:Text(r['title'].toString()),subtitle:Text('${((r['size'] as num)/1024).round()} KB'),onTap:busy||failed?null:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>DocumentPreview(id:r['id'] as String,title:r['title'] as String))),trailing:IconButton(tooltip:'Remove document',onPressed:busy||failed?null:()=>remove(r),icon:const Icon(Icons.delete_outline)))))
 ]);
}
class DocumentPreview extends StatefulWidget{
 final String id,title;
 const DocumentPreview({super.key,required this.id,required this.title});
 @override State<DocumentPreview> createState()=>_DocumentPreviewState();
}
class _DocumentPreviewState extends State<DocumentPreview>{
 int page=0;
 late Future<Map<dynamic,dynamic>?> request=load();
 Future<Map<dynamic,dynamic>?> load()=>_DocumentVaultPageState.channel.invokeMapMethod<dynamic,dynamic>('preview',{'id':widget.id,'page':page});
 void change(int n)=>setState((){page=n;request=load();});
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.title)),body:SafeArea(child:FutureBuilder<Map<dynamic,dynamic>?>(future:request,builder:(context,s){
  if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
  if(s.hasError||s.data==null)return Center(child:TextButton(onPressed:()=>change(page),child:const Text('Preview unavailable. Retry')));
  final data=s.data!,pages=data['pages'] as int,bytes=data['image'] as Uint8List;
  return Column(children:[
   Expanded(child:InteractiveViewer(minScale:1,maxScale:4,child:Center(child:Image.memory(bytes,fit:BoxFit.contain,gaplessPlayback:false)))),
   Row(mainAxisAlignment:MainAxisAlignment.spaceAround,children:[IconButton(tooltip:'Previous page',onPressed:page>0?()=>change(page-1):null,icon:const Icon(Icons.chevron_left)),Text('${page+1} / $pages'),IconButton(tooltip:'Next page',onPressed:page+1<pages?()=>change(page+1):null,icon:const Icon(Icons.chevron_right))])
  ]);
 })));
}
