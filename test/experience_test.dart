import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/experience.dart';
import 'package:nainom/core/intro.dart';
void main(){
 testWidgets('guide advances without touching medication records',(tester)async{
   await tester.pumpWidget(const MaterialApp(home:Scaffold(body:GuideWelcome())));
   expect(find.text('Make a schedule'),findsOneWidget);
   await tester.tap(find.text('Next'));await tester.pumpAndSettle();
   expect(find.text('Understand your medicine'),findsOneWidget);
 });
 testWidgets('reduced-motion intro is immediately readable',(tester)async{
   await tester.pumpWidget(const MaterialApp(home:ContinuumIntro(message:'Opening records',reduced:true)));
   await tester.pumpAndSettle();expect(find.text('nainom.'),findsOneWidget);expect(find.text('Opening records'),findsNothing);
   expect(tester.takeException(),isNull);
 });
}
