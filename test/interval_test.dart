import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/medication.dart';
void main(){
 for(var n=2;n<=30;n++){
  test('interval $n spans year boundary',(){
   final m=Medication(id:'m',name:'Sample',ingredient:'',instruction:'',hour:8,minute:30,startDate:'2026-12-20',endDate:'2027-03-01',intervalDays:n);
   for(var d=-1;d<=75;d++){
    final date=DateTime(2026,12,20+d);
    expect(m.dueOn(date),d>=0&&d% n==0&&dateKey(date).compareTo('2027-03-01')<=0);
   }
   expect(Medication.fromJson(m.toJson()).intervalDays,n);
  });
 }
 test('legacy records retain weekly recurrence',(){const m=Medication(id:'m',name:'Sample',ingredient:'',instruction:'',hour:8,minute:0,weekdays:[1]);final j=m.toJson()..remove('intervalDays');expect(Medication.fromJson(j).intervalDays,0);});
}
