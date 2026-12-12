import 'dart:convert';
import 'package:flutter/material.dart';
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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(Nainom(prefs:await SharedPreferences.getInstance()));
}

class Nainom extends StatefulWidget {
  final SharedPreferences prefs;
  const Nainom({super.key, required this.prefs});
  @override State<Nainom> createState()=>_NainomState();
}
class _NainomState extends State<Nainom> {
  bool dark=false,large=false,reduce=false;
  @override void initState(){super.initState();dark=widget.prefs.getBool('dark')??false;large=widget.prefs.getBool('large')??false;reduce=widget.prefs.getBool('reduce')??false;}
  ThemeData theme(Brightness b)=>Azure.theme(b);
  @override Widget build(BuildContext context)=>MaterialApp(title:'Nainom',debugShowCheckedModeBanner:false,theme:theme(Brightness.light),darkTheme:theme(Brightness.dark),themeMode:dark?ThemeMode.dark:ThemeMode.light,builder:(context,child){final m=MediaQuery.of(context);return MediaQuery(data:m.copyWith(textScaler:large?TextScaler.linear(m.textScaler.scale(1)*1.15):m.textScaler,disableAnimations:reduce||m.disableAnimations),child:child!);},home:BrandSplash(child:Home(prefs:widget.prefs,dark:dark,large:large,reduce:reduce,onSetting:(key,value)async{await widget.prefs.setBool(key,value);if(!mounted)return;setState((){if(key=='dark')dark=value;if(key=='large')large=value;if(key=='reduce')reduce=value;});})));
}

class Home extends StatefulWidget {
  final SharedPreferences prefs;
  final bool dark,large,reduce;
  final void Function(String,bool) onSetting;
  const Home({super.key,required this.prefs,required this.dark,required this.large,required this.reduce,required this.onSetting});
  @override State<Home> createState()=>_HomeState();
}
class _HomeState extends State<Home> with WidgetsBindingObserver {
  int tab=0;
  DateTime selected=DateTime.now();
  List<Medication> meds=[];
  Set<String> taken={};
  bool storageError=false, saving=false;
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);try{meds=(jsonDecode(widget.prefs.getString('meds')??'[]') as List).map((e)=>Medication.fromJson(Map<String,dynamic>.from(e as Map))).toList();taken=(widget.prefs.getStringList('taken')??[]).toSet();}catch(_){storageError=true;}}
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);super.dispose();}
  @override void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.resumed && mounted)setState(()=>selected=DateTime.now());}
  Future<void> save(List<Medication> next,Set<String> records) async{
    if(storageError||saving)return;
    setState(()=>saving=true);
    try {
      final ok=await widget.prefs.setString('meds',jsonEncode(next.map((m)=>m.toJson()).toList()));
      final ok2=await widget.prefs.setStringList('taken',records.toList());
      if(!ok||!ok2)throw StateError('Storage write failed');
      if(mounted)setState((){meds=next;taken=records;});
      if(!await ReminderBridge.syncIfEnabled(next) && mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Reminder sync failed. Review TimeCore settings.')));
    }catch(_){if(mounted){setState(()=>storageError=true);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not save records. Do not rely on this log.')));}}
    finally{if(mounted)setState(()=>saving=false);}
  }
  Widget panel(Widget child)=>Card(child:Padding(padding:const EdgeInsets.all(18),child:child));
  Widget heading(String t,String s)=>Padding(padding:const EdgeInsets.only(bottom:16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t,style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w800)),const SizedBox(height:5),Text(s,style:Theme.of(context).textTheme.bodyMedium)]));
  Widget page(List<Widget> children,{required String id})=>ListView(key:PageStorageKey(id),primary:false,padding:const EdgeInsets.fromLTRB(18,12,18,110),children:children.expand((w)=>[w,const SizedBox(height:14)]).toList());
  Future<void> add() async{
    final med=await showModalBottomSheet<Medication>(context:context,isScrollControlled:true,useSafeArea:true,builder:(_)=>const AddMedicine());
    if(med!=null&&mounted)await save([...meds,med],{...taken});
  }
  Future<void> toggle(Medication m) async{
    final k=m.doseKey(selected);
    final undo=taken.contains(k);
    if(!undo && selected.isAfter(DateTime(DateTime.now().year,DateTime.now().month,DateTime.now().day,23,59,59))){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Cannot record a future day as taken.')));return;}
    final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text(undo?'Undo this record?':'Record a dose?'),content:Text(undo?'This removes the logged confirmation. It does not mean you should take another dose.':'Only confirm a dose you have already taken. This is a record, not advice to take medicine.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:Text(undo?'Undo':'Record'))]));
    if(yes==true&&mounted){final next={...taken};if(undo){next.remove(k);}else{next.add(k);}await save([...meds],next);}
  }
  Widget today(){
    final list=meds.where((m)=>m.dueOn(selected)).toList()..sort((a,b)=>(a.hour*60+a.minute).compareTo(b.hour*60+b.minute));
    final done=list.where((m)=>taken.contains(m.doseKey(selected))).length;
    final progress=list.isEmpty?0.0:done/list.length;
    return page([heading('Nainom mo na ba?','Your health, one day at a time.'),
      Container(decoration:BoxDecoration(borderRadius:BorderRadius.circular(26),gradient:const LinearGradient(colors:[Azure.deep,Azure.blue,Color(0xff149ed7)],begin:Alignment.topLeft,end:Alignment.bottomRight)),padding:const EdgeInsets.all(20),child:Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('DAILY RECORD',style:TextStyle(color:Color(0xffdbeafe),letterSpacing:1.5)),AnimatedSwitcher(duration:MotionCore.duration(context),child:Text('$done of ${list.length}',key:ValueKey('$done/${list.length}'),style:const TextStyle(color:Colors.white,fontSize:32,fontWeight:FontWeight.w800))),const Text('Scheduled doses logged',style:TextStyle(color:Colors.white))])),SizedBox(width:76,height:76,child:TweenAnimationBuilder<double>(tween:Tween(end:progress),duration:MotionCore.duration(context,450),builder:(_,v,__)=>Stack(alignment:Alignment.center,children:[SizedBox.expand(child:CircularProgressIndicator(value:v,strokeWidth:7,backgroundColor:Colors.white24,color:const Color(0xff93c5fd))),Text('${(v*100).round()}%',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold))]))) ])),
      DateStrip(selected:selected,onChange:(d)=>setState(()=>selected=d)),
      ToolTile(icon:Icons.shield_outlined,title:'Safety center',subtitle:'Review your recorded medicines',onTap:()=>setState(()=>tab=2)),
      const Text('Medication schedule',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
      if(list.isEmpty)EmptyPanel(icon:Icons.event_available_rounded,title:'Your day is clear',subtitle:'No medication schedule for this date. Add a test medicine to get started.',action:'Add medicine',onAction:saving||storageError?null:add),
      ...list.map((m){final isTaken=taken.contains(m.doseKey(selected));return panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.medication_outlined),title:Text(m.name),subtitle:Text('${TimeOfDay(hour:m.hour,minute:m.minute).format(context)} • ${m.instruction}'),trailing:AnimatedSwitcher(duration:MotionCore.duration(context),child:Icon(isTaken?Icons.check_circle:Icons.schedule,key:ValueKey(isTaken)))),OutlinedButton.icon(onPressed:saving||storageError?null:()=>toggle(m),icon:Icon(isTaken?Icons.undo:Icons.check),label:Text(isTaken?'Undo record':'Record dose taken'))]));}),
      ToolTile(icon:Icons.insights_rounded,title:'Your weekly overview',subtitle:'See logged doses and schedules',onTap:()=>openTool('Insights',WeekInsights(meds:meds,taken:taken,today:DateTime.now()))),],id:'today');
  }
  Widget cabinet()=>page([const SectionHero(eyebrow:'MEDICINE CABINET',title:'Care, organized.',subtitle:'Keep your recorded medicines, dates and instructions together.',icon:Icons.medication_outlined),ToolTile(icon:Icons.inventory_2_outlined,title:'Medicine inventory',subtitle:'Manage supply and refill notes',onTap:()=>openTool('Inventory',LocalTools(prefs:widget.prefs,kind:'inventory',meds:meds))),if(meds.isEmpty)EmptyPanel(icon:Icons.medication_outlined,title:'Your cabinet is empty',subtitle:'Create a fictional medication profile to begin.',action:'Add medicine',onAction:saving||storageError?null:add), ...meds.map((m)=>panel(ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.medication),title:Text(m.name),subtitle:Text([m.ingredient.isEmpty?'Ingredient not entered':m.ingredient,m.strength,m.form,m.instruction,if(m.startDate.isNotEmpty)'Starts ${m.startDate}',if(m.endDate.isNotEmpty)'Ends ${m.endDate}'].where((v)=>v.isNotEmpty).join(' • ')),isThreeLine:true,trailing:IconButton(tooltip:'Remove medication',icon:const Icon(Icons.delete_outline),onPressed:saving||storageError?null:()async{final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Remove schedule?'),content:const Text('This removes the schedule from the app, not your prescribed treatment.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),TextButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Remove'))]));if(yes==true&&mounted)await save(meds.where((x)=>x.id!=m.id).toList(),{...taken});}))))],id:'cabinet');
  Widget safety(){final matches=matchingIngredients(meds.where((m)=>m.activeOn(DateTime.now())).toList());return page([const SectionHero(eyebrow:'SAFETY CENTER',title:'Know before you act.',subtitle:'Review recorded ingredients and bring questions to your pharmacist.',icon:Icons.shield_outlined),ToolTile(icon:Icons.compare_arrows_rounded,title:'Compare medicines',subtitle:'Check entered ingredient text',onTap:()=>openTool('Compare medicines',const GuestCompare())),panel(const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.info_outline,size:30),SizedBox(height:10),Text('Clinical interactions are not assessed',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),Text('This prototype only compares exact user-entered ingredient names. It cannot establish compatibility or detect all duplicates. Ask a pharmacist or doctor about your medication list.')])),...matches.map((pair)=>panel(ListTile(leading:const Icon(Icons.warning_amber_rounded),title:const Text('Matching ingredient text'),subtitle:Text('${pair[0].name} + ${pair[1].name}: ${pair[0].ingredient}. Ask a pharmacist to review; do not change treatment yourself.')))),if(matches.isEmpty)panel(const Text('No exact text matches. This does not mean the medicines are safe together.'))],id:'safety');}
  Widget library()=>page([const SectionHero(eyebrow:'MEDICINE LIBRARY',title:'Understand your medicine.',subtitle:'Find official product labeling and trusted reference sources.',icon:Icons.menu_book_outlined),const KnowledgeSearch(),panel(const Text('Live label search is available. A complete, locally validated medication encyclopedia is not yet integrated.')),for(final ref in [('DailyMed','https://dailymed.nlm.nih.gov/'),('MedlinePlus','https://medlineplus.gov/druginformation.html'),('Philippine FDA','https://verification.fda.gov.ph/')])panel(ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.menu_book_outlined),title:Text(ref.$1),trailing:const Icon(Icons.open_in_new),onTap:()async{try{if(!await launchUrl(Uri.parse(ref.$2),mode:LaunchMode.externalApplication))throw StateError('Link unavailable');}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not open reference.')));}}))],id:'library');
  void openTool(String title,Widget child)=>Navigator.of(context).push(MaterialPageRoute(builder:(context)=>Scaffold(appBar:AppBar(title:Text(title)),body:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[child])))));
  Widget settings()=>page([const SectionHero(eyebrow:'YOUR SPACE',title:'Make it yours.',subtitle:'Personal tools, accessibility and app preferences.',icon:Icons.tune_rounded),
    ToolTile(icon:Icons.notifications_active_outlined,title:'Reminders',subtitle:'Test and manage experimental notifications',onTap:()=>openTool('Reminders',TimeDiagnostics(meds:meds))),
    ToolTile(icon:Icons.edit_note_rounded,title:'Health journal',subtitle:'Private test notes and symptoms',onTap:()=>openTool('Health journal',LocalTools(prefs:widget.prefs,kind:'journal',meds:meds))),
    ToolTile(icon:Icons.contact_emergency_outlined,title:'Emergency information',subtitle:'Manage a test emergency note',onTap:()=>openTool('Emergency information',LocalTools(prefs:widget.prefs,kind:'emergency',meds:meds))),
    ToolTile(icon:Icons.groups_outlined,title:'Caregiver contacts',subtitle:'Local contact notes, no sharing',onTap:()=>openTool('Caregiver contacts',LocalTools(prefs:widget.prefs,kind:'caregiver',meds:meds))),
    ToolTile(icon:Icons.receipt_long_outlined,title:'Consultation summary',subtitle:'Review and copy your test medication list',onTap:()=>openTool('Consultation summary',ConsultationSummary(meds:meds))),
    ToolTile(icon:Icons.school_outlined,title:'Help and tutorials',subtitle:'Learn how the tools work',onTap:()=>openTool('GuideCore',const GuidePanel())),
    ToolTile(icon:Icons.auto_awesome_outlined,title:'MotionCore lab',subtitle:'Explore visual interactions',onTap:()=>openTool('MotionCore',const MotionLab())),
    panel(Column(children:[Text('Appearance',style:Theme.of(context).textTheme.titleLarge),SwitchListTile(title:const Text('Dark mode'),value:widget.dark,onChanged:(v)=>widget.onSetting('dark',v)),SwitchListTile(title:const Text('Larger text'),value:widget.large,onChanged:(v)=>widget.onSetting('large',v)),SwitchListTile(title:const Text('Reduce motion'),value:widget.reduce,onChanged:(v)=>widget.onSetting('reduce',v))])),
    panel(const Text('About Nainom • 0.4.0\nExperimental prototype. Fictional data only. Storage is not encrypted, clinical screening is unavailable, and reminders may be delayed or fail.'))
  ],id:'settings');
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(toolbarHeight:76,title:const BrandHeader(),actions:[IconButton(tooltip:'Settings',onPressed:()=>setState(()=>tab=4),icon:const Icon(Icons.settings_outlined))]),body:Column(children:[if(storageError)const MaterialBanner(content:Text('Storage error. Records may be incomplete; changes are disabled.'),actions:[SizedBox.shrink()]),Padding(padding:const EdgeInsets.fromLTRB(18,0,18,6),child:Row(children:[Icon(Icons.info_outline,size:16,color:Theme.of(context).colorScheme.primary),const SizedBox(width:6),const Expanded(child:Text('Test build • Fictional data only • Reminders unverified',style:TextStyle(fontSize:11)))])),Expanded(child:IndexedStack(index:tab,children:[for(final entry in [today(),cabinet(),safety(),library(),settings()].asMap().entries)TickerMode(enabled:tab==entry.key,child:entry.value)]))]),floatingActionButton:tab<2?FloatingActionButton.extended(onPressed:saving||storageError?null:add,icon:const Icon(Icons.add),label:const Text('Add medicine')):null,bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [NavigationDestination(icon:Icon(Icons.home_outlined),label:'Today'),NavigationDestination(icon:Icon(Icons.medication_outlined),label:'Meds'),NavigationDestination(icon:Icon(Icons.shield_outlined),label:'Safety'),NavigationDestination(icon:Icon(Icons.menu_book_outlined),label:'Library'),NavigationDestination(icon:Icon(Icons.settings_outlined),label:'More')]));
}

class AddMedicine extends StatefulWidget {
  const AddMedicine({super.key});
  @override State<AddMedicine> createState()=>_AddMedicineState();
}
class _AddMedicineState extends State<AddMedicine>{
  final name=TextEditingController(),ingredient=TextEditingController(),instructions=TextEditingController(),strength=TextEditingController(),formName=TextEditingController();
  DateTime start=DateTime.now(); DateTime? end;
  final form=GlobalKey<FormState>();
  TimeOfDay time=const TimeOfDay(hour:8,minute:0);
  final days={1,2,3,4,5,6,7};
  @override void dispose(){name.dispose();ingredient.dispose();instructions.dispose();strength.dispose();formName.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Padding(padding:EdgeInsets.fromLTRB(20,20,20,MediaQuery.viewInsetsOf(context).bottom+24),child:SingleChildScrollView(child:Form(key:form,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,mainAxisSize:MainAxisSize.min,children:[Text('Add test medication',style:Theme.of(context).textTheme.headlineSmall),const Text('Enter fictional information. Scheduling does not validate dosage or timing.'),const SizedBox(height:16),TextFormField(controller:name,decoration:const InputDecoration(labelText:'Name',border:OutlineInputBorder()),validator:(v)=>v==null||v.trim().isEmpty?'Enter a name':null),const SizedBox(height:10),TextFormField(controller:ingredient,decoration:const InputDecoration(labelText:'Ingredient (optional)',border:OutlineInputBorder())),const SizedBox(height:10),TextFormField(controller:instructions,decoration:const InputDecoration(labelText:'Recorded instructions',border:OutlineInputBorder()),maxLines:2),TextFormField(controller:strength,decoration:const InputDecoration(labelText:'Strength as printed (optional)',border:OutlineInputBorder())),const SizedBox(height:10),
    TextFormField(controller:formName,decoration:const InputDecoration(labelText:'Form / route as printed (optional)',border:OutlineInputBorder())),
    ListTile(contentPadding:EdgeInsets.zero,title:const Text('Schedule start'),subtitle:Text(dateKey(start)),trailing:const Icon(Icons.calendar_today),onTap:()async{final d=await showDatePicker(context:context,initialDate:start,firstDate:DateTime(2020),lastDate:DateTime(2100));if(d!=null&&mounted)setState((){start=d;if(end!=null&&dateKey(end!).compareTo(dateKey(start))<0)end=null;});}),
    ListTile(contentPadding:EdgeInsets.zero,title:const Text('Schedule end (optional)'),subtitle:Text(end==null?'No end date entered':dateKey(end!)),trailing:end==null?const Icon(Icons.event):IconButton(tooltip:'Clear end date',icon:const Icon(Icons.close),onPressed:()=>setState(()=>end=null)),onTap:()async{final d=await showDatePicker(context:context,initialDate:end??start,firstDate:DateTime(start.year,start.month,start.day),lastDate:DateTime(2100));if(d!=null&&mounted)setState(()=>end=d);}),
    ListTile(contentPadding:EdgeInsets.zero,title:const Text('Schedule time'),subtitle:Text(time.format(context)),trailing:const Icon(Icons.schedule),onTap:()async{final t=await showTimePicker(context:context,initialTime:time);if(t!=null&&mounted)setState(()=>time=t);}),Wrap(spacing:5,children:List.generate(7,(i)=>FilterChip(label:Text(['M','Tu','W','Th','F','Sa','Su'][i]),selected:days.contains(i+1),onSelected:(v)=>setState(()=>v?days.add(i+1):days.remove(i+1))))),const SizedBox(height:14),FilledButton(onPressed:days.isEmpty?null:(){if(form.currentState!.validate())Navigator.pop(context,Medication(id:DateTime.now().microsecondsSinceEpoch.toString(),name:name.text.trim(),ingredient:ingredient.text.trim(),instruction:instructions.text.trim(),hour:time.hour,minute:time.minute,weekdays:days.toList()..sort(),strength:strength.text.trim(),form:formName.text.trim(),startDate:dateKey(start),endDate:end==null?'':dateKey(end!)));},child:const Text('Save schedule'))]))));
}
