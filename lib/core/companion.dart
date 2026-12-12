import 'package:flutter/material.dart';
import 'medication.dart';
import 'motion.dart';

class WeekInsights extends StatelessWidget {
  final List<Medication> meds;
  final Set<String> taken;
  final DateTime today;
  const WeekInsights({super.key,required this.meds,required this.taken,required this.today});
  @override Widget build(BuildContext context){
    final theme=Theme.of(context);
    final days=List.generate(7,(i)=>DateTime(today.year,today.month,today.day-6+i));
    return Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('Seven-day record overview',style:theme.textTheme.titleLarge),
      const SizedBox(height:5),const Text('Based on current schedules, not a verified historical adherence score. Removing or adding a schedule changes this view.'),
      const SizedBox(height:16),
      Row(crossAxisAlignment:CrossAxisAlignment.end,children:days.map((d){
        final scheduled=meds.where((m)=>m.dueOn(d)).toList();
        final logged=scheduled.where((m)=>taken.contains(m.doseKey(d))).length;
        final fraction=scheduled.isEmpty?0.0:logged/scheduled.length;
        return Expanded(child:Semantics(label:'${dateKey(d)}: $logged of ${scheduled.length} logged',child:Column(children:[Text('$logged/${scheduled.length}',style:theme.textTheme.labelSmall),const SizedBox(height:4),SizedBox(height:70,width:14,child:Stack(alignment:Alignment.bottomCenter,children:[Container(decoration:BoxDecoration(color:theme.colorScheme.surfaceContainerHighest,borderRadius:BorderRadius.circular(12))),AnimatedContainer(duration:MotionCore.duration(context,350),height:70*fraction,decoration:BoxDecoration(color:theme.colorScheme.primary,borderRadius:BorderRadius.circular(12)))])),const SizedBox(height:5),Text(['M','T','W','T','F','S','S'][d.weekday-1])])));}).toList()),
      const SizedBox(height:12),const Text('A logged dose is not confirmation that the treatment is medically appropriate.')
    ])));
  }
}

class GuidePanel extends StatelessWidget {
  const GuidePanel({super.key});
  @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text('GuideCore • Getting started',style:Theme.of(context).textTheme.titleLarge),
    for(final item in [('1. Add a fictional medicine','Enter a name and the instructions you want to test. The app does not prescribe doses.'),('2. Build your schedule','Choose a time and weekdays. Add multiple daily times when creating a medicine.'),('3. Record a dose','Only log a dose already taken. Undo removes a record, not the dose itself.'),('4. Review medicine information','Look up official product labels. Confirm the precise medicine with a pharmacist.'),('5. Understand safety results','Selected label-based alerts and matching ingredients are prompts for professional review. Other interactions remain unassessed.'),('6. Check notification permission','Use the test notification to check Android settings. Experimental scheduling must be enabled separately; it may be delayed or fail.')])ExpansionTile(tilePadding:EdgeInsets.zero,title:Text(item.$1),children:[Padding(padding:const EdgeInsets.only(bottom:12),child:Text(item.$2))])
  ])));
}
