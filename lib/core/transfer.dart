import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'medication.dart';
import 'glass.dart';

class TransferRecords {
 final List<Medication> meds;final Set<String> taken;
 const TransferRecords(this.meds,this.taken);
 String encode()=>jsonEncode({'schema':1,'meds':meds.map((m)=>m.toJson()).toList(),'taken':taken.toList()});
 static TransferRecords decode(String raw){
  if(raw.length>2*1024*1024)throw const FormatException('File too large');
  final j=jsonDecode(raw) as Map<String,dynamic>;
  if(j['schema']!=1||j['meds'] is! List||j['taken'] is! List)throw const FormatException('Unsupported format');
  final rows=j['meds'] as List,logs=j['taken'] as List;
  if(rows.length>100||logs.length>20000)throw const FormatException('Too many records');
  final meds=<Medication>[],ids=<String>{};
  bool date(String s){final d=DateTime.tryParse(s);return d!=null&&dateKey(d)==s;}
  for(final row in rows){
   final m=Medication.fromJson(Map<String,dynamic>.from(row as Map));
   if(!RegExp(r'^[0-9A-Za-z_-]{1,100}$').hasMatch(m.id)||!ids.add(m.id)||m.name.trim().isEmpty||m.name.length>300||m.hour<0||m.hour>23||m.minute<0||m.minute>59||m.weekdays.any((d)=>d<1||d>7)||m.weekdays.toSet().length!=m.weekdays.length||m.intervalDays<0||m.intervalDays==1||m.intervalDays>30||(m.intervalDays==0&&m.weekdays.isEmpty)||(m.startDate.isNotEmpty&&!date(m.startDate))||(m.intervalDays>0&&!date(m.startDate))||(m.endDate.isNotEmpty&&!date(m.endDate))||(m.endDate.isNotEmpty&&m.startDate.isNotEmpty&&m.endDate.compareTo(m.startDate)<0))throw const FormatException('Invalid schedule');
   meds.add(m);
  }
  final taken=<String>{};
  for(final log in logs){
   if(log is! String)throw const FormatException('Invalid record');
   final parts=log.split(':');
   if(parts.length!=2||!RegExp(r'^[0-9A-Za-z_-]{1,100}$').hasMatch(parts[0])||!date(parts[1])||parts[1].compareTo(dateKey(DateTime.now()))>0)throw const FormatException('Invalid log date');
   taken.add(log);
  }
  return TransferRecords(meds,taken);
 }
}
class TransferPage extends StatefulWidget{
 final TransferRecords records;final bool canRestore;
 const TransferPage({super.key,required this.records,required this.canRestore});
 @override State<TransferPage> createState()=>_TransferPageState();
}
class _TransferPageState extends State<TransferPage>{
 static const channel=MethodChannel('com.nainom.app/transfer');
 bool busy=false;TransferRecords? pending;String? status;
 Future<String?> password(bool export)=>showDialog<String>(context:context,builder:(_)=>TransferPassphraseDialog(export:export));
 Future<void> run(bool export)async{
  if(busy||!export&&!widget.canRestore)return;
  final pass=await password(export);
  if(!mounted||pass==null)return;
  setState((){busy=true;pending=null;status=null;});
  try{
   final raw=await channel.invokeMethod<String>(export?'export':'import',{'password':pass,if(export)'raw':widget.records.encode()});
   if(!mounted)return;
   if(raw==null)return;
   if(export)setState(()=>status='Encrypted file saved.');
   else{final records=TransferRecords.decode(raw);setState(()=>pending=records);}
  }catch(_){if(mounted)setState(()=>status='Could not complete transfer. Check the file, passphrase and Android version.');}
  finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Encrypted transfer')),body:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
  GlassPanel(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Text('Move sample schedules',style:Theme.of(context).textTheme.headlineSmall),
   const SizedBox(height:8),const Text('A password-encrypted file for personal schedules and dose logs only. Family records, health notes, documents, and preferences are not included. Android 8 or newer. No cloud sync or independent security audit.'),
   const SizedBox(height:12),Text('${widget.records.meds.length} schedule entries · ${widget.records.taken.length} logs'),
   FilledButton.icon(onPressed:busy?null:()=>run(true),icon:const Icon(Icons.lock_outline),label:const Text('Export encrypted file')),
   OutlinedButton.icon(onPressed:busy||!widget.canRestore?null:()=>run(false),icon:const Icon(Icons.file_open_outlined),label:const Text('Open encrypted file')),
   if(!widget.canRestore)const Text('Restore requires an empty personal cabinet, no existing dose logs, and personal reminders turned off.'),
   if(busy)const LinearProgressIndicator(),
   if(status!=null)Text(status!)
  ])),
  if(pending!=null)...[
   const SizedBox(height:16),Text('Review before restoring',style:Theme.of(context).textTheme.titleLarge),
   Text('${pending!.meds.length} schedules · ${pending!.taken.length} historical logs'),
   for(final m in pending!.meds)ListTile(title:Text(m.name),subtitle:Text('${TimeOfDay(hour:m.hour,minute:m.minute).format(context)} · ${m.recurrenceLabel}')),
   const Text('These are imported sample records, not verified treatment. Restoring does not enable reminders.'),
   FilledButton(onPressed:busy?null:()=>Navigator.pop(context,pending),child:const Text('Restore into empty cabinet')),
   TextButton(onPressed:()=>setState(()=>pending=null),child:const Text('Discard preview'))
  ]
 ])));
}

class TransferPassphraseDialog extends StatefulWidget{
 final bool export;
 const TransferPassphraseDialog({super.key,required this.export});
 @override State<TransferPassphraseDialog> createState()=>_TransferPassphraseDialogState();
}
class _TransferPassphraseDialogState extends State<TransferPassphraseDialog>{
 final first=TextEditingController(),second=TextEditingController();
 final form=GlobalKey<FormState>();
 @override void dispose(){first.dispose();second.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>AlertDialog(
 title:Text(widget.export?'Encrypt transfer file':'Unlock transfer file'),
 content:SingleChildScrollView(child:Form(key:form,child:Column(mainAxisSize:MainAxisSize.min,children:[
  const Text('Use a unique passphrase of at least 12 characters. It is not recoverable by the app.'),
  TextFormField(controller:first,obscureText:true,enableSuggestions:false,autocorrect:false,maxLength:128,decoration:const InputDecoration(labelText:'Passphrase'),validator:(s)=>s==null||s.length<12?'Use at least 12 characters':null),
  if(widget.export)TextFormField(controller:second,obscureText:true,enableSuggestions:false,autocorrect:false,decoration:const InputDecoration(labelText:'Repeat passphrase'),validator:(s)=>s!=first.text?'Passphrases do not match':null)
 ]))),
 actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Cancel')),FilledButton(onPressed:(){if(form.currentState!.validate())Navigator.pop(context,first.text);},child:const Text('Continue'))]);
}
