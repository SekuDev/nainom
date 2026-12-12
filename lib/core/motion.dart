import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
  @override Widget build(BuildContext context)=>AnimatedSwitcher(duration:MotionCore.duration(context,300),transitionBuilder:(child,a)=>FadeTransition(opacity:a,child:ScaleTransition(scale:Tween<double>(begin:.94,end:1).animate(CurvedAnimation(parent:a,curve:Curves.easeOutCubic)),child:child)),child:Text(value,key:ValueKey(value),style:style));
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
class _MotionSurfaceState extends State<MotionSurface> {
  bool down=false;
  void press(bool v){if(mounted&&v!=down)setState(()=>down=v);}
  @override Widget build(BuildContext context)=>TweenAnimationBuilder<double>(tween:Tween(end:(down && !MediaQuery.disableAnimationsOf(context)) ? 1.0 : 0.0),duration:MotionCore.duration(context,down?125:340),curve:down?Curves.easeOutCubic:Curves.easeOutBack,builder:(context,t,child)=>Transform(transform:Matrix4.diagonal3Values(1-.035*t,1-.055*t,1),alignment:Alignment.center,child:child),child:Material(type:MaterialType.transparency,child:InkWell(borderRadius:widget.radius,onTap:widget.onTap,onHighlightChanged:press,child:widget.child)));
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
 @override void didUpdateWidget(covariant ActivePageMotion old){super.didUpdateWidget(old);if(widget.active&&!old.active){final duration=MotionCore.duration(context,240);if(duration==Duration.zero){c.value=1;}else{c.duration=duration;c.forward(from:0);}}else if(!widget.active){c.stop();c.value=1;}}
 @override void dispose(){c.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>AnimatedBuilder(animation:c,child:widget.child,builder:(context,child){final t=Curves.easeOutCubic.transform(c.value);return Transform.translate(offset:Offset(0,7*(1-t)),child:child);});
}
