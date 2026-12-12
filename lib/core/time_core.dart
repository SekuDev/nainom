import 'dart:convert';
import 'package:flutter/material.dart';
import 'language.dart';
import 'package:flutter/services.dart';
import 'medication.dart';

class ReminderBridge {
  static const channel=MethodChannel('com.nainom.app/time');
  static String payload(List<Medication> meds)=>jsonEncode(meds.map((m)=>{'id':m.id,'hour':m.hour,'minute':m.minute,'weekdays':m.weekdays,'startDate':m.startDate,'endDate':m.endDate,'intervalDays':m.intervalDays}).toList());
  static Future<bool> syncIfEnabled(List<Medication> meds)async{
    try{return await channel.invokeMethod<bool>('syncIfEnabled',payload(meds))??false;}
    on MissingPluginException{return false;}catch(_){return false;}
  }
}
class TimeDiagnostics extends StatefulWidget {
  final List<Medication> meds;
  const TimeDiagnostics({super.key,required this.meds});
  @override State<TimeDiagnostics> createState()=>_TimeDiagnosticsState();
}
class _TimeDiagnosticsState extends State<TimeDiagnostics> with WidgetsBindingObserver {
  static const channel=ReminderBridge.channel;
  String status='Checking notification availability…';
  bool busy=false, allowed=false, scheduled=false,exact=false;
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);refresh();}
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);super.dispose();}
  @override void didChangeAppLifecycleState(AppLifecycleState s){if(s==AppLifecycleState.resumed)refresh();}
  Future<void> refresh()async{
    try{final result=await channel.invokeMethod<bool>('enabled')??false;final on=await channel.invokeMethod<bool>('remindersEnabled')??false;final precise=await channel.invokeMethod<bool>('exactAvailable')??false;if(mounted)setState((){exact=precise;allowed=result;scheduled=on;status=result?'Notifications enabled':'Notifications not enabled';});}
    catch(_){if(mounted)setState(()=>status='Native notification support unavailable');}
  }
  Future<void> action(String method)async{
    if(busy)return;
    setState(()=>busy=true);
    try{
      final result=await channel.invokeMethod<bool>(method,method=='enableReminders'?ReminderBridge.payload(widget.meds):null)??false;
      if(!mounted)return;
      final message=switch(method){'test'=>result?'Test notification requested. Check your notification tray.':'Test notification unavailable.','permission'=>result?'Permission request opened.':'Open Android settings.','enableReminders'=>result?'Experimental reminders requested; delivery is not verified.':'Could not enable reminders.','disableReminders'=>result?'Experimental reminders disabled.':'Could not disable reminders.',_=>'Action completed.'};
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));await refresh();
    }catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Android notification action failed.')));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text('TimeCore • Reminder diagnostics',style:Theme.of(context).textTheme.titleLarge),
    const SizedBox(height:8),Text(status),
    const Text('Android reminders use exact alarms when permission is available and approximate alarms otherwise. They may arrive late or not at all, especially after force-stop or device restrictions. Use fictional schedules and keep your normal reminder system. Notifications contain no medicine names.'),
    const SizedBox(height:12),Text(exact?'Precise alarm access available':'Approximate alarm mode'),if(!exact)OutlinedButton(onPressed:busy?null:()=>action('requestExact'),child:const CareText('Allow precise alarms')),Wrap(spacing:8,runSpacing:8,children:[OutlinedButton(onPressed:busy?null:()=>action('permission'),child:const CareText('Enable notifications')),OutlinedButton.icon(onPressed:busy||!allowed?null:()=>action('test'),icon:const Icon(Icons.notifications_active_outlined),label:const CareText('Send test notification'))]),
    SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Experimental scheduled reminders'),subtitle:Text(scheduled?'Enabled in app; delivery unverified':'Off'),value:scheduled,onChanged:busy||(!allowed&&!scheduled)?null:(v)=>action(v?'enableReminders':'disableReminders')),
    if(scheduled)OutlinedButton(onPressed:busy||!allowed?null:()=>action('enableReminders'),child:const CareText('Resync schedules'))
  ])));
}
