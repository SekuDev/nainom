import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/family.dart';
import 'package:nainom/core/medication.dart';
void main(){
 test('family profile schedules and dose records are independent',(){
 const med=Medication(id:'m',name:'Sample',ingredient:'',instruction:'',hour:8,minute:0);
 final a=FamilyProfile('a','A',[med],{'m:sample'});
 final b=FamilyProfile.fromJson(FamilyProfile('b','B',[med],{}).toJson());
 expect(a.logged,isNotEmpty);expect(b.logged,isEmpty);expect(b.schedules.single.id,'m');
 });
}
