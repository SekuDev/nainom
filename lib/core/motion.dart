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
  @override Widget build(BuildContext context)=>SizedBox.square(dimension:size,child:CustomPaint(painter:_ContinuumPainter()));
}
class _ContinuumPainter extends CustomPainter {
  @override void paint(Canvas canvas,Size size){
    canvas.save();canvas.scale(size.width/100,size.height/100);
    final paint=Paint()..style=PaintingStyle.stroke..strokeCap=StrokeCap.round;
    paint.color=const Color(0xff60a5fa);paint.strokeWidth=5;
    canvas.drawArc(const Rect.fromLTWH(7,7,86,86),0.25,5.2,false,paint);
    paint.color=const Color(0xff2563eb);paint.strokeWidth=17;paint.strokeJoin=StrokeJoin.round;
    canvas.drawPath(Path()..moveTo(30,70)..lineTo(30,32)..lineTo(70,70)..lineTo(70,32),paint);
    paint.color=const Color(0xffdbeafe);paint.strokeWidth=3;
    canvas.drawLine(const Offset(23,49),const Offset(37,49),paint);
    paint.color=Colors.white;paint.strokeWidth=3.8;
    canvas.drawPath(Path()..moveTo(64,34)..lineTo(69,39)..lineTo(77,29),paint);
    canvas.restore();
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}
