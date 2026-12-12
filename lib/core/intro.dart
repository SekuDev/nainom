import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'motion.dart';
import 'fluid_field.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ContinuumIntro extends StatefulWidget{
  final String message;final bool reduced;
  const ContinuumIntro({super.key,required this.message,this.reduced=false});
  @override State<ContinuumIntro> createState()=>_ContinuumIntroState();
}
class _ContinuumIntroState extends State<ContinuumIntro> with SingleTickerProviderStateMixin{
  late final AnimationController motion;
  @override void initState(){super.initState();motion=AnimationController(vsync:this,duration:const Duration(milliseconds:2600));}
  @override void didChangeDependencies(){super.didChangeDependencies();if(widget.reduced||MediaQuery.disableAnimationsOf(context)){motion.stop();motion.value=1;}else if(motion.value==0){motion.forward();}}
  @override void didUpdateWidget(covariant ContinuumIntro old){super.didUpdateWidget(old);if(widget.reduced&&!old.reduced){motion.stop();motion.value=1;}}
  @override void dispose(){motion.dispose();super.dispose();}
  double phase(double t,double a,double b)=>Curves.easeOutCubic.transform(((t-a)/(b-a)).clamp(0.0,1.0).toDouble());
  @override Widget build(BuildContext context)=>Scaffold(backgroundColor:const Color(0xff061934),body:SafeArea(child:AnimatedBuilder(animation:motion,builder:(context,_){
    final t=motion.value,word=phase(t,.77,.98);
    return Stack(fit:StackFit.expand,children:[
      const DecoratedBox(decoration:BoxDecoration(gradient:RadialGradient(center:Alignment(0,-.1),radius:1.05,colors:[Color(0xffc7efff),Color(0xff46b9ef),Color(0xff0860bb),Color(0xff063278)]))),
      FluidField(phase:t),
      RepaintBoundary(child:CustomPaint(painter:_IntroField(t))),
      Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
        SizedBox(width:240,height:240,child:Stack(fit:StackFit.expand,children:[
          for(var i=0;i<6;i++)_AssemblyPart(index:i,progress:phase(t,[0.02,.16,.33,.48,.58,.69][i],[.27,.43,.60,.68,.83,.88][i])),
        ])),
        const SizedBox(height:12),
        Opacity(opacity:word,child:Transform.translate(offset:Offset(0,14*(1-word)),child:const Text('nainom.',style:TextStyle(fontFamily:'Jakarta',fontSize:51,fontWeight:FontWeight.w800,letterSpacing:-3,color:Color(0xff062e79))))),
      ]))),
      // Loading status is available to assistive technology, not extra visual copy.
      Positioned(top:0,left:0,child:Semantics(label:widget.message,liveRegion:true,child:const SizedBox.shrink()))
    ]);
  })));
}
class _AssemblyPart extends StatelessWidget{
  final int index;final double progress;
  const _AssemblyPart({required this.index,required this.progress});
  @override Widget build(BuildContext context)=>Opacity(opacity:progress,child:Transform.translate(offset:Offset((index.isEven?1:-1)*14*(1-progress),12*(1-progress)),child:Transform.scale(scale:.92+.08*progress,child:ClipRect(clipper:_AssemblyClip(progress,index==1||index==3),child:SvgPicture.asset('assets/assembly/part$index.svg',fit:BoxFit.contain,excludeFromSemantics:true)))));
}
class _AssemblyClip extends CustomClipper<Rect>{
  final double progress;final bool vertical;
  const _AssemblyClip(this.progress,this.vertical);
  @override Rect getClip(Size size)=>vertical?Rect.fromLTWH(0,0,size.width,size.height*progress):Rect.fromLTWH(0,0,size.width*progress,size.height);
  @override bool shouldReclip(covariant _AssemblyClip old)=>old.progress!=progress||old.vertical!=vertical;
}
class _IntroField extends CustomPainter{
  final double t;_IntroField(this.t);
  @override void paint(Canvas c,Size s){
    final o=Offset(s.width/2,s.height*.40),r=math.min(s.width,s.height)*.40;
    final p=Paint()..style=PaintingStyle.stroke..strokeCap=StrokeCap.round;
    for(var i=0;i<4;i++){
      final radius=r*(.85+i*.32);
      p..color=const Color(0xff80d6ff).withOpacity(.09+i*.025)..strokeWidth=1;
      c.drawCircle(o,radius,p);
      p..color=const Color(0xff68d9ff).withOpacity(.25+.45*t)..strokeWidth=1.6;
      final a=-math.pi/2+i*.8+t*math.pi*1.2;
      c.drawArc(Rect.fromCircle(center:o,radius:radius),a,math.pi*(.15+.42*t),false,p);
      final dot=o+Offset(math.cos(a)*radius,math.sin(a)*radius);
      c.drawCircle(dot,3,Paint()..color=const Color(0xffc7f3ff));
    }
    for(var i=0;i<22;i++){
      final a=i*2.39996+t*.26,rad=r*(.85+(i%9)*.15);
      c.drawCircle(o+Offset(math.cos(a)*rad,math.sin(a)*rad),1.2+i%3*.45,Paint()..color=const Color(0xff91d7ff).withOpacity(.10+(i%4)*.07));
    }
    for(var j=0;j<3;j++){
      final wave=Path()..moveTo(0,s.height*.84+j*18);
      for(double x=0;x<=s.width;x+=4){wave.lineTo(x,s.height*.84+j*18+20*math.sin(x/s.width*math.pi*1.4+j*.8+t*1.1));}
      p..color=const Color(0xff4ac7fa).withOpacity(.15+j*.07)..strokeWidth=1.4;c.drawPath(wave,p);
    }
  }
  @override bool shouldRepaint(covariant _IntroField old)=>old.t!=t;
}
