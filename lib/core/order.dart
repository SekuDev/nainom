import 'package:flutter/material.dart';
import 'medication.dart';
import 'language.dart';
import 'motion.dart';
class MedicineOrder extends StatefulWidget {
 final List<Medication> items;
 const MedicineOrder({super.key,required this.items});
 @override State<MedicineOrder> createState()=>_MedicineOrderState();
}
class _MedicineOrderState extends State<MedicineOrder>{
 late final List<Medication> order=[...widget.items];
 @override Widget build(BuildContext context)=>SafeArea(child:SizedBox(height:MediaQuery.sizeOf(context).height*.72,child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 CareText('Reorder medicine cards',style:Theme.of(context).textTheme.headlineSmall),
 const SizedBox(height:6),const CareText('Change display order, not scheduled times'),
 const SizedBox(height:12),Expanded(child:ReorderableListView.builder(itemCount:order.length,buildDefaultDragHandles:false,onReorder:(a,b){setState((){if(b>a)b--;order.insert(b,order.removeAt(a));});},proxyDecorator:(child,i,a)=>AnimatedBuilder(animation:a,builder:(context,w)=>Material(elevation:MediaQuery.disableAnimationsOf(context)?0:6*a.value,borderRadius:BorderRadius.circular(20),child:Transform.scale(scale:MediaQuery.disableAnimationsOf(context)?1:1+.025*a.value,child:w)),child:child),itemBuilder:(context,i)=>Card(key:ValueKey(order[i].id),child:ListTile(title:Text(order[i].name),subtitle:Text(TimeOfDay(hour:order[i].hour,minute:order[i].minute).format(context)),trailing:ReorderableDragStartListener(index:i,child:const Padding(padding:EdgeInsets.all(12),child:Icon(Icons.drag_handle))))))),
 const SizedBox(height:8),FilledButton(onPressed:()=>Navigator.pop(context,order),child:const CareText('Save order'))
 ]))));
}
