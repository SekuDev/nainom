import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'motion.dart';
import 'style.dart';

class GlassPanel extends StatelessWidget {
 final Widget child;final double radius;final bool blur;final EdgeInsetsGeometry padding;
 const GlassPanel({super.key,required this.child,this.radius=24,this.blur=false,this.padding=EdgeInsets.zero});
 @override Widget build(BuildContext context){
 final c=Theme.of(context).colorScheme,dark=c.brightness==Brightness.dark;
 final style=StyleScope.of(context);
 final useBlur=blur&&style.glassSigma>0;
 final r=BorderRadius.circular(radius==24?style.surfaceRadius:radius);
 final base=style.material==4?Color.lerp(c.surface,c.primaryContainer,dark ? .25:.11)!:c.surface;
 final tint=Color.lerp(base,c.primaryContainer,dark?style.tint*.85:style.tint)!;
 final content=DecoratedBox(decoration:BoxDecoration(borderRadius:r,gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[base.withOpacity(useBlur ? .96:1),tint.withOpacity(useBlur ? .98:1)]),border:Border.all(color:style.glossy&&!dark?Colors.white.withOpacity(.98):c.outlineVariant),boxShadow:[BoxShadow(color:c.primary.withOpacity(dark ? .045:.055),blurRadius:style.glossy?13:7,offset:const Offset(0,5))]),child:Stack(fit:StackFit.passthrough,children:[
 if(style.glossy)Positioned(top:1,left:radius*.55,right:radius*.55,child:IgnorePointer(child:Container(height:1.5,decoration:BoxDecoration(gradient:LinearGradient(colors:[Colors.transparent,Colors.white.withOpacity(dark ? .17:.9),Colors.transparent]))))),
 Padding(padding:padding,child:child)
 ]));
 return useBlur?ClipRRect(borderRadius:r,child:BackdropFilter(filter:ui.ImageFilter.blur(sigmaX:style.glassSigma,sigmaY:style.glassSigma),child:content)):content;
 }
}
class GelIndicator extends StatefulWidget{
 final int slot,count;final double centerY,height;
 const GelIndicator({super.key,required this.slot,required this.count,this.centerY=.5,this.height=32}):assert(count>0),assert(slot>=0&&slot<count),assert(centerY>=0&&centerY<=1),assert(height>0);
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
  return IgnorePointer(child:AnimatedBuilder(animation:position,builder:(context,_)=>CustomPaint(painter:_GelPainter(position.value.clamp(0.0,(widget.count-1).toDouble()).toDouble(),widget.slot.toDouble(),widget.count,c.primary,c.primaryContainer,c.brightness==Brightness.dark,widget.centerY,widget.height))));
 }
}
class _GelPainter extends CustomPainter {
 final double pos,target;final int count;final Color color,soft;final bool dark;final double centerY,height;
 _GelPainter(this.pos,this.target,this.count,this.color,this.soft,this.dark,this.centerY,this.height);
 @override void paint(Canvas canvas,Size s){
 if(s.isEmpty)return;
 final cell=s.width/count,delta=(target-pos).abs().clamp(0.0,2.0).toDouble(),x=(pos+.5)*cell;
 final w=math.min(cell*1.08,cell*.79+delta*cell*.14),h=math.min(math.min(height,s.height-4),cell*.86)-delta*2;
 if(h<=0)return;
 final y=(s.height*centerY).clamp(h/2,s.height-h/2).toDouble();
 final rect=Rect.fromCenter(center:Offset(x,y),width:w,height:h);
 final tail=math.min(cell*.24,delta*cell*.14);
 final dir=(target-pos).sign;
 final left=rect.left-(dir>0?tail:0),right=rect.right+(dir<0?tail:0);
 final r=h/2,cy=rect.center.dy;
 final shape=Path()..moveTo(rect.left+r,rect.top)
 ..lineTo(rect.right-r,rect.top)
 ..cubicTo(rect.right-r*.2,rect.top,right,cy-r*.42,right,cy)
 ..cubicTo(right,cy+r*.42,rect.right-r*.2,rect.bottom,rect.right-r,rect.bottom)
 ..lineTo(rect.left+r,rect.bottom)
 ..cubicTo(rect.left+r*.2,rect.bottom,left,cy+r*.42,left,cy)
 ..cubicTo(left,cy-r*.42,rect.left+r*.2,rect.top,rect.left+r,rect.top)..close();
 final p=Paint()..isAntiAlias=true;
 canvas.save();canvas.clipRect(Offset.zero&s);canvas.save();canvas.translate(0,2);canvas.drawPath(shape,p..color=color.withOpacity(.12));canvas.restore();
 p.shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color.lerp(soft,Colors.white,dark ? .14 : .72)!,soft,Color.lerp(soft,color,.26)!]).createShader(rect);
 canvas.drawPath(shape,p);p.shader=null;p..color=Colors.white.withOpacity(dark ? .24 : .85)..style=PaintingStyle.stroke..strokeWidth=1;
 canvas.drawPath(shape,p);
 canvas.save();canvas.clipPath(shape);
 p..style=PaintingStyle.fill..shader=LinearGradient(colors:[Colors.white.withOpacity(.60),Colors.white.withOpacity(0)],begin:Alignment.topCenter,end:Alignment.bottomCenter).createShader(rect);
 canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(rect.left+5,rect.top+3,math.max(0.0,w-10),h*.36),const Radius.circular(10)),p);
 canvas.restore();canvas.restore();
 }
 @override bool shouldRepaint(covariant _GelPainter old)=>old.pos!=pos||old.target!=target||old.count!=count||old.color!=color||old.soft!=soft||old.dark!=dark||old.centerY!=centerY||old.height!=height;
}
class GlassSection extends StatefulWidget {
 final String title,subtitle;final Widget child;final IconData icon;final bool initiallyOpen;
 const GlassSection({super.key,required this.title,required this.subtitle,required this.child,this.icon=Icons.article_outlined,this.initiallyOpen=false});
 @override State<GlassSection> createState()=>_GlassSectionState();
}
class _GlassSectionState extends State<GlassSection>{
 late bool open=widget.initiallyOpen;
 @override Widget build(BuildContext context){
 final c=Theme.of(context).colorScheme;
 return GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 Semantics(button:true,expanded:open,child:MotionSurface(onTap:()=>setState(()=>open=!open),child:Padding(padding:const EdgeInsets.all(15),child:Row(children:[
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
 final dark=Theme.of(context).brightness==Brightness.dark,style=StyleScope.of(context);
 return Stack(fit:StackFit.expand,children:[
 Positioned.fill(child:IgnorePointer(child:RepaintBoundary(child:CustomPaint(painter:_Atmosphere(style,dark))))),
 child
 ]);
 }
}
class _Atmosphere extends CustomPainter{
 final CareStyle style;final bool dark;
 _Atmosphere(this.style,this.dark);
 @override void paint(Canvas c,Size s){
  final rect=Offset.zero&s;if(s.isEmpty)return;
  final base=dark?const Color(0xff081626):const Color(0xfff7faff);
  final tone=style.colors.mid;
  final p=Paint()..color=base;
  c.drawRect(rect,p);
  if(style.ambience==3)return;
  final blend=Color.lerp(base,tone,dark ? .18:.085)!;
  p.shader=RadialGradient(center:const Alignment(-.8,-.85),radius:1.2,colors:[blend,base]).createShader(rect);c.drawRect(rect,p);p.shader=null;
  if(style.ambience==0){
   p.shader=RadialGradient(center:const Alignment(.95,.55),radius:1.0,colors:[style.colors.light.withOpacity(dark ? .09:.23),Colors.transparent]).createShader(rect);c.drawRect(rect,p);
  }else if(style.ambience==1){
   p..style=PaintingStyle.stroke..color=tone.withOpacity(dark ? .12:.08)..strokeWidth=1;
   final center=Offset(s.width*.94,s.height*.18);
   for(var n=0;n<5;n++)c.drawCircle(center,s.width*(.25+n*.15),p);
  }else{
   final path=Path()..moveTo(0,s.height*.66)..cubicTo(s.width*.35,s.height*.37,s.width*.74,s.height*.94,s.width,s.height*.6)..lineTo(s.width,s.height)..lineTo(0,s.height)..close();
   p..style=PaintingStyle.fill..color=tone.withOpacity(dark ? .08:.06);c.drawPath(path,p);
  }
 }
 @override bool shouldRepaint(covariant _Atmosphere old)=>old.dark!=dark||old.style.id!=style.id;
}
