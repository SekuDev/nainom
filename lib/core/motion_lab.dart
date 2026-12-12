import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'language.dart';
import 'package:flutter/services.dart';
import 'motion.dart';
import 'design.dart';

const motionCatalog=<String>[
 '3D tilt','Number pop-in','Text state swaps','Confetti burst','Gooey plus reveal','Icon swap','Success check','Avatar group touch','Card stack touch','Error state shake','Input clear with dissolve','Skeleton loader and reveal','Text reveal','Shimmer text','Organic shimmer','Dropdown menu morph','Toast open/close','Like button','Learn more expansion','Checkbox check',
 'Spring physics','Shared-element transition','Staggered entrances','Elastic bottom sheet','Page morphing preview','Magnetic button','Dynamic gradient flow','Liquid progress','Frosted glass','Animated mesh gradient','Interactive particle field','Procedural wave','Gesture-driven transition','Synchronized haptics','Expandable card','Drag-and-drop reordering','Contextual ripple','Morphing navigation indicator','Timeline progression','Relationship graph','Dynamic chart transition','Orbital progress','Interactive visual walkthrough','Adaptive motion intensity'
];

class MotionLab extends StatefulWidget{
  final int initialEffect;
  const MotionLab({super.key,this.initialEffect=0});
  @override State<MotionLab> createState()=>_MotionLabState();
}
class _MotionLabState extends State<MotionLab> with SingleTickerProviderStateMixin{
  late final AnimationController c;
  final text=TextEditingController(text:'Sample text');
  int selected=0, run=0, tour=0;
  double intensity=1, drag=0;
  bool expanded=false,checked=false;
  List<String> order=['First','Second','Third'];
  @override void initState(){super.initState();selected=widget.initialEffect.clamp(0,motionCatalog.length-1).toInt();c=AnimationController(vsync:this,duration:const Duration(milliseconds:850),value:1);}
  @override void dispose(){c.dispose();text.dispose();super.dispose();}
  void play(){
    setState(()=>run++);
    if(MediaQuery.disableAnimationsOf(context)||intensity==0){c.value=1;return;}
    c.duration=Duration(milliseconds:(850*intensity).round().clamp(100,1700).toInt());c.forward(from:0);
  }
  Future<void> activate()async{
    if(selected==10){text.clear();}
    if(selected==15||selected==18||selected==34)setState(()=>expanded=!expanded);
    if(selected==17||selected==19)setState(()=>checked=!checked);
    if(selected==16){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('MotionCore toast preview')));}
    if(selected==33&&!MediaQuery.disableAnimationsOf(context)){await HapticFeedback.selectionClick();}
    if(selected==42)setState(()=>tour=(tour+1)%3);
    if(selected==21){
      await Navigator.of(context).push(MaterialPageRoute(builder:(context)=>Scaffold(appBar:AppBar(title:const Text('Shared element')),body:const Center(child:Hero(tag:'motion-shared',child:ContinuumMark(size:140))))));
      if(!mounted)return;
    }
    if(selected==23){
      await showModalBottomSheet<void>(context:context,showDragHandle:true,builder:(context)=>const SizedBox(height:220,child:Center(child:Text('Bottom-sheet motion preview'))));
      if(!mounted)return;
    }
    play();
  }
  @override Widget build(BuildContext context){
    final colors=Theme.of(context).colorScheme;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const SectionHero(eyebrow:'MOTIONCORE LAB',title:'44 motion effects',subtitle:'Try each effect. Some are demonstrations rather than integrated screen components.',icon:Icons.auto_awesome_outlined),
      const SizedBox(height:14),
      Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        CareText('Choose an effect',style:Theme.of(context).textTheme.titleLarge),
        const SizedBox(height:12),
        DropdownButtonFormField<int>(value:selected,isExpanded:true,decoration:const InputDecoration(labelText:'Effect catalogue'),items:List.generate(motionCatalog.length,(i)=>DropdownMenuItem(value:i,child:Text('${i+1}. ${motionCatalog[i]}',overflow:TextOverflow.ellipsis))),onChanged:(v){if(v==null)return;c.value=1;setState((){selected=v;expanded=false;checked=false;drag=0;text.text='Sample text';});}),
        const SizedBox(height:14),
        if(selected==10)TextField(controller:text,decoration:const InputDecoration(labelText:'Text to clear')),
        if(selected==21)const Center(child:Hero(tag:'motion-shared',child:ContinuumMark(size:70))),
        if(selected==35)SizedBox(height:170,child:ReorderableListView(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),onReorder:(a,b){setState((){if(b>a)b--;order.insert(b,order.removeAt(a));});},children:[for(final item in order)ListTile(key:ValueKey(item),title:Text(item),leading:const Icon(Icons.drag_indicator))])),
        if(selected==43)...[Text('Motion duration: ${(intensity*100).round()}%'),Slider(value:intensity,min:0,max:2,divisions:8,onChanged:(v)=>setState(()=>intensity=v))],
        if(selected==36)Material(color:colors.primaryContainer,borderRadius:BorderRadius.circular(18),child:InkWell(borderRadius:BorderRadius.circular(18),onTap:play,child:const Padding(padding:EdgeInsets.all(24),child:Center(child:Text('Tap for a real ripple'))))),
        if(selected!=35&&selected!=36&&selected!=21)GestureDetector(
          onPanUpdate:selected==25||selected==32||selected==30?(details)=>setState(()=>drag=(drag+details.delta.dx/160).clamp(-1.0,1.0).toDouble()):null,
          onPanEnd:selected==25||selected==32||selected==30?(_){setState(()=>drag=0);play();}:null,
          child:Container(height:172,clipBehavior:Clip.antiAlias,decoration:BoxDecoration(color:colors.primaryContainer.withOpacity(.46),borderRadius:BorderRadius.circular(22)),child:AnimatedBuilder(animation:c,builder:(context,_){
            final t=MediaQuery.disableAnimationsOf(context)?1.0:c.value;
            if(selected==0)return Center(child:Transform(transform:Matrix4.identity()..setEntry(3,2,.002)..rotateY(.45*math.sin(t*math.pi*2))..rotateX(.22*math.sin(t*math.pi)),alignment:Alignment.center,child:stageCard(colors,'3D tilt',Icons.medication_outlined)));
            if(selected==1)return Center(child:Transform.scale(scale:1+.35*math.sin(t*math.pi),child:Text('${run+1}',style:TextStyle(fontSize:64,fontWeight:FontWeight.w900,color:colors.primary))));
            if(selected==2||selected==5)return Center(child:Opacity(opacity:.25+.75*(2*t-1).abs(),child:stageCard(colors,selected==2?(t<.5?'Ready':'Updated'):'Icon swap',t<.5?Icons.schedule:Icons.check_circle_outline)));
            if(selected==9)return Center(child:Transform.translate(offset:Offset(10*math.sin(t*math.pi*8)*(1-t),0),child:stageCard(colors,'Sample validation',Icons.error_outline)));
            if(selected==10)return Center(child:Opacity(opacity:1-t,child:stageCard(colors,'Sample text',Icons.close)));
            if(selected==12)return Center(child:ClipRect(child:Align(alignment:Alignment.centerLeft,widthFactor:math.max(.02,t),child:Text('Care in every dose',maxLines:1,style:TextStyle(fontSize:22,fontWeight:FontWeight.bold,color:colors.primary)))));
            if(selected==13)return Center(child:ShaderMask(shaderCallback:(bounds)=>LinearGradient(colors:[colors.primary,Colors.white,colors.primary],stops:[0,.5,1],begin:Alignment(-2+4*t,0),end:Alignment(-1+4*t,0)).createShader(bounds),child:const Text('Nainom',style:TextStyle(fontSize:38,fontWeight:FontWeight.w900,color:Colors.white))));
            if(selected==15||selected==18||selected==34)return Center(child:AnimatedContainer(duration:MotionCore.duration(context),width:230,height:expanded?140:64,decoration:BoxDecoration(color:colors.surface,borderRadius:BorderRadius.circular(expanded?24:14)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(selected==15?'Menu':selected==18?'Learn more':'Expandable card',style:const TextStyle(fontWeight:FontWeight.bold)),if(expanded)...[const SizedBox(height:8),const Text('More information'),const Text('Additional details')]])));
            if(selected==17||selected==19)return Center(child:Transform.scale(scale:1+.25*math.sin(t*math.pi),child:Icon(selected==17?(checked?Icons.favorite:Icons.favorite_border):(checked?Icons.check_box:Icons.check_box_outline_blank),size:70,color:colors.primary)));
            if(selected==20)return Center(child:Transform.translate(offset:Offset(0,22*(1-Curves.elasticOut.transform(t))),child:stageCard(colors,'Spring',Icons.bolt)));
            if(selected==24)return Center(child:Transform.scale(scale:.8+.2*t,child:AnimatedContainer(duration:MotionCore.duration(context),width:210,height:110,decoration:BoxDecoration(color:colors.surface,borderRadius:BorderRadius.circular(12+24*t)),child:const Center(child:Text('Page morph preview')))));
            if(selected==25)return Center(child:Transform.translate(offset:Offset(60*drag,0),child:stageCard(colors,'Drag toward me',Icons.touch_app)));
            if(selected==28)return Stack(children:[Positioned.fill(child:DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(colors:[colors.primary,colors.tertiary],begin:Alignment(-1+2*t,-1),end:Alignment(1,1))))),Center(child:ClipRRect(borderRadius:BorderRadius.circular(18),child:BackdropFilter(filter:ui.ImageFilter.blur(sigmaX:8,sigmaY:8),child:Container(width:190,height:88,color:Colors.white.withOpacity(.30),alignment:Alignment.center,child:const Text('Frosted glass',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold))))))]);
            if(selected==32)return Center(child:Transform.translate(offset:Offset(90*drag,0),child:stageCard(colors,'Drag horizontally',Icons.swipe)));
            if(selected==33)return Center(child:Transform.scale(scale:1+.12*math.sin(t*math.pi),child:stageCard(colors,'Haptic preview',Icons.vibration)));
            if(selected==42)return Center(child:stageCard(colors,['1 • Explore','2 • Try an action','3 • Review'][tour],Icons.school_outlined));
            if(selected==43)return Center(child:Transform.scale(scale:1+.24*math.sin(t*math.pi),child:stageCard(colors,'Adaptive intensity',Icons.speed)));
            return CustomPaint(painter:EffectPainter(mode:selected,t:t,drag:drag,primary:colors.primary,accent:colors.secondary,background:colors.surface),child:const SizedBox.expand());
          })),
        ),
        const SizedBox(height:14),
        FilledButton.icon(onPressed:activate,icon:const Icon(Icons.play_arrow_rounded),label:Text(selected==21?'Open shared element':selected==23?'Open sheet':selected==42?'Next tutorial step':'Play / interact')),
        const SizedBox(height:8),Text(MediaQuery.disableAnimationsOf(context)?'Reduced motion is enabled.':'Tap play; drag effects respond to horizontal touch.',style:Theme.of(context).textTheme.bodySmall)
      ]))),
      const SizedBox(height:14),
      const Text('Motion previews never affect medication records, warnings, or reminders. Not all effects are appropriate for clinical interfaces.')
    ]);
  }
  Widget stageCard(ColorScheme c,String label,IconData icon)=>Container(width:205,padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:c.surface,borderRadius:BorderRadius.circular(20),border:Border.all(color:c.outlineVariant)),child:Row(children:[Icon(icon,color:c.primary),const SizedBox(width:10),Expanded(child:Text(label,style:const TextStyle(fontWeight:FontWeight.w700)))]));
}

class EffectPainter extends CustomPainter{
  final int mode; final double t,drag; final Color primary,accent,background;
  EffectPainter({required this.mode,required this.t,required this.drag,required this.primary,required this.accent,required this.background});
  @override void paint(Canvas canvas,Size size){
    final w=size.width,h=size.height,center=Offset(w/2,h/2),p=Paint()..isAntiAlias=true;
    void dot(Offset o,double r,Color color){p.color=color;p.style=PaintingStyle.fill;p.shader=null;canvas.drawCircle(o,r,p);}
    void box(Rect r,Color color,[double radius=12]){p.color=color;p.style=PaintingStyle.fill;p.shader=null;canvas.drawRRect(RRect.fromRectAndRadius(r,Radius.circular(radius)),p);}
    void line(Offset a,Offset b,Color color,[double width=3]){p.color=color;p.strokeWidth=width;p.strokeCap=StrokeCap.round;p.style=PaintingStyle.stroke;p.shader=null;canvas.drawLine(a,b,p);}
    void label(String s,Offset o,Color color){final tp=TextPainter(text:TextSpan(text:s,style:TextStyle(color:color,fontSize:13,fontWeight:FontWeight.w700)),textDirection:TextDirection.ltr)..layout();tp.paint(canvas,o-Offset(tp.width/2,tp.height/2));}
    switch(mode){
      case 3: // confetti
        for(var i=0;i<22;i++){final a=i*2.39996;final r=(18+i%6*11)*t;final pos=center+Offset(math.cos(a)*r,math.sin(a)*r+24*t*t);dot(pos,2.5+i%3,(i.isEven?primary:accent).withOpacity((1-t*.7).clamp(0.0,1.0).toDouble()));}
        break;
      case 4: // overlapping plus reveal
        dot(center,25,primary);for(var i=0;i<3;i++){final a=-math.pi/2+i*math.pi/2;dot(center+Offset(math.cos(a)*49*t,math.sin(a)*49*t),18,primary);}
        line(center-const Offset(9,0),center+const Offset(9,0),background);line(center-const Offset(0,9),center+const Offset(0,9),background);break;
      case 6: // drawn success check
        dot(center,43,primary);final a=center+const Offset(-20,0),b=center+const Offset(-5,15),d=center+const Offset(22,-18);if(t<.4){line(a,Offset.lerp(a,b,t/.4)!,Colors.white,6);}else{line(a,b,Colors.white,6);line(b,Offset.lerp(b,d,(t-.4)/.6)!,Colors.white,6);}break;
      case 7:
        for(var i=0;i<4;i++){final o=center+Offset((i-1.5)*(23+15*t),0);dot(o,22,background);dot(o,19,i.isEven?primary:accent);label(String.fromCharCode(65+i),o,Colors.white);}break;
      case 8:
        for(var i=2;i>=0;i--){final x=center.dx-72+i*10*t,y=center.dy-37-i*12*t;box(Rect.fromLTWH(x,y,144,74),i==0?primary:accent.withOpacity(.5+i*.12),16);if(i==0)label('Card stack',Offset(x+72,y+37),Colors.white);}break;
      case 11:
        for(var i=0;i<3;i++){box(Rect.fromLTWH(w*.15,24+i*36,w*(.66-i*.12),20),primary.withOpacity(.15+.6*t),10);if(t>.65)label(['Title','Description','Details'][i],Offset(w*.36,34+i*36),background);}break;
      case 14:
        for(var i=0;i<5;i++){final r=25+7*math.sin(t*math.pi*2+i);dot(center+Offset(math.cos(i*1.3)*45,math.sin(i*1.3)*35),r,accent.withOpacity(.18+.12*t));}break;
      case 16:
        box(Rect.fromCenter(center:center+Offset(0,60*(1-math.sin(t*math.pi))),width:w*.82,height:46),primary,15);label('Action confirmed',center+Offset(0,60*(1-math.sin(t*math.pi))),Colors.white);break;
      case 22:
        for(var i=0;i<4;i++){final q=((t-i*.12)/.64).clamp(0.0,1.0).toDouble();box(Rect.fromLTWH(w*.12+30*(1-q),16+i*35,w*.76,25),primary.withOpacity(q),9);}break;
      case 26:
        p.shader=LinearGradient(colors:[primary,accent,background],begin:Alignment(-1+2*t,-1),end:Alignment(1,1)).createShader(Offset.zero&size);p.style=PaintingStyle.fill;canvas.drawRect(Offset.zero&size,p);p.shader=null;break;
      case 27:
        final rect=Rect.fromCenter(center:center,width:120,height:120);box(rect,background,20);canvas.save();canvas.clipRRect(RRect.fromRectAndRadius(rect,const Radius.circular(20)));final y=rect.bottom-rect.height*t;final path=Path()..moveTo(rect.left,rect.bottom)..lineTo(rect.left,y);for(double x=rect.left;x<=rect.right;x+=2){path.lineTo(x,y+6*math.sin(x/12+t*math.pi*4));}path.lineTo(rect.right,rect.bottom);path.close();p.color=primary;p.style=PaintingStyle.fill;canvas.drawPath(path,p);canvas.restore();label('${(t*100).round()}%',center,accent);break;
      case 29:
        for(var i=0;i<5;i++){final o=Offset(w*(.2+.15*i)+22*math.sin(t*math.pi*2+i),h*(.35+.2*math.sin(i)));final r=75.0;p.shader=RadialGradient(colors:[(i.isEven?primary:accent).withOpacity(.65),Colors.transparent]).createShader(Rect.fromCircle(center:o,radius:r));p.style=PaintingStyle.fill;canvas.drawCircle(o,r,p);}p.shader=null;break;
      case 30:
        for(var i=0;i<28;i++){final a=i*2.39996;final r=15+i%9*6.0;dot(center+Offset(math.cos(a+t)*r+35*drag,math.sin(a+t)*r),2+i%3.0,i.isEven?primary:accent);}break;
      case 31:
        for(var i=0;i<3;i++){final path=Path()..moveTo(0,h/2+i*15);for(double x=0;x<=w;x+=3){path.lineTo(x,h/2+i*15+16*math.sin(x/32+t*math.pi*2+i));}p.color=primary.withOpacity(.35+i*.25);p.style=PaintingStyle.stroke;p.strokeWidth=3;canvas.drawPath(path,p);}break;
      case 37:
        for(var i=0;i<4;i++){final o=Offset(w*(.2+.2*i),h/2);dot(o,7,accent);}box(Rect.fromCenter(center:Offset(w*(.2+.6*t),h/2),width:46,height:24),primary,13);break;
      case 38:
        line(Offset(w*.13,h/2),Offset(w*.87,h/2),accent.withOpacity(.3),5);line(Offset(w*.13,h/2),Offset(w*(.13+.74*t),h/2),primary,5);for(var i=0;i<5;i++){dot(Offset(w*(.13+.185*i),h/2),7,i/4<=t?primary:accent.withOpacity(.4));}break;
      case 39:
        final a=Offset(w*.24,h*.28),b=Offset(w*.76,h*.28),d=Offset(w*.5,h*.76);line(a,Offset.lerp(a,b,t)!,primary);line(b,Offset.lerp(b,d,t)!,accent);line(d,Offset.lerp(d,a,t)!,primary.withOpacity(.4));for(final o in [a,b,d]){dot(o,16,background);dot(o,10,primary);}break;
      case 40:
        for(var i=0;i<6;i++){final v=(.2+.12*i)*t;box(Rect.fromLTWH(w*(.12+i*.13),h*.86-h*.7*v,w*.075,h*.7*v),i.isEven?primary:accent,7);}break;
      case 41:
        p.color=accent.withOpacity(.25);p.strokeWidth=8;p.style=PaintingStyle.stroke;canvas.drawCircle(center,54,p);p.color=primary;p.strokeCap=StrokeCap.round;canvas.drawArc(Rect.fromCircle(center:center,radius:54),-math.pi/2,2*math.pi*t,false,p);label('${(t*100).round()}%',center,primary);break;
      default:
        box(Rect.fromCenter(center:center,width:180,height:64),primary,18);label('Motion preview',center,Colors.white);break;
    }
  }
  @override bool shouldRepaint(covariant EffectPainter old)=>old.mode!=mode||old.t!=t||old.drag!=drag||old.primary!=primary||old.accent!=accent||old.background!=background;
}

const liveMotionExamples=<int,String>{
 0:'Medicine cards and startup',1:'Dashboard counters',2:'Schedule action labels',3:'Tutorial completion',5:'Navigation and actions',6:'Logged dose checks',7:'Family profile selection',9:'Form validation',10:'Search clear control',11:'Medicine and OCR loading',12:'Startup wordmark',13:'Reference search preview / startup styling',15:'Expandable action menu',16:'Saved-record feedback',17:'Saved references',18:'Tutorial and label sections',19:'Dose status',22:'Dashboard cards',23:'Native sheet entry',26:'Dashboard gradient reveal',29:'Dashboard light field',30:'Startup particles',31:'Startup waves',33:'Saved-record feedback',34:'Action menu',35:'Cabinet ordering',36:'Interactive surfaces',37:'Bottom navigation',38:'Logo assembly sequence',39:'Matched ingredient lines',40:'Health trends and weekly heatmap',41:'Daily progress dial',42:'Getting-started guide',43:'Reduced motion and faster transitions'
};
class MotionGallery extends StatelessWidget{
 const MotionGallery({super.key});
 @override Widget build(BuildContext context){
 final c=Theme.of(context).colorScheme;
 return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 const SectionHero(eyebrow:'MOTIONCORE',title:'44 motion effects',subtitle:'Tap any effect to interact with its preview. The listed screen locations indicate related live components, not exact parity with every demo.',icon:Icons.auto_awesome_outlined),
 const SizedBox(height:14),
 for(var i=0;i<motionCatalog.length;i++)Padding(padding:const EdgeInsets.only(bottom:8),child:Card(child:ListTile(
 leading:Container(width:40,height:40,alignment:Alignment.center,decoration:BoxDecoration(color:c.primaryContainer,borderRadius:BorderRadius.circular(13)),child:Text('${i+1}',style:TextStyle(color:c.onPrimaryContainer,fontWeight:FontWeight.bold))),
 title:Text(motionCatalog[i],style:const TextStyle(fontWeight:FontWeight.w700)),
 subtitle:Text(liveMotionExamples[i]??'Interactive demonstration'),
 trailing:const Icon(Icons.play_circle_outline),
 onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>Scaffold(appBar:AppBar(title:Text(motionCatalog[i])),body:SafeArea(child:SingleChildScrollView(padding:const EdgeInsets.all(18),child:MotionLab(initialEffect:i))))))))),
 ]);
 }
}
