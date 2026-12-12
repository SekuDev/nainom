import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/schedule_controls.dart';
import 'package:nainom/core/medicine_detail.dart';
import 'package:nainom/core/medication.dart';
import 'package:nainom/core/glass.dart';
import 'package:nainom/core/transfer.dart';

Widget quiet(Widget child)=>MaterialApp(home:MediaQuery(data:const MediaQueryData(disableAnimations:true),child:Scaffold(body:child)));

void main(){
 testWidgets('time control shows the selected time and permits explicit confirmation',(tester)async{
  await tester.pumpWidget(quiet(const ScheduleTimePicker(initial:TimeOfDay(hour:13,minute:25))));
  await tester.pump();
  expect(find.text('Confirm time'),findsOneWidget);
  expect(find.text('Enter time with keyboard'),findsOneWidget);
  expect(tester.takeException(),isNull);
 });
 testWidgets('interval controls do not silently change the selected recurrence',(tester)async{
  var interval=0;
  await tester.pumpWidget(quiet(StatefulBuilder(builder:(c,set)=>ScheduleRepeat(intervalDays:interval,days:{1,3},onInterval:(n)=>set(()=>interval=n),onDay:(d,v){}))));
  await tester.tap(find.text('Day interval'));await tester.pumpAndSettle();
  expect(interval,2);expect(find.text('Every 2 days'),findsWidgets);
  await tester.tap(find.text('Weekly'));await tester.pumpAndSettle();
  expect(interval,0);expect(tester.takeException(),isNull);
 });
 testWidgets('gel selection handles reduced motion and changing slot count',(tester)async{
  int selected=0,count=3;
  await tester.pumpWidget(quiet(StatefulBuilder(builder:(c,set)=>Column(children:[SizedBox(height:55,width:250,child:GelIndicator(slot:selected,count:count)),TextButton(onPressed:()=>set((){selected=2;count=4;}),child:const Text('Select'))]))));
  await tester.tap(find.text('Select'));await tester.pumpAndSettle();
  expect(tester.takeException(),isNull);
 });
 testWidgets('medicine detail preserves recorded fields',(tester)async{
  const med=Medication(id:'sample',name:'Sample tablet',ingredient:'Sample ingredient',instruction:'Sample instruction',hour:8,minute:0,intervalDays:2,startDate:'2026-01-01');
  await tester.pumpWidget(MaterialApp(home:const MedicineDetail(med:med,editable:true)));
  await tester.pumpAndSettle();
  expect(find.text('Sample tablet'),findsOneWidget);
  expect(find.text('Every 2 days'),findsOneWidget);
  expect(find.text('Sample ingredient'),findsOneWidget);
  expect(tester.takeException(),isNull);
 });
 testWidgets('passphrase dialog rejects short and unmatched entries',(tester)async{
  await tester.pumpWidget(quiet(const TransferPassphraseDialog(export:true)));
  await tester.tap(find.text('Continue'));await tester.pumpAndSettle();
  expect(find.text('Use at least 12 characters'),findsOneWidget);
  await tester.enterText(find.byType(TextFormField).first,'sample-phrase-123');
  await tester.enterText(find.byType(TextFormField).last,'different-phrase');
  await tester.tap(find.text('Continue'));await tester.pumpAndSettle();
  expect(find.text('Passphrases do not match'),findsOneWidget);
  expect(tester.takeException(),isNull);
 });
}
