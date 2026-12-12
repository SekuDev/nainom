import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/design.dart';
void main(){
 testWidgets('navigation uses five destinations and selects by tap',(tester)async{
   int index=0;
   await tester.pumpWidget(MaterialApp(theme:Azure.theme(Brightness.light),home:Scaffold(bottomNavigationBar:CareNav(selected:0,onChange:(i)=>index=i))));
   expect(find.text('Today'),findsOneWidget);
   await tester.tap(find.text('Library'));await tester.pumpAndSettle();expect(index,3);
   expect(tester.takeException(),isNull);
 });
 testWidgets('empty dashboard does not claim completion',(tester)async{
   await tester.pumpWidget(MaterialApp(theme:Azure.theme(Brightness.light),home:const Scaffold(body:DailyHero(done:0,total:0,remaining:0,day:'Saturday',next:'No entries for this date')))));
   await tester.pumpAndSettle();expect(find.text('No doses scheduled'),findsOneWidget);expect(tester.takeException(),isNull);
 });
}
