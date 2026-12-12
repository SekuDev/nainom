import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/motion.dart';
import 'package:nainom/core/experience.dart';
void main(){
 testWidgets('global duration setting applies to reusable motion',(tester)async{
 await tester.pumpWidget(MaterialApp(home:MotionIntensity(factor:.5,child:Builder(builder:(context){expect(MotionCore.duration(context,300).inMilliseconds,150);return const SizedBox();}))));
 });
 testWidgets('guide completion is separate from medication logging',(tester)async{
 await tester.pumpWidget(const MaterialApp(home:Scaffold(body:GuideWelcome())));
 await tester.tap(find.text('Next'));await tester.pumpAndSettle();
 await tester.tap(find.text('Next'));await tester.pumpAndSettle();
 await tester.tap(find.text('Finish'));await tester.pumpAndSettle();
 expect(find.text('Guide complete'),findsOneWidget);
 });
}
