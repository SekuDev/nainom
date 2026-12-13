import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'style.dart';

class MotionCore {
  static Duration duration(BuildContext context, [int ms=240]) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : Duration(milliseconds:(ms*MotionIntensity.of(context)).round());
  static const curve = Curves.easeOutCubic;
}

class MotionPress extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const MotionPress({super.key,required this.child,required this.onTap});
  @override State<MotionPress> createState()=>_MotionPressState();
}
class _MotionPressState extends State<MotionPress> {
  bool down=false;
  @override Widget build(BuildContext context)=>Semantics(button:true,child:GestureDetector(
    onTap:widget.onTap,onTapDown:(_)=>setState(()=>down=true),
    onTapUp:(_)=>setState(()=>down=false),onTapCancel:()=>setState(()=>down=false),
    child:AnimatedScale(scale:down && !MediaQuery.disableAnimationsOf(context)?0.98:1,duration:MotionCore.duration(context,120),child:widget.child)));
}

class ContinuumMark extends StatelessWidget {
  final double size;
  const ContinuumMark({super.key,this.size=52});
  @override Widget build(BuildContext context)=>SvgPicture.asset('assets/continuum.svg',width:size,height:size,fit:BoxFit.contain,semanticsLabel:'Nainom Continuum');
}

class MotionValue extends StatelessWidget{
  final String value; final TextStyle? style;
  const MotionValue({super.key,required this.value,this.style});
  @override Widget build(BuildContext context)=>TweenAnimationBuilder<double>(key:ValueKey(value),tween:Tween(begin:0,end:1),duration:MotionCore.duration(context,300),curve:Curves.easeOutCubic,builder:(context,t,child)=>Transform.translate(offset:Offset(0,3*(1-t)),child:Transform.scale(scale:.96+.04*t,child:child)),child:Text(value,style:style));
}
class MotionStatus extends StatelessWidget{
  final bool active; final IconData normal,confirmed;
  const MotionStatus({super.key,required this.active,this.normal=Icons.schedule,this.confirmed=Icons.check_circle});
  @override Widget build(BuildContext context)=>AnimatedSwitcher(duration:MotionCore.duration(context,260),transitionBuilder:(child,a)=>ScaleTransition(scale:a,child:child),child:Icon(active?confirmed:normal,key:ValueKey(active),color:active?Theme.of(context).colorScheme.primary:Theme.of(context).colorScheme.onSurfaceVariant));
}

// Shared press and navigation motion. Text entry remains outside animated wrappers.
class MotionSurface extends StatefulWidget {
  final Widget child; final VoidCallback onTap; final BorderRadius radius;
  const MotionSurface({super.key,required this.child,required this.onTap,this.radius=const BorderRadius.all(Radius.circular(22))});
  @override State<MotionSurface> createState()=>_MotionSurfaceState();
}
class _MotionSurfaceState extends State<MotionSurface> with SingleTickerProviderStateMixin {
 late final AnimationController pressure;
 bool down=false;
 Offset anchor=Offset.zero;
 @override void initState(){super.initState();pressure=AnimationController.unbounded(vsync:this,value:0);}
 @override void didChangeDependencies(){super.didChangeDependencies();if(MediaQuery.disableAnimationsOf(context)){pressure.stop();pressure.value=0;}}
 @override void dispose(){pressure.dispose();super.dispose();}
 void press(bool value){
  if(!mounted||down==value)return;
  down=value;
  if(MediaQuery.disableAnimationsOf(context)){pressure.stop();pressure.value=0;return;}
  final factor=MotionIntensity.of(context);
  if(value){pressure.animateTo(1,duration:MotionCore.duration(context,105),curve:Curves.easeOutCubic);}
  else{
   final spring=SpringDescription(mass:1,stiffness:340/(factor*factor),damping:19/factor);
   pressure.animateWith(SpringSimulation(spring,pressure.value,0,0,tolerance:const Tolerance(distance:.003,velocity:.003)));
  }
 }
 @override Widget build(BuildContext context)=>Listener(
  onPointerDown:(event){if(!MediaQuery.disableAnimationsOf(context)){final size=context.size;if(size!=null&&!size.isEmpty){setState(()=>anchor=Offset((event.localPosition.dx/size.width*2-1).clamp(-1.0,1.0).toDouble(),(event.localPosition.dy/size.height*2-1).clamp(-1.0,1.0).toDouble()));}}},
  child:AnimatedBuilder(animation:pressure,child:Material(type:MaterialType.transparency,child:InkWell(borderRadius:widget.radius,onTap:widget.onTap,onHighlightChanged:press,child:widget.child)),builder:(context,child){
   final t=MediaQuery.disableAnimationsOf(context)?0.0:pressure.value.clamp(-.25,1.15).toDouble()*StyleScope.of(context).pressDepth;
   return Transform(alignment:Alignment.center,transformHitTests:false,transform:Matrix4.identity()..setEntry(3,2,.001)..rotateX(-anchor.dy*.045*t)..rotateY(anchor.dx*.045*t)..scale(1-.033*t,1-.052*t),child:Stack(fit:StackFit.passthrough,alignment:Alignment.center,clipBehavior:Clip.none,children:[child!,if(t>0&&StyleScope.of(context).glossy)Positioned.fill(child:IgnorePointer(child:CustomPaint(painter:_ContactLight(anchor,t,widget.radius,Theme.of(context).colorScheme.primary))))]));
  }));
}

class MotionIntensity extends InheritedWidget {
 final double factor;
 const MotionIntensity({super.key,required this.factor,required super.child});
 static double of(BuildContext context)=>context.dependOnInheritedWidgetOfExactType<MotionIntensity>()?.factor??1;
 @override bool updateShouldNotify(covariant MotionIntensity old)=>old.factor!=factor;
}

class ActivePageMotion extends StatefulWidget{
 final bool active;final Widget child;
 const ActivePageMotion({super.key,required this.active,required this.child});
 @override State<ActivePageMotion> createState()=>_ActivePageMotionState();
}
class _ActivePageMotionState extends State<ActivePageMotion> with SingleTickerProviderStateMixin{
 late final AnimationController c;
 @override void initState(){super.initState();c=AnimationController(vsync:this,value:1,duration:const Duration(milliseconds:240));}
 @override void didChangeDependencies(){super.didChangeDependencies();if(MediaQuery.disableAnimationsOf(context)){c.stop();c.value=1;}}
 @override void didUpdateWidget(covariant ActivePageMotion old){super.didUpdateWidget(old);if(widget.active&&!old.active){final duration=MotionCore.duration(context,240);if(duration==Duration.zero){c.value=1;}else{c.duration=duration;c.forward(from:0);}}else if(!widget.active){c.stop();c.value=1;}}
 @override void dispose(){c.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>AnimatedBuilder(animation:c,child:widget.child,builder:(context,child){final t=Curves.easeOutCubic.transform(c.value);return Transform.translate(offset:Offset(0,7*(1-t)),child:child);});
}

class _ContactLight extends CustomPainter{
 final Offset anchor;final double pressure;final BorderRadius radius;final Color color;
 _ContactLight(this.anchor,this.pressure,this.radius,this.color);
 @override void paint(Canvas canvas,Size size){
  if(size.isEmpty)return;
  final rect=Offset.zero&size;
  final p=Paint()..shader=RadialGradient(center:Alignment(anchor.dx,anchor.dy),radius:.65,colors:[Colors.white.withOpacity((pressure*.16).clamp(0.0,.22).toDouble()),color.withOpacity((pressure*.045).clamp(0.0,.09).toDouble()),Colors.transparent]).createShader(rect);
  canvas.drawRRect(radius.toRRect(rect),p);
 }
 @override bool shouldRepaint(covariant _ContactLight old)=>old.anchor!=anchor||old.pressure!=pressure||old.radius!=radius||old.color!=color;
}
void navigationHaptic(BuildContext context){
 if(StyleScope.tactile(context)&&!MediaQuery.disableAnimationsOf(context))HapticFeedback.selectionClick();
}

class PrismPageTransitions extends PageTransitionsBuilder{
 const PrismPageTransitions();
 @override Widget buildTransitions<T>(PageRoute<T> route,BuildContext context,Animation<double> animation,Animation<double> secondaryAnimation,Widget child){
  if(MediaQuery.disableAnimationsOf(context))return child;
  final incoming=animation.drive(CurveTween(curve:Curves.easeOutCubic));
  return SlideTransition(position:Tween<Offset>(begin:const Offset(.065,0),end:Offset.zero).animate(incoming),child:ScaleTransition(scale:Tween<double>(begin:.985,end:1).animate(incoming),child:child));
 }
}
