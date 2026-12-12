import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'glass.dart';
import 'motion.dart';
import 'visual.dart';

class KapGuide extends StatefulWidget {
 final VoidCallback onGuide,onLibrary,onReminders;
 const KapGuide({super.key,required this.onGuide,required this.onLibrary,required this.onReminders});
 @override State<KapGuide> createState()=>_KapGuideState();
}
class _KapGuideState extends State<KapGuide>{
 int selected=0;
 static const titles=['Getting started','Find a medicine label','Review reminders'];
 static const descriptions=['Explore the tools with sample records.','Find official product information and verify the exact local medicine.','Check Android permissions and reminder settings.'];
 static const icons=[Icons.school_outlined,Icons.menu_book_outlined,Icons.notifications_outlined];
 @override Widget build(BuildContext context){
 final c=Theme.of(context).colorScheme;
 final actions=[widget.onGuide,widget.onLibrary,widget.onReminders];
 return GlassPanel(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 Row(children:[KapBuddy(size:82,gaze:(selected-1).toDouble(),alert:selected==2),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Ask Kap',style:Theme.of(context).textTheme.titleLarge),const Text('Choose a tool to explore.')]))]),
 const SizedBox(height:12),
 Container(padding:const EdgeInsets.all(5),decoration:BoxDecoration(color:c.primaryContainer.withOpacity(.55),borderRadius:BorderRadius.circular(19)),child:Stack(children:[
 Positioned.fill(child:GelIndicator(slot:selected,count:3)),
 Row(children:[for(var i=0;i<3;i++)Expanded(child:Semantics(selected:selected==i,button:true,label:titles[i],child:MotionSurface(onTap:(){if(selected!=i){setState(()=>selected=i);HapticFeedback.selectionClick();}},child:Padding(padding:const EdgeInsets.symmetric(vertical:10),child:Icon(icons[i],color:c.onPrimaryContainer)))) )])
 ])),
 const SizedBox(height:12),
 AnimatedSize(duration:MotionCore.duration(context,240),alignment:Alignment.topLeft,child:Column(key:ValueKey(selected),crossAxisAlignment:CrossAxisAlignment.start,children:[Text(titles[selected],style:Theme.of(context).textTheme.titleMedium),const SizedBox(height:5),Text(descriptions[selected])])),
 const SizedBox(height:12),
 FilledButton.icon(onPressed:actions[selected],icon:Icon(icons[selected]),label:Text(titles[selected]))
 ]));
 }
}
