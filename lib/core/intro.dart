import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'motion.dart';

class ContinuumIntro extends StatefulWidget{
  final String message;final bool reduced;
  const ContinuumIntro({super.key,required this.message,this.reduced=false});
  @override State<ContinuumIntro> createState()=>_ContinuumIntroState();
}
class _ContinuumIntroState extends State<ContinuumIntro> with SingleTickerProviderStateMixin{
  late final AnimationController motion;
  @override void initState(){super.initState();motion=AnimationController(vsync:this,duration:const Duration(milliseconds:2200));}
  @override void didChangeDependencies(){super.didChangeDependencies();if(widget.reduced||MediaQuery.disableAnimationsOf(context)){motion.stop();motion.value=1;}else if(motion.value==0){motion.forward();}}
  @override void didUpdateWidget(covariant ContinuumIntro old){super.didUpdateWidget(old);if(widget.reduced&&!old.reduced){motion.stop();motion.value=1;}}
  @override void dispose(){motion.dispose();super.dispose();}
  double phase(double t,double a,double b)=>Curves.easeOutCubic.transform(((t-a)/(b-a)).clamp(0.0,1.0).toDouble());
  @override Widget build(BuildContext context)=>Scaffold(backgroundColor:const Color(0xff061934),body:SafeArea(child:AnimatedBuilder(animation:motion,builder:(context,_){
    final t=motion.value,mark=phase(t,.08,.52),word=phase(t,.36,.75),tag=phase(t,.58,.91);
    return Stack(fit:StackFit.expand,children:[
      const DecoratedBox(decoration:BoxDecoration(gradient:RadialGradient(center:Alignment(0,-.23),radius:1.25,colors:[Color(0xff175fa2),Color(0xff0a2c53),Color(0xff06152c)]))),
      RepaintBoundary(child:CustomPaint(painter:_IntroField(t))),
      Center(child:SingleChildScrollView(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[
        Opacity(opacity:mark,child:Transform(transform:Matrix4.identity()..setEntry(3,2,.001)..rotateY(.23*(1-mark))..scale(.78+.22*mark),alignment:Alignment.center,child:Container(width:164,height:164,padding:const EdgeInsets.all(14),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Colors.white,Color(0xffd9f3ff)],begin:Alignment.topLeft,end:Alignment.bottomRight),borderRadius:BorderRadius.circular(46),boxShadow:[BoxShadow(color:const Color(0xff51ccff).withOpacity(.13+.22*mark),blurRadius:38,spreadRadius:3)]),child:const ContinuumMark(size:136)))),
        const SizedBox(height:28),
        Opacity(opacity:word,child:Transform.translate(offset:Offset(0,18*(1-word)),child:ShaderMask(shaderCallback:(rect)=>LinearGradient(begin:Alignment(-1.8+3.6*t,0),end:Alignment(-.6+3.6*t,0),colors:const [Colors.white,Color(0xffa5eaff),Colors.white]).createShader(rect),child:const Text('nainom.',style:TextStyle(fontFamily:'Jakarta',fontSize:54,fontWeight:FontWeight.w800,letterSpacing:-3.5,color:Colors.white))))),
        const SizedBox(height:4),Opacity(opacity:tag,child:const Text('Your daily dose of care',textAlign:TextAlign.center,style:TextStyle(color:Color(0xffd0eaff),fontSize:17,fontWeight:FontWeight.w600))),
        const SizedBox(height:42),
        Row(mainAxisAlignment:MainAxisAlignment.center,children:[for(var i=0;i<3;i++)Container(margin:const EdgeInsets.symmetric(horizontal:4),width:8+5*math.sin(math.pi*phase(t,i*.1,.8+i*.05)),height:8,decoration:BoxDecoration(color:Color.lerp(const Color(0xff487caf),const Color(0xffa1eaff),phase(t,i*.15,.95)),borderRadius:BorderRadius.circular(12)))]),
        const SizedBox(height:14),Semantics(liveRegion:true,child:Text(widget.message,textAlign:TextAlign.center,style:const TextStyle(color:Color(0xffbfe4ff),fontWeight:FontWeight.w600)))
      ]))),
      const Positioned(bottom:16,left:20,right:20,child:Text('CARE  •  CLARITY  •  CONTINUITY',textAlign:TextAlign.center,style:TextStyle(color:Color(0xffa0c6ed),fontSize:10,fontWeight:FontWeight.w700,letterSpacing:1.7)))
    ]);
  })));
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
