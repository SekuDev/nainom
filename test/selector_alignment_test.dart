import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/design.dart';
import 'package:nainom/core/kap.dart';
import 'package:nainom/core/glass.dart';
import 'package:nainom/core/motion.dart';

Widget frame(Widget child,double width,{double scale=1})=>MaterialApp(home:Scaffold(body:Center(child:SizedBox(width:width,child:MediaQuery(data:MediaQueryData(size:Size(width,800),disableAnimations:true,textScaler:TextScaler.linear(scale)),child:child)))));
void main(){
 for(final width in [320.0,360.0,393.0,430.0,600.0]){
  testWidgets('nav centers every icon at $width',(tester)async{
   var selected=0;
   await tester.pumpWidget(frame(StatefulBuilder(builder:(c,set)=>CareNav(selected:selected,onChange:(i)=>set(()=>selected=i),onAdd:(){})),width));
   for(var i=0;i<5;i++){
    final item=find.byKey(ValueKey('nav-item-$i')),icon=find.byKey(ValueKey('nav-icon-$i'));
    expect((tester.getCenter(item).dx-tester.getCenter(icon).dx).abs(),lessThan(.5));
    await tester.tap(icon);await tester.pumpAndSettle();expect(selected,i);
   }
   expect(tester.takeException(),isNull);
  });
  testWidgets('Kap aligns all three choices at $width',(tester)async{
   await tester.pumpWidget(frame(KapGuide(onGuide:(){},onLibrary:(){},onReminders:(){}),width));
   final track=tester.getRect(find.byKey(const ValueKey('kap-gel')));
   for(var i=0;i<3;i++){
    final center=tester.getCenter(find.byKey(ValueKey('kap-icon-$i')));
    expect((center.dx-(track.left+track.width*(i+.5)/3)).abs(),lessThan(.5));
    expect((center.dy-track.center.dy).abs(),lessThan(.5));
    await tester.tap(find.byKey(ValueKey('kap-icon-$i')));await tester.pumpAndSettle();
   }
   expect(tester.takeException(),isNull);
  });
 }
 testWidgets('large text navigation stays usable',(tester)async{
  await tester.pumpWidget(frame(CareNav(selected:4,onChange:(_){},onAdd:(){}),320,scale:2));
  expect(find.byKey(const ValueKey('nav-item-4')),findsOneWidget);expect(tester.takeException(),isNull);
 });
 testWidgets('motion surface preserves tight child width',(tester)async{
  await tester.pumpWidget(frame(Row(children:[Expanded(child:MotionSurface(onTap:(){},child:const Icon(Icons.home,key:ValueKey('left')))),Expanded(child:MotionSurface(onTap:(){},child:const Icon(Icons.star,key:ValueKey('right'))))]),360));
  final left=tester.getCenter(find.byKey(const ValueKey('left'))),right=tester.getCenter(find.byKey(const ValueKey('right')));
  expect(right.dx-left.dx,closeTo(180,.5));
 });
}
