import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/design.dart';
import 'package:nainom/core/glass.dart';
import 'package:nainom/core/motion.dart';
void main(){
 testWidgets('date selection reports the exact selected day',(tester)async{
  var selected=DateTime(2026,12,7);
  await tester.pumpWidget(MaterialApp(home:Scaffold(body:StatefulBuilder(builder:(c,set)=>DateStrip(selected:selected,onChange:(v)=>set(()=>selected=v))))));
  await tester.tap(find.text('9'));await tester.pumpAndSettle();
  expect(selected,DateTime(2026,12,9));expect(tester.takeException(),isNull);
 });
 testWidgets('initially expanded label section can close',(tester)async{
  await tester.pumpWidget(const MaterialApp(home:Scaffold(body:GlassSection(title:'Sample section',subtitle:'Source text',initiallyOpen:true,child:Text('Sample narrative')))));
  expect(find.text('Sample narrative'),findsOneWidget);
  await tester.tap(find.text('Sample section'));await tester.pumpAndSettle();
  expect(find.text('Sample narrative'),findsNothing);
 });
 testWidgets('motion value never displays a stale prior count',(tester)async{
  String value='1 / 3';
  await tester.pumpWidget(MaterialApp(home:Scaffold(body:StatefulBuilder(builder:(c,set)=>Column(children:[MotionValue(value:value),TextButton(onPressed:()=>set(()=>value='2 / 3'),child:const Text('Change'))])))));
  await tester.tap(find.text('Change'));await tester.pump();
  expect(find.text('1 / 3'),findsNothing);expect(find.text('2 / 3'),findsOneWidget);
 });
}
