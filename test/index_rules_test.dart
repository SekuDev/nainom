import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/knowledge.dart';
import 'package:nainom/core/safety_rules.dart';
void main(){
 test('name index accepts official string pagination metadata',(){final data=parseIndex('{"metadata":{"total_elements":"301","total_pages":"11"},"data":[{"drug_name":"EXAMPLE","name_type":"G"}]}',names:true);expect(data.total,301);expect(data.pages,11);expect(data.names.single.name,'EXAMPLE');});
 test('listed pair works in either order, aliases normalize',(){expect(reviewLabelRules(['nitroglycerin','sildenafil citrate']).length,1);expect(reviewLabelRules(['warfarin sodium','ibuprofen']).length,1);});
 test('unlisted and single ingredients never generate a positive clearance',(){expect(reviewLabelRules(['fictional a','fictional b']),isEmpty);expect(reviewLabelRules(['warfarin']),isEmpty);});
 test('separately entered combination ingredients are reviewed',(){expect(reviewLabelRules(['dofetilide','trimethoprim / sulfamethoxazole']).length,1);});
}
