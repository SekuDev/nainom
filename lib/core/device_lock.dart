import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'motion.dart';
import 'glass.dart';

class DeviceLock extends StatefulWidget{
 final Widget child;final SharedPreferences prefs;
 const DeviceLock({super.key,required this.child,required this.prefs});
 @override State<DeviceLock> createState()=>_DeviceLockState();
}
class DeviceLockScope extends InheritedWidget{
 final bool enabled,busy;final Future<void> Function(bool) change;
 const DeviceLockScope({super.key,required this.enabled,required this.busy,required this.change,required super.child});
 static DeviceLockScope? of(BuildContext c)=>c.dependOnInheritedWidgetOfExactType<DeviceLockScope>();
 @override bool updateShouldNotify(covariant DeviceLockScope old)=>old.enabled!=enabled||old.busy!=busy;
}
class _DeviceLockState extends State<DeviceLock> with WidgetsBindingObserver{
 static const channel=MethodChannel('com.nainom.app/lock');
 late bool enabled=widget.prefs.getBool('device_lock_v1')??false;
 late bool locked=enabled;
 bool busy=false;String? error;
 @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);protect();}
 Future<void> protect()async{try{await channel.invokeMethod<bool>('protect',enabled);}catch(_){}}
 @override void dispose(){WidgetsBinding.instance.removeObserver(this);super.dispose();}
 @override void didChangeAppLifecycleState(AppLifecycleState state){
  if(enabled&&!busy&&(state==AppLifecycleState.paused||state==AppLifecycleState.hidden||state==AppLifecycleState.inactive)){
   FocusManager.instance.primaryFocus?.unfocus();
   if(mounted)setState(()=>locked=true);
  }
 }
 Future<bool> verify()async{
  try{return await channel.invokeMethod<bool>('verify')??false;}
  catch(_){return false;}
 }
 Future<void> unlock()async{
  if(busy)return;
  setState((){busy=true;error=null;});
  final verified=await verify();
  if(!mounted)return;
  setState((){busy=false;if(verified){locked=false;}else{error='Verification was cancelled or unavailable. Use your Android screen lock credential.';}});
 }
 Future<void> change(bool next)async{
  if(busy||next==enabled)return;
  setState(()=>busy=true);
  try{
   if(await verify()){
    if(!await widget.prefs.setBool('device_lock_v1',next))throw StateError('Could not save setting');
    if(mounted)setState((){enabled=next;locked=false;error=null;});
    await protect();
   }else if(mounted){ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(content:Text('Android credential verification is required.')));}
  }catch(_){if(mounted)ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(content:Text('Could not update lock setting.')));}
  finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>DeviceLockScope(enabled:enabled,busy:busy,change:change,child:Stack(fit:StackFit.expand,children:[
  ExcludeSemantics(excluding:locked,child:ExcludeFocus(excluding:locked,child:IgnorePointer(ignoring:locked,child:TickerMode(enabled:!locked,child:widget.child)))),
  if(locked)Positioned.fill(child:Material(color:Theme.of(context).colorScheme.surface,child:GlassBackdrop(child:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[
   const ContinuumMark(size:112),const SizedBox(height:16),
   Text('Nainom is locked',style:Theme.of(context).textTheme.headlineMedium,textAlign:TextAlign.center),
   const SizedBox(height:8),const Text('Unlock with your Android device credential.',textAlign:TextAlign.center),
   const SizedBox(height:20),FilledButton.icon(onPressed:busy?null:unlock,icon:const Icon(Icons.lock_open_outlined),label:Text(busy?'Verifying…':'Unlock')),
   if(error!=null)Padding(padding:const EdgeInsets.only(top:12),child:Text(error!,textAlign:TextAlign.center))
  ]))))))))
 ]));
}
class DeviceLockSetting extends StatelessWidget{
 const DeviceLockSetting({super.key});
 @override Widget build(BuildContext context){
  final scope=DeviceLockScope.of(context);
  return SwitchListTile(title:const Text('App lock'),subtitle:const Text('Require Android device credentials after leaving the app. Blocks screenshots when enabled. Not an independent security audit.'),value:scope?.enabled??false,onChanged:scope==null||scope.busy?null:scope.change);
 }
}
