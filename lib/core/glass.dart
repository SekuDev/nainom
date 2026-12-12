import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'motion.dart';

class GlassPanel extends StatelessWidget {
 final Widget child;final double radius;final bool blur;final EdgeInsetsGeometry padding;
 const GlassPanel({super.key,required this.child,this.radius=24,this.blur=false,this.padding=EdgeInsets.zero});
 @override Widget build(BuildContext context){
 final c=Theme.of(context).colorScheme,dark=c.brightness==Brightness.dark;
 final r=BorderRadius.circular(radius);
 final content=DecoratedBox(decoration:BoxDecoration(borderRadius:r,gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[c.surface.withOpacity(blur ? .86 : 1),Color.lerp(c.surface,c.primaryContainer,dark ? .26 : .35)!.withOpacity(blur ? .92 : 1)]),border:Border.all(color:dark?c.outline:Colors.white.withOpacity(.95)),boxShadow:[BoxShadow(color:c.primary.withOpacity(dark ? .05 : .09),blurRadius:16,offset:const Offset(0,6))]),child:Padding(padding:padding,child:child));
 return blur?ClipRRect(borderRadius:r,child:BackdropFilter(filter:ui.ImageFilter.blur(sigmaX:12,sigmaY:12),child:content)):content;
 }
}
class GelIndicator extends StatefulWidget{
 final int slot,count;
 const GelIndicator({super.key,required this.slot,required this.count});
 @override State<GelIndicator> createState()=>_GelIndicatorState();
}
class _GelIndicatorState extends State<GelIndicator> with SingleTickerProviderStateMixin{
 late final AnimationController position;
 @override void initState(){super.initState();position=AnimationController.unbounded(vsync:this,value:widget.slot.toDouble());}
 @override void didChangeDependencies(){super.didChangeDependencies();if(MediaQuery.disableAnimationsOf(context)){position.stop();position.value=widget.slot.toDouble();}}
 @override void didUpdateWidget(covariant GelIndicator old){
  super.didUpdateWidget(old);
  if(old.slot==widget.slot&&old.count==widget.count)return;
  final goal=widget.slot.toDouble();
  if(MediaQuery.disableAnimationsOf(context)||old.count!=widget.count){position.stop();position.value=goal;return;}
  final factor=MotionIntensity.of(context);
  final spring=SpringDescription(mass:1,stiffness:220/(factor*factor),damping:25/factor);
  position.animateWith(SpringSimulation(spring,position.value,goal,position.velocity.clamp(-15.0,15.0).toDouble(),tolerance:const Tolerance(distance:.003,velocity:.003)));
 }
 @override void dispose(){position.dispose();super.dispose();}
 @override Widget build(BuildContext context){
  final c=Theme.of(context).colorScheme;
  return IgnorePointer(child:AnimatedBuilder(animation:position,builder:(context,_)=>CustomPaint(painter:_GelPainter(position.value.clamp(0.0,(widget.count-1).toDouble()).toDouble(),widget.slot.toDouble(),widget.count,c.primary,c.primaryContainer,c.brightness==Brightness.dark))));
 }
}
class _GelPainter extends CustomPainter {
 final double pos,target;final int count;final Color color,soft;final bool dark;
 _GelPainter(this.pos,this.target,this.count,this.color,this.soft,this.dark);
 @override void paint(Canvas canvas,Size s){
 if(s.isEmpty)return;
 final cell=s.width/count,delta=(target-pos).abs().clamp(0.0,2.0).toDouble(),x=(pos+.5)*cell;
 final w=math.min(cell*1.08,cell*.79+delta*cell*.15),h=32.0-delta*2;
 final rect=Rect.fromCenter(center:Offset(x,21),width:w,height:h);
 final rr=RRect.fromRectAndRadius(rect,Radius.circular(h/2));
 final p=Paint()..isAntiAlias=true;
 canvas.drawRRect(rr.shift(const Offset(0,2)),p..color=color.withOpacity(.12));
 p.shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color.lerp(soft,Colors.white,dark ? .14 : .72)!,soft,Color.lerp(soft,color,.26)!]).createShader(rect);
 canvas.drawRRect(rr,p);p.shader=null;p..color=Colors.white.withOpacity(dark ? .24 : .85)..style=PaintingStyle.stroke..strokeWidth=1;
 canvas.drawRRect(rr.deflate(.5),p);
 p..style=PaintingStyle.fill..shader=LinearGradient(colors:[Colors.white.withOpacity(.60),Colors.white.withOpacity(0)],begin:Alignment.topCenter,end:Alignment.bottomCenter).createShader(rect);
 canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(rect.left+5,rect.top+3,math.max(0.0,w-10),h*.36),const Radius.circular(10)),p);
 }
 @override bool shouldRepaint(covariant _GelPainter old)=>old.pos!=pos||old.target!=target||old.count!=count||old.color!=color||old.soft!=soft||old.dark!=dark;
}
class GlassSection extends StatefulWidget {
 final String title,subtitle;final Widget child;final IconData icon;
 const GlassSection({super.key,required this.title,required this.subtitle,required this.child,this.icon=Icons.article_outlined});
 @override State<GlassSection> createState()=>_GlassSectionState();
}
class _GlassSectionState extends State<GlassSection>{
 bool open=false;
 @override Widget build(BuildContext context){
 final c=Theme.of(context).colorScheme;
 return GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 Semantics(button:true,child:MotionSurface(onTap:()=>setState(()=>open=!open),child:Padding(padding:const EdgeInsets.all(15),child:Row(children:[
 Container(width:42,height:42,decoration:BoxDecoration(color:c.primaryContainer,borderRadius:BorderRadius.circular(14)),child:Icon(widget.icon,color:c.onPrimaryContainer)),
 const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(widget.title,style:Theme.of(context).textTheme.titleMedium),Text(widget.subtitle,style:Theme.of(context).textTheme.bodySmall)])),
 AnimatedRotation(turns:open ? .5 : 0.0,duration:MotionCore.duration(context,260),curve:Curves.easeOutCubic,child:const Icon(Icons.keyboard_arrow_down_rounded))
 ])))),
 AnimatedSize(duration:MotionCore.duration(context,310),curve:Curves.easeOutCubic,alignment:Alignment.topCenter,child:open?Padding(padding:const EdgeInsets.fromLTRB(16,0,16,18),child:widget.child):const SizedBox.shrink())
 ]));
 }
}
class GlassBackdrop extends StatelessWidget{
 final Widget child;const GlassBackdrop({super.key,required this.child});
 @override Widget build(BuildContext context){
 final dark=Theme.of(context).brightness==Brightness.dark;
 return Stack(fit:StackFit.expand,children:[
 const SizedBox.expand(),
 IgnorePointer(child:DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:dark?[const Color(0xff071525),const Color(0xff102d47),const Color(0xff071525)]:[const Color(0xffe0efff),const Color(0xfff8fbff),const Color(0xffe1f4fa)])))),
 child
 ]);
 }
}
