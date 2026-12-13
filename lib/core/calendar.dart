import 'package:flutter/material.dart';
import 'medication.dart';
import 'glass.dart';
import 'motion.dart';
import 'visual.dart';

class ScheduleDay{
 final DateTime date;final List<Medication> entries;final int logged;
 const ScheduleDay(this.date,this.entries,this.logged);
}
ScheduleDay scheduleDay(DateTime date,List<Medication> meds,Set<String> taken){
 final entries=meds.where((m)=>m.dueOn(date)).toList()..sort((a,b)=>(a.hour*60+a.minute).compareTo(b.hour*60+b.minute));
 return ScheduleDay(date,entries,entries.where((m)=>taken.contains(m.doseKey(date))).length);
}
List<DateTime> monthDates(DateTime month){
 final first=DateTime(month.year,month.month,1);
 final count=DateTime(month.year,month.month+1,0).day;
 final leading=first.weekday-1;
 final slots=((leading+count+6)~/7)*7;
 return List.generate(slots,(i)=>DateTime(first.year,first.month,1-leading+i));
}
class ScheduleCalendar extends StatefulWidget{
 final List<Medication> meds;final Set<String> taken;final DateTime initial;
 const ScheduleCalendar({super.key,required this.meds,required this.taken,required this.initial});
 @override State<ScheduleCalendar> createState()=>_ScheduleCalendarState();
}
class _ScheduleCalendarState extends State<ScheduleCalendar>{
 late DateTime chosen=widget.initial,month=DateTime(chosen.year,chosen.month);
 void shift(int delta){navigationHaptic(context);setState((){month=DateTime(month.year,month.month+delta);final last=DateTime(month.year,month.month+1,0).day;chosen=DateTime(month.year,month.month,chosen.day.clamp(1,last).toInt());});}
 void select(DateTime day){navigationHaptic(context);setState((){chosen=day;month=DateTime(day.year,day.month);});}
 @override Widget build(BuildContext context){
 final c=Theme.of(context).colorScheme,days=monthDates(month);
 final selected=scheduleDay(chosen,widget.meds,widget.taken);
 final today=dateKey(DateTime.now());
 return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 GlassPanel(padding:const EdgeInsets.all(13),child:Column(children:[
 Row(children:[IconButton(tooltip:'Previous month',onPressed:()=>shift(-1),icon:const Icon(Icons.chevron_left)),Expanded(child:Text(MaterialLocalizations.of(context).formatMonthYear(month),textAlign:TextAlign.center,style:Theme.of(context).textTheme.titleLarge)),IconButton(tooltip:'Next month',onPressed:()=>shift(1),icon:const Icon(Icons.chevron_right))]),
 const SizedBox(height:10),
 Row(children:[for(final label in ['M','T','W','T','F','S','S'])Expanded(child:Center(child:Text(label,style:Theme.of(context).textTheme.labelMedium)))]),
 const SizedBox(height:6),
 if(MediaQuery.textScalerOf(context).scale(1)>1.45)Wrap(spacing:6,runSpacing:6,children:[for(final day in days.where((d)=>d.month==month.month))ChoiceChip(label:Text('${day.day}'),selected:dateKey(day)==dateKey(chosen),onSelected:(_)=>select(day))])else for(var row=0;row<days.length~/7;row++)Row(children:[for(var col=0;col<7;col++)Expanded(child:Builder(builder:(context){
 final d=days[row*7+col],data=scheduleDay(d,widget.meds,widget.taken),active=dateKey(d)==dateKey(chosen),inMonth=d.month==month.month;
 return Padding(padding:const EdgeInsets.all(2),child:Semantics(button:true,selected:active,label:'${dateKey(d)}, ${data.logged} of ${data.entries.length} entries logged',child:MotionSurface(onTap:()=>select(d),child:AnimatedContainer(duration:MotionCore.duration(context,250),padding:const EdgeInsets.symmetric(vertical:8),decoration:BoxDecoration(color:active?c.primaryContainer:Colors.transparent,border:Border.all(color:active?c.primary:dateKey(d)==today?c.outline:Colors.transparent,width:active?2:1),borderRadius:BorderRadius.circular(13)),child:Column(children:[Text('${d.day}',style:TextStyle(color:inMonth?c.onSurface:c.onSurfaceVariant,fontWeight:active?FontWeight.w800:FontWeight.w500)),const SizedBox(height:5),if(data.entries.isNotEmpty)Container(height:4,width:16,decoration:BoxDecoration(color:c.primary,borderRadius:BorderRadius.circular(4)))else const SizedBox(height:4)])))));
 }))]),
 Wrap(spacing:8,runSpacing:4,children:[TextButton(onPressed:()=>select(DateTime.now()),child:const Text('Return to today')),TextButton.icon(onPressed:()async{final picked=await showDatePicker(context:context,initialDate:chosen,firstDate:DateTime(1900),lastDate:DateTime(2200));if(picked!=null&&mounted)select(picked);},icon:const Icon(Icons.date_range),label:const Text('Jump to date'))])
 ])),
 const SizedBox(height:14),
 Text(MaterialLocalizations.of(context).formatFullDate(chosen),style:Theme.of(context).textTheme.titleLarge),
 const SizedBox(height:5),Text(selected.entries.isEmpty?'No scheduled entries':'${selected.logged} of ${selected.entries.length} scheduled entries logged'),
 const SizedBox(height:12),
 const Text('Calendar is based on current schedules, not a permanent historical prescription record.'),
 if(selected.entries.isEmpty)const Padding(padding:EdgeInsets.all(16),child:Text('No entries on this date.')),
 for(final m in selected.entries)Padding(padding:const EdgeInsets.only(top:9),child:GlassPanel(child:ListTile(leading:MedicineArt(form:m.displayForm,color:m.artColor,accent:m.artAccent,size:44),title:Text(m.name),subtitle:Text(TimeOfDay(hour:m.hour,minute:m.minute).format(context)),trailing:Icon(widget.taken.contains(m.doseKey(chosen))?Icons.check_circle_outline:Icons.schedule))))
 ]);
 }
}
