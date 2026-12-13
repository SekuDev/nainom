import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/style.dart';
import 'package:nainom/core/design.dart';
import 'package:nainom/core/kap.dart';
import 'package:nainom/core/motion.dart';

void main(){
 // Render every persisted style ID, not just its model. This is a widget
 // geometry smoke matrix, not an Android GPU or a 1000-idea acceptance test.
 for(var palette=0;palette<10;palette++){
  testWidgets('render 100 appearance combinations for palette $palette',(tester)async{
   for(var n=0;n<100;n++){
    final id=palette*100+n,style=CareStyle.fromId(id);
    final width=const [320.0,360.0,393.0,430.0,600.0][id%5];
    final scale=id%7==0?2.0:1.0;
    final brightness=id.isEven?Brightness.light:Brightness.dark;
    final tab=id%5;
    await tester.pumpWidget(MaterialApp(key:ValueKey(id),theme:Azure.theme(brightness,style:style),home:StyleScope(style:style,child:MotionIntensity(factor:style.durationFactor,child:Scaffold(body:Center(child:SizedBox(width:width,child:MediaQuery(data:MediaQueryData(size:Size(width,600),disableAnimations:true,textScaler:TextScaler.linear(scale)),child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
     CareNav(selected:tab,onChange:(_){},onAdd:(){}),
     KapGuide(onGuide:(){},onLibrary:(){},onReminders:(){}),
    ]))))))))));
    await tester.pump();
    expect(tester.takeException(),isNull,reason:'Style $id at $width scale $scale');
    final icon=tester.getCenter(find.byKey(ValueKey('nav-icon-$tab')));
    final slot=tester.getCenter(find.byKey(ValueKey('nav-item-$tab')));
    expect(icon.dx,closeTo(slot.dx,.5),reason:'Style $id nav center');
    final track=tester.getRect(find.byKey(const ValueKey('kap-gel')));
    for(var i=0;i<3;i++){
     final center=tester.getCenter(find.byKey(ValueKey('kap-icon-$i')));
     expect(center.dx,closeTo(track.left+track.width*(i+.5)/3,.5),reason:'Style $id Kap center');
    }
   }
  });
 }
}
