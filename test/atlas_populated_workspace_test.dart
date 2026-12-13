import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nainom/main.dart';
import 'package:nainom/core/design.dart';
import 'package:nainom/core/medication.dart';

void main(){
 testWidgets('disabled add slot leaves all destinations in place',(t)async{
  bool enabled=true;var added=0;late StateSetter change;
  await t.pumpWidget(MaterialApp(home:Scaffold(body:Center(child:SizedBox(width:360,child:StatefulBuilder(builder:(context,set){change=set;return CareNav(selected:3,onChange:(_){},onAdd:enabled?()=>added++:null,keepAddSlot:true);}))))));
  final original=List.generate(5,(i)=>t.getCenter(find.byKey(ValueKey('nav-icon-$i'))));
  change(()=>enabled=false);await t.pumpAndSettle();
  for(var i=0;i<5;i++){expect(t.getCenter(find.byKey(ValueKey('nav-icon-$i'))),original[i]);}
  await t.tap(find.byKey(const ValueKey('nav-item--1')));await t.pumpAndSettle();expect(added,0);
  expect(t.takeException(),isNull);
 });
 testWidgets('populated workspace filters logged entries without modifying records',(t)async{
  t.view.devicePixelRatio=1;t.view.physicalSize=const Size(393,850);
  addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({});
  final prefs=await SharedPreferences.getInstance();
  const first=Medication(id:'a',name:'Fixture morning',ingredient:'',instruction:'',hour:8,minute:0);
  const second=Medication(id:'b',name:'Fixture evening',ingredient:'',instruction:'',hour:18,minute:0);
  final raw=jsonEncode({'meds':[first.toJson(),second.toJson()],'taken':[first.doseKey(DateTime.now())]});
  await t.pumpWidget(MaterialApp(theme:Azure.theme(Brightness.light),home:MediaQuery(data:const MediaQueryData(size:Size(393,850),disableAnimations:true),child:Home(prefs:prefs,records:raw,dark:false,large:false,reduce:true,onSetting:(_,__){}))));
  await t.pump();
  final chip=find.text('Not logged (1)');await t.ensureVisible(chip);await t.tap(chip);await t.pumpAndSettle();
  expect(find.text('Fixture morning'),findsNothing);
  expect(find.text('Fixture evening'),findsWidgets);
  final logged=find.text('Logged (1)');await t.ensureVisible(logged);await t.tap(logged);await t.pumpAndSettle();
  expect(find.text('Fixture morning'),findsWidgets);
  await t.tap(find.byKey(const ValueKey('nav-icon-1')));await t.pumpAndSettle();
  expect(find.text('My medicines'),findsOneWidget);
  expect(t.takeException(),isNull);
  await t.pumpWidget(const SizedBox.shrink());
 });
}
