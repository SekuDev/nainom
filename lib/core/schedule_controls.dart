import 'package:flutter/material.dart';
import 'glass.dart';
import 'motion.dart';
import 'visual.dart';

/// User-selected time. No calculation or prescription interpretation.
class ScheduleTimePicker extends StatefulWidget{
 final TimeOfDay initial;
 const ScheduleTimePicker({super.key,required this.initial});
 @override State<ScheduleTimePicker> createState()=>_ScheduleTimePickerState();
}
class _ScheduleTimePickerState extends State<ScheduleTimePicker>{
 late int hour=widget.initial.hour,minute=widget.initial.minute;
 late final FixedExtentScrollController h=FixedExtentScrollController(initialItem:hour),m=FixedExtentScrollController(initialItem:minute);
 @override void dispose(){h.dispose();m.dispose();super.dispose();}
 Widget wheel(FixedExtentScrollController controller,int count,int selected,ValueChanged<int> onChange){
  final c=Theme.of(context).colorScheme;
  final step=MediaQuery.textScalerOf(context).scale(1)>1.4?72.0:48.0;
  return Expanded(child:Stack(alignment:Alignment.center,children:[
   Positioned(left:5,right:5,child:GlassPanel(radius:17,padding:EdgeInsets.symmetric(vertical:step/2),child:const SizedBox())),
   ListWheelScrollView.useDelegate(controller:controller,itemExtent:step,diameterRatio:1.7,perspective:.003,physics:const FixedExtentScrollPhysics(),onSelectedItemChanged:(i){onChange(i);navigationHaptic(context);},childDelegate:ListWheelChildBuilderDelegate(childCount:count,builder:(context,i)=>Center(child:AnimatedDefaultTextStyle(duration:MotionCore.duration(context,130),style:TextStyle(fontSize:i==selected?28:20,fontWeight:i==selected?FontWeight.w800:FontWeight.w400,color:i==selected?c.primary:c.onSurfaceVariant,fontFamily:'Jakarta'),child:Text(i.toString().padLeft(2,'0'))))))
  ]));
 }
 @override Widget build(BuildContext context){
  final time=TimeOfDay(hour:hour,minute:minute);
  return SafeArea(child:Padding(padding:const EdgeInsets.fromLTRB(20,10,20,20),child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Row(children:[KapBuddy(size:72,gaze:(hour-11.5)/12),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Schedule time',style:Theme.of(context).textTheme.headlineSmall),const Text('Select the time from your instructions.')]))]),
   const SizedBox(height:12),Center(child:MotionValue(value:time.format(context),style:Theme.of(context).textTheme.headlineMedium)),
   const SizedBox(height:8),const Row(children:[Expanded(child:Center(child:Text('Hour (24-hour)'))),Expanded(child:Center(child:Text('Minute')))]),
   SizedBox(height:175,child:Row(children:[wheel(h,24,hour,(i)=>setState(()=>hour=i)),const Text(':',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),wheel(m,60,minute,(i)=>setState(()=>minute=i))])),
   TextButton.icon(onPressed:()async{final next=await showTimePicker(context:context,initialTime:time,initialEntryMode:TimePickerEntryMode.input);if(next!=null&&mounted){h.jumpToItem(next.hour);m.jumpToItem(next.minute);setState((){hour=next.hour;minute=next.minute;});}},icon:const Icon(Icons.keyboard_outlined),label:const Text('Enter time with keyboard')),
   FilledButton(onPressed:(){final selectedHour=h.hasClients?h.selectedItem:hour;final selectedMinute=m.hasClients?m.selectedItem:minute;Navigator.pop(context,TimeOfDay(hour:selectedHour,minute:selectedMinute));},child:const Text('Confirm time'))
  ]))));
 }
}
class ScheduleRepeat extends StatelessWidget{
 final int intervalDays;final Set<int> days;final ValueChanged<int> onInterval;final void Function(int,bool) onDay;
 const ScheduleRepeat({super.key,required this.intervalDays,required this.days,required this.onInterval,required this.onDay});
 @override Widget build(BuildContext context)=>GlassPanel(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  Text('Repeat schedule',style:Theme.of(context).textTheme.titleMedium),
  const SizedBox(height:8),
  Wrap(spacing:7,children:[ChoiceChip(label:const Text('Weekly'),selected:intervalDays==0,onSelected:(_)=>onInterval(0)),ChoiceChip(label:const Text('Day interval'),selected:intervalDays>0,onSelected:(_)=>onInterval(intervalDays==0?2:intervalDays))]),
  const SizedBox(height:8),
  if(intervalDays==0)Wrap(spacing:5,children:[for(var i=0;i<7;i++)FilterChip(label:Text(['M','Tu','W','Th','F','Sa','Su'][i]),selected:days.contains(i+1),onSelected:(v)=>onDay(i+1,v))])
  else DropdownButtonFormField<int>(value:intervalDays,isExpanded:true,decoration:const InputDecoration(labelText:'Repeat from start date'),items:[for(var n=2;n<=30;n++)DropdownMenuItem(value:n,child:Text('Every $n days'))],onChanged:(v){if(v!=null)onInterval(v);}),
  const SizedBox(height:8),const Text('Record the prescribed recurrence only. This does not recommend how often to take a medicine.')
 ]));
}
