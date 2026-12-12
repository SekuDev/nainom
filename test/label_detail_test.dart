import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/label_detail.dart';
import 'package:nainom/core/inventory.dart';
void main(){
 test('reject unrelated label',(){expect(()=>parseOfficialLabel('{"results":[{"set_id":"other","warnings":["test"]}]}','exact'),throwsFormatException);});
 test('missing label sections remain absent',(){final l=parseOfficialLabel('{"results":[{"set_id":"exact","effective_time":"20261212","warnings":["test"],"drug_interactions":[]}]}','exact');expect(l.sections['warnings'],['test']);expect(l.sections.containsKey('drug_interactions'),false);});
 test('inventory threshold and round trip',(){const i=InventoryItem(id:'a',name:'Test',quantity:2,threshold:2,unit:'units',expiry:'');expect(i.low,true);expect(InventoryItem.fromJson(i.toJson()).quantity,2);});
}
