import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'motion.dart';
import 'style.dart';

/// A decorative, bounded runtime shader. Never draws over medication text.
class FluidField extends StatefulWidget {
 final double? phase;
 const FluidField({super.key,this.phase});
 @override State<FluidField> createState()=>_FluidFieldState();
}
class _FluidFieldState extends State<FluidField>{
 static Future<ui.FragmentProgram>? program;
 ui.FragmentShader? shader;
 @override void initState(){super.initState();load();}
 Future<void> load()async{
  try{
   final p=await(program??=ui.FragmentProgram.fromAsset('shaders/fluid_field.frag'));
   if(!mounted)return;
   final next=p.fragmentShader();
   setState(()=>shader=next);
  }catch(_){/* Keep the painter-based fallback on unsupported devices. */}
 }
 @override void dispose(){shader?.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>IgnorePointer(child:RepaintBoundary(child:widget.phase!=null?CustomPaint(painter:_FluidPainter(shader,widget.phase!,StyleScope.of(context).colors.light)):TweenAnimationBuilder<double>(tween:Tween(begin:0,end:1),duration:MotionCore.duration(context,1250),curve:Curves.easeOutCubic,builder:(context,t,_)=>CustomPaint(painter:_FluidPainter(shader,t,StyleScope.of(context).colors.light)))));
}
class _FluidPainter extends CustomPainter{
 final ui.FragmentShader? shader;final double phase;final Color light;
 _FluidPainter(this.shader,this.phase,this.light);
 @override void paint(Canvas c,Size s){
  if(s.isEmpty)return;
  final active=shader;
  if(active!=null){
    active.setFloat(0,s.width);active.setFloat(1,s.height);active.setFloat(2,phase);
    active.setFloat(3,light.red/255);active.setFloat(4,light.green/255);active.setFloat(5,light.blue/255);
    c.drawRect(Offset.zero&s,Paint()..shader=active);
  }else{
    final rect=Offset.zero&s;
    c.drawRect(rect,Paint()..shader=RadialGradient(center:Alignment(.85-.4*phase,-.65),radius:1.1,colors:[light.withOpacity(.20),Colors.transparent]).createShader(rect));
  }
 }
 @override bool shouldRepaint(covariant _FluidPainter old)=>old.shader!=shader||old.phase!=phase||old.light!=light;
}
