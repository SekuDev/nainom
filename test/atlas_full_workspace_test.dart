import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nainom/main.dart';
import 'package:nainom/core/design.dart';

void main(){
 for(final setting in [(320.0,1.0),(393.0,1.5),(600.0,1.0)]){
  testWidgets('all five Atlas destinations at ${setting.$1} scale ${setting.$2}',(t)async{
   t.view.devicePixelRatio=1;t.view.physicalSize=Size(setting.$1,780);
   addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
   SharedPreferences.setMockInitialValues({});
   final prefs=await SharedPreferences.getInstance();
   await t.pumpWidget(MaterialApp(theme:Azure.theme(Brightness.light),home:MediaQuery(data:MediaQueryData(size:Size(setting.$1,780),textScaler:TextScaler.linear(setting.$2),disableAnimations:true),child:Home(prefs:prefs,records:'{"meds":[],"taken":[]}',dark:false,large:false,reduce:true,onSetting:(_,__){}))));
   await t.pump();
   for(var i=0;i<5;i++){
    await t.tap(find.byKey(ValueKey('nav-icon-$i')));await t.pump(const Duration(milliseconds:200));
    expect(t.takeException(),isNull,reason:'destination $i at ${setting.$1}');
   }
   await t.pumpWidget(const SizedBox.shrink());await t.pump();
  });
 }
}
