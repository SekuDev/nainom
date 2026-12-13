import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'motion.dart';
import 'fluid_field.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ContinuumIntro extends StatefulWidget{
  static const durationMs=3000;
  final String message;final bool reduced;
  const ContinuumIntro({super.key,required this.message,this.reduced=false});
  @override State<ContinuumIntro> createState()=>_ContinuumIntroState();
}
class _ContinuumIntroState extends State<ContinuumIntro> with SingleTickerProviderStateMixin{
  late final AnimationController motion;
  @override void initState(){super.initState();motion=AnimationController(vsync:this,duration:const Duration(milliseconds:ContinuumIntro.durationMs));}
  @override void didChangeDependencies(){super.didChangeDependencies();if(widget.reduced||MediaQuery.disableAnimationsOf(context)){motion.stop();motion.value=1;}else if(motion.value==0){motion.forward();}}
  @override void didUpdateWidget(covariant ContinuumIntro old){super.didUpdateWidget(old);if(widget.reduced&&!old.reduced){motion.stop();motion.value=1;}}
  @override void dispose(){motion.dispose();super.dispose();}
  double phase(double t,double a,double b)=>Curves.easeOutCubic.transform(((t-a)/(b-a)).clamp(0.0,1.0).toDouble());
  @override Widget build(BuildContext context)=>Scaffold(backgroundColor:const Color(0xff061934),body:SafeArea(child:AnimatedBuilder(animation:motion,builder:(context,_){
    final t=motion.value,word=phase(t,.55,.92),stage=phase(t,0,.27),assembled=phase(t,.65,.95);
    return Stack(fit:StackFit.expand,children:[
      const DecoratedBox(decoration:BoxDecoration(gradient:RadialGradient(center:Alignment(0,-.12),radius:1.0,colors:[Color(0xff286cc1),Color(0xff124582),Color(0xff0b2852),Color(0xff061934)]))),
      FluidField(phase:t),
      RepaintBoundary(child:CustomPaint(painter:_IntroField(t))),
      Center(child:SingleChildScrollView(padding:const EdgeInsets.all(20),child:Column(mainAxisSize:MainAxisSize.min,children:[
        LayoutBuilder(builder:(context,box){final size=math.min(270.0,box.maxWidth*.82);return SizedBox(width:size,height:size,child:Stack(fit:StackFit.expand,children:[
          IgnorePointer(child:CustomPaint(painter:_PrismStage(stage,assembled,t))),
          Padding(padding:EdgeInsets.all(size*.10),child:Stack(fit:StackFit.expand,children:[
            if(t<.15)Opacity(opacity:(1-t/.15).clamp(0.0,1.0).toDouble()*.24,child:const ContinuumMark(size:160)),
            for(var n=0;n<6;n++)_AssemblyPart(index:n,progress:phase(t,[.07,.19,.31,.43,.54,.65][n],[.32,.46,.58,.69,.79,.88][n])),
          ])),
          IgnorePointer(child:CustomPaint(painter:_AssemblyLight(phase(t,.71,.96))))
        ]));}),
        const SizedBox(height:18),
        Opacity(opacity:.35+.65*word,child:Transform.translate(offset:Offset(0,12*(1-word)),child:Transform.scale(scale:.96+.04*word,child:const Text('nainom.',style:TextStyle(fontFamily:'Jakarta',fontSize:51,fontWeight:FontWeight.w800,letterSpacing:-3,color:Colors.white))))),
      ]))),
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

class _PrismStage extends CustomPainter{
 final double reveal,settle,t;
 _PrismStage(this.reveal,this.settle,this.t);
 @override void paint(Canvas canvas,Size size){
  if(size.isEmpty)return;
  final center=Offset(size.width/2,size.height/2);
  final r=math.min(size.width,size.height)*(.42+.035*settle);
  final disk=Rect.fromCircle(center:center,radius:r);
  final shadow=Paint()..color=const Color(0xff06376a).withOpacity(.17*reveal);
  canvas.drawCircle(center+Offset(0,10*reveal),r,shadow);
  final p=Paint()..shader=RadialGradient(center:const Alignment(-.35,-.65),radius:1.1,colors:[Colors.white.withOpacity(.9*reveal),const Color(0xffd8f5ff).withOpacity(.75*reveal),const Color(0xff82ceff).withOpacity(.42*reveal)]).createShader(disk);
  canvas.drawCircle(center,r,p);
  p..shader=null..style=PaintingStyle.stroke..strokeWidth=1.4..color=Colors.white.withOpacity(.7*reveal);
  canvas.drawCircle(center,r,p);
  p..strokeWidth=3..strokeCap=StrokeCap.round..color=Colors.white.withOpacity(.76*reveal);
  canvas.drawArc(disk.deflate(5),-math.pi*.93,math.pi*.64,false,p);
  p..strokeWidth=1.5..color=const Color(0xffb7f3ff).withOpacity(.8*reveal);
  canvas.drawArc(disk.inflate(7),-math.pi/2+t*math.pi,math.pi*.86*reveal,false,p);
 }
 @override bool shouldRepaint(covariant _PrismStage old)=>old.reveal!=reveal||old.settle!=settle||old.t!=t;
}
class _AssemblyLight extends CustomPainter{
 final double t;_AssemblyLight(this.t);
 @override void paint(Canvas canvas,Size size){
  if(t<=0||t>=1||size.isEmpty)return;
  final rect=Offset.zero&size;
  final center=rect.center,r=math.min(size.width,size.height)*.455;
  canvas.save();canvas.clipPath(Path()..addOval(Rect.fromCircle(center:center,radius:r)));
  final x=-size.width*.6+size.width*1.8*t;
  final light=Rect.fromLTWH(x,0,size.width*.32,size.height);
  final p=Paint()..shader=LinearGradient(colors:[Colors.transparent,Colors.white.withOpacity(.34*math.sin(math.pi*t)),Colors.transparent]).createShader(light);
  canvas.save();canvas.translate(center.dx,center.dy);canvas.rotate(.23);canvas.translate(-center.dx,-center.dy);canvas.drawRect(light.inflate(0),p);canvas.restore();canvas.restore();
 }
 @override bool shouldRepaint(covariant _AssemblyLight old)=>old.t!=t;
}
