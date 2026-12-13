import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/calendar.dart';
import 'package:nainom/core/visual.dart';
import 'package:nainom/core/design.dart';
import 'package:nainom/core/kap.dart';

Widget frame(Widget child,{double scale=1,double width=320,bool reduced=true})=>MaterialApp(home:Scaffold(body:Center(child:SizedBox(width:width,child:MediaQuery(data:MediaQueryData(size:Size(width,600),textScaler:TextScaler.linear(scale),disableAnimations:reduced),child:SingleChildScrollView(child:child))))));
void main(){
 testWidgets('dashboard adapts at double text size',(tester)async{
  await tester.pumpWidget(frame(PulseDashboard(done:1,total:3,date:'Sample day',next:'Review',onOpen:(){}),scale:2));
  await tester.pumpAndSettle();expect(find.byKey(const ValueKey('dashboard-stacked')),findsOneWidget);expect(find.text('1 / 3'),findsOneWidget);expect(tester.takeException(),isNull);
 });
 testWidgets('calendar month selection follows actual month and clamps date',(tester)async{
  await tester.pumpWidget(frame(ScheduleCalendar(meds:const [],taken:const {},initial:DateTime(2026,1,31))));
  await tester.tap(find.byTooltip('Next month'));await tester.pumpAndSettle();
  expect(find.text('February 2026'),findsOneWidget);
  expect(find.text(MaterialLocalizations.of(tester.element(find.byType(ScheduleCalendar))).formatFullDate(DateTime(2026,2,28))),findsOneWidget);
  expect(tester.takeException(),isNull);
 });
 testWidgets('large text week selection still changes day',(tester)async{
  var date=DateTime(2026,12,7);
  await tester.pumpWidget(frame(StatefulBuilder(builder:(c,set)=>DateStrip(selected:date,onChange:(d)=>set(()=>date=d))),scale:2));
  final format=MaterialLocalizations.of(tester.element(find.byType(DateStrip)));
  await tester.tap(find.text(format.formatCompactDate(DateTime(2026,12,9))));await tester.pumpAndSettle();
  expect(date,DateTime(2026,12,9));expect(tester.takeException(),isNull);
 });
 testWidgets('rapid navigation still ends on last chosen destination with motion enabled',(tester)async{
  var selected=0;
  await tester.pumpWidget(frame(StatefulBuilder(builder:(c,set)=>CareNav(selected:selected,onChange:(i)=>set(()=>selected=i),onAdd:(){})),width:393,reduced:false));
  for(final i in [4,1,3,0,2]){await tester.tap(find.byKey(ValueKey('nav-icon-$i')));await tester.pump(const Duration(milliseconds:40));}
  await tester.pumpAndSettle();expect(selected,2);expect(tester.takeException(),isNull);
 });
 testWidgets('Kap responds to rapid switches with live motion',(tester)async{
  await tester.pumpWidget(frame(KapGuide(onGuide:(){},onLibrary:(){},onReminders:(){}),reduced:false));
  for(final i in [2,1,0,2]){await tester.tap(find.byKey(ValueKey('kap-icon-$i')));await tester.pump(const Duration(milliseconds:40));}
  await tester.pump(const Duration(seconds:2));expect(find.text('Review reminders'),findsNWidgets(2));expect(tester.takeException(),isNull);
 });
}
