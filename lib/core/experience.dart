import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'language.dart';
import 'package:flutter/services.dart';
import 'motion.dart';
import 'glass.dart';
import 'style.dart';

/// Bounded one-shot motion: never wrap editable text or urgent warnings.
class Entrance extends StatelessWidget {
  final Widget child; final int delay;
  const Entrance({super.key,required this.child,this.delay=0});
  @override Widget build(BuildContext context)=>TweenAnimationBuilder<double>(
    tween:Tween(begin:0,end:1),duration:MotionCore.duration(context,380+delay),
    builder:(context,t,child){final v=Curves.easeOutCubic.transform(t);return Transform.translate(offset:Offset(0,10*(1-v)),child:Opacity(opacity:v,child:child));},child:child);
}
class LoadingSkeleton extends StatelessWidget {
  final String label;
  const LoadingSkeleton({super.key,this.label='Loading references'});
  @override Widget build(BuildContext context){
    final c=Theme.of(context).colorScheme;
    return Semantics(label:label,liveRegion:true,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(label,style:Theme.of(context).textTheme.labelLarge),const SizedBox(height:12),
      for(var i=0;i<3;i++)Padding(padding:const EdgeInsets.only(bottom:10),child:TweenAnimationBuilder<double>(
        tween:Tween(begin:0,end:1),duration:MotionCore.duration(context,800+i*100),builder:(context,t,child)=>Container(height:64,decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),gradient:LinearGradient(begin:Alignment(-2+4*t,0),end:Alignment(-.5+4*t,0),colors:[c.surfaceContainerHighest,c.primaryContainer,c.surfaceContainerHighest])),child:child),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Container(height:8,width:130,color:c.surface),const SizedBox(height:8),Container(height:8,width:75,color:c.surface)]))))
    ]));
  }
}
class ClearAction extends StatelessWidget {
  final TextEditingController controller;final VoidCallback onClear;
  const ClearAction({super.key,required this.controller,required this.onClear});
  @override Widget build(BuildContext context)=>ValueListenableBuilder<TextEditingValue>(valueListenable:controller,builder:(context,value,_)=>
    AnimatedSwitcher(duration:MotionCore.duration(context,160),child:value.text.isEmpty?const SizedBox(width:48,key:ValueKey('empty')):IconButton(key:const ValueKey('clear'),tooltip:'Clear search',icon:const Icon(Icons.close_rounded),onPressed:onClear)));
}
class DrawnCheck extends StatelessWidget{
  final bool checked;const DrawnCheck({super.key,required this.checked});
  @override Widget build(BuildContext context){
    final c=Theme.of(context).colorScheme;
    return SizedBox(width:34,height:34,child:TweenAnimationBuilder<double>(tween:Tween(end:checked?1.0:0.0),duration:MotionCore.duration(context,300),builder:(context,t,_)=>CustomPaint(painter:_CheckPainter(t,c.primary,c.outline))));
  }
}
class _CheckPainter extends CustomPainter{
  final double t;final Color primary,outline;
  _CheckPainter(this.t,this.primary,this.outline);
  @override void paint(Canvas c,Size s){
    final p=Paint()..color=Color.lerp(outline,primary,t)!..style=PaintingStyle.stroke..strokeWidth=1.7;
    final r=RRect.fromRectAndRadius(Rect.fromLTWH(3,3,s.width-6,s.height-6),const Radius.circular(10));
    c.drawRRect(r,p);if(t<=0)return;
    p..style=PaintingStyle.fill..color=primary.withOpacity(.12*t);c.drawRRect(r,p);
    final path=Path()..moveTo(10,17)..lineTo(15,22)..lineTo(24,12);
    final metric=path.computeMetrics().first;
    p..style=PaintingStyle.stroke..color=primary..strokeWidth=3..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round;
    c.drawPath(metric.extractPath(0,metric.length*t),p);
  }
  @override bool shouldRepaint(covariant _CheckPainter old)=>old.t!=t||old.primary!=primary||old.outline!=outline;
}
void careToast(BuildContext context,String text,{bool error=false}){
  final c=Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)..hideCurrentSnackBar()..showSnackBar(SnackBar(
    behavior:SnackBarBehavior.floating,backgroundColor:error?c.errorContainer:c.inverseSurface,
    shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18)),
    content:Row(children:[Icon(error?Icons.info_outline:Icons.check_circle_outline,color:error?c.onErrorContainer:c.onInverseSurface),const SizedBox(width:10),Expanded(child:Text(text,style:TextStyle(color:error?c.onErrorContainer:c.onInverseSurface)))])));
}
class ValidationShake extends StatelessWidget{
  final int attempt;final Widget child;
  const ValidationShake({super.key,required this.attempt,required this.child});
  @override Widget build(BuildContext context)=>TweenAnimationBuilder<double>(
    key:ValueKey(attempt),tween:Tween(begin:attempt==0?1.0:0.0,end:1.0),duration:MotionCore.duration(context,310),
    builder:(context,t,child)=>Transform.translate(offset:Offset(math.sin(t*math.pi*6)*7*(1-t),0),child:child),child:child);
}
class FavoriteAction extends StatelessWidget{
  final bool selected;final VoidCallback onTap;
  const FavoriteAction({super.key,required this.selected,required this.onTap});
  @override Widget build(BuildContext context)=>IconButton(tooltip:selected?'Remove saved reference':'Save reference for this session',onPressed:onTap,icon:AnimatedSwitcher(duration:MotionCore.duration(context,210),transitionBuilder:(child,a)=>ScaleTransition(scale:a,child:child),child:Icon(selected?Icons.favorite_rounded:Icons.favorite_border_rounded,key:ValueKey(selected),color:Theme.of(context).colorScheme.primary)));
}
class GuideWelcome extends StatefulWidget{
  const GuideWelcome({super.key});
  @override State<GuideWelcome> createState()=>_GuideWelcomeState();
}
class _GuideWelcomeState extends State<GuideWelcome>{
  int page=0;bool completed=false;
  static const titles=['Make a schedule','Understand your medicine','Keep a record'];
  static const details=['Add a fictional medicine and record the instructions you want to explore. Scheduling is not a prescription.','Search official labels and discuss precautions with a pharmacist. Ingredient matches do not establish drug compatibility.','Log only doses already taken. Notifications can be delayed or fail; keep your existing reminder system.'];
  static const icons=[Icons.calendar_month_outlined,Icons.menu_book_outlined,Icons.fact_check_outlined];
  @override Widget build(BuildContext context){
    final c=Theme.of(context).colorScheme;
    if(completed)return Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(children:[SizedBox(height:100,width:220,child:Stack(alignment:Alignment.center,children:[TweenAnimationBuilder<double>(tween:Tween(begin:0,end:1),duration:MotionCore.duration(context,700),builder:(context,t,_)=>CustomPaint(size:const Size(220,100),painter:_GuideBurst(t,c.primary,c.secondary))),const Icon(Icons.school_outlined,size:50)])),CareText('Guide complete',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:10),TextButton(onPressed:()=>setState((){page=0;completed=false;}),child:const CareText('Start again'))])));
    return Card(child:Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      CareText('Getting started',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:14),
      AnimatedSwitcher(duration:MotionCore.duration(context,240),child:Column(key:ValueKey(page),children:[Icon(icons[page],size:42,color:c.primary),const SizedBox(height:12),Text(titles[page],style:Theme.of(context).textTheme.titleMedium),const SizedBox(height:8),Text(details[page],textAlign:TextAlign.center)])),
      const SizedBox(height:16),Row(mainAxisAlignment:MainAxisAlignment.center,children:[for(var i=0;i<3;i++)AnimatedContainer(duration:MotionCore.duration(context),margin:const EdgeInsets.symmetric(horizontal:3),width:i==page?22:7,height:7,decoration:BoxDecoration(color:i==page?c.primary:c.outlineVariant,borderRadius:BorderRadius.circular(8)))]),
      const SizedBox(height:12),Row(children:[TextButton(onPressed:page==0?null:()=>setState(()=>page--),child:const CareText('Back')),const Spacer(),FilledButton(onPressed:()=>setState((){if(page==2){completed=true;}else{page++;}}),child:CareText(page==2?'Finish':'Next'))])
    ])));
  }
}
void careHaptic(BuildContext context){if(StyleScope.tactile(context)&&!MediaQuery.disableAnimationsOf(context))HapticFeedback.selectionClick();}

class QuickMenu extends StatefulWidget{
 final VoidCallback add,scan,inventory;
 final bool canAdd;
 const QuickMenu({super.key,required this.add,required this.scan,required this.inventory,required this.canAdd});
 @override State<QuickMenu> createState()=>_QuickMenuState();
}
class _QuickMenuState extends State<QuickMenu>{
 bool open=false;
 void choose(VoidCallback action){setState(()=>open=false);action();}
 @override Widget build(BuildContext context){
 final c=Theme.of(context).colorScheme;
 return Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.end,children:[
 AnimatedSize(duration:MotionCore.duration(context,260),curve:Curves.easeOutCubic,alignment:Alignment.bottomRight,child:open?GlassPanel(child:Padding(padding:const EdgeInsets.all(9),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.end,children:[
 TextButton.icon(onPressed:widget.canAdd?()=>choose(widget.add):null,icon:const Icon(Icons.medication_outlined),label:const CareText('Add medicine')),
 TextButton.icon(onPressed:()=>choose(widget.scan),icon:const Icon(Icons.qr_code_scanner),label:const CareText('Scan package')),
 TextButton.icon(onPressed:()=>choose(widget.inventory),icon:const Icon(Icons.inventory_2_outlined),label:const CareText('Inventory'))
 ]))):const SizedBox.shrink()),
 const SizedBox(height:5),FloatingActionButton.extended(heroTag:'medicine-quick-menu',backgroundColor:c.primary,foregroundColor:c.onPrimary,onPressed:()=>setState(()=>open=!open),icon:TweenAnimationBuilder<double>(tween:Tween(end:open?1.0:0.0),duration:MotionCore.duration(context,330),curve:Curves.easeOutCubic,builder:(context,t,_)=>Transform.rotate(angle:t*math.pi/4,child:Transform.scale(scale:1+.16*math.sin(t*math.pi),child:const Icon(Icons.add_rounded)))),label:MotionValue(value:open?'Close':'Add'))
 ]);
 }
}
class CardTilt extends StatefulWidget{
 final Widget child;
 const CardTilt({super.key,required this.child});
 @override State<CardTilt> createState()=>_CardTiltState();
}
class _CardTiltState extends State<CardTilt>{
 bool down=false;
 @override Widget build(BuildContext context){
 final reduce=MediaQuery.disableAnimationsOf(context);
 return Listener(onPointerDown:(_)=>setState(()=>down=true),onPointerUp:(_)=>setState(()=>down=false),onPointerCancel:(_)=>setState(()=>down=false),child:TweenAnimationBuilder<double>(tween:Tween(end:(down && !reduce) ? 1.0 : 0.0),duration:MotionCore.duration(context,160),builder:(context,t,child)=>Transform(alignment:Alignment.center,transform:Matrix4.identity()..setEntry(3,2,.001)..rotateX(.035*t)..scale(1-.012*t),child:child),child:widget.child));
 }
}

class _GuideBurst extends CustomPainter{
 final double t;final Color a,b;
 _GuideBurst(this.t,this.a,this.b);
 @override void paint(Canvas c,Size s){final o=Offset(s.width/2,s.height/2);for(var i=0;i<22;i++){final angle=i*2.39996;final radius=(25+i%5*11)*t;final pos=o+Offset(math.cos(angle)*radius,math.sin(angle)*radius+8*t*t);c.drawCircle(pos,2+i%3*.5,Paint()..color=(i.isEven?a:b).withOpacity((1-t).clamp(0.0,1.0).toDouble()));}}
 @override bool shouldRepaint(covariant _GuideBurst old)=>old.t!=t||old.a!=a||old.b!=b;
}
