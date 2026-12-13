import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/medicine_query.dart';
void main(){
 test('Philippine terms normalize into US combination query',(){
 final q=MedicineQuery.parse('Ibuprofen + Paracetamol');
 expect(q.ingredients,['ibuprofen','acetaminophen']);
 expect(combinationExpression(q),'openfda.substance_name:"ibuprofen" AND openfda.substance_name:"acetaminophen"');
 });
 test('single aliases and named combinations',(){
 expect(MedicineQuery.parse('Salbutamol').sourceTerm,'albuterol');
 expect(MedicineQuery.parse('Co-amoxiclav').ingredients,['amoxicillin','clavulanate potassium']);
 expect(MedicineQuery.parse('Paracetamol / Ibuprofen').combination,true);
 });
 test('combination rejects injected query operators',(){expect(MedicineQuery.parse('ibuprofen + "x"').valid,false);});
 test('exact metadata rejects missing and extra ingredients and duplicates',(){
 final q=MedicineQuery.parse('Ibuprofen + Paracetamol');
 final raw='{"meta":{"results":{"total":4}},"results":[{"set_id":"55cd65fc-91bf-4979-e063-6294a90ab9b7","openfda":{"brand_name":["Example combination"],"substance_name":["ACETAMINOPHEN","IBUPROFEN"]}},{"set_id":"9cec2952-6f40-4352-8ffd-b46988b7df31","openfda":{"substance_name":["IBUPROFEN"]}},{"set_id":"030d9bca-a934-6ef9-e063-6394a90a8277","openfda":{"substance_name":["IBUPROFEN","ACETAMINOPHEN","CAFFEINE"]}},{"set_id":"55cd65fc-91bf-4979-e063-6294a90ab9b7","openfda":{"substance_name":["IBUPROFEN","ACETAMINOPHEN"]}}]}';
 final r=parseCombination(raw,q);expect(r.sourceTotal,4);expect(r.candidates.length,1);
 expect(r.candidates.single.id,'55cd65fc-91bf-4979-e063-6294a90ab9b7');
 });
 test('RxNorm results retain distinct valid concept IDs',(){
 final r=parseRxNames('{"drugGroup":{"conceptGroup":[{"tty":"SCD","conceptProperties":[{"rxcui":"123","name":"Sample product"},{"rxcui":"123","name":"Duplicate"}]}]}}');
 expect(r.length,1);expect(r.single.id,'123');
 });
}
