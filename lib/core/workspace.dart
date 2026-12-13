import 'package:flutter/material.dart';
import 'glass.dart';
import 'motion.dart';
import 'visual.dart';
import 'medication.dart';

class WorkspaceTitle extends StatelessWidget{
 final String title,subtitle;final IconData icon;
 const WorkspaceTitle({super.key,required this.title,required this.subtitle,required this.icon});
 @override Widget build(BuildContext context){
  final theme=Theme.of(context),c=theme.colorScheme;
  return Padding(padding:const EdgeInsets.fromLTRB(3,5,3,4),child:Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title,style:theme.textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w800)),
    const SizedBox(height:4),Text(subtitle,style:theme.textTheme.bodyMedium?.copyWith(color:c.onSurfaceVariant))
   ])),
   const SizedBox(width:12),Container(width:54,height:54,decoration:BoxDecoration(color:c.primaryContainer,borderRadius:BorderRadius.circular(18)),child:Icon(icon,color:c.onPrimaryContainer,size:28))
  ]));
 }
}
class WorkspaceGroup extends StatelessWidget{
 final String title,description;final List<Widget> children;
 const WorkspaceGroup({super.key,required this.title,required this.description,required this.children});
 @override Widget build(BuildContext context){
  final c=Theme.of(context).colorScheme;
  return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Padding(padding:const EdgeInsets.fromLTRB(3,5,3,9),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:3),Text(description,style:TextStyle(color:c.onSurfaceVariant,fontSize:13))])),
   GlassPanel(padding:const EdgeInsets.symmetric(vertical:4),child:Column(children:[for(var i=0;i<children.length;i++)...[
    if(i>0)Divider(height:1,indent:62,endIndent:12,color:c.outlineVariant),
    children[i]
   ]]))
  ]);
 }
}
class WorkspaceLink extends StatelessWidget{
 final IconData icon;final String title,subtitle;final VoidCallback onTap;
 const WorkspaceLink({super.key,required this.icon,required this.title,required this.subtitle,required this.onTap});
 @override Widget build(BuildContext context){
  final c=Theme.of(context).colorScheme;
  return MotionSurface(radius:BorderRadius.circular(15),onTap:onTap,child:Padding(padding:const EdgeInsets.fromLTRB(12,12,10,12),child:Row(children:[
   Container(width:39,height:39,decoration:BoxDecoration(color:c.primaryContainer,borderRadius:BorderRadius.circular(12)),child:Icon(icon,color:c.onPrimaryContainer,size:22)),
   const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:Theme.of(context).textTheme.titleMedium),const SizedBox(height:2),Text(subtitle,style:Theme.of(context).textTheme.bodySmall)])),
   const SizedBox(width:8),Icon(Icons.chevron_right_rounded,color:c.onSurfaceVariant,size:21)
  ])));
 }
}
class CabinetEntry extends StatelessWidget{
 final Medication med;final VoidCallback open;final VoidCallback? remove;
 final DateTime today;
 const CabinetEntry({super.key,required this.med,required this.open,this.remove,required this.today});
 @override Widget build(BuildContext context){
  final c=Theme.of(context).colorScheme,theme=Theme.of(context);
  final ended=med.endDate.isNotEmpty&&med.endDate.compareTo(dateKey(today))<0;
  final status=ended?'Ended':med.activeOn(today)?'Active':'Upcoming';
  return GlassPanel(padding:const EdgeInsets.all(13),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   MotionSurface(onTap:open,child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Hero(tag:'cabinet-art-${med.id}',child:MedicineArt(form:med.displayForm,color:med.artColor,accent:med.artAccent,size:60)),
    const SizedBox(width:12),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Text(med.name,style:theme.textTheme.titleLarge),
     const SizedBox(height:3),Text([med.ingredient.isEmpty?'Ingredient not entered':med.ingredient,med.strength,med.form].where((v)=>v.isNotEmpty).join(' · '),style:theme.textTheme.bodySmall),
     const SizedBox(height:7),Wrap(spacing:6,runSpacing:5,crossAxisAlignment:WrapCrossAlignment.center,children:[
      Text(TimeOfDay(hour:med.hour,minute:med.minute).format(context),style:TextStyle(color:c.primary,fontWeight:FontWeight.w800)),
      Text(med.recurrenceLabel,style:theme.textTheme.bodySmall),
     ])
    ])),const Icon(Icons.chevron_right_rounded)
   ])),
   const SizedBox(height:10),const Divider(height:1),const SizedBox(height:7),
   Row(children:[
    Expanded(child:Wrap(spacing:7,runSpacing:4,children:[
     Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:5),decoration:BoxDecoration(color:c.primaryContainer,borderRadius:BorderRadius.circular(9)),child:Text(status,style:theme.textTheme.labelMedium?.copyWith(color:c.onPrimaryContainer))),
     if(med.doseText.isNotEmpty)Text(med.doseText,style:theme.textTheme.bodySmall)
    ])),
    IconButton(tooltip:'Remove medication',onPressed:remove,icon:const Icon(Icons.delete_outline))
   ])
  ]));
 }
}

enum SchedulePeriod { overnight,morning,afternoon,evening }
SchedulePeriod periodForHour(int hour)=>hour<6?SchedulePeriod.overnight:hour<12?SchedulePeriod.morning:hour<18?SchedulePeriod.afternoon:SchedulePeriod.evening;
class SchedulePeriodHeading extends StatelessWidget{
 final SchedulePeriod period;final int count;
 const SchedulePeriodHeading({super.key,required this.period,required this.count});
 @override Widget build(BuildContext context){
  final c=Theme.of(context).colorScheme;
  final name=const ['Overnight','Morning','Afternoon','Evening'][period.index];
  final icon=const [Icons.nightlight_outlined,Icons.wb_sunny_outlined,Icons.light_mode_outlined,Icons.nights_stay_outlined][period.index];
  return Row(children:[Container(width:34,height:34,decoration:BoxDecoration(color:c.primaryContainer,borderRadius:BorderRadius.circular(10)),child:Icon(icon,size:20,color:c.onPrimaryContainer)),const SizedBox(width:8),Expanded(child:Text(name,style:Theme.of(context).textTheme.titleMedium)),Text('$count ${count==1?'entry':'entries'}',style:Theme.of(context).textTheme.bodySmall)]);
 }
}
