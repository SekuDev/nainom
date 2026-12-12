import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/command_center.dart';
import 'package:nainom/core/style.dart';
import 'package:nainom/core/intro.dart';
void main(){
 testWidgets('pinning is an independent tool action',(tester)async{
  List<String> pins=[];
  await tester.pumpWidget(MaterialApp(home:Scaffold(body:CommandCenter(destinations:[AppDestination('Calendar','Browse dates','schedule',Icons.calendar_month,(){})],onPins:(v)=>pins=v))));
  await tester.tap(find.byTooltip('Pin Calendar'));await tester.pumpAndSettle();
  expect(pins,['Calendar']);expect(find.byTooltip('Unpin Calendar'),findsOneWidget);
  await tester.tap(find.byTooltip('Unpin Calendar'));await tester.pumpAndSettle();expect(pins,isEmpty);
 });
 testWidgets('reduced intro displays brand immediately',(tester)async{
  await tester.pumpWidget(const MaterialApp(home:ContinuumIntro(message:'Loading',reduced:true)));
  await tester.pumpAndSettle();
  expect(find.text('nainom.'),findsOneWidget);expect(tester.takeException(),isNull);
 });
}
