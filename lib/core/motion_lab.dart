import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'motion.dart';

class MotionLab extends StatefulWidget {
  const MotionLab({super.key});
  @override State<MotionLab> createState()=>_MotionLabState();
}
class _MotionLabState extends State<MotionLab>{
  bool active=false, liked=false, expanded=false, checked=false, tilted=false;
  int count=0;
  final input=TextEditingController();
  @override void dispose(){input.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final d=MotionCore.duration(context,300), colors=Theme.of(context).colorScheme;
    return Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('MotionCore • Interaction lab',style:Theme.of(context).textTheme.titleLarge),const Text('Try these visual components using fictional data.'),
      const SizedBox(height:12),
      MotionPress(onTap:(){setState((){active=!active;count++;});if(!MediaQuery.disableAnimationsOf(context))HapticFeedback.selectionClick();},child:AnimatedContainer(duration:d,padding:const EdgeInsets.all(18),decoration:BoxDecoration(borderRadius:BorderRadius.circular(active?32:16),color:active?colors.primaryContainer:colors.surfaceContainerHighest),child:Row(children:[AnimatedSwitcher(duration:d,transitionBuilder:(child,a)=>ScaleTransition(scale:a,child:child),child:Icon(active?Icons.check_circle:Icons.touch_app,key:ValueKey(active))),const SizedBox(width:10),Expanded(child:AnimatedSwitcher(duration:d,child:Text(active?'Success state':'Tap to change state',key:ValueKey(active)))),AnimatedSwitcher(duration:d,transitionBuilder:(child,a)=>ScaleTransition(scale:a,child:child),child:Text('$count',key:ValueKey(count),style:const TextStyle(fontSize:26,fontWeight:FontWeight.bold)))]))),
      const SizedBox(height:12),
      AnimatedRotation(turns:tilted?0.012:0,duration:d,child:OutlinedButton.icon(onPressed:()=>setState(()=>tilted=!tilted),icon:const Icon(Icons.layers_outlined),label:const Text('Card tilt preview'))),
      Row(children:[IconButton(tooltip:'Toggle saved state',onPressed:()=>setState(()=>liked=!liked),icon:AnimatedSwitcher(duration:d,transitionBuilder:(child,a)=>ScaleTransition(scale:a,child:child),child:Icon(liked?Icons.favorite:Icons.favorite_border,key:ValueKey(liked),color:colors.primary))),const Text('Save animation'),const Spacer(),Checkbox(value:checked,onChanged:(v)=>setState(()=>checked=v??false))]),
      AnimatedSize(duration:d,curve:MotionCore.curve,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[OutlinedButton.icon(onPressed:()=>setState(()=>expanded=!expanded),icon:AnimatedRotation(turns:expanded?0.125:0,duration:d,child:const Icon(Icons.add)),label:Text(expanded?'Show less':'Learn more')),if(expanded)const Padding(padding:EdgeInsets.all(12),child:Text('Smooth content expansion, icon rotation and animated size. Safety warnings must remain instantly visible.'))])),
      TextField(controller:input,decoration:InputDecoration(labelText:'Test input',suffixIcon:IconButton(tooltip:'Clear',onPressed:input.clear,icon:const Icon(Icons.close)))),
      const SizedBox(height:12),
      OutlinedButton(onPressed:()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('MotionCore test confirmation'))),child:const Text('Show animated toast'))
    ])));
  }
}
