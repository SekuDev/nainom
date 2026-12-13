import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/design.dart';
import 'package:nainom/core/style.dart';
import 'package:nainom/core/command_center.dart';
import 'package:nainom/core/visual.dart';
double contrast(Color a,Color b){final x=a.computeLuminance(),y=b.computeLuminance();return (x>y?x+.05:y+.05)/(x>y?y+.05:x+.05);}
void main(){
 for(var p=0;p<10;p++)for(final brightness in Brightness.values){
  test('palette $p $brightness core text contrast',(){
   final c=Azure.theme(brightness,style:CareStyle(palette:p)).colorScheme;
   expect(contrast(c.primary,c.onPrimary),greaterThanOrEqualTo(4.5));
   expect(contrast(c.surface,c.onSurface),greaterThanOrEqualTo(4.5));
   expect(contrast(c.primaryContainer,c.onPrimaryContainer),greaterThanOrEqualTo(4.5));
  });
 }
 testWidgets('empty weekly data is not zero adherence',(tester)async{
  await tester.pumpWidget(MaterialApp(home:Scaffold(body:WeekHeat(meds:const [],taken:const {},selected:DateTime.now(),onDay:(_){}))));
  expect(find.text('No schedules added yet'),findsOneWidget);expect(find.text('0/0'),findsNothing);
 });
 testWidgets('tool sheet scrolls in landscape with keyboard inset',(tester)async{
  await tester.pumpWidget(MaterialApp(home:Scaffold(body:Center(child:SizedBox(width:360,height:260,child:MediaQuery(data:const MediaQueryData(size:Size(360,260),viewInsets:EdgeInsets.only(bottom:100)),child:CommandCenter(destinations:[AppDestination('Calendar','Browse dates','schedule',Icons.calendar_month,(){})])))))));
  await tester.pumpAndSettle();expect(find.byKey(const ValueKey('command-scroll')),findsOneWidget);expect(tester.takeException(),isNull);
 });
}
