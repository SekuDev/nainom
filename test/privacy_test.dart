import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/privacy.dart';
void main(){
 test('accept valid record envelope',(){expect(RecordStore.validate('{"meds":[],"taken":[]}')['meds'],isEmpty);});
 test('reject malformed record envelope',(){expect(()=>RecordStore.validate('{"meds":[],"taken":[1]}'),throwsFormatException);});
}
