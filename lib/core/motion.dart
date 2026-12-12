import 'package:flutter/material.dart';

class MotionCore {
  static Duration duration(BuildContext context, [int ms=240]) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : Duration(milliseconds:ms);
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
  @override Widget build(BuildContext context)=>ClipRRect(borderRadius:BorderRadius.circular(size*.24),child:Image.asset('assets/continuum.jpg',width:size,height:size,fit:BoxFit.cover,semanticLabel:'Nainom Continuum'));
}
