import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/knowledge.dart';
import 'package:nainom/core/medicine_query.dart';

Future<IndexPageData> emptyIndex(String term,{required int page,required bool names,String type='both',String? rxcui})async=>const IndexPageData(total:0,pages:0);
Widget finder(CombinationLoader combination,{IndexLoader index=emptyIndex})=>MaterialApp(home:Scaffold(body:MediaQuery(data:const MediaQueryData(disableAnimations:true),child:SingleChildScrollView(padding:const EdgeInsets.all(12),child:KnowledgeSearch(indexLoader:index,combinationLoader:combination,savedLoader:()async=>[])))));
Future<void> submit(WidgetTester t,String term)async{
 await t.enterText(find.byType(TextField).first,term);
 await t.tap(find.text('Search official labels'));
 await t.pump();
}
void main(){
 testWidgets('reported combination reaches the correct ingredient source and displays its candidate',(t)async{
  MedicineQuery? captured;
  await t.pumpWidget(finder((q,p)async{captured=q;return const CombinationPage([SourceCandidate('55cd65fc-91bf-4979-e063-6294a90ab9b7','Fixture combination','20260101',['IBUPROFEN','ACETAMINOPHEN'])],1);}));
  await submit(t,'Ibuprofen + Paracetamol');await t.pumpAndSettle();
  expect(captured!.ingredients,['ibuprofen','acetaminophen']);
  expect(find.text('Combination label candidates'),findsOneWidget);
  expect(find.text('Fixture combination'),findsOneWidget);
  expect(find.text('Known US reference'),findsNothing);
  expect(t.takeException(),isNull);
 });
 testWidgets('empty combination is distinct from failed source and has reference link',(t)async{
  await t.pumpWidget(finder((q,p)async=>const CombinationPage([],0)));
  await submit(t,'Ibuprofen + Paracetamol');await t.pumpAndSettle();
  expect(find.text('No matching candidates on this page'),findsOneWidget);
  expect(find.text('Known US reference'),findsOneWidget);
  expect(t.takeException(),isNull);
 });
 testWidgets('clearing during a request discards a stale response',(t)async{
  final pending=Completer<CombinationPage>();
  await t.pumpWidget(finder((q,p)=>pending.future));
  await submit(t,'Ibuprofen + Paracetamol');
  await t.tap(find.byTooltip('Clear search'));await t.pump();
  pending.complete(const CombinationPage([SourceCandidate('55cd65fc-91bf-4979-e063-6294a90ab9b7','Stale result','20260101',['IBUPROFEN','ACETAMINOPHEN'])],1));
  await t.pumpAndSettle();
  expect(find.text('Stale result'),findsNothing);expect(find.text('Try a search'),findsOneWidget);
 });
 testWidgets('failed combination stays a connection error rather than no results',(t)async{
  await t.pumpWidget(finder((q,p)async=>throw StateError('fixture offline')));
  await submit(t,'Ibuprofen + Paracetamol');await t.pumpAndSettle();
  expect(find.text('Could not retrieve source records. Check your connection and retry.'),findsOneWidget);
  expect(find.text('No matching candidates on this page'),findsNothing);
  expect(find.text('Try RxNorm instead'),findsOneWidget);
 });
}
