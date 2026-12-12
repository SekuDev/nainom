import 'package:flutter/material.dart';
import 'glass.dart';
import 'motion.dart';

class AppDestination {
 final String title,description,keywords;
 final IconData icon;
 final VoidCallback action;
 const AppDestination(this.title,this.description,this.keywords,this.icon,this.action);
 bool matches(String query){
  final text='$title $description $keywords'.toLowerCase();
  return query.toLowerCase().trim().split(RegExp(r'\s+')).every(text.contains);
 }
}
class CommandCenter extends StatefulWidget {
 final List<AppDestination> destinations;
 const CommandCenter({super.key,required this.destinations});
 @override State<CommandCenter> createState()=>_CommandCenterState();
}
class _CommandCenterState extends State<CommandCenter>{
 final controller=TextEditingController();
 String query='';
 @override void dispose(){controller.dispose();super.dispose();}
 void choose(AppDestination item)=>Navigator.pop(context,item);
 @override Widget build(BuildContext context){
 final list=widget.destinations.where((e)=>e.matches(query)).toList();
 return SafeArea(child:Padding(padding:EdgeInsets.fromLTRB(16,8,16,MediaQuery.viewInsetsOf(context).bottom+12),child:SizedBox(height:(MediaQuery.sizeOf(context).height-MediaQuery.viewInsetsOf(context).bottom-110).clamp(160.0,MediaQuery.sizeOf(context).height*.72).toDouble(),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 Text('Find anything',style:Theme.of(context).textTheme.headlineSmall),
 const SizedBox(height:8),
 TextField(controller:controller,onChanged:(v)=>setState(()=>query=v),textInputAction:TextInputAction.search,onSubmitted:(_){if(list.length==1)choose(list.first);},decoration:InputDecoration(prefixIcon:const Icon(Icons.search),hintText:'Search app tools',suffixIcon:IconButton(tooltip:'Clear search',icon:const Icon(Icons.clear),onPressed:(){controller.clear();setState(()=>query='');}))),
 const SizedBox(height:10),
 Text('${list.length} tools',style:Theme.of(context).textTheme.labelLarge),
 const SizedBox(height:8),
 Expanded(child:list.isEmpty?const Center(child:Text('No matching tools. Try another word.')):ListView.separated(itemCount:list.length,separatorBuilder:(_,__)=>const SizedBox(height:8),itemBuilder:(context,i){final item=list[i];return GlassPanel(child:MotionSurface(onTap:()=>choose(item),child:ListTile(leading:Icon(item.icon),title:Text(item.title),subtitle:Text(item.description),trailing:const Icon(Icons.arrow_outward_rounded,size:18))));}))
 ]))));
 }
}
