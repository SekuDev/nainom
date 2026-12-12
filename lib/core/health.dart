import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'privacy.dart';
import 'motion.dart';
import 'visual.dart';
import 'language.dart';
import 'experience.dart';
import 'medication.dart';

class HealthKind{
 final String id,title,primary,secondary;final IconData icon;final bool numeric;
 const HealthKind(this.id,this.title,this.primary,this.secondary,this.icon,{this.numeric=false});
}
const healthKinds=[
 HealthKind('vitals','Vitals','Measurement','Value and unit',Icons.monitor_heart_outlined,numeric:true),
 HealthKind('labs','Lab results','Test name','Result and unit',Icons.science_outlined,numeric:true),
 HealthKind('symptoms','Symptoms','Symptom','Description or suspected trigger',Icons.healing_outlined),
 HealthKind('notes','Care notes','Title','Care instructions or observations',Icons.edit_note_rounded),
 HealthKind('visits','Doctor visits','Doctor or clinic','Questions and appointment details',Icons.event_available_outlined),
 HealthKind('vaccines','Vaccinations','Vaccine name','Location or next appointment',Icons.vaccines_outlined),
 HealthKind('allergies','Allergies','Substance as recorded','Recorded reaction',Icons.health_and_safety_outlined),
 HealthKind('prn','As-needed history','Medicine as recorded','Amount already taken and time',Icons.history_rounded),
 HealthKind('documents','Document index','Document name','Where the document is stored',Icons.folder_open_outlined),
];
class HealthEntry{
 final String id,kind,title,value,note,date,unit;
 const HealthEntry({required this.id,required this.kind,required this.title,required this.value,required this.note,required this.date,this.unit=''});
 Map<String,dynamic> toJson()=>{'id':id,'kind':kind,'title':title,'value':value,'note':note,'date':date,'unit':unit};
 factory HealthEntry.fromJson(Map<String,dynamic> j)=>HealthEntry(id:j['id'] as String,kind:j['kind'] as String,title:j['title'] as String,value:j['value'] as String,note:j['note'] as String,date:j['date'] as String,unit:j['unit'] as String? ?? '');
}
class HealthWorkspace extends StatefulWidget{
 final SharedPreferences prefs;final String? profileId;final String? profileName;
 const HealthWorkspace({super.key,required this.prefs,this.profileId,this.profileName});
 @override State<HealthWorkspace> createState()=>_HealthWorkspaceState();
}
class _HealthWorkspaceState extends State<HealthWorkspace>{
 String get key=>widget.profileId==null?'health_workspace_v1':'health_workspace_family_${widget.profileId}';
 List<HealthEntry> records=[];String active='vitals';bool busy=true,failed=false;
 @override void initState(){super.initState();load();}
 Future<void> load()async{
 try{final raw=await RecordStore.readTool(widget.prefs,key);final rows=(jsonDecode(raw) as List).map((v)=>HealthEntry.fromJson(Map<String,dynamic>.from(v as Map))).toList();if(mounted)setState(()=>records=rows);}
 catch(_){if(mounted)setState(()=>failed=true);}finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> save(List<HealthEntry> next)async{
 if(busy||failed)return;
 setState(()=>busy=true);
 try{await RecordStore.writeTool(key,jsonEncode(next.map((v)=>v.toJson()).toList()));if(mounted){setState(()=>records=next);careToast(context,'Health record saved');}}
 catch(_){if(mounted)careToast(context,'Could not save health records.',error:true);}
 finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> edit(HealthKind kind,[HealthEntry? entry])async{
 final result=await showModalBottomSheet<HealthEntry>(context:context,isScrollControlled:true,useSafeArea:true,builder:(_)=>HealthEditor(kind:kind,entry:entry));
 if(result!=null&&mounted)await save(entry==null?[...records,result]:records.map((r)=>r.id==entry.id?result:r).toList());
 }
 Future<void> remove(HealthEntry entry)async{
 final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Remove record?'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const CareText('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const CareText('Remove'))]));
 if(yes==true&&mounted)await save(records.where((r)=>r.id!=entry.id).toList());
 }
 Future<void> copy()async{
 final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Copy sample health summary?'),content:const Text('Only share reviewed sample records. Clipboard contents may be accessible to other apps.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const CareText('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const CareText('Copy'))]));
 if(yes!=true||!mounted)return;
 final text=['Nainom sample health records','Unverified user-entered information, not a clinical report.',for(final r in records)'${r.date} | ${r.kind} | ${r.title} | ${r.value} ${r.unit} | ${r.note}'].join('\n');
 await Clipboard.setData(ClipboardData(text:text));if(mounted)careToast(context,'Summary copied');
 }
 @override Widget build(BuildContext context){
 final c=Theme.of(context).colorScheme;
 final kind=healthKinds.firstWhere((k)=>k.id==active);
 final rows=records.where((r)=>r.kind==active).toList()..sort((a,b)=>b.date.compareTo(a.date));
 return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 Text(widget.profileName==null?'Health records':'${widget.profileName}: health records',style:Theme.of(context).textTheme.headlineMedium),
 const SizedBox(height:6),const Text('Sample records only. Values are not interpreted or diagnosed. Keep the original medical documents.'),
 const SizedBox(height:16),
 FeatureGrid(items:[for(final k in healthKinds)FeatureTile(icon:k.icon,title:k.title,subtitle:'${records.where((r)=>r.kind==k.id).length} records',accent:k.id==active?const Color(0xff1559c9):const Color(0xff168e86),onTap:()=>setState(()=>active=k.id))]),
 const SizedBox(height:18),
 Row(children:[Expanded(child:Text(kind.title,style:Theme.of(context).textTheme.titleLarge)),FilledButton.icon(onPressed:busy||failed?null:()=>edit(kind),icon:const Icon(Icons.add),label:const CareText('Add'))]),
 const SizedBox(height:12),
 if(active=='prn')const Padding(padding:EdgeInsets.only(bottom:10),child:Text('Log only doses already taken. No next-dose, limit, or safety calculation is provided.')),
 if(active=='allergies')const Padding(padding:EdgeInsets.only(bottom:10),child:Text('These are personal records, not verified allergies. Consult a clinician before changing treatment.')),
 if(busy)const LinearProgressIndicator(),
 if(failed)const Text('Records could not be loaded. Editing is disabled.'),
 if(rows.isEmpty&&!busy)Card(child:Padding(padding:const EdgeInsets.all(20),child:Column(children:[const KapBuddy(size:82),const Text('No records yet'),const SizedBox(height:7),Text('Add a sample ${kind.title.toLowerCase()} record to explore this section.',textAlign:TextAlign.center)]))),
 if(kind.numeric&&rows.isNotEmpty)HealthTrend(records:rows),
 for(final r in rows)Padding(padding:const EdgeInsets.only(top:10),child:Card(child:MotionSurface(onTap:busy||failed?(){}:()=>edit(kind,r),child:Padding(padding:const EdgeInsets.all(14),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Container(width:44,height:44,decoration:BoxDecoration(color:c.primaryContainer,borderRadius:BorderRadius.circular(14)),child:Icon(kind.icon,color:c.primary)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(r.title,style:Theme.of(context).textTheme.titleMedium),Text('${r.value} ${r.unit}'.trim(),style:Theme.of(context).textTheme.bodyLarge),Text(r.date,style:Theme.of(context).textTheme.bodySmall),if(r.note.isNotEmpty)Text(r.note)])),IconButton(tooltip:'Remove record',onPressed:busy||failed?null:()=>remove(r),icon:const Icon(Icons.delete_outline))]))))),
 if(records.isNotEmpty)...[const SizedBox(height:14),OutlinedButton.icon(onPressed:busy||failed?null:copy,icon:const Icon(Icons.receipt_long_outlined),label:const Text('Copy sample health summary'))]
 ]);
 }
}
class HealthEditor extends StatefulWidget{
 final HealthKind kind;final HealthEntry? entry;
 const HealthEditor({super.key,required this.kind,this.entry});
 @override State<HealthEditor> createState()=>_HealthEditorState();
}
class _HealthEditorState extends State<HealthEditor>{
 final form=GlobalKey<FormState>();late final TextEditingController title,value,unit,note;
 late DateTime day;
 @override void initState(){super.initState();final r=widget.entry;title=TextEditingController(text:r?.title??'');value=TextEditingController(text:r?.value??'');unit=TextEditingController(text:r?.unit??'');note=TextEditingController(text:r?.note??'');day=DateTime.tryParse(r?.date??'')??DateTime.now();}
 @override void dispose(){title.dispose();value.dispose();unit.dispose();note.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Padding(padding:EdgeInsets.fromLTRB(20,12,20,MediaQuery.viewInsetsOf(context).bottom+20),child:SingleChildScrollView(child:Form(key:form,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,mainAxisSize:MainAxisSize.min,children:[
 Text(widget.kind.title,style:Theme.of(context).textTheme.headlineSmall),const SizedBox(height:5),const Text('Enter sample information exactly as recorded.'),
 const SizedBox(height:12),TextFormField(controller:title,maxLength:80,decoration:InputDecoration(labelText:widget.kind.primary),validator:(v)=>v==null||v.trim().isEmpty?'Enter a title':null),
 const SizedBox(height:8),TextFormField(controller:value,maxLength:250,decoration:InputDecoration(labelText:widget.kind.secondary)),
 if(widget.kind.numeric)...[const SizedBox(height:8),TextFormField(controller:unit,maxLength:30,decoration:const InputDecoration(labelText:'Unit as recorded'))],
 ListTile(contentPadding:EdgeInsets.zero,title:const Text('Date'),subtitle:Text(dateKey(day)),trailing:const Icon(Icons.calendar_month_outlined),onTap:()async{final d=await showDatePicker(context:context,initialDate:day,firstDate:DateTime(1900),lastDate:DateTime(2100));if(d!=null&&mounted)setState(()=>day=d);}),
 const SizedBox(height:8),TextFormField(controller:note,maxLength:500,maxLines:3,decoration:const InputDecoration(labelText:'Additional notes')),
 const SizedBox(height:12),FilledButton(onPressed:(){if(form.currentState!.validate())Navigator.pop(context,HealthEntry(id:widget.entry?.id??DateTime.now().microsecondsSinceEpoch.toString(),kind:widget.kind.id,title:title.text.trim(),value:value.text.trim(),note:note.text.trim(),date:dateKey(day),unit:unit.text.trim()));},child:const CareText('Save'))
 ]))));
}
class HealthTrend extends StatefulWidget{
 final List<HealthEntry> records;const HealthTrend({super.key,required this.records});
 @override State<HealthTrend> createState()=>_HealthTrendState();
}
class _HealthTrendState extends State<HealthTrend>{
 String? selected;
 @override Widget build(BuildContext context){
 final groups=<String,List<HealthEntry>>{};
 for(final r in widget.records){final v=double.tryParse(r.value);if(v!=null&&v.isFinite&&v.abs()<=1e12&&r.unit.isNotEmpty){groups.putIfAbsent('${r.title.toLowerCase()} | ${r.unit}',()=>[]).add(r);}}
 groups.removeWhere((k,v)=>v.length<2);
 if(groups.isEmpty)return const SizedBox.shrink();
 final current=groups.containsKey(selected)?selected!:groups.keys.first;
 final rows=[...groups[current]!]..sort((a,b)=>a.date.compareTo(b.date));
 final shown=rows.length>12?rows.sublist(rows.length-12):rows;
 final values=shown.map((r)=>double.parse(r.value)).toList();
 final c=Theme.of(context).colorScheme;
 return Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 Text('Recorded trend',style:Theme.of(context).textTheme.titleMedium),const SizedBox(height:8),
 DropdownButton<String>(value:current,isExpanded:true,items:groups.keys.map((k)=>DropdownMenuItem(value:k,child:Text(k,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v)=>setState(()=>selected=v)),
 Text('Latest: ${shown.last.value} ${shown.last.unit} · ${shown.last.date}'),
 const SizedBox(height:12),
 TweenAnimationBuilder<double>(key:ValueKey(current+values.join(',')),tween:Tween(begin:0,end:1),duration:MotionCore.duration(context,650),builder:(context,t,_)=>SizedBox(height:110,child:CustomPaint(painter:_TrendPainter(values,t,c.primary,c.outlineVariant)))),
 Text('${shown.first.date} to ${shown.last.date}',style:Theme.of(context).textTheme.bodySmall),
 const Text('Same entered test name and unit only. No target ranges or clinical interpretation.')
 ])));
 }
}
class _TrendPainter extends CustomPainter{
 final List<double> values;final double t;final Color color,grid;
 _TrendPainter(this.values,this.t,this.color,this.grid);
 @override void paint(Canvas c,Size s){
 final lo=values.reduce(math.min),hi=values.reduce(math.max),span=math.max(hi-lo,.000001);
 final p=Paint()..color=grid..strokeWidth=1;
 for(var i=0;i<4;i++)c.drawLine(Offset(0,s.height*i/3),Offset(s.width,s.height*i/3),p);
 final path=Path();
 for(var i=0;i<values.length;i++){final x=6+(s.width-12)*i/(values.length-1),y=6+(s.height-12)*(1-(hi==lo ? 0.5 : (values[i]-lo)/span));if(i==0)path.moveTo(x,y);else path.lineTo(x,y);}
 final m=path.computeMetrics().first;p..color=color..strokeWidth=3..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round..style=PaintingStyle.stroke;c.drawPath(m.extractPath(0,m.length*t),p);
 }
 @override bool shouldRepaint(covariant _TrendPainter old)=>old.t!=t||old.values!=values||old.color!=color;
}
