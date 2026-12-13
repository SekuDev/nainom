import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/workspace.dart';
import 'package:nainom/core/medication.dart';
void main(){
 testWidgets('cabinet card keeps primary and remove actions separate at large text',(t)async{
  var opened=0,removed=0;
  const m=Medication(id:'sample',name:'Sample medicine',ingredient:'Sample ingredient',instruction:'Recorded instructions',hour:8,minute:0);
  await t.pumpWidget(MaterialApp(home:Scaffold(body:Center(child:SizedBox(width:320,child:MediaQuery(data:const MediaQueryData(disableAnimations:true,textScaler:TextScaler.linear(2)),child:SingleChildScrollView(child:CabinetEntry(med:m,today:DateTime(2026,12,13),open:()=>opened++,remove:()=>removed++))))))));
  await t.tap(find.text('Sample medicine'));await t.pumpAndSettle();expect(opened,1);expect(removed,0);
  await t.tap(find.byTooltip('Remove medication'));await t.pumpAndSettle();expect(removed,1);expect(opened,1);
  expect(t.takeException(),isNull);
 });
 testWidgets('workspace link exposes its destination at double text',(t)async{
  var opened=false;
  await t.pumpWidget(MaterialApp(home:Scaffold(body:Center(child:SizedBox(width:320,child:MediaQuery(data:const MediaQueryData(disableAnimations:true,textScaler:TextScaler.linear(2)),child:WorkspaceGroup(title:'Tools',description:'Useful actions',children:[WorkspaceLink(icon:Icons.search,title:'Medicine finder',subtitle:'Search official references',onTap:()=>opened=true)])))))));
  await t.tap(find.text('Medicine finder'));await t.pumpAndSettle();expect(opened,true);expect(t.takeException(),isNull);
 });
}
