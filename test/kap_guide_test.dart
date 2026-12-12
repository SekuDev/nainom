import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/visual.dart';
void main(){
 testWidgets('Kap guide exposes genuine destinations without medical actions',(tester)async{
  int action=-1;
  await tester.pumpWidget(MaterialApp(home:Scaffold(body:MediaQuery(data:const MediaQueryData(disableAnimations:true),child:KapGuide(onGuide:()=>action=0,onLibrary:()=>action=1,onReminders:()=>action=2)))));
  await tester.tap(find.byIcon(Icons.menu_book_outlined).first);
  await tester.pumpAndSettle();
  expect(find.text('Find a medicine label'),findsNWidgets(2));
  await tester.tap(find.widgetWithText(FilledButton,'Find a medicine label'));
  await tester.pumpAndSettle();
  expect(action,1);expect(tester.takeException(),isNull);
 });
}
