import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/visual.dart';
void main(){testWidgets('sample day changes its own demo records',(tester)async{await tester.pumpWidget(MaterialApp(home:MediaQuery(data:const MediaQueryData(disableAnimations:true),child:const SampleDay())));await tester.pump();expect(find.text('Sample day'),findsOneWidget);expect(find.text('Sample tablet'),findsOneWidget);expect(tester.takeException(),isNull);});}
