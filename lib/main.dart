import 'dart:convert';
import 'package:flutter/material.dart';
import 'core/language.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'core/medication.dart';
import 'core/motion.dart';
import 'core/knowledge.dart';
import 'core/time_core.dart';
import 'core/companion.dart';
import 'core/motion_lab.dart';
import 'core/design.dart';
import 'core/tools.dart';
import 'core/privacy.dart';
import 'core/scan.dart';
import 'core/inventory.dart';
import 'core/experience.dart';
import 'core/intro.dart';
import 'core/safety_rules.dart';
import 'core/family.dart';
import 'core/order.dart';
import 'core/visual.dart';
import 'core/health.dart';
import 'core/glass.dart';
import 'core/kap.dart';
import 'core/command_center.dart';
import 'core/calendar.dart';
import 'core/performance.dart';
import 'core/schedule_controls.dart';
import 'core/document_vault.dart';
import 'core/transfer.dart';
import 'core/device_lock.dart';
import 'core/medicine_detail.dart';
import 'core/style.dart';
import 'core/appearance.dart';
import 'core/workspace.dart';
import 'core/product_lookup.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Bootstrap());
}
class Bootstrap extends StatefulWidget{
  const Bootstrap({super.key});
  @override State<Bootstrap> createState()=>_BootstrapState();
}
class _BootstrapState extends State<Bootstrap>{
  SharedPreferences? prefs;String? records;bool failed=false,reduced=false;String stage='Preparing your space';
  @override void initState(){super.initState();initialize();}
  Future<void> initialize()async{
    try{
      final started=DateTime.now();
      final p=await SharedPreferences.getInstance();
      final skip=(p.getBool('reduce')??false)||WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
      if(mounted)setState((){stage='Opening local records';reduced=skip;});
      String? raw;
      try{raw=await RecordStore.load(p);}catch(_){raw=null;}
      if(mounted)setState(()=>stage=raw==null?'Checking storage availability':'Your space is ready');
      final left=ContinuumIntro.durationMs-DateTime.now().difference(started).inMilliseconds;
      if(!skip&&left>0)await Future<void>.delayed(Duration(milliseconds:left));
      if(mounted)setState((){prefs=p;records=raw;});
    }catch(_){if(mounted)setState(()=>failed=true);}
  }
  @override Widget build(BuildContext context){
    if(prefs!=null)return Nainom(prefs:prefs!,records:records);
    return MaterialApp(debugShowCheckedModeBanner:false,theme:Azure.theme(Brightness.light),home:failed?Scaffold(body:SafeArea(child:Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[const Text('Could not initialize local storage. No records were changed.'),FilledButton(onPressed:(){setState(()=>failed=false);initialize();},child:const CareText('Retry'))]))))):ContinuumIntro(message:stage,reduced:reduced));
  }
}
class Nainom extends StatefulWidget {
  final SharedPreferences prefs; final String? records;
  const Nainom({super.key, required this.prefs,this.records});
  @override State<Nainom> createState()=>_NainomState();
}
class _NainomState extends State<Nainom> {
  bool dark=false,large=false,reduce=false,filipino=false,softMotion=false,haptics=true;
  CareStyle style=const CareStyle();
  @override void initState(){super.initState();dark=widget.prefs.getBool('dark')??false;large=widget.prefs.getBool('large')??false;reduce=widget.prefs.getBool('reduce')??false;filipino=widget.prefs.getBool('filipino')??false;softMotion=widget.prefs.getBool('softMotion')??false;style=CareStyle.fromId(widget.prefs.getInt('care_style_v1')??0);haptics=widget.prefs.getBool('care_haptics_v1')??true;}
  ThemeData theme(Brightness b)=>Azure.theme(b,style:style);
  void updateStyle(CareStyle next){setState(()=>style=next);widget.prefs.setInt('care_style_v1',next.id);}
  void updateHaptics(bool value){setState(()=>haptics=value);widget.prefs.setBool('care_haptics_v1',value);}
  @override Widget build(BuildContext context)=>MaterialApp(title:'Nainom',debugShowCheckedModeBanner:false,theme:theme(Brightness.light),darkTheme:theme(Brightness.dark),themeMode:dark?ThemeMode.dark:ThemeMode.light,builder:(context,child){final m=MediaQuery.of(context);return StyleScope(style:style,haptics:haptics,onStyle:updateStyle,onHaptics:updateHaptics,child:MotionIntensity(factor:style.durationFactor*(softMotion ? 0.5 : 1.0),child:CareLanguage(filipino:filipino,child:MediaQuery(data:m.copyWith(textScaler:large?TextScaler.linear(m.textScaler.scale(1)*1.15):m.textScaler,disableAnimations:reduce||m.disableAnimations),child:DeviceLock(prefs:widget.prefs,child:child!)))));},home:Home(prefs:widget.prefs,records:widget.records,dark:dark,large:large,reduce:reduce,onSetting:(key,value)async{await widget.prefs.setBool(key,value);if(!mounted)return;setState((){if(key=='dark')dark=value;if(key=='large')large=value;if(key=='reduce')reduce=value;if(key=='filipino')filipino=value;if(key=='softMotion')softMotion=value;});}));
}

class Home extends StatefulWidget {
  final SharedPreferences prefs; final String? records;
  final bool dark,large,reduce;
  final void Function(String,bool) onSetting;
  const Home({super.key,required this.prefs,required this.records,required this.dark,required this.large,required this.reduce,required this.onSetting});
  @override State<Home> createState()=>_HomeState();
}
class _HomeState extends State<Home> with WidgetsBindingObserver {
  int tab=0;final visitedTabs=<int>{0};
  List<String> pinnedTools=[];String cabinetFilter='all',cabinetQuery='',cabinetSort='custom',doseFilter='all';bool simple=false;
  final cabinetSearch=TextEditingController();
  DateTime selected=DateTime.now();
  bool followToday=true;
  void selectDay(DateTime day){setState((){selected=day;followToday=dateKey(day)==dateKey(DateTime.now());doseFilter='all';});}
  List<Medication> meds=[];
  Set<String> taken={};
  bool storageError=false, saving=false;
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);pinnedTools=(widget.prefs.getStringList('pinned_tools_v1')??[]).toSet().take(6).toList();simple=widget.prefs.getBool('simple_dashboard_v1')??false;try{final raw=widget.records;if(raw==null)throw StateError('Secure store unavailable');final data=RecordStore.validate(raw);meds=(data['meds'] as List).map((e)=>Medication.fromJson(Map<String,dynamic>.from(e as Map))).toList();taken=Set<String>.from(data['taken'] as List);}catch(_){storageError=true;}}
  @override void dispose(){cabinetSearch.dispose();WidgetsBinding.instance.removeObserver(this);super.dispose();}
  @override void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.resumed && mounted)setState((){if(followToday&&dateKey(selected)!=dateKey(DateTime.now())){selected=DateTime.now();doseFilter='all';}});}
  Future<void> save(List<Medication> next,Set<String> records,{String? confirmation}) async{
    if(storageError||saving)return;
    setState(()=>saving=true);
    try {
      await RecordStore.write(jsonEncode({'meds':next.map((m)=>m.toJson()).toList(),'taken':records.toList()}));
      if(mounted){setState((){meds=next;taken=records;});if(confirmation!=null){careHaptic(context);careToast(context,confirmation);}}
      if(!await ReminderBridge.syncIfEnabled(next) && mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Reminder sync failed. Review TimeCore settings.')));
    }catch(_){if(mounted){setState(()=>storageError=true);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not save records. Do not rely on this log.')));}}
    finally{if(mounted)setState(()=>saving=false);}
  }
  Widget panel(Widget child)=>GlassPanel(child:Padding(padding:const EdgeInsets.all(18),child:child));
  Widget heading(String t,String s)=>Padding(padding:const EdgeInsets.only(bottom:2),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[CareText(t,style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w800)),const SizedBox(height:5),CareText(s,style:Theme.of(context).textTheme.bodyMedium)]));
  Widget page(List<Widget> children,{required String id})=>LayoutBuilder(builder:(context,box){final inset=box.maxWidth>740?(box.maxWidth-710)/2:14.0;return ListView(key:PageStorageKey(id),primary:false,keyboardDismissBehavior:ScrollViewKeyboardDismissBehavior.onDrag,padding:EdgeInsets.fromLTRB(inset,12,inset,24),children:children.expand((w)=>[w,const SizedBox(height:12)]).toList());});
  Future<void> add() async{
    if(!(widget.prefs.getBool('record_notice_v2')??false)){
      final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Before adding a medicine'),content:const Text('Use sample records while privacy and reminder reliability are being verified. Nainom records schedules; it does not prescribe or verify doses. Keep your usual medication reminders.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const CareText('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const CareText('Continue'))]));
      if(ok!=true||!mounted)return;await widget.prefs.setBool('record_notice_v2',true);if(!mounted)return;
    }
    final items=await showModalBottomSheet<List<Medication>>(context:context,isScrollControlled:true,useSafeArea:true,builder:(_)=>const AddMedicine());
    if(items!=null&&mounted)await save([...meds,...items],{...taken},confirmation:'Schedule saved');
  }
  Future<void> edit(Medication med)async{
    final items=await showModalBottomSheet<List<Medication>>(context:context,isScrollControlled:true,useSafeArea:true,builder:(_)=>AddMedicine(existing:med));
    if(items!=null&&items.length==1&&mounted)await save(meds.map((m)=>m.id==med.id?items.first:m).toList(),{...taken});
  }
  Future<void> toggle(Medication m) async{
    final k=m.doseKey(selected);
    final undo=taken.contains(k);
    if(!undo && selected.isAfter(DateTime(DateTime.now().year,DateTime.now().month,DateTime.now().day,23,59,59))){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Cannot record a future day as taken.')));return;}
    final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text(undo?'Undo this record?':'Record a dose?'),content:Text(undo?'This removes the logged confirmation. It does not mean you should take another dose.':'Only confirm a dose you have already taken. This is a record, not advice to take medicine.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const CareText('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:Text(undo?'Undo':'Record'))]));
    if(yes==true&&mounted){final next={...taken};if(undo){next.remove(k);}else{next.add(k);}await save([...meds],next,confirmation:undo?'Record removed':'Dose record saved');}
  }
  Widget today(){
    final list=meds.where((m)=>m.dueOn(selected)).toList()..sort((a,b)=>(a.hour*60+a.minute).compareTo(b.hour*60+b.minute));
    final done=list.where((m)=>taken.contains(m.doseKey(selected))).length;
    final unlogged=list.where((m)=>!taken.contains(m.doseKey(selected))).toList();
    final next=unlogged.isEmpty?(list.isEmpty?'No entries for this date':'All scheduled entries logged'):'${unlogged.first.name} · ${TimeOfDay(hour:unlogged.first.hour,minute:unlogged.first.minute).format(context)}';
    final current=dateKey(selected)==dateKey(DateTime.now());
    final displayed=list.where((m)=>doseFilter=='all'||(doseFilter=='logged')==taken.contains(m.doseKey(selected))).toList();
    return page([
      WorkspaceTitle(title:current?'Today':'Your schedule',subtitle:MaterialLocalizations.of(context).formatFullDate(selected),icon:Icons.calendar_today_outlined),
      PulseDashboard(done:done,total:list.length,date:current?'Today':'Selected day',next:next,onOpen:()=>openTool('Insights',WeekInsights(meds:meds,taken:taken,today:DateTime.now()))),
      DateStrip(selected:selected,onChange:selectDay),
      Row(children:[Expanded(child:Text('Medication schedule',style:Theme.of(context).textTheme.titleLarge)),IconButton(tooltip:'Open schedule calendar',onPressed:openCalendar,icon:const Icon(Icons.calendar_month_outlined))]),
      if(list.isEmpty)GlassPanel(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Row(children:[const KapBuddy(size:72),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('No scheduled entries',style:Theme.of(context).textTheme.titleMedium),
          Text(meds.isEmpty?'Set up your first sample schedule.':'There are no entries for this date.')
        ]))]),
        const SizedBox(height:10),if(meds.isEmpty)FilledButton.icon(onPressed:saving||storageError?null:add,icon:const Icon(Icons.add),label:const Text('Add medicine'))else OutlinedButton(onPressed:()=>setState(()=>tab=1),child:const Text('View my medicines'))
      ])),
      if(list.isNotEmpty)Wrap(spacing:6,runSpacing:5,children:[for(final option in [('all','All (${list.length})'),('unlogged','Not logged (${list.length-done})'),('logged','Logged ($done)')])ChoiceChip(key:ValueKey('dose-filter-${option.$1}'),label:Text(option.$2),selected:doseFilter==option.$1,onSelected:(_)=>setState(()=>doseFilter=option.$1))]),
      if(list.isNotEmpty&&displayed.isEmpty)const GlassPanel(padding:EdgeInsets.all(16),child:Text('No entries in this view. Choose another filter.')),
      for(final period in SchedulePeriod.values)if(displayed.any((m)=>periodForHour(m.hour)==period))...[
        SchedulePeriodHeading(period:period,count:displayed.where((m)=>periodForHour(m.hour)==period).length),
        for(final m in displayed.where((m)=>periodForHour(m.hour)==period))DoseSurface(key:ValueKey(m.doseKey(selected)),med:m,logged:taken.contains(m.doseKey(selected)),enabled:!saving&&!storageError&&dateKey(selected).compareTo(dateKey(DateTime.now()))<=0,onToggle:()=>toggle(m)),
      ],
      if(!simple)...[
        WorkspaceGroup(title:'Quick tools',description:'Keep your day organized.',children:[
          WorkspaceLink(icon:Icons.menu_book_outlined,title:'Medicine finder',subtitle:'Find an official reference',onTap:()=>setState(()=>tab=3)),
          WorkspaceLink(icon:Icons.notifications_outlined,title:'Reminders',subtitle:'Check notification and alarm settings',onTap:()=>openTool('Reminders',TimeDiagnostics(meds:meds))),
          WorkspaceLink(icon:Icons.shield_outlined,title:'Safety review',subtitle:'Review selected alerts and ingredient overlaps',onTap:()=>setState(()=>tab=2)),
          WorkspaceLink(icon:Icons.groups_outlined,title:'Family profiles',subtitle:'Separate sample schedules',onTap:openFamily),
          WorkspaceLink(icon:Icons.monitor_heart_outlined,title:'Health records',subtitle:'Vitals, labs and visits',onTap:openHealth),
        ]),
        if(meds.isEmpty)ToolTile(icon:Icons.visibility_outlined,title:'Explore a sample day',subtitle:'Try the interactions without adding records',onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const SampleDay()))),
        if(pinnedTools.isNotEmpty)PinnedToolDock(destinations:destinations(),pinned:pinnedTools,onManage:openCommands),
        WeekHeat(meds:meds,taken:taken,selected:selected,onDay:selectDay),
        KapGuide(onGuide:()=>openTool('Getting started',const GuideWelcome()),onLibrary:()=>setState(()=>tab=3),onReminders:()=>openTool('Reminders',TimeDiagnostics(meds:meds))),
        ToolTile(icon:Icons.insights_rounded,title:'Your weekly overview',subtitle:'See logged entries and schedules',onTap:()=>openTool('Insights',WeekInsights(meds:meds,taken:taken,today:DateTime.now()))),
      ],
      TextButton.icon(onPressed:(){setState(()=>simple=!simple);widget.prefs.setBool('simple_dashboard_v1',simple);navigationHaptic(context);},icon:Icon(simple?Icons.dashboard_outlined:Icons.accessibility_new),label:Text(simple?'Show all dashboard tools':'Simplify dashboard')),
    ],id:'today');
  }
  Future<void> reorderCabinet()async{
    final next=await showModalBottomSheet<List<Medication>>(context:context,isScrollControlled:true,useSafeArea:true,builder:(_)=>MedicineOrder(items:meds));
    if(next!=null&&mounted)await save(next,{...taken},confirmation:'Card order saved');
  }
  Future<void> openMedicine(Medication med)async{
    final action=await Navigator.of(context).push<bool>(MaterialPageRoute(builder:(_)=>MedicineDetail(med:med,editable:!saving&&!storageError,onReference:(){Navigator.of(context).push(MaterialPageRoute(builder:(_)=>Scaffold(appBar:AppBar(title:const Text('Find medicine reference')),body:GlassBackdrop(child:SafeArea(child:ListView(padding:const EdgeInsets.all(14),children:[KnowledgeSearch(initialQuery:med.ingredient.isEmpty?med.name:med.ingredient)]))))));})));
    if(action==true&&mounted&&!saving&&!storageError)await edit(med);
  }
  Future<void> removeMedicine(Medication m)async{
    final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Remove schedule?'),content:const Text('This removes the schedule from the app, not your prescribed treatment.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),TextButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Remove'))]));
    if(yes==true&&mounted)await save(meds.where((x)=>x.id!=m.id).toList(),{...taken});
  }
  Widget cabinet(){
    final today=DateTime.now();
    bool ended(Medication m)=>m.endDate.isNotEmpty&&m.endDate.compareTo(dateKey(today))<0;
    bool upcoming(Medication m)=>m.startDate.isNotEmpty&&m.startDate.compareTo(dateKey(today))>0;
    final rows=meds.where((m)=>'${m.name} ${m.ingredient} ${m.strength}'.toLowerCase().contains(cabinetQuery)).where((m)=>cabinetFilter=='all'||cabinetFilter=='active'&&m.activeOn(today)||cabinetFilter=='ended'&&ended(m)||cabinetFilter=='upcoming'&&upcoming(m)).toList();
    if(cabinetSort=='name')rows.sort((a,b)=>a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    if(cabinetSort=='time')rows.sort((a,b)=>(a.hour*60+a.minute).compareTo(b.hour*60+b.minute));
    return page([
      const WorkspaceTitle(title:'My medicines',subtitle:'Your recorded schedules and medicine details.',icon:Icons.medication_outlined),
      GlassPanel(padding:const EdgeInsets.all(15),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
       Text('${meds.length} schedule entries',style:Theme.of(context).textTheme.titleLarge),
       const SizedBox(height:6),Text('${meds.where((m)=>m.activeOn(today)).length} active · ${meds.where(upcoming).length} upcoming · ${meds.where(ended).length} ended'),
       const SizedBox(height:12),
       TextField(controller:cabinetSearch,onChanged:(value)=>setState(()=>cabinetQuery=value.trim().toLowerCase()),decoration:InputDecoration(prefixIcon:const Icon(Icons.search),hintText:'Search your medicines',suffixIcon:ClearAction(controller:cabinetSearch,onClear:(){cabinetSearch.clear();setState(()=>cabinetQuery='');}))),
       const SizedBox(height:9),Wrap(spacing:6,runSpacing:5,children:[for(final e in [('all','All'),('active','Active'),('upcoming','Upcoming'),('ended','Ended')])ChoiceChip(label:Text(e.$2),selected:cabinetFilter==e.$1,onSelected:(value){if(value)setState(()=>cabinetFilter=e.$1);})]),
       const SizedBox(height:8),FilledButton.icon(onPressed:saving||storageError?null:add,icon:const Icon(Icons.add),label:const Text('Add schedule'))
      ])),
      if(meds.isEmpty)const EmptyPanel(icon:Icons.medication_outlined,title:'Your cabinet is empty',subtitle:'Use sample records to explore the organizer.'),
      if(meds.isNotEmpty&&rows.isEmpty)const GlassPanel(padding:EdgeInsets.all(16),child:Text('No schedules match your search and filter.')),
      if(rows.isNotEmpty)Wrap(alignment:WrapAlignment.spaceBetween,crossAxisAlignment:WrapCrossAlignment.center,spacing:8,children:[Text('${rows.length} matching entries',style:Theme.of(context).textTheme.labelLarge),DropdownButton<String>(value:cabinetSort,items:const [DropdownMenuItem(value:'custom',child:Text('Custom order')),DropdownMenuItem(value:'name',child:Text('Name A–Z')),DropdownMenuItem(value:'time',child:Text('Schedule time'))],onChanged:(value){if(value!=null)setState(()=>cabinetSort=value);})]),
      for(final med in rows)CabinetEntry(key:ValueKey(med.id),med:med,today:today,open:()=>openMedicine(med),remove:saving||storageError?null:()=>removeMedicine(med)),
      WorkspaceGroup(title:'Manage medicines',description:'Package information and supply notes.',children:[
        WorkspaceLink(icon:Icons.qr_code_scanner,title:'Package scanner',subtitle:'Read printed text or barcodes',onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const ScanPage()))),
        WorkspaceLink(icon:Icons.inventory_2_outlined,title:'Medicine inventory',subtitle:'Manage supply and refill notes',onTap:()=>openTool('Inventory',InventoryPage(prefs:widget.prefs))),
        if(meds.length>1)WorkspaceLink(icon:Icons.swap_vert_rounded,title:'Reorder cards',subtitle:'Change custom display order, not scheduled times',onTap:saving||storageError?()=>careToast(context,'Records are unavailable.'):()async{await reorderCabinet();if(mounted)setState(()=>cabinetSort='custom');})
      ])
    ],id:'cabinet');
  }
  Widget safety(){final active=meds.where((m)=>m.activeOn(selected)).toList();final matches=ingredientOverlaps(active.map((m)=>m.ingredient).toList());return page([const SectionHero(eyebrow:'SAFETY CENTER',title:'Medication safety',subtitle:'Review selected interactions and repeated ingredients.',icon:Icons.shield_outlined),DateStrip(selected:selected,onChange:selectDay),ToolTile(icon:Icons.compare_arrows_rounded,title:'Compare ingredient names',subtitle:'Selected label alerts and repeated ingredients',onTap:()=>openTool('Compare medicines',const GuestCompare())),panel(const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.info_outline,size:30),SizedBox(height:10),Text('Interaction coverage is limited',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),Text('Selected label-based alerts and recognized ingredient-name overlaps are available. This is not a complete interaction checker. Consult a pharmacist before changing treatment.')])),SafetyRulePanel(ingredients:meds.where((m)=>m.activeOn(selected)).map((m)=>m.ingredient).toList()),...matches.map((pair)=>panel(ListTile(leading:const Icon(Icons.warning_amber_rounded),title:const Text('Repeated ingredient across entries'),subtitle:Text('${active[pair.first].name} + ${active[pair.second].name}: ${pair.shared.join(', ')}. This may be one medicine scheduled at different times. Ask a pharmacist to review; do not change treatment yourself.')))),if(matches.isEmpty)panel(const Text('No recognized repeated ingredient names found. Compatibility is not established.'))],id:'safety');}
  Widget library()=>page([const WorkspaceTitle(title:'Medicine library',subtitle:'Official references and local verification.',icon:Icons.menu_book_outlined),const KnowledgeSearch(),ToolTile(icon:Icons.pin_outlined,title:'Find by product identifier',subtitle:'US NDC code or DailyMed label ID',onTap:()=>openTool('Product lookup',const ProductLookup())),for(final ref in [('DailyMed','https://dailymed.nlm.nih.gov/'),('MedlinePlus','https://medlineplus.gov/druginformation.html'),('Philippine FDA','https://verification.fda.gov.ph/')])panel(ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.menu_book_outlined),title:Text(ref.$1),trailing:const Icon(Icons.open_in_new),onTap:()async{try{if(!await launchUrl(Uri.parse(ref.$2),mode:LaunchMode.externalApplication))throw StateError('Link unavailable');}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not open reference.')));}}))],id:'library');
  void openTool(String title,Widget child)=>Navigator.of(context).push(PageRouteBuilder(pageBuilder:(context,a,b)=>Scaffold(appBar:AppBar(title:CareText(title)),body:GlassBackdrop(child:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[child])))),transitionDuration:MotionCore.duration(context,330),reverseTransitionDuration:MotionCore.duration(context,240),transitionsBuilder:(context,a,b,w)=>SlideTransition(position:Tween(begin:const Offset(.07,0),end:Offset.zero).animate(CurvedAnimation(parent:a,curve:Curves.easeOutCubic)),child:w)));
  Future<void> openTransfer()async{
    bool off=false;
    try{off=await ReminderBridge.channel.invokeMethod<bool>('remindersEnabled')==false;}catch(_){}
    if(!mounted)return;
    final empty=off&&!storageError&&!saving&&meds.isEmpty&&taken.isEmpty;
    final result=await Navigator.of(context).push<TransferRecords>(MaterialPageRoute(builder:(_)=>TransferPage(records:TransferRecords([...meds],{...taken}),canRestore:empty)));
    if(result==null||!mounted||storageError||saving||meds.isNotEmpty||taken.isNotEmpty)return;
    try{if(await ReminderBridge.channel.invokeMethod<bool>('remindersEnabled')!=false)return;}catch(_){return;}
    if(mounted)await save(result.meds,result.taken,confirmation:'Sample records restored');
  }
  void openCalendar()=>openTool('Schedule calendar',ScheduleCalendar(meds:meds,taken:taken,initial:selected));
  List<AppDestination> destinations()=>[
      AppDestination('Today','Daily medication schedule','home dose log',Icons.home_outlined,()=>setState(()=>tab=0)),
      AppDestination('My medicines','Manage schedules','cabinet medication',Icons.medication_outlined,()=>setState(()=>tab=1)),
      AppDestination('Medicine index','Search official medicine labels','library generic brand',Icons.menu_book_outlined,()=>setState(()=>tab=3)),
      AppDestination('Product lookup','Find a US NDC or DailyMed label ID','product code identifier packaging',Icons.pin_outlined,()=>openTool('Product lookup',const ProductLookup())),
      AppDestination('Medication safety','Review selected ingredient warnings','interactions compare',Icons.shield_outlined,()=>setState(()=>tab=2)),
      AppDestination('Schedule calendar','Browse a month of schedules','dates day week',Icons.calendar_month_outlined,openCalendar),
      AppDestination('Family profiles','Separate sample records','caregiver',Icons.groups_outlined,openFamily),
      AppDestination('Health records','Vitals, lab results and visits','journal symptoms allergy',Icons.monitor_heart_outlined,openHealth),
      AppDestination('Package scanner','Barcode and printed text','ocr camera photo',Icons.qr_code_scanner,()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const ScanPage()))),
      AppDestination('Encrypted transfer','Export sample schedules and logs','backup restore migrate',Icons.lock_outline,openTransfer),
      AppDestination('Document vault','Local sample file storage','pdf photo document',Icons.folder_outlined,()=>openTool('Document vault',const DocumentVaultPage())),
      AppDestination('Inventory','Manage stock notes','supply refill expiry',Icons.inventory_2_outlined,()=>openTool('Inventory',InventoryPage(prefs:widget.prefs))),
      AppDestination('Reminders','Notification settings','alarm permission',Icons.notifications_outlined,()=>openTool('Reminders',TimeDiagnostics(meds:meds))),
      AppDestination('Motion performance','Measure a rendering sample','fps speed benchmark',Icons.speed,()=>openTool('Motion performance',const PerformanceCheck())),
      AppDestination('MotionCore lab','44 interactive motion previews','animation effects',Icons.auto_awesome_outlined,()=>openTool('MotionCore',const MotionGallery())),
      AppDestination('Appearance studio','Personalize color, glass and motion','theme palette design startup',Icons.palette_outlined,()=>openTool('Appearance studio',const AppearanceStudio())),
      AppDestination('Settings','Appearance and accessibility','dark language motion',Icons.settings_outlined,()=>setState(()=>tab=4))
    ];
  void updatePins(List<String> next){setState(()=>pinnedTools=next);widget.prefs.setStringList('pinned_tools_v1',next);}
  Future<void> openCommands()async{
    final item=await showModalBottomSheet<AppDestination>(context:context,isScrollControlled:true,useSafeArea:true,builder:(_)=>CommandCenter(destinations:destinations(),pinned:pinnedTools,onPins:updatePins));
    if(item!=null&&mounted)item.action();
  }
  void openHealth()=>openTool('Health records',HealthWorkspace(prefs:widget.prefs));
  void openFamily()=>openTool('Family',FamilyPage(prefs:widget.prefs,editSchedules:(context,m)=>showModalBottomSheet<List<Medication>>(context:context,isScrollControlled:true,useSafeArea:true,builder:(_)=>AddMedicine(existing:m))));
  Widget settings()=>page([
    const WorkspaceTitle(title:'Your space',subtitle:'Tools, preferences and private sample records.',icon:Icons.tune_rounded),
    WorkspaceGroup(title:'Care tools',description:'Everything for your daily routine.',children:[
     WorkspaceLink(icon:Icons.monitor_heart_outlined,title:'Health records',subtitle:'Vitals, labs, visits and more',onTap:openHealth),
     WorkspaceLink(icon:Icons.groups_outlined,title:'Family profiles',subtitle:'Manage separate schedules',onTap:openFamily),
     WorkspaceLink(icon:Icons.notifications_active_outlined,title:'Reminders',subtitle:'Test and manage notifications',onTap:()=>openTool('Reminders',TimeDiagnostics(meds:meds))),
     WorkspaceLink(icon:Icons.receipt_long_outlined,title:'Consultation summary',subtitle:'Review and copy your sample medication list',onTap:()=>openTool('Consultation summary',ConsultationSummary(meds:meds))),
     WorkspaceLink(icon:Icons.edit_note_rounded,title:'Health journal',subtitle:'Private sample notes and symptoms',onTap:()=>openTool('Health journal',LocalTools(prefs:widget.prefs,kind:'journal',meds:meds))),
     WorkspaceLink(icon:Icons.contact_emergency_outlined,title:'Emergency information',subtitle:'Manage a sample emergency note',onTap:()=>openTool('Emergency information',LocalTools(prefs:widget.prefs,kind:'emergency',meds:meds))),
     WorkspaceLink(icon:Icons.family_restroom,title:'Caregiver contacts',subtitle:'Local contact notes, no sharing',onTap:()=>openTool('Caregiver contacts',LocalTools(prefs:widget.prefs,kind:'caregiver',meds:meds))),
    ]),
    WorkspaceGroup(title:'Privacy and storage',description:'Manage local files and credentials.',children:[
     const DeviceLockSetting(),
     WorkspaceLink(icon:Icons.lock_outline,title:'Encrypted transfer',subtitle:'Move personal sample schedules and logs',onTap:openTransfer),
     WorkspaceLink(icon:Icons.folder_outlined,title:'Document vault',subtitle:'Import and preview sample files',onTap:()=>openTool('Document vault',const DocumentVaultPage())),
    ]),
    WorkspaceGroup(title:'Appearance',description:'Customize the experience, not the medical records.',children:[
     WorkspaceLink(icon:Icons.palette_outlined,title:'Appearance studio',subtitle:'Color, glass, motion and startup',onTap:()=>openTool('Appearance studio',const AppearanceStudio())),
     SwitchListTile(title:const CareText('Dark mode'),value:widget.dark,onChanged:(v)=>widget.onSetting('dark',v)),
     SwitchListTile(title:const CareText('Larger text'),value:widget.large,onChanged:(v)=>widget.onSetting('large',v)),
     SwitchListTile(title:const CareText('Reduce motion'),value:widget.reduce,onChanged:(v)=>widget.onSetting('reduce',v)),
     SwitchListTile(title:const CareText('Faster transitions'),subtitle:const Text('Use shorter animations.'),value:widget.prefs.getBool('softMotion')??false,onChanged:(v)=>widget.onSetting('softMotion',v)),
     SwitchListTile(title:const CareText('Filipino interface'),subtitle:const Text('Common navigation and controls. Official text stays in its source language.'),value:CareLanguage.enabled(context),onChanged:(v)=>widget.onSetting('filipino',v)),
    ]),
    WorkspaceGroup(title:'Help and development',description:'Learn the tools and test the interface.',children:[
     WorkspaceLink(icon:Icons.school_outlined,title:'Help and tutorials',subtitle:'Learn how the tools work',onTap:()=>openTool('Getting started',const Column(children:[GuideWelcome(),SizedBox(height:14),GuidePanel()]))),
     WorkspaceLink(icon:Icons.speed,title:'Motion performance',subtitle:'Measure rendering on this device',onTap:()=>openTool('Motion performance',const PerformanceCheck())),
     WorkspaceLink(icon:Icons.auto_awesome_outlined,title:'MotionCore lab',subtitle:'Explore interactive motion previews',onTap:()=>openTool('MotionCore',const MotionGallery())),
    ]),
    panel(const Text('Nainom 2.1 · Atlas\nUse sample records. Privacy and reminder reliability are not independently verified. Interaction checks cover selected pairs only.'))
  ],id:'settings');
  @override Widget build(BuildContext context){visitedTabs.add(tab);final c=Theme.of(context).colorScheme;return Scaffold(appBar:AppBar(toolbarHeight:60,backgroundColor:c.surface,foregroundColor:c.primary,shape:Border(bottom:BorderSide(color:c.outlineVariant)),title:const BrandHeader(),actions:[IconButton(tooltip:'Find tools',onPressed:openCommands,icon:const Icon(Icons.search_rounded)),IconButton(tooltip:'Family profiles',onPressed:openFamily,icon:const Icon(Icons.groups_outlined)),IconButton(tooltip:'Settings',onPressed:()=>setState(()=>tab=4),icon:const Icon(Icons.settings_outlined))]),extendBody:false,body:GlassBackdrop(child:Column(children:[if(storageError)const MaterialBanner(content:Text('Storage error. Records may be incomplete; changes are disabled.'),actions:[SizedBox.shrink()]),Expanded(child:IndexedStack(index:tab,children:[for(var index=0;index<5;index++)TickerMode(enabled:tab==index,child:visitedTabs.contains(index)?ActivePageMotion(active:tab==index,child:[today,cabinet,safety,library,settings][index]()):const SizedBox.shrink())]))])),bottomNavigationBar:CareNav(selected:tab,onChange:(i)=>setState(()=>tab=i),onAdd:saving||storageError?null:add,keepAddSlot:true));}
}

class AddMedicine extends StatefulWidget {
  final Medication? existing;
  const AddMedicine({super.key,this.existing});
  @override State<AddMedicine> createState()=>_AddMedicineState();
}
class _AddMedicineState extends State<AddMedicine>{
  final name=TextEditingController(),ingredient=TextEditingController(),instructions=TextEditingController(),strength=TextEditingController(),formName=TextEditingController(),reason=TextEditingController(),doseText=TextEditingController(),mealNote=TextEditingController();
  String artForm='Capsule';
  DateTime start=DateTime.now(); DateTime? end;
  final form=GlobalKey<FormState>();int artColor=0,artAccent=10,intervalDays=0;
  List<TimeOfDay> times=[const TimeOfDay(hour:8,minute:0)];
  final days={1,2,3,4,5,6,7};
  @override void initState(){super.initState();final m=widget.existing;if(m==null)return;name.text=m.name;ingredient.text=m.ingredient;instructions.text=m.instruction;strength.text=m.strength;formName.text=m.form;artForm=m.displayForm;reason.text=m.reason;doseText.text=m.doseText;mealNote.text=m.mealNote;artColor=m.artColor;artAccent=m.artAccent;intervalDays=m.intervalDays;start=DateTime.tryParse(m.startDate)??DateTime.now();end=DateTime.tryParse(m.endDate);times=[TimeOfDay(hour:m.hour,minute:m.minute)];days..clear()..addAll(m.weekdays);}
  @override void dispose(){scroll.dispose();name.dispose();ingredient.dispose();instructions.dispose();strength.dispose();formName.dispose();reason.dispose();doseText.dispose();mealNote.dispose();super.dispose();}
  int step=0;
  final ScrollController scroll=ScrollController();
  String? issue;
  void move(int value){
   FocusScope.of(context).unfocus();
   setState((){step=value;issue=null;});
   if(scroll.hasClients)scroll.jumpTo(0);
   navigationHaptic(context);
  }
  String? problem(){
   if(name.text.trim().isEmpty)return 'Enter the medicine name.';
   if(intervalDays==0&&days.isEmpty)return 'Select at least one day of the week.';
   if(times.map((t)=>t.hour*60+t.minute).toSet().length!=times.length)return 'Remove duplicate schedule times.';
   if(end!=null&&dateKey(end!).compareTo(dateKey(start))<0)return 'The end date cannot precede the start date.';
   return null;
  }
  void next(){
   if(step==0&&!form.currentState!.validate())return;
   if(step==1&&problem()!=null){setState(()=>issue=problem());return;}
   if(step<2){move(step+1);return;}
   final error=problem();
   if(error!=null){setState(()=>issue=error);return;}
   final base=DateTime.now().microsecondsSinceEpoch.toString();
   Navigator.pop(context,[for(final t in times)Medication(id:widget.existing?.id??'$base-${t.hour*60+t.minute}',name:name.text.trim(),ingredient:ingredient.text.trim(),instruction:instructions.text.trim(),hour:t.hour,minute:t.minute,weekdays:days.toList()..sort(),strength:strength.text.trim(),form:formName.text.trim(),startDate:dateKey(start),endDate:end==null?'':dateKey(end!),artColor:artColor,artAccent:artAccent,artForm:artForm,reason:reason.text.trim(),doseText:doseText.text.trim(),mealNote:mealNote.text.trim(),intervalDays:intervalDays)]);
  }
  Widget section(String title,String subtitle)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:4),Text(subtitle,style:Theme.of(context).textTheme.bodySmall)]);
  Widget details()=>Form(key:form,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   section('Medicine details','Copy the names and instructions from the fictional sample package.'),
   const SizedBox(height:12),
   TextFormField(controller:name,maxLength:300,decoration:const InputDecoration(labelText:'Medicine name',prefixIcon:Icon(Icons.medication_outlined),counterText:''),validator:(v)=>v==null||v.trim().isEmpty?'Enter a name':null),
   const SizedBox(height:10),TextFormField(controller:ingredient,decoration:const InputDecoration(labelText:'Ingredient names (optional)',helperText:'Separate multiple ingredients with +',helperMaxLines:2)),
   const SizedBox(height:10),TextFormField(controller:strength,decoration:const InputDecoration(labelText:'Strength as printed (optional)')),
   const SizedBox(height:10),TextFormField(controller:formName,decoration:const InputDecoration(labelText:'Form / route as printed (optional)')),
   const SizedBox(height:10),ExpansionTile(tilePadding:EdgeInsets.zero,title:const Text('Additional instructions'),subtitle:const Text('Optional recorded information'),children:[
    TextFormField(controller:doseText,maxLength:80,decoration:const InputDecoration(labelText:'Dose amount as prescribed')),
    TextFormField(controller:mealNote,maxLength:100,decoration:const InputDecoration(labelText:'Food instructions as prescribed')),
    TextFormField(controller:reason,maxLength:80,decoration:const InputDecoration(labelText:'Reason as recorded')),
    TextFormField(controller:instructions,maxLines:3,decoration:const InputDecoration(labelText:'Other recorded instructions'))
   ]),
  ]));
  Widget timing()=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   section('Schedule and recurrence','Record the intended schedule only; the app does not recommend a frequency.'),
   const SizedBox(height:10),
   GlassPanel(padding:const EdgeInsets.symmetric(horizontal:12,vertical:4),child:Column(children:[
    ListTile(contentPadding:EdgeInsets.zero,title:const CareText('Schedule start'),subtitle:Text(dateKey(start)),trailing:const Icon(Icons.calendar_today),onTap:()async{final d=await showDatePicker(context:context,initialDate:start,firstDate:DateTime(1900),lastDate:DateTime(2200));if(d!=null&&mounted)setState((){start=d;if(end!=null&&dateKey(end!).compareTo(dateKey(start))<0)end=null;});}),
    const Divider(height:1),
    ListTile(contentPadding:EdgeInsets.zero,title:const CareText('Schedule end (optional)'),subtitle:Text(end==null?'No end date entered':dateKey(end!)),trailing:end==null?const Icon(Icons.event):IconButton(tooltip:'Clear end date',icon:const Icon(Icons.close),onPressed:()=>setState(()=>end=null)),onTap:()async{final d=await showDatePicker(context:context,initialDate:end??start,firstDate:DateTime(start.year,start.month,start.day),lastDate:DateTime(2200));if(d!=null&&mounted)setState(()=>end=d);}),
   ])),
   const SizedBox(height:14),Text('Scheduled times',style:Theme.of(context).textTheme.titleMedium),
   const Text('Each time becomes a separate schedule entry. Editing may change how past records are displayed.'),
   for(var i=0;i<times.length;i++)ListTile(contentPadding:EdgeInsets.zero,title:Text(times[i].format(context)),leading:const Icon(Icons.schedule),trailing:times.length>1?IconButton(tooltip:'Remove time',onPressed:()=>setState(()=>times.removeAt(i)),icon:const Icon(Icons.remove_circle_outline)):const Icon(Icons.edit_outlined),onTap:()async{final t=await showModalBottomSheet<TimeOfDay>(context:context,isScrollControlled:true,useSafeArea:true,builder:(_)=>ScheduleTimePicker(initial:times[i]));if(t!=null&&mounted)setState(()=>times[i]=t);}),
   if(widget.existing==null)OutlinedButton.icon(onPressed:times.length>=8?null:()=>setState(()=>times.add(const TimeOfDay(hour:12,minute:0))),icon:const Icon(Icons.add),label:const CareText('Add time')),
   const SizedBox(height:8),ScheduleRepeat(intervalDays:intervalDays,days:days,onInterval:(v)=>setState(()=>intervalDays=v),onDay:(d,v)=>setState(()=>v?days.add(d):days.remove(d))),
  ]);
  Widget review()=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   section('Review your schedule','Check every recorded field before saving.'),
   const SizedBox(height:10),
   GlassPanel(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[MedicineArt(form:artForm,color:artColor,accent:artAccent,size:64),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(name.text.trim(),style:Theme.of(context).textTheme.titleLarge),Text([ingredient.text,strength.text,formName.text].where((s)=>s.trim().isNotEmpty).join(' · '))]))]),
    const Divider(height:20),
    Text('From ${dateKey(start)}${end==null?'':' to ${dateKey(end!)}'}'),
    Text(intervalDays>0?'Every $intervalDays days':days.length==7?'Every day':(days.toList()..sort()).map((d)=>const ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'][d-1]).join(', ')),
    Wrap(spacing:6,runSpacing:4,children:[for(final t in times)Chip(label:Text(t.format(context)),avatar:const Icon(Icons.schedule,size:16))]),
    for(final entry in {'Dose amount':doseText.text,'Food instructions':mealNote.text,'Reason':reason.text,'Other instructions':instructions.text}.entries)if(entry.value.trim().isNotEmpty)...[const Divider(height:14),Text(entry.key,style:Theme.of(context).textTheme.labelLarge),Text(entry.value)],
   ])),
   const SizedBox(height:10),ExpansionTile(tilePadding:EdgeInsets.zero,title:const Text('Customize appearance'),subtitle:const Text('Illustration only, not medicine identification'),children:[
    Center(child:AnimatedSwitcher(duration:MotionCore.duration(context,240),child:MedicineArt(key:ValueKey('$artForm-$artColor-$artAccent'),form:artForm,color:artColor,accent:artAccent,size:100))),
    const SizedBox(height:8),
    Wrap(spacing:6,runSpacing:6,children:[for(final kind in medicineForms)ChoiceChip(label:Text(kind),avatar:MedicineArt(form:kind,size:26),selected:artForm==kind,onSelected:(v){if(v)setState(()=>artForm=kind);})]),
    const SizedBox(height:8),Wrap(spacing:5,runSpacing:5,children:[for(var i=0;i<artColors.length;i++)Semantics(label:'Appearance color ${i+1}',selected:i==artAccent,button:true,child:InkWell(onTap:()=>setState(()=>artAccent=i),child:SizedBox(width:44,height:44,child:Center(child:Container(width:31,height:31,decoration:BoxDecoration(color:artColors[i],shape:BoxShape.circle,border:Border.all(color:i==artAccent?Theme.of(context).colorScheme.primary:Theme.of(context).colorScheme.outline,width:i==artAccent?3:1)),child:i==artAccent?const Icon(Icons.check,size:17,color:Colors.black):null)))))]),
   ]),
   const Text('This records sample information only. It does not confirm that a dose or schedule is appropriate.'),
  ]);
  @override Widget build(BuildContext context){
   final c=Theme.of(context).colorScheme;
   return SafeArea(top:false,child:Padding(padding:EdgeInsets.only(bottom:MediaQuery.viewInsetsOf(context).bottom),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Padding(padding:const EdgeInsets.fromLTRB(18,4,18,10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Text(widget.existing==null?'Add medicine':'Edit schedule',style:Theme.of(context).textTheme.headlineSmall),
     const SizedBox(height:9),Row(children:[for(var i=0;i<3;i++)Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:2),child:AnimatedContainer(duration:MotionCore.duration(context,180),height:5,decoration:BoxDecoration(color:i<=step?c.primary:c.outlineVariant,borderRadius:BorderRadius.circular(4)))))]),
     const SizedBox(height:7),Text('Step ${step+1} of 3 · ${const ['Details','Timing','Review'][step]}',style:Theme.of(context).textTheme.labelLarge)
    ])),
    Flexible(child:SingleChildScrollView(controller:scroll,padding:const EdgeInsets.fromLTRB(18,4,18,16),keyboardDismissBehavior:ScrollViewKeyboardDismissBehavior.onDrag,child:[details,timing,review][step]())),
    if(issue!=null)Padding(padding:const EdgeInsets.symmetric(horizontal:18,vertical:4),child:Text(issue!,style:TextStyle(color:c.error))),
    Padding(padding:const EdgeInsets.fromLTRB(18,8,18,14),child:Row(children:[
     if(step>0)...[OutlinedButton(onPressed:()=>move(step-1),child:const Text('Back')),const SizedBox(width:8)],
     Expanded(child:FilledButton(onPressed:next,child:Text(step==2?'Save schedule':'Continue')))
    ])),
   ])));
  }
}
