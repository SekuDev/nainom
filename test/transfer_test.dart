import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/transfer.dart';
import 'package:nainom/core/medication.dart';
void main(){
 const m=Medication(id:'sample',name:'Sample',ingredient:'',instruction:'',hour:8,minute:0);
 test('portable schema round trip',(){final r=TransferRecords.decode(const TransferRecords([m],{'sample:2026-01-01'}).encode());expect(r.meds.single.id,'sample');expect(r.taken.single,'sample:2026-01-01');});
 test('duplicate IDs rejected',(){expect(()=>TransferRecords.decode(const TransferRecords([m,m],{}).encode()),throwsFormatException);});
 test('future dose records rejected',(){expect(()=>TransferRecords.decode(const TransferRecords([m],{'sample:2100-01-01'}).encode()),throwsFormatException);});
 test('unknown schema rejected',(){expect(()=>TransferRecords.decode('{"schema":2,"meds":[],"taken":[]}'),throwsFormatException);});
}
