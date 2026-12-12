import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/glass.dart';
import 'package:nainom/core/design.dart';
void main(){
 testWidgets('glass section expands and collapses', (tester)async{
  await tester.pumpWidget(const MaterialApp(home:Scaffold(body:GlassSection(title:'Sample heading',subtitle:'Source',child:Text('Sample content')))));
  expect(find.text('Sample content'),findsNothing);
  await tester.tap(find.text('Sample heading'));await tester.pumpAndSettle();
  expect(find.text('Sample content'),findsOneWidget);
  await tester.tap(find.text('Sample heading'));await tester.pumpAndSettle();
  expect(find.text('Sample content'),findsNothing);
  expect(tester.takeException(),isNull);
 });
 testWidgets('gel nav handles tab selection with a center action',(tester)async{
  int index=0;
  await tester.pumpWidget(MaterialApp(home:Scaffold(bottomNavigationBar:CareNav(selected:0,onChange:(i)=>index=i,onAdd:(){}))));
  await tester.tap(find.text('Library'));await tester.pumpAndSettle();
  expect(index,3);expect(tester.takeException(),isNull);
 });
}
