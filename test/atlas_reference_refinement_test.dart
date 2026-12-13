import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/medicine_query.dart';
import 'package:nainom/core/label_detail.dart';
void main(){
 test('compound alias inside a larger query is expanded',(){expect(MedicineQuery.parse('co-amoxiclav + paracetamol').ingredients,['amoxicillin','clavulanate potassium','acetaminophen']);});
 test('local search suggests names without assigning an identity',(){expect(localMedicineSuggestions('para',['Ibuprofen + Paracetamol','Paracetamol','Paracetamol sample']),['Paracetamol','Paracetamol sample','Ibuprofen + Paracetamol']);expect(localMedicineSuggestions('a + b',['A']),isEmpty);});
 test('label metadata is preserved and unknown headings are not guessed',(){
 final label=parseSplLabel('<document><setId root="sample"/><title>Sample title</title><versionNumber value="3"/><section><code code="34073-7"/><text>Sample interaction section</text></section></document>','sample');
 expect(label.documentTitle,'Sample title');expect(label.version,'3');expect(labelCategory('drug_interactions_3'),'Safety');expect(labelCategory('spl_2'),'Other sections');
 });
 test('empty fallback source does not count as a label',(){expect(()=>parseOfficialLabel('{"results":[{"set_id":"sample"}]}','sample'),throwsFormatException);});
}
