import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TimeDiagnostics extends StatefulWidget {
  const TimeDiagnostics({super.key});
  @override State<TimeDiagnostics> createState()=>_TimeDiagnosticsState();
}
class _TimeDiagnosticsState extends State<TimeDiagnostics> with WidgetsBindingObserver {
  static const channel=MethodChannel('com.nainom.app/time');
  String status='Checking notification availability…';
  bool busy=false, allowed=false;
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);refresh();}
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);super.dispose();}
  @override void didChangeAppLifecycleState(AppLifecycleState s){if(s==AppLifecycleState.resumed)refresh();}
  Future<void> refresh()async{
    try{final result=await channel.invokeMethod<bool>('enabled')??false;if(mounted)setState((){allowed=result;status=result?'Notifications enabled':'Notifications not enabled';});}
    catch(_){if(mounted)setState(()=>status='Native notification support unavailable');}
  }
  Future<void> action(String method)async{
    setState(()=>busy=true);
    try{
      final result=await channel.invokeMethod<bool>(method)??false;
      if(!mounted)return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(method=='test'?(result?'Test notification requested. Check your notification tray.':'Test notification unavailable.'):(result?'Permission request opened.':'Open Android settings to enable notifications.'))));
      await refresh();
    }catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Android notification action failed.')));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text('TimeCore • Reminder diagnostics',style:Theme.of(context).textTheme.titleLarge),
    const SizedBox(height:8),Text(status),
    const Text('This sends an immediate test notification only. Scheduled background medication alarms are not implemented; continue using your existing reminder system.'),
    const SizedBox(height:12),Wrap(spacing:8,runSpacing:8,children:[OutlinedButton(onPressed:busy?null:()=>action('permission'),child:const Text('Enable notifications')),FilledButton.icon(onPressed:busy||!allowed?null:()=>action('test'),icon:const Icon(Icons.notifications_active_outlined),label:const Text('Send test notification'))])
  ])));
}
