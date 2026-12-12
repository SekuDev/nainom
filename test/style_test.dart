import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/style.dart';
import 'package:nainom/core/design.dart';
void main(){
 test('exactly 1000 combinations round trip without collision',(){
  final ids=<int>{};
  for(var p=0;p<10;p++)for(var m=0;m<5;m++)for(var a=0;a<5;a++)for(var b=0;b<4;b++){
   final s=CareStyle(palette:p,material:m,motion:a,ambience:b);
   expect(ids.add(s.id),true);expect(CareStyle.fromId(s.id).id,s.id);
   expect(Azure.theme(Brightness.light,style:s).colorScheme.primary,s.colors.deep);
  }
  expect(ids.length,1000);expect(CareStyle.fromId(-1).id,0);
 });
}
