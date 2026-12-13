import 'package:flutter/material.dart';
import 'medication.dart';
import 'visual.dart';
import 'glass.dart';
import 'fluid_field.dart';
import 'motion.dart';

class MedicineDetail extends StatelessWidget{
 final Medication med;final bool editable;final VoidCallback? onReference;
 const MedicineDetail({super.key,required this.med,required this.editable,this.onReference});
 @override Widget build(BuildContext context){
  final c=Theme.of(context).colorScheme;
  final fields=<String,String>{
   'Recorded ingredient':med.ingredient,'Strength':med.strength,'Form / route':med.form,'Prescribed amount':med.doseText,
   'Food instructions':med.mealNote,'Reason':med.reason,'Other recorded instructions':med.instruction,'Starts':med.startDate,'Ends':med.endDate
  };
  return Scaffold(appBar:AppBar(title:const Text('Medicine details')),body:GlassBackdrop(child:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
   GlassPanel(padding:const EdgeInsets.all(18),child:Column(children:[
    SizedBox(height:155,child:Stack(alignment:Alignment.center,children:[
     const Positioned.fill(child:FluidField()),
     Hero(tag:'cabinet-art-${med.id}',transitionOnUserGestures:true,child:MedicineArt(form:med.displayForm,color:med.artColor,accent:med.artAccent,size:130))
    ])),
    const SizedBox(height:12),Text(med.name,style:Theme.of(context).textTheme.headlineMedium,textAlign:TextAlign.center),
    const SizedBox(height:4),const Text('Recorded appearance is a visual aid, not identification.',textAlign:TextAlign.center)
   ])),
   const SizedBox(height:14),
   GlassPanel(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text('Schedule',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),
    Row(children:[Icon(Icons.schedule,color:c.primary,size:30),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(TimeOfDay(hour:med.hour,minute:med.minute).format(context),style:Theme.of(context).textTheme.headlineSmall),Text(med.recurrenceLabel)]))]),
    for(final e in fields.entries)if(e.value.isNotEmpty)...[
     const Divider(height:20),Text(e.key,style:Theme.of(context).textTheme.labelLarge),SelectableText(e.value)
    ]
   ])),
   const SizedBox(height:14),const Text('User-entered schedule, not verified treatment. Review the original prescription before making changes.'),
   const SizedBox(height:12),FilledButton.icon(onPressed:editable?()=>Navigator.pop(context,true):null,icon:const Icon(Icons.edit_outlined),label:const Text('Edit schedule')),
   if(onReference!=null)OutlinedButton.icon(onPressed:onReference,icon:const Icon(Icons.menu_book_outlined),label:const Text('Find official reference'))
  ]))));
 }
}
