import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/main.dart';
import 'package:nainom/core/medication.dart';
void main(){
 testWidgets('guided editor validates name and preserves draft when moving back',(t)async{
  List<Medication>? saved;
  await t.pumpWidget(MaterialApp(home:Scaffold(body:Builder(builder:(context)=>TextButton(onPressed:()async{saved=await showModalBottomSheet<List<Medication>>(context:context,isScrollControlled:true,builder:(_)=>const AddMedicine());},child:const Text('Open editor'))))));
  await t.tap(find.text('Open editor'));await t.pumpAndSettle();
  await t.tap(find.text('Continue'));await t.pumpAndSettle();
  expect(find.text('Enter a name'),findsOneWidget);
  await t.enterText(find.byType(TextFormField).first,'Fixture tablet');
  await t.tap(find.text('Continue'));await t.pumpAndSettle();
  expect(find.text('Schedule and recurrence'),findsOneWidget);
  await t.tap(find.text('Back'));await t.pumpAndSettle();
  expect(find.text('Fixture tablet'),findsOneWidget);
  await t.tap(find.text('Continue'));await t.pumpAndSettle();
  await t.tap(find.text('Continue'));await t.pumpAndSettle();
  expect(find.text('Review your schedule'),findsOneWidget);
  await t.tap(find.text('Save schedule'));await t.pumpAndSettle();
  expect(saved!.single.name,'Fixture tablet');expect(saved!.single.hour,8);expect(t.takeException(),isNull);
 });
}
