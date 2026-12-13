import 'dart:convert';
import 'package:flutter/material.dart';
import 'language.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'medication.dart';
import 'design.dart';
import 'safety_rules.dart';
import 'privacy.dart';

class LocalTools extends StatefulWidget {
  final SharedPreferences prefs; final String kind; final List<Medication> meds;
  const LocalTools({super.key,required this.prefs,required this.kind,required this.meds});
  @override State<LocalTools> createState()=>_LocalToolsState();
}
class _LocalToolsState extends State<LocalTools>{
  List<Map<String,dynamic>> records=[];
  bool broken=false,busy=true;
  @override void initState(){super.initState();load();}
  Future<void> load()async{try{final raw=await RecordStore.readTool(widget.prefs,'tool_${widget.kind}');if(mounted)setState(()=>records=(jsonDecode(raw) as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList());}catch(_){if(mounted)setState(()=>broken=true);}finally{if(mounted)setState(()=>busy=false);}}
  Future<void> persist(List<Map<String,dynamic>> next)async{
    if(busy||broken)return;setState(()=>busy=true);
    try{await RecordStore.writeTool('tool_${widget.kind}',jsonEncode(next));if(mounted)setState(()=>records=next);}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not save your test record.')));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  String get title=>switch(widget.kind){'inventory'=>'Stock and refill notes','journal'=>'Health journal','emergency'=>'Emergency information',_=>'Caregiver contact notes'};
  String get hint=>switch(widget.kind){'inventory'=>'Record a fictional quantity, expiry or refill date. Stock is manually tracked.','journal'=>'Record fictional symptoms or observations. No diagnosis is provided.','emergency'=>'Record fictional emergency contacts or allergies. Not a lock-screen medical ID.',_=>'Record fictional contacts. No remote access or automatic sharing.'};
  Future<void> add()async{
    final name=TextEditingController(),note=TextEditingController();
    final result=await showDialog<Map<String,dynamic>>(context:context,builder:(c)=>AlertDialog(title:Text('New ${widget.kind} entry'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:name,maxLength:80,decoration:const InputDecoration(labelText:'Title')),const SizedBox(height:12),TextField(controller:note,maxLength:500,maxLines:4,decoration:const InputDecoration(labelText:'Test details'))])),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const CareText('Cancel')),FilledButton(onPressed:(){if(name.text.trim().isNotEmpty)Navigator.pop(c,{'title':name.text.trim(),'note':note.text.trim(),'date':DateTime.now().toIso8601String()});},child:const CareText('Save'))]));
    name.dispose();note.dispose();if(result!=null&&mounted)await persist([...records,result]);
  }
  @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[SectionHero(eyebrow:'COMPANION',title:title,subtitle:hint,icon:Icons.edit_note_rounded),const SizedBox(height:14),const Text('Test data only. Secure storage integration is not independently verified.'),const SizedBox(height:10),if(broken)const Text('Could not read existing records; changes disabled.'),FilledButton.icon(onPressed:busy||broken?null:add,icon:const Icon(Icons.add),label:const CareText('Add test entry')),const SizedBox(height:14),if(records.isEmpty)const EmptyPanel(icon:Icons.note_alt_outlined,title:'Nothing recorded yet',subtitle:'Add an entry to try this tool.'),for(final e in records.asMap().entries)Padding(padding:const EdgeInsets.only(bottom:10),child:Card(child:ListTile(title:Text(e.value['title'].toString()),subtitle:Text(e.value['note'].toString()),trailing:IconButton(tooltip:'Delete entry',onPressed:busy||broken?null:()async{final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Delete this entry?'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const CareText('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const CareText('Delete'))]));if(yes==true&&mounted){final next=[...records]..removeAt(e.key);await persist(next);}},icon:const Icon(Icons.delete_outline)))))]);
}
class GuestCompare extends StatefulWidget{
  const GuestCompare({super.key});
  @override State<GuestCompare> createState()=>_GuestCompareState();
}
class _GuestCompareState extends State<GuestCompare>{
  final fields=[TextEditingController(),TextEditingController()];
  bool assessed=false;
  @override void dispose(){for(final c in fields){c.dispose();}super.dispose();}
  @override Widget build(BuildContext context){
    final values=fields.map((c)=>normalizeIngredient(c.text)).where((s)=>s.isNotEmpty).toList();
    final matches=ingredientOverlaps(values);
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[const SectionHero(eyebrow:'INGREDIENT REVIEW',title:'Compare medicine entries',subtitle:'Selected label-based alerts and exact text comparison. Not comprehensive.',icon:Icons.compare_arrows),const SizedBox(height:16),for(var i=0;i<fields.length;i++)Padding(padding:const EdgeInsets.only(bottom:10),child:TextField(controller:fields[i],decoration:InputDecoration(labelText:'Ingredient ${i+1}'),onChanged:(_)=>setState(()=>assessed=false))),OutlinedButton.icon(onPressed:fields.length>=10?null:()=>setState((){fields.add(TextEditingController());assessed=false;}),icon:const Icon(Icons.add),label:const CareText('Add another ingredient')),FilledButton(onPressed:values.length<2?null:()=>setState(()=>assessed=true),child:const CareText('Review ingredients')),if(assessed)SafetyRulePanel(ingredients:values),if(assessed)Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(matches.isNotEmpty?'Possible repeated ingredients':'No recognized repeated ingredient names',style:Theme.of(context).textTheme.titleLarge),for(final match in matches)Padding(padding:const EdgeInsets.only(top:8),child:Text('Entry ${match.first+1} and ${match.second+1}: ${match.shared.join(', ')}')),const Text('Only recognized entered ingredient names are compared, including listed naming aliases. Compatibility remains unknown. Consult a pharmacist before changing any treatment.')])) )]);
  }
}
class ConsultationSummary extends StatelessWidget{
  final List<Medication> meds;
  const ConsultationSummary({super.key,required this.meds});
  @override Widget build(BuildContext context){
    final summary=['NAINOM • TEST MEDICATION LIST','Unverified user-entered information. Not a prescription.',for(final m in meds)'${m.name} | ${m.ingredient} | ${m.strength} | ${m.form} | ${m.instruction} | ${TimeOfDay(hour:m.hour,minute:m.minute).format(context)} | days ${m.weekdays.join(",")} | ${m.startDate} to ${m.endDate}'].join('\n\n');
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[const SectionHero(eyebrow:'CONSULTATION',title:'Prepare your questions.',subtitle:'Review your fictional list before copying it. Clipboard contents may be accessible to other apps.',icon:Icons.receipt_long_outlined),const SizedBox(height:14),Card(child:Padding(padding:const EdgeInsets.all(18),child:SelectableText(summary))),const SizedBox(height:12),FilledButton.icon(onPressed:()async{final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Copy test summary?'),content:const Text('Never copy real medical information into an untrusted app.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const CareText('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const CareText('Copy'))]));if(yes==true){await Clipboard.setData(ClipboardData(text:summary));if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Test summary copied.')));}},icon:const Icon(Icons.copy),label:const CareText('Copy summary'))]);
  }
}
