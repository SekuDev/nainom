import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'medication.dart';
import 'motion.dart';
import 'language.dart';
import 'experience.dart';
import 'glass.dart';
import 'fluid_field.dart';
import 'style.dart';

/// Native illustrations inspired by the original Nainom web artwork.
/// User-entered appearance is a visual aid, never an identification method.
const medicineForms=['Round tablet','Oval tablet','Long tablet','Capsule','Softgel','Syrup','Drops','Inhaler','Insulin pen','Sachet','Patch','Cream'];
const artColors=[Color(0xfff7f8fb),Color(0xfff4e6c4),Color(0xfff7d2d9),Color(0xfff3b47c),Color(0xffe3e86f),Color(0xff9fd7b5),Color(0xff9ec7f2),Color(0xffb9a4ea),Color(0xffe8798c),Color(0xffd94f45),Color(0xff6b8de0),Color(0xff7a5236)];
class MedicineArt extends StatelessWidget{
 final String form;final int color,accent;final double size;
 const MedicineArt({super.key,this.form='Capsule',this.color=0,this.accent=10,this.size=64});
 @override Widget build(BuildContext context)=>Container(width:size,height:size,decoration:BoxDecoration(borderRadius:BorderRadius.circular(size*.28),gradient:LinearGradient(colors:[Theme.of(context).colorScheme.primaryContainer,Theme.of(context).colorScheme.surface],begin:Alignment.topLeft,end:Alignment.bottomRight)),child:Padding(padding:EdgeInsets.all(size*.12),child:CustomPaint(painter:_MedicinePainter(form,artColors[color.clamp(0,artColors.length-1).toInt()],artColors[accent.clamp(0,artColors.length-1).toInt()]))));
}
class _MedicinePainter extends CustomPainter{
 final String form;final Color a,b;
 _MedicinePainter(this.form,this.a,this.b);
 @override void paint(Canvas c,Size s){
 c.save();c.scale(s.width/64,s.height/64);
 final p=Paint()..isAntiAlias=true;
 Color dark(Color v)=>Color.lerp(v,Colors.black,.20)!;
 void fill(Rect r,Color v,double radius){p.shader=LinearGradient(colors:[Color.lerp(v,Colors.white,.4)!,v,dark(v)],begin:Alignment.topLeft,end:Alignment.bottomRight).createShader(r);p.style=PaintingStyle.fill;c.drawRRect(RRect.fromRectAndRadius(r,Radius.circular(radius)),p);p.shader=null;}
 void line(Offset a,Offset b,Color v,[double width=2]){p.color=v;p.strokeWidth=width;p.strokeCap=StrokeCap.round;c.drawLine(a,b,p);}
 p.color=Colors.black.withOpacity(.12);c.drawOval(const Rect.fromLTWH(10,46,44,9),p);
 final kind=form.toLowerCase();
 if(kind.contains('syrup')||kind.contains('liquid')||kind.contains('drops')||kind.contains('bottle')){
 fill(const Rect.fromLTWH(23,6,18,13),b,3);fill(const Rect.fromLTWH(16,18,32,37),a,7);fill(const Rect.fromLTWH(19,30,26,14),Colors.white,3);line(const Offset(24,35),const Offset(40,35),dark(b));line(const Offset(24,40),const Offset(34,40),dark(b));
 }else if(kind.contains('inhaler')||kind.contains('pen')){
 fill(const Rect.fromLTWH(22,6,17,40),b,5);fill(Rect.fromLTWH(22,kind.contains('pen')?44:35,kind.contains('pen')?17:32,12),a,4);line(const Offset(27,12),const Offset(27,30),Colors.white.withOpacity(.7),3);
 }else if(kind.contains('sachet')||kind.contains('patch')||kind.contains('cream')){
 fill(const Rect.fromLTWH(13,10,38,43),a,6);fill(const Rect.fromLTWH(13,12,38,9),b,3);line(const Offset(21,30),const Offset(43,30),dark(b),3);line(const Offset(21,36),const Offset(37,36),dark(b));
 }else{
 c.translate(32,32);c.rotate(-.55);
 if(kind.contains('round')){fill(const Rect.fromLTWH(-19,-19,38,38),a,19);line(const Offset(-13,0),const Offset(13,0),dark(a));}
 else if(kind.contains('oval')||kind.contains('softgel')){fill(const Rect.fromLTWH(-24,-13,48,26),kind.contains('softgel')?b:a,13);}
 else if(kind.contains('long')){fill(const Rect.fromLTWH(-25,-11,50,22),a,11);line(const Offset(0,-8),const Offset(0,8),dark(a));}
 else{final r=RRect.fromRectAndRadius(const Rect.fromLTWH(-26,-12,52,24),const Radius.circular(12));c.save();c.clipRRect(r);fill(const Rect.fromLTWH(-26,-12,52,24),a,12);fill(const Rect.fromLTWH(0,-12,26,24),b,0);c.restore();}
 line(const Offset(-13,-6),const Offset(-3,-6),Colors.white.withOpacity(.75),3);
 }
 c.restore();
 }
 @override bool shouldRepaint(covariant _MedicinePainter old)=>old.form!=form||old.a!=a||old.b!=b;
}
class KapBuddy extends StatefulWidget{
 final double size,gaze;final bool alert;const KapBuddy({super.key,this.size=84,this.gaze=0,this.alert=false});
 @override State<KapBuddy> createState()=>_KapBuddyState();
}
class _KapBuddyState extends State<KapBuddy> with SingleTickerProviderStateMixin{
 late final AnimationController c;
 @override void initState(){super.initState();c=AnimationController(vsync:this,duration:const Duration(milliseconds:1800));}
 @override void didChangeDependencies(){super.didChangeDependencies();if(MediaQuery.disableAnimationsOf(context)||!TickerMode.of(context)){c.stop();c.value=0;}else if(!c.isAnimating){c.repeat(reverse:true);}}
 @override void dispose(){c.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>ExcludeSemantics(child:SizedBox(width:widget.size,height:widget.size,child:TweenAnimationBuilder<double>(tween:Tween(end:widget.gaze),duration:MotionCore.duration(context,280),curve:Curves.easeOutCubic,builder:(context,gaze,_)=>AnimatedBuilder(animation:c,builder:(_,__)=>CustomPaint(painter:_KapPainter(c.value,gaze,widget.alert))))));
}
class _KapPainter extends CustomPainter{
 final double t,gaze;final bool alert;_KapPainter(this.t,this.gaze,this.alert);
 @override void paint(Canvas c,Size s){
 c.save();c.scale(s.width/100,s.height/100);
 final p=Paint()..isAntiAlias=true;
 void dot(double x,double y,double r,Color v){p.color=v;p.style=PaintingStyle.fill;c.drawCircle(Offset(x,y),r,p);}
 void line(Offset a,Offset b,Color v,double w){p.color=v;p.strokeWidth=w;p.strokeCap=StrokeCap.round;c.drawLine(a,b,p);}
 p.color=const Color(0x180b3f9e);c.drawOval(const Rect.fromLTWH(28,89,44,7),p);
 c.translate(0,-4*math.sin(t*math.pi/2));
 line(const Offset(27,62),const Offset(16,72),const Color(0xffe6d8ba),6);
 line(const Offset(73,62),Offset(84,alert?52+4*math.sin(t*math.pi):69),const Color(0xffe6d8ba),6);
 line(const Offset(40,84),const Offset(40,91),const Color(0xff1559c9),5);line(const Offset(60,84),const Offset(60,91),const Color(0xff1559c9),5);
 final capsule=RRect.fromRectAndRadius(const Rect.fromLTWH(24,12,52,74),const Radius.circular(26));
 c.save();c.clipRRect(capsule);p.shader=const LinearGradient(colors:[Color(0xfffffaf1),Color(0xffe6dfd0)],begin:Alignment.topLeft,end:Alignment.bottomRight).createShader(const Rect.fromLTWH(24,12,52,74));c.drawRect(const Rect.fromLTWH(24,12,52,74),p);p.shader=const LinearGradient(colors:[Color(0xff68a3ff),Color(0xff1559c9)]).createShader(const Rect.fromLTWH(24,12,52,30));c.drawRect(const Rect.fromLTWH(24,12,52,30),p);p.shader=null;c.restore();
 line(const Offset(34,23),const Offset(34,35),Colors.white.withOpacity(.7),5);
 final look=3.0*gaze.clamp(-1.0,1.0).toDouble();dot(41+look,54,3.8,const Color(0xff102844));dot(59+look,54,3.8,const Color(0xff102844));dot(42+look,52,1.2,Colors.white);dot(60+look,52,1.2,Colors.white);
 dot(34,62,3.6,const Color(0xfff2a0ac));dot(66,62,3.6,const Color(0xfff2a0ac));
 p..color=const Color(0xff102844)..style=PaintingStyle.stroke..strokeWidth=2.2..strokeCap=StrokeCap.round;c.drawPath(Path()..moveTo(45,63)..quadraticBezierTo(50,68,55,63),p);
 c.restore();
 }
 @override bool shouldRepaint(covariant _KapPainter old)=>old.t!=t||old.gaze!=gaze||old.alert!=alert;
}
class PulseDashboard extends StatelessWidget{
 final int done,total;final String date,next;final VoidCallback onOpen;
 const PulseDashboard({super.key,required this.done,required this.total,required this.date,required this.next,required this.onOpen});
 @override Widget build(BuildContext context){
 final ratio=total<=0?0.0:(done/total).clamp(0.0,1.0).toDouble();
 final palette=StyleScope.of(context).colors;
 return Container(clipBehavior:Clip.antiAlias,decoration:BoxDecoration(borderRadius:BorderRadius.circular(28),gradient:LinearGradient(colors:[palette.deep,Color.lerp(palette.deep,palette.mid,.68)!,palette.deep],begin:Alignment.topLeft,end:Alignment.bottomRight),boxShadow:[BoxShadow(color:palette.deep.withOpacity(.20),blurRadius:20,offset:const Offset(0,6))]),child:Stack(children:[
 Positioned.fill(child:IgnorePointer(child:TweenAnimationBuilder<double>(tween:Tween(begin:0,end:1),duration:MotionCore.duration(context,1150),builder:(context,t,_)=>CustomPaint(painter:_HeroField(t))))),
 const Positioned.fill(child:FluidField()),
 Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Text(date,style:const TextStyle(color:Color(0xffdaedff),fontWeight:FontWeight.w700,fontSize:12)),
 const SizedBox(height:12),
 LayoutBuilder(builder:(context,box){
  final scale=MediaQuery.textScalerOf(context).scale(1),stacked=box.maxWidth<210||scale>1.35;
  final summary=Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const CareText('Daily record',style:TextStyle(color:Color(0xffdbeeff),fontWeight:FontWeight.w700)),const SizedBox(height:3),
   MotionValue(value:total==0?'0': '$done / $total',style:TextStyle(fontFamily:'Jakarta',fontSize:stacked?32:38,fontWeight:FontWeight.w800,color:Colors.white,letterSpacing:-1)),
   CareText(total==0?'No doses scheduled':'Doses logged',style:const TextStyle(color:Colors.white,fontSize:13))
  ]);
  final dial=Semantics(label:total==0?'No scheduled doses':'${(100*ratio).round()} percent logged',child:SizedBox(width:112,height:112,child:TweenAnimationBuilder<double>(tween:Tween(end:ratio),duration:MotionCore.duration(context,850),curve:Curves.easeOutCubic,builder:(context,t,_)=>Stack(alignment:Alignment.center,children:[
   CustomPaint(size:const Size(112,112),painter:_DialPainter(t,palette.light)),
   Padding(padding:const EdgeInsets.all(22),child:FittedBox(fit:BoxFit.scaleDown,child:Text(total==0?'None':'${(100*ratio).round()}%',style:const TextStyle(color:Colors.white,fontFamily:'Jakarta',fontSize:23,fontWeight:FontWeight.w800))))
  ]))));
  return stacked?Column(key:const ValueKey('dashboard-stacked'),crossAxisAlignment:CrossAxisAlignment.start,children:[summary,const SizedBox(height:12),Center(child:dial)]):Row(children:[Expanded(child:summary),const SizedBox(width:12),dial]);
 }),
 const SizedBox(height:12),
 MotionSurface(onTap:onOpen,radius:BorderRadius.circular(18),child:Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:Colors.white.withOpacity(.12),border:Border.all(color:Colors.white24),borderRadius:BorderRadius.circular(18)),child:Row(children:[const Icon(Icons.schedule_rounded,color:Colors.white),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Record overview',style:TextStyle(color:Color(0xffdbeeff),fontSize:11)),CareText(next,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w700))])),const Icon(Icons.chevron_right,color:Colors.white)])))
 ]))
 ]));
 }
}
class _HeroField extends CustomPainter{
 final double t;_HeroField(this.t);
 @override void paint(Canvas c,Size s){
 final center=Offset(s.width*.87,s.height*.21);
 for(var i=0;i<4;i++){final r=65.0+i*33;final p=Paint()..style=PaintingStyle.stroke..strokeWidth=1..color=Colors.white.withOpacity(.12);c.drawCircle(center,r,p);p.color=Colors.white.withOpacity(.2);p.strokeWidth=2;c.drawArc(Rect.fromCircle(center:center,radius:r),-math.pi/2+i*.6,math.pi*.6*t,false,p);}
 final p=Paint()..shader=RadialGradient(colors:[const Color(0xff7ee3ff).withOpacity(.27),Colors.transparent]).createShader(Rect.fromCircle(center:Offset(s.width*.1,s.height*(.95-.18*t)),radius:s.width*.6));c.drawRect(Offset.zero&s,p);
 }
 @override bool shouldRepaint(covariant _HeroField old)=>old.t!=t;
}
class _DialPainter extends CustomPainter{
 final double t;final Color highlight;_DialPainter(this.t,this.highlight);
 @override void paint(Canvas c,Size s){final o=Offset(s.width/2,s.height/2),r=s.width/2-9;final p=Paint()..style=PaintingStyle.stroke..strokeWidth=7..strokeCap=StrokeCap.round..color=Colors.white24;c.drawCircle(o,r,p);p.color=highlight;if(t>0)c.drawArc(Rect.fromCircle(center:o,radius:r),-math.pi/2,t*math.pi*2,false,p);p.strokeWidth=1;p.color=Colors.white38;for(var i=0;i<24;i++){final a=i*math.pi/12;c.drawLine(o+Offset(math.cos(a)*(r-13),math.sin(a)*(r-13)),o+Offset(math.cos(a)*(r-10),math.sin(a)*(r-10)),p);}}
 @override bool shouldRepaint(covariant _DialPainter old)=>old.t!=t||old.highlight!=highlight;
}
class WeekHeat extends StatelessWidget{
 final List<Medication> meds;final Set<String> taken;final DateTime selected;final ValueChanged<DateTime> onDay;
 const WeekHeat({super.key,required this.meds,required this.taken,required this.selected,required this.onDay});
 @override Widget build(BuildContext context){
 final today=DateTime.now(),c=Theme.of(context).colorScheme;
 return GlassPanel(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Text('Last 7 days',style:Theme.of(context).textTheme.titleMedium),const SizedBox(height:4),Text(meds.isEmpty?'No schedules added yet':'Logged doses from current schedules',style:const TextStyle(fontSize:12)),const SizedBox(height:14),
 Row(children:[for(var i=0;i<7;i++)Expanded(child:Builder(builder:(context){
 final d=DateTime(today.year,today.month,today.day-6+i);final list=meds.where((m)=>m.dueOn(d)).toList();final n=list.where((m)=>taken.contains(m.doseKey(d))).length;
 final ratio=list.isEmpty?0.0:n/list.length;final color=list.isEmpty?c.surfaceContainerHighest:Color.lerp(c.primaryContainer,const Color(0xff0a8f63),ratio)!;
 return Padding(padding:const EdgeInsets.symmetric(horizontal:3),child:Semantics(button:true,selected:dateKey(d)==dateKey(selected),label:'${dateKey(d)}: ${list.isEmpty?'No scheduled entries':'$n of ${list.length} logged'}',child:InkWell(onTap:(){navigationHaptic(context);onDay(d);},borderRadius:BorderRadius.circular(11),child:Column(children:[Text(['M','T','W','T','F','S','S'][d.weekday-1],style:const TextStyle(fontSize:11)),const SizedBox(height:6),AnimatedContainer(duration:MotionCore.duration(context,350+i*35),height:34,decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(9),border:Border.all(color:dateKey(d)==dateKey(selected)?c.primary:Colors.transparent,width:2))),const SizedBox(height:5),Text(list.isEmpty?'–':'$n/${list.length}',style:const TextStyle(fontSize:11),textAlign:TextAlign.center,maxLines:1,overflow:TextOverflow.ellipsis)]))));}))]
 )
 ]));
 }
}
class DoseSurface extends StatelessWidget{
 final Medication med;final bool logged,enabled;final VoidCallback onToggle;
 const DoseSurface({super.key,required this.med,required this.logged,required this.enabled,required this.onToggle});
 @override Widget build(BuildContext context){
 final c=Theme.of(context).colorScheme;
 final status=logged?const Color(0xff0a8f63):c.primary;
 return AnimatedContainer(duration:MotionCore.duration(context,280),decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[c.surface,Color.lerp(c.surface,logged?status:c.primaryContainer,logged ? .07 : .30)!]),borderRadius:BorderRadius.circular(22),border:Border.all(color:logged?status.withOpacity(.65):c.outlineVariant),boxShadow:[BoxShadow(color:c.shadow.withOpacity(.055),blurRadius:12,offset:const Offset(0,4))]),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 Row(crossAxisAlignment:CrossAxisAlignment.start,children:[MedicineArt(form:med.displayForm,color:med.artColor,accent:med.artAccent),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(med.name,style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.w800)),if(med.strength.isNotEmpty)Text(med.strength,style:Theme.of(context).textTheme.bodySmall),Text(TimeOfDay(hour:med.hour,minute:med.minute).format(context),style:TextStyle(color:c.primary,fontWeight:FontWeight.w800)),Text(med.recurrenceLabel,style:Theme.of(context).textTheme.bodySmall),if(med.doseText.isNotEmpty)Text(med.doseText),if(med.mealNote.isNotEmpty)Text(med.mealNote),if(med.reason.isNotEmpty)Text(med.reason,style:Theme.of(context).textTheme.bodySmall),if(med.instruction.isNotEmpty)Text(med.instruction)])),const SizedBox(width:4),DrawnCheck(checked:logged)]),
 const SizedBox(height:10),Wrap(alignment:WrapAlignment.spaceBetween,crossAxisAlignment:WrapCrossAlignment.center,spacing:8,runSpacing:6,children:[Text(logged?'Logged':'Not logged',style:TextStyle(color:status,fontWeight:FontWeight.w700)),OutlinedButton.icon(onPressed:enabled?onToggle:null,icon:MotionStatus(active:logged,normal:Icons.check,confirmed:Icons.undo),label:CareText(logged?'Undo record':'Record dose taken'))])
 ])));
 }
}
class FeatureTile extends StatelessWidget{
 final IconData icon;final String title,subtitle;final VoidCallback onTap;final Color accent;
 const FeatureTile({super.key,required this.icon,required this.title,required this.subtitle,required this.onTap,this.accent=const Color(0xff1559c9)});
 @override Widget build(BuildContext context){final c=Theme.of(context).colorScheme;return GlassPanel(child:MotionSurface(onTap:onTap,child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Container(width:45,height:45,decoration:BoxDecoration(color:accent.withOpacity(.13),borderRadius:BorderRadius.circular(15)),child:Icon(icon,color:c.brightness==Brightness.dark?c.primary:accent)),const SizedBox(height:12),CareText(title,style:Theme.of(context).textTheme.titleMedium),const SizedBox(height:3),CareText(subtitle,style:Theme.of(context).textTheme.bodySmall),const SizedBox(height:8),Icon(Icons.arrow_forward_rounded,size:17,color:c.primary)]))));}
}
class FeatureGrid extends StatelessWidget{
 final List<Widget> items;const FeatureGrid({super.key,required this.items});
 @override Widget build(BuildContext context)=>LayoutBuilder(builder:(context,box){final n=MediaQuery.textScalerOf(context).scale(1)>1.35||box.maxWidth<280?1:box.maxWidth>560?3:2;final width=(box.maxWidth-10*(n-1))/n;return Wrap(spacing:10,runSpacing:10,children:[for(final item in items)SizedBox(width:width,child:item)]);});
}

class SampleDay extends StatefulWidget{
 const SampleDay({super.key});
 @override State<SampleDay> createState()=>_SampleDayState();
}
class _SampleDayState extends State<SampleDay>{
 static const items=[
 Medication(id:'sample-a',name:'Sample tablet',ingredient:'',instruction:'Illustration only',hour:8,minute:0,form:'Round tablet',artColor:1,artAccent:10),
 Medication(id:'sample-b',name:'Sample capsule',ingredient:'',instruction:'Illustration only',hour:12,minute:0,form:'Capsule',artColor:0,artAccent:10),
 Medication(id:'sample-c',name:'Sample bottle',ingredient:'',instruction:'Illustration only',hour:19,minute:0,form:'Syrup',artColor:3,artAccent:10)
 ];
 final logged=<String>{'sample-a'};
 @override Widget build(BuildContext context){
 final c=Theme.of(context).colorScheme;
 return Scaffold(appBar:AppBar(title:const Text('Sample day')),body:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
 Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:c.primaryContainer,borderRadius:BorderRadius.circular(16)),child:const Text('Interactive demo only. These are fictional entries and are not saved or scheduled.')),
 const SizedBox(height:14),
 PulseDashboard(done:logged.length,total:items.length,date:'Sample schedule',next:logged.length==items.length?'Sample entries logged':'Tap the sample cards below',onOpen:()=>careToast(context,'Sample dashboard only')),
 const SizedBox(height:14),
 for(final med in items)Padding(padding:const EdgeInsets.only(bottom:12),child:DoseSurface(med:med,logged:logged.contains(med.id),enabled:true,onToggle:(){setState((){if(logged.contains(med.id)){logged.remove(med.id);}else{logged.add(med.id);}});careHaptic(context);})),
 Card(child:Padding(padding:const EdgeInsets.all(14),child:Row(children:[const KapBuddy(),const SizedBox(width:10),const Expanded(child:Text('Try each card to see number, progress, color and check animations.'))]))),
 const SizedBox(height:12),OutlinedButton.icon(onPressed:()=>setState((){logged..clear()..add('sample-a');}),icon:const Icon(Icons.refresh),label:const Text('Reset demo'))
 ])));
 }
}
