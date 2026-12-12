import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/medication.dart';
Medication med(String id,String ingredient)=>Medication(id:id,name:'Test $id',ingredient:ingredient,instruction:'Fictional',hour:8,minute:0,weekdays:[1]);
void main(){
 test('weekday scheduling',(){expect(med('a','').dueOn(DateTime(2026,12,14)),true);expect(med('a','').dueOn(DateTime(2026,12,15)),false);});
 test('dose keys differ by date',(){expect(med('a','').doseKey(DateTime(2026,12,14)),isNot(med('a','').doseKey(DateTime(2026,12,15))));});
 test('matches only normalized nonempty ingredient text',(){expect(matchingIngredients([med('a',' Test X '),med('b','test x'),med('c',''),med('d','')]).length,1);});
 test('treatment date boundaries',(){const m=Medication(id:'a',name:'Test',ingredient:'',instruction:'',hour:8,minute:0,startDate:'2026-12-12',endDate:'2026-12-14');expect(m.dueOn(DateTime(2026,12,11)),false);expect(m.dueOn(DateTime(2026,12,12)),true);expect(m.dueOn(DateTime(2026,12,14)),true);expect(m.dueOn(DateTime(2026,12,15)),false);});
 test('serialization round trip',(){final m=med('a','X');expect(Medication.fromJson(m.toJson()).toJson(),m.toJson());});
}
