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
 final List<AppDestination> destinations;final List<String> pinned;final ValueChanged<List<String>>? onPins;
 const CommandCenter({super.key,required this.destinations,this.pinned=const [],this.onPins});
 @override State<CommandCenter> createState()=>_CommandCenterState();
}
class _CommandCenterState extends State<CommandCenter>{
 final controller=TextEditingController();
 String query='';
 late final List<String> pinned=[...widget.pinned];
 void toggle(AppDestination item){setState((){if(pinned.contains(item.title)){pinned.remove(item.title);}else if(pinned.length<6){pinned.add(item.title);}});widget.onPins?.call([...pinned]);navigationHaptic(context);}
 @override void dispose(){controller.dispose();super.dispose();}
 void choose(AppDestination item)=>Navigator.pop(context,item);
 @override Widget build(BuildContext context){
 final list=widget.destinations.where((e)=>e.matches(query)).toList()..sort((a,b){final pa=pinned.contains(a.title)?0:1,pb=pinned.contains(b.title)?0:1;return pa==pb?a.title.compareTo(b.title):pa.compareTo(pb);});
 return SafeArea(child:Padding(padding:EdgeInsets.fromLTRB(16,8,16,MediaQuery.viewInsetsOf(context).bottom+12),child:SizedBox(height:(MediaQuery.sizeOf(context).height-MediaQuery.viewInsetsOf(context).bottom-110).clamp(160.0,MediaQuery.sizeOf(context).height*.72).toDouble(),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 Text('Find anything',style:Theme.of(context).textTheme.headlineSmall),
 const SizedBox(height:8),
 TextField(controller:controller,onChanged:(v)=>setState(()=>query=v),textInputAction:TextInputAction.search,onSubmitted:(_){if(list.length==1)choose(list.first);},decoration:InputDecoration(prefixIcon:const Icon(Icons.search),hintText:'Search app tools',suffixIcon:IconButton(tooltip:'Clear search',icon:const Icon(Icons.clear),onPressed:(){controller.clear();setState(()=>query='');}))),
 const SizedBox(height:10),
 Text('${list.length} tools · ${pinned.length}/6 pinned',style:Theme.of(context).textTheme.labelLarge),
 const SizedBox(height:8),
 Expanded(child:list.isEmpty?const Center(child:Text('No matching tools. Try another word.')):ListView.separated(itemCount:list.length,separatorBuilder:(_,__)=>const SizedBox(height:8),itemBuilder:(context,i){final item=list[i];return GlassPanel(child:MotionSurface(onTap:()=>choose(item),child:ListTile(leading:Icon(item.icon),title:Text(item.title),subtitle:Text(item.description),trailing:widget.onPins==null?const Icon(Icons.arrow_outward_rounded,size:18):IconButton(tooltip:pinned.contains(item.title)?'Unpin ${item.title}':'Pin ${item.title}',onPressed:pinned.contains(item.title)||pinned.length<6?()=>toggle(item):null,icon:AnimatedSwitcher(duration:MotionCore.duration(context,180),child:Icon(pinned.contains(item.title)?Icons.push_pin:Icons.push_pin_outlined,key:ValueKey(pinned.contains(item.title))))))));}))
 ]))));
 }
}

class PinnedToolDock extends StatelessWidget{
 final List<AppDestination> destinations;final List<String> pinned;final VoidCallback onManage;
 const PinnedToolDock({super.key,required this.destinations,required this.pinned,required this.onManage});
 @override Widget build(BuildContext context){
 final entries=[for(final title in pinned)for(final item in destinations)if(item.title==title)item];
 final c=Theme.of(context).colorScheme;
 if(entries.isEmpty)return const SizedBox.shrink();
 return GlassPanel(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 Row(children:[Expanded(child:Text('Pinned tools',style:Theme.of(context).textTheme.titleLarge)),TextButton(onPressed:onManage,child:const Text('Manage'))]),
 Wrap(spacing:8,runSpacing:8,children:[for(final item in entries)ActionChip(avatar:Icon(item.icon,size:18,color:c.primary),label:Text(item.title),onPressed:item.action)])
 ]));
 }
}
