import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'language.dart';
import 'motion.dart';
import 'experience.dart';
import 'glass.dart';
import 'fluid_field.dart';
import 'style.dart';

class Azure {
  static const blue=Color(0xff1a63d8), deep=Color(0xff0b3f9e), sky=Color(0xff39bdf5), navy=Color(0xff081a32);
  static ThemeData theme(Brightness brightness,{CareStyle style=const CareStyle()}){
    final dark=brightness==Brightness.dark;
    final palette=style.colors;
    final scheme=ColorScheme.fromSeed(seedColor:palette.mid,brightness:brightness).copyWith(primary:dark?palette.light:palette.deep,onPrimary:dark?navy:Colors.white,secondary:dark?palette.light:palette.mid,surface:dark?const Color(0xff12243c):Colors.white,onSurface:dark?const Color(0xffedf6ff):navy,primaryContainer:dark?Color.lerp(navy,palette.mid,.42)!:Color.lerp(Colors.white,palette.light,.47)!,onPrimaryContainer:dark?Colors.white:palette.deep,outline:dark?const Color(0xff38516f):const Color(0xffc6d9eb),outlineVariant:dark?const Color(0xff243b54):const Color(0xffe2ecf5));
    final base=ThemeData(useMaterial3:true,fontFamily:'Atkinson',brightness:brightness,colorScheme:scheme,scaffoldBackgroundColor:dark?const Color(0xff071525):const Color(0xfff3f6fa));
    return base.copyWith(
      pageTransitionsTheme:const PageTransitionsTheme(builders:{TargetPlatform.android:PrismPageTransitions(),TargetPlatform.iOS:CupertinoPageTransitionsBuilder()}),
      textTheme:base.textTheme.copyWith(displaySmall:base.textTheme.displaySmall?.copyWith(fontFamily:'Jakarta',fontWeight:FontWeight.w800,letterSpacing:-1.5),headlineMedium:base.textTheme.headlineMedium?.copyWith(fontFamily:'Jakarta',fontWeight:FontWeight.w800,letterSpacing:-1.1),headlineSmall:base.textTheme.headlineSmall?.copyWith(fontFamily:'Jakarta',fontWeight:FontWeight.w700,letterSpacing:-.6),titleLarge:base.textTheme.titleLarge?.copyWith(fontFamily:'Jakarta',fontWeight:FontWeight.w700,letterSpacing:-.5),titleMedium:base.textTheme.titleMedium?.copyWith(fontWeight:FontWeight.w800),bodyMedium:base.textTheme.bodyMedium?.copyWith(height:1.5,fontWeight:FontWeight.w500),labelLarge:base.textTheme.labelLarge?.copyWith(fontWeight:FontWeight.w700)),
      cardTheme:CardThemeData(color:scheme.surface,elevation:1,shadowColor:const Color(0x220f1b2d),margin:EdgeInsets.zero,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(style.surfaceRadius),side:BorderSide(color:scheme.outlineVariant))),
      appBarTheme:AppBarTheme(backgroundColor:base.scaffoldBackgroundColor,surfaceTintColor:Colors.transparent,elevation:0,scrolledUnderElevation:0),
      navigationBarTheme:NavigationBarThemeData(backgroundColor:scheme.surface,indicatorColor:scheme.primaryContainer,elevation:0,height:72,labelTextStyle:WidgetStatePropertyAll(base.textTheme.labelSmall?.copyWith(fontWeight:FontWeight.w700))),
      filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(minimumSize:const Size(48,48),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)))),
      outlinedButtonTheme:OutlinedButtonThemeData(style:OutlinedButton.styleFrom(minimumSize:const Size(48,44),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14)))),
      floatingActionButtonTheme:FloatingActionButtonThemeData(backgroundColor:palette.deep,foregroundColor:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)),elevation:3),
      inputDecorationTheme:InputDecorationTheme(focusedBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:BorderSide(color:scheme.primary,width:2)),errorBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:BorderSide(color:scheme.error)),filled:true,fillColor:scheme.surface,border:OutlineInputBorder(borderRadius:BorderRadius.circular(15)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:BorderSide(color:scheme.outline)),contentPadding:const EdgeInsets.all(16)),
      bottomSheetTheme:BottomSheetThemeData(backgroundColor:scheme.surface,shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(30))),showDragHandle:true),
    );
  }
}
class BrandHeader extends StatelessWidget {
  final bool onBlue;
  const BrandHeader({super.key,this.onBlue=false});
  @override Widget build(BuildContext context)=>Row(children:[Container(width:42,height:42,padding:const EdgeInsets.all(5),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(14),border:Border.all(color:Theme.of(context).colorScheme.outlineVariant)),child:const ContinuumMark(size:32)),const SizedBox(width:10),Flexible(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,child:Text('nainom.',style:Theme.of(context).textTheme.titleLarge?.copyWith(color:onBlue?Colors.white:Theme.of(context).colorScheme.primary,fontWeight:FontWeight.w800,letterSpacing:-1.5,fontSize:27)))]))]);
}
class SectionHero extends StatelessWidget {
  final String eyebrow,title,subtitle; final IconData icon;
  const SectionHero({super.key,required this.eyebrow,required this.title,required this.subtitle,required this.icon});
  @override Widget build(BuildContext context)=>Container(clipBehavior:Clip.antiAlias,decoration:BoxDecoration(borderRadius:BorderRadius.circular(26),gradient:LinearGradient(colors:[StyleScope.of(context).colors.deep,StyleScope.of(context).colors.mid],begin:Alignment.topLeft,end:Alignment.bottomRight)),child:Stack(children:[const Positioned.fill(child:FluidField()),const Positioned(right:-22,top:-44,child:OrbitDecoration()),Padding(padding:const EdgeInsets.all(22),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Icon(icon,color:Colors.white,size:20),const SizedBox(width:8),Expanded(child:CareText(eyebrow,style:const TextStyle(color:Color(0xffd5efff),fontSize:12,fontWeight:FontWeight.w700,letterSpacing:1.6)))]),const SizedBox(height:14),CareText(title,style:const TextStyle(color:Colors.white,fontSize:27,fontWeight:FontWeight.w800,height:1.12,letterSpacing:-.7)),const SizedBox(height:9),CareText(subtitle,style:const TextStyle(color:Color(0xffedf8ff),height:1.35))]))]));
}
class OrbitDecoration extends StatelessWidget {
  const OrbitDecoration({super.key});
  @override Widget build(BuildContext context)=>IgnorePointer(child:Container(width:190,height:190,padding:const EdgeInsets.all(21),decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:Colors.white24,width:2)),child:Container(padding:const EdgeInsets.all(19),decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:Colors.white24,width:1.5)),child:Container(decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:Colors.white24))))));
}
class EmptyPanel extends StatelessWidget {
  final IconData icon;final String title,subtitle;final String? action;final VoidCallback? onAction;
  const EmptyPanel({super.key,required this.icon,required this.title,required this.subtitle,this.action,this.onAction});
  @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(24),child:Column(children:[Container(width:72,height:72,decoration:BoxDecoration(color:Theme.of(context).colorScheme.primaryContainer,borderRadius:BorderRadius.circular(24)),child:Icon(icon,size:36,color:Theme.of(context).colorScheme.onPrimaryContainer)),const SizedBox(height:14),Text(title,style:Theme.of(context).textTheme.titleLarge,textAlign:TextAlign.center),const SizedBox(height:7),Text(subtitle,textAlign:TextAlign.center),if(action!=null&&onAction!=null)...[const SizedBox(height:14),FilledButton.icon(onPressed:onAction,icon:const Icon(Icons.add),label:CareText(action!))]])));
}
class ToolTile extends StatelessWidget {
  final IconData icon;final String title,subtitle;final VoidCallback onTap;
  const ToolTile({super.key,required this.icon,required this.title,required this.subtitle,required this.onTap});
  @override Widget build(BuildContext context)=>GlassPanel(child:MotionSurface(radius:BorderRadius.circular(24),onTap:onTap,child:Padding(padding:const EdgeInsets.all(15),child:Row(children:[Container(width:49,height:49,decoration:BoxDecoration(color:Theme.of(context).colorScheme.primaryContainer,borderRadius:BorderRadius.circular(16)),child:Icon(icon,color:Theme.of(context).colorScheme.onPrimaryContainer)),const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[CareText(title,style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.w800)),CareText(subtitle,style:Theme.of(context).textTheme.bodySmall)])),const Icon(Icons.chevron_right_rounded)]))));
}
class DateStrip extends StatelessWidget {
 final DateTime selected;final ValueChanged<DateTime> onChange;
 const DateStrip({super.key,required this.selected,required this.onChange});
 @override Widget build(BuildContext context){
  final c=Theme.of(context).colorScheme;
  final first=DateTime(selected.year,selected.month,selected.day-selected.weekday+1);
  final today=DateTime.now();
  bool same(DateTime a,DateTime b)=>a.year==b.year&&a.month==b.month&&a.day==b.day;
  void choose(DateTime day){if(!same(day,selected)){navigationHaptic(context);onChange(day);}}
  return GlassPanel(padding:const EdgeInsets.fromLTRB(8,9,8,9),child:Column(children:[
   Row(children:[IconButton(tooltip:'Previous week',onPressed:()=>choose(DateTime(selected.year,selected.month,selected.day-7)),icon:const Icon(Icons.chevron_left_rounded)),Expanded(child:Text(MaterialLocalizations.of(context).formatFullDate(selected),textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.w700))),IconButton(tooltip:'Next week',onPressed:()=>choose(DateTime(selected.year,selected.month,selected.day+7)),icon:const Icon(Icons.chevron_right_rounded))]),
   const SizedBox(height:5),
   if(MediaQuery.textScalerOf(context).scale(1)>1.45)Wrap(spacing:6,runSpacing:6,children:[for(var i=0;i<7;i++)Builder(builder:(context){final day=DateTime(first.year,first.month,first.day+i);return ChoiceChip(label:Text(MaterialLocalizations.of(context).formatCompactDate(day)),selected:same(day,selected),onSelected:(_)=>choose(day));})])else Stack(children:[
    Positioned.fill(child:GelIndicator(slot:selected.weekday-1,count:7,height:44)),
    Row(children:List.generate(7,(index){
     final day=DateTime(first.year,first.month,first.day+index),active=same(day,selected),now=same(day,today);
     return Expanded(child:Semantics(selected:active,button:true,label:MaterialLocalizations.of(context).formatFullDate(day)+(now?', today':''),child:MotionSurface(onTap:()=>choose(day),child:Padding(padding:const EdgeInsets.symmetric(vertical:7),child:Column(children:[
      Text('${day.day}',style:TextStyle(color:active?c.onPrimaryContainer:c.onSurface,fontWeight:active?FontWeight.w800:FontWeight.w600,fontSize:16)),
      const SizedBox(height:3),Text(['M','T','W','T','F','S','S'][index],style:TextStyle(fontSize:10,color:c.onSurfaceVariant)),
      const SizedBox(height:4),Container(height:3,width:now?13:3,decoration:BoxDecoration(borderRadius:BorderRadius.circular(3),color:now?c.primary:Colors.transparent))
     ])))));
    }))
   ]),
   TextButton(onPressed:()=>choose(today),child:const CareText('Return to today'))
  ]));
 }
}

/// Full-screen startup UI; stays until the real local initialization finishes.
class StartupScreen extends StatelessWidget {
  final String message;final bool ready;
  const StartupScreen({super.key,this.message='Opening your space',this.ready=false});
  @override Widget build(BuildContext context){
    final reduced=MediaQuery.disableAnimationsOf(context);
    return Scaffold(backgroundColor:const Color(0xff071d3f),body:SafeArea(child:LayoutBuilder(builder:(context,limits){
      return Stack(fit:StackFit.expand,children:[
        const DecoratedBox(decoration:BoxDecoration(gradient:RadialGradient(center:Alignment(0,-.2),radius:1.2,colors:[Color(0xff1668a6),Color(0xff0b345e),Color(0xff06162f)]))),
        IgnorePointer(child:TweenAnimationBuilder<double>(tween:Tween(begin:0,end:1),duration:reduced?Duration.zero:const Duration(milliseconds:1100),builder:(context,t,_)=>CustomPaint(painter:StartupOrbit(t)))),
        Center(child:SingleChildScrollView(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[
          TweenAnimationBuilder<double>(tween:Tween(begin:.78,end:1),duration:reduced?Duration.zero:const Duration(milliseconds:700),curve:Curves.easeOutCubic,builder:(context,t,child)=>Transform.scale(scale:t,child:Opacity(opacity:((t-.78)/.22).clamp(0.0,1.0).toDouble(),child:child)),child:Container(width:148,height:148,padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:const Color(0xffeaf7ff),borderRadius:BorderRadius.circular(42),boxShadow:const [BoxShadow(color:Color(0x5528c8ff),blurRadius:38,spreadRadius:3)]),child:const ContinuumMark(size:118))),
          const SizedBox(height:25),
          const Text('nainom.',style:TextStyle(fontFamily:'Jakarta',fontSize:48,fontWeight:FontWeight.w800,letterSpacing:-3,color:Colors.white)),
          const SizedBox(height:6),const Text('Your daily dose of care',style:TextStyle(fontFamily:'Manrope',color:Color(0xffd0eaff),fontSize:17,fontWeight:FontWeight.w600),textAlign:TextAlign.center),
          const SizedBox(height:44),
          SizedBox(width:126,child:LinearProgressIndicator(value:ready?1:null,minHeight:3,borderRadius:BorderRadius.circular(3),backgroundColor:Colors.white24,color:const Color(0xff54d9ff))),
          const SizedBox(height:14),Text(message,style:const TextStyle(color:Color(0xffc5e6ff),fontWeight:FontWeight.w600))
        ]))),
        const Positioned(bottom:18,left:16,right:16,child:Text('',textAlign:TextAlign.center,style:TextStyle(color:Color(0xffa1c8eb),fontSize:10,fontWeight:FontWeight.w700,letterSpacing:2.2)))
      ]);
    })));
  }
}
class StartupOrbit extends CustomPainter {
  final double t;const StartupOrbit(this.t);
  @override void paint(Canvas c,Size s){
    final center=Offset(s.width/2,s.height*.42); final r=math.min(s.width,s.height)*.45;
    final p=Paint()..style=PaintingStyle.stroke..strokeWidth=1.1..color=const Color(0x4476d8ff);
    for(var i=0;i<3;i++){c.drawCircle(center,r*(.75+i*.3),p);}
    p..strokeWidth=2..strokeCap=StrokeCap.round..color=const Color(0xff58ccff);
    c.drawArc(Rect.fromCircle(center:center,radius:r),-math.pi*.8,math.pi*1.35*t,false,p);
    for(var i=0;i<3;i++){final a=-math.pi*.8+math.pi*1.35*t+i*2.05;final o=center+Offset(math.cos(a)*r*(.75+i*.3),math.sin(a)*r*(.75+i*.3));c.drawCircle(o,3.5,Paint()..color=const Color(0xff87e3ff));}
  }
  @override bool shouldRepaint(covariant StartupOrbit old)=>old.t!=t;
}

class DailyHero extends StatelessWidget {
  final int done,total,remaining;final String day,next;
  const DailyHero({super.key,required this.done,required this.total,required this.remaining,required this.day,required this.next});
  @override Widget build(BuildContext context){
    final progress=total==0?0.0:done/total;
    return Container(clipBehavior:Clip.antiAlias,decoration:BoxDecoration(borderRadius:BorderRadius.circular(30),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xff073d91),Color(0xff0877d4),Color(0xff0b8cc0)]),boxShadow:const [BoxShadow(color:Color(0x22056bc1),blurRadius:22,offset:Offset(0,10))]),child:Stack(children:[
      const Positioned(top:-45,right:-55,child:OrbitDecoration()),
      Padding(padding:const EdgeInsets.all(22),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[const Icon(Icons.calendar_today_outlined,size:15,color:Color(0xffbfeaff)),const SizedBox(width:7),Expanded(child:Text(day,style:const TextStyle(color:Color(0xffd9f2ff),fontSize:12,fontWeight:FontWeight.w700)))]),
        const SizedBox(height:20),
        Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const CareText('Daily record',style:TextStyle(color:Color(0xffe0f3ff),fontSize:13,fontWeight:FontWeight.w700)),MotionValue(value:'$done / $total',style:const TextStyle(fontFamily:'Jakarta',color:Colors.white,fontSize:37,fontWeight:FontWeight.w800,letterSpacing:-1.8)),CareText(total==0?'No doses scheduled':'Doses logged',style:const TextStyle(color:Colors.white,fontSize:13))])),const SizedBox(width:12),
        SizedBox(width:90,height:90,child:TweenAnimationBuilder<double>(tween:Tween(end:progress),duration:MotionCore.duration(context,650),curve:Curves.easeOutCubic,builder:(_,v,__)=>Stack(alignment:Alignment.center,children:[CustomPaint(size:const Size(90,90),painter:ProgressOrbit(v)),Text(total==0?'—':'${(v*100).round()}%',style:const TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w800))]))) ]),
        const SizedBox(height:22),
        Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:const Color(0x22ffffff),borderRadius:BorderRadius.circular(18),border:Border.all(color:Colors.white24)),child:Row(children:[const Icon(Icons.schedule_rounded,color:Colors.white,size:22),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[CareText(remaining==0?'Schedule overview':'Next unlogged entry',style:const TextStyle(color:Color(0xffdcf1ff),fontSize:11,fontWeight:FontWeight.w600)),Text(next,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800),maxLines:2,overflow:TextOverflow.ellipsis)]))]))
      ]))
    ]));
  }
}
class ProgressOrbit extends CustomPainter{
  final double fraction;const ProgressOrbit(this.fraction);
  @override void paint(Canvas c,Size s){
    final center=Offset(s.width/2,s.height/2),radius=s.shortestSide/2-9;
    final rect=Rect.fromCircle(center:center,radius:radius);
    final p=Paint()..style=PaintingStyle.stroke..strokeWidth=7..strokeCap=StrokeCap.round..color=Colors.white24;
    c.drawCircle(center,radius,p);
    if(fraction>0){p.color=const Color(0xffb0f3ff);c.drawArc(rect,-math.pi/2,2*math.pi*fraction,false,p);}
    p..strokeWidth=1..color=Colors.white24;c.drawCircle(center,radius-10,p);
  }
  @override bool shouldRepaint(covariant ProgressOrbit old)=>old.fraction!=fraction;
}
class CareNav extends StatelessWidget {
 final int selected;final ValueChanged<int> onChange;final VoidCallback? onAdd;final bool keepAddSlot;
 const CareNav({super.key,required this.selected,required this.onChange,this.onAdd,this.keepAddSlot=false});
 static const labels=['Today','Meds','Safety','Library','More'];
 static const icons=[Icons.home_outlined,Icons.medication_outlined,Icons.shield_outlined,Icons.menu_book_outlined,Icons.grid_view_rounded];
 static const active=[Icons.home_rounded,Icons.medication_rounded,Icons.shield_rounded,Icons.menu_book_rounded,Icons.grid_view_rounded];
 @override Widget build(BuildContext context){
  final c=Theme.of(context).colorScheme;
  final hasAdd=onAdd!=null||keepAddSlot;
  final count=hasAdd?6:5;
  final entries=<int>[0,1,if(hasAdd)-1,2,3,4];
  Widget item(int i,{required bool expanded}){
   final isAdd=i==-1,chosen=i==selected;
   final label=isAdd?'Add':labels[i];
   final enabled=!isAdd||onAdd!=null;
   final content=Padding(padding:const EdgeInsets.symmetric(horizontal:2,vertical:4),child:Column(mainAxisSize:MainAxisSize.min,children:[
    SizedBox(height:36,child:Center(child:isAdd?Container(width:36,height:36,decoration:BoxDecoration(gradient:enabled?LinearGradient(colors:[StyleScope.of(context).colors.mid,StyleScope.of(context).colors.deep]):null,color:enabled?null:c.outlineVariant,borderRadius:BorderRadius.circular(12)),child:Icon(Icons.add_rounded,color:enabled?Colors.white:c.onSurfaceVariant,size:25)):Icon(chosen?active[i]:icons[i],key:ValueKey('nav-icon-$i'),color:chosen?c.primary:c.onSurfaceVariant,size:23))),
    const SizedBox(height:3),
    CareText(label,textAlign:TextAlign.center,maxLines:expanded?2:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:11,fontWeight:chosen||isAdd?FontWeight.w800:FontWeight.w600,color:chosen||isAdd&&enabled?c.primary:c.onSurfaceVariant))
   ]));
   return Semantics(key:ValueKey('nav-item-$i'),button:true,enabled:enabled,selected:!isAdd&&chosen,label:isAdd?'Add medicine':tr(context,label),child:enabled?MotionSurface(radius:BorderRadius.circular(16),onTap:(){if(isAdd){onAdd!();}else if(!chosen){navigationHaptic(context);onChange(i);}},child:content):content);
  }
  return SafeArea(top:false,child:Padding(padding:const EdgeInsets.fromLTRB(9,4,9,7),child:GlassPanel(radius:24,padding:const EdgeInsets.all(5),child:LayoutBuilder(builder:(context,box){
   final accessible=box.maxWidth/count<44||MediaQuery.textScalerOf(context).scale(1)>1.45;
   if(accessible)return Wrap(runSpacing:4,children:[for(final i in entries)SizedBox(width:box.maxWidth/3,child:DecoratedBox(decoration:BoxDecoration(color:i==selected?c.primaryContainer:Colors.transparent,borderRadius:BorderRadius.circular(16)),child:item(i,expanded:true)))]);
   return Stack(clipBehavior:Clip.hardEdge,children:[
    Positioned(left:0,right:0,top:4,height:36,child:GelIndicator(key:const ValueKey('nav-gel'),slot:entries.indexOf(selected),count:count,height:32)),
    Row(crossAxisAlignment:CrossAxisAlignment.start,children:[for(final i in entries)Expanded(child:item(i,expanded:false))])
   ]);
  }))));
 }
}
class QuickAction extends StatelessWidget{
  final String label; final IconData icon; final VoidCallback? onTap;
  const QuickAction({super.key,required this.label,required this.icon,required this.onTap});
  @override Widget build(BuildContext context){
    final c=Theme.of(context).colorScheme;
    final content=Padding(padding:const EdgeInsets.symmetric(horizontal:7,vertical:15),child:Column(children:[
      Container(width:43,height:43,decoration:BoxDecoration(color:c.primaryContainer,borderRadius:BorderRadius.circular(15),gradient:onTap==null?null:LinearGradient(colors:[Color.lerp(c.primaryContainer,Colors.white,.18)!,c.primaryContainer],begin:Alignment.topLeft,end:Alignment.bottomRight)),child:Icon(icon,color:onTap==null?c.onSurfaceVariant:c.onPrimaryContainer)),
      const SizedBox(height:8),CareText(label,textAlign:TextAlign.center,style:Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight:FontWeight.w800,color:onTap==null?c.onSurfaceVariant:null))
    ]));
    return Entrance(child:GlassPanel(child:onTap==null?Semantics(enabled:false,child:content):MotionSurface(onTap:onTap!,child:content)));
  }
}
