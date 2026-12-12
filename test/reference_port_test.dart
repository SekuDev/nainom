import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/reference_names.dart';
import 'package:nainom/core/medication.dart';
void main(){
 test('original search-name count and distinct values',(){expect(referenceNames.length,139);expect(referenceNames.toSet().length,139);});
 test('appearance is separate from clinical form',(){const m=Medication(id:'a',name:'Sample',ingredient:'',instruction:'',hour:8,minute:0,form:'Recorded form',artForm:'Capsule',doseText:'Recorded amount');final r=Medication.fromJson(m.toJson());expect(r.form,'Recorded form');expect(r.displayForm,'Capsule');expect(r.doseText,'Recorded amount');});
}
