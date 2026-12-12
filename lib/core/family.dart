import 'dart:convert';
import 'package:flutter/material.dart';
import 'language.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'medication.dart';
import 'privacy.dart';
import 'motion.dart';
import 'experience.dart';
import 'package:flutter/services.dart';
import 'time_core.dart';
import 'health.dart';
import 'visual.dart';

class FamilyProfile {
 final String id,name;
 final List<Medication> schedules;
 final Set<String> logged;
 const FamilyProfile(this.id,this.name,this.schedules,this.logged);
 Map<String,dynamic> toJson()=>{'id':id,'name':name,'schedules':schedules.map((m)=>m.toJson()).toList(),'logged':logged.toList()};
 factory FamilyProfile.fromJson(Map<String,dynamic> j)=>FamilyProfile(j['id'] as String,j['name'] as String,(j['schedules'] as List).map((m)=>Medication.fromJson(Map<String,dynamic>.from(m as Map))).toList(),Set<String>.from(j['logged'] as List));
}
class FamilyPage extends StatefulWidget {
 final SharedPreferences prefs;
 final Future<List<Medication>?> Function(BuildContext,Medication?) editSchedules;
 const FamilyPage({super.key,required this.prefs,required this.editSchedules});
 @override State<FamilyPage> createState()=>_FamilyPageState();
}
class _FamilyPageState extends State<FamilyPage>{
 List<FamilyProfile> profiles=[];String? selected;bool busy=true,failed=false,reminders=false;
 static const channel=ReminderBridge.channel;
 String payload(List<FamilyProfile> values)=>jsonEncode([for(final p in values)for(final m in p.schedules){'id':'family:${p.id}:${m.id}','hour':m.hour,'minute':m.minute,'weekdays':m.weekdays,'startDate':m.startDate,'endDate':m.endDate,'intervalDays':m.intervalDays}]);
 Future<void> setReminders(bool value)async{if(busy||failed)return;setState(()=>busy=true);try{final ok=await channel.invokeMethod<bool>(value?'enableFamily':'disableFamily',value?payload(profiles):null)??false;if(!ok)throw StateError('Not enabled');if(mounted)setState(()=>reminders=value);}catch(_){if(mounted)careToast(context,'Could not change reminders. Check Android notification permissions.',error:true);}finally{if(mounted)setState(()=>busy=false);}}
 @override void initState(){super.initState();load();}
 Future<void> load()async{
 try{final raw=await RecordStore.readTool(widget.prefs,'family_profiles_v1');final result=(jsonDecode(raw) as List).map((j)=>FamilyProfile.fromJson(Map<String,dynamic>.from(j as Map))).toList();final on=await channel.invokeMethod<bool>('familyEnabled')??false;if(mounted)setState((){profiles=result;reminders=on;});}
 catch(_){if(mounted)setState(()=>failed=true);}finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> persist(List<FamilyProfile> next,{String? selection})async{
 if(busy||failed)return;setState(()=>busy=true);
 try{await RecordStore.writeTool('family_profiles_v1',jsonEncode(next.map((p)=>p.toJson()).toList()));if(mounted)setState((){profiles=next;if(selection!=null)selected=selection;if(!profiles.any((p)=>p.id==selected))selected=null;});try{final ok=await channel.invokeMethod<bool>('syncFamily',payload(next))??false;if(!ok)throw StateError('Sync failed');}catch(_){if(mounted)careToast(context,'Family schedules saved, but reminder sync failed. Review settings.',error:true);}}
 catch(_){if(mounted)careToast(context,'Could not save family records.',error:true);}
 finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> create()async{
 String value='';
 final name=await showDialog<String>(context:context,builder:(c)=>AlertDialog(title:const Text('New sample profile'),content:TextField(maxLength:40,onChanged:(v)=>value=v,decoration:const InputDecoration(labelText:'Profile nickname')),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const CareText('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,value.trim()),child:const Text('Create'))]));
 if(name==null||name.isEmpty||!mounted)return;
 final p=FamilyProfile(DateTime.now().microsecondsSinceEpoch.toString(),name,[],{});
 await persist([...profiles,p],selection:p.id);
 }
 Future<void> update(FamilyProfile profile)async=>persist(profiles.map((p)=>p.id==profile.id?profile:p).toList());
 Future<bool> confirm(String title,String body)async=>await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text(title),content:Text(body),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const CareText('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const CareText('Confirm'))]))??false;
 Future<void> edit(FamilyProfile p,[Medication? m])async{
 final items=await widget.editSchedules(context,m);
 if(items==null||!mounted)return;
 final next=m==null?[...p.schedules,...items]:p.schedules.expand((v)=>v.id==m.id?items:[v]).toList();
 await update(FamilyProfile(p.id,p.name,next,p.logged));
 }
 @override Widget build(BuildContext context){
 final c=Theme.of(context).colorScheme;
 FamilyProfile? chosen;for(final p in profiles){if(p.id==selected)chosen=p;}
 final profile=chosen;
 final today=DateTime.now();
 return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 CareText('Family profiles',style:Theme.of(context).textTheme.headlineMedium),
 const SizedBox(height:8),const Text('Separate sample schedules and dose logs on this device. Optional reminders contain no names. No records are shared.'),
 const SizedBox(height:16),
 SwitchListTile(title:const CareText('Family reminders'),subtitle:const Text('Delivery may be delayed or fail. Keep your usual reminders.'),value:reminders,onChanged:busy||failed?null:setReminders),if(busy)const LinearProgressIndicator(),if(failed)const Text('Family records could not be loaded. Changes are disabled.'),
 Wrap(spacing:10,runSpacing:10,children:[
 for(final p in profiles)Semantics(selected:p.id==selected,button:true,child:InkWell(borderRadius:BorderRadius.circular(24),onTap:busy?null:()=>setState(()=>selected=p.id),child:AnimatedContainer(duration:MotionCore.duration(context),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:p.id==selected?c.primaryContainer:c.surface,border:Border.all(color:p.id==selected?c.primary:c.outlineVariant),borderRadius:BorderRadius.circular(24)),child:Column(mainAxisSize:MainAxisSize.min,children:[CircleAvatar(backgroundColor:c.primaryContainer,foregroundColor:c.onPrimaryContainer,child:Text(p.name.characters.first.toUpperCase())),const SizedBox(height:7),Text(p.name)])))),
 OutlinedButton.icon(onPressed:busy||failed||profiles.length>=12?null:create,icon:const Icon(Icons.person_add_alt_1),label:const CareText('Add profile'))]),
 const SizedBox(height:18),
 if(profile!=null)...[
 Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Text(profile.name,style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),Text('${profile.schedules.length} separate schedule entries'),
 FilledButton.icon(onPressed:busy||failed?null:()=>edit(profile),icon:const Icon(Icons.add),label:const CareText('Add schedule')),
 OutlinedButton.icon(onPressed:busy||failed?null:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>Scaffold(appBar:AppBar(title:Text(profile.name)),body:SafeArea(child:SingleChildScrollView(padding:const EdgeInsets.all(18),child:HealthWorkspace(prefs:widget.prefs,profileId:profile.id,profileName:profile.name)))))),icon:const Icon(Icons.monitor_heart_outlined),label:const Text('Health records')),
 TextButton(onPressed:busy||failed?null:()async{if(await confirm('Remove profile?','All sample schedules, logs and health records for this profile will be deleted.')&&mounted){try{await RecordStore.writeTool('health_workspace_family_${profile.id}','[]');if(mounted)await persist(profiles.where((p)=>p.id!=profile.id).toList());}catch(_){if(mounted)careToast(context,'Could not remove profile health records.',error:true);}}},child:const CareText('Remove profile'))
 ]))),
 const SizedBox(height:12),
 for(final m in profile.schedules)Padding(padding:const EdgeInsets.only(bottom:8),child:Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 ListTile(contentPadding:EdgeInsets.zero,leading:MedicineArt(form:m.displayForm,color:m.artColor,accent:m.artAccent,size:48),title:Text(m.name),subtitle:Text('${TimeOfDay(hour:m.hour,minute:m.minute).format(context)} · ${m.strength}'),trailing:DrawnCheck(checked:profile.logged.contains(m.doseKey(today)))),
 Text(m.dueOn(today)?'Scheduled today':'Not scheduled today'),
 Wrap(spacing:6,children:[
 OutlinedButton(onPressed:busy||failed||!m.dueOn(today)?null:()async{final key=m.doseKey(today);final undo=profile.logged.contains(key);if(await confirm(undo?'Undo record?':'Record a dose?',undo?'Remove the record only. This does not mean another dose is needed.':'Confirm only an already taken sample dose.')&&mounted){final log={...profile.logged};if(undo){log.remove(key);}else{log.add(key);}await update(FamilyProfile(profile.id,profile.name,profile.schedules,log));}},child:Text(profile.logged.contains(m.doseKey(today))?'Undo record':'Record dose')),
 TextButton(onPressed:busy||failed?null:()=>edit(profile,m),child:const CareText('Edit')),
 TextButton(onPressed:busy||failed?null:()async{if(await confirm('Remove schedule?','This removes only this profile schedule.')&&mounted)await update(FamilyProfile(profile.id,profile.name,profile.schedules.where((s)=>s.id!=m.id).toList(),profile.logged));},child:const CareText('Remove'))
 ])
 ]))))
 ]else const Text('Select a profile to see its own schedule.')
 ]);
 }
}
