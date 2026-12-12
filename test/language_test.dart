import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/language.dart';
void main(){
 testWidgets('Filipino navigation label and untranslated source text', (tester)async{
 await tester.pumpWidget(const MaterialApp(home:CareLanguage(filipino:true,child:Scaffold(body:Column(children:[CareText('Today'),CareText('Untranslated source')])))));
 expect(find.text('Ngayon'),findsOneWidget);
 expect(find.text('Untranslated source'),findsOneWidget);
 });
}
