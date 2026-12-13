import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/safety_rules.dart';
import 'package:nainom/core/medicine_query.dart';
void main(){
 test('single and combination entries overlap through naming alias',(){
  final result=ingredientOverlaps(['Ibuprofen + Paracetamol','Acetaminophen','Ibuprofen']);
  expect(result.length,2);expect(result.first.shared,{'acetaminophen'});expect(result.last.shared,{'ibuprofen'});
 });
 test('within one product is not a duplicate across entries',(){expect(ingredientOverlaps(['Ibuprofen + Ibuprofen']),isEmpty);});
 test('no unsupported match from substrings',(){expect(ingredientOverlaps(['metformin','metformin hydrochloride']),isEmpty);});
 test('combination names feed selected warning rules',(){expect(reviewLabelRules(['warfarin','ibuprofen + paracetamol']).any((r)=>r.a=='warfarin'&&r.b=='ibuprofen'),true);});
 test('brand containing and is not split',(){expect(MedicineQuery.parse('Brand and Company').combination,false);});
}
