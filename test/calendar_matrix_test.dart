import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/calendar.dart';
import 'package:nainom/core/medication.dart';
void main(){
 for(var mask=1;mask<128;mask++){
  for(var weekday=1;weekday<=7;weekday++){
   test('weekly mask $mask weekday $weekday',(){
    final days=[for(var d=1;d<=7;d++)if((mask&(1<<(d-1)))!=0)d];
    final date=DateTime(2026,12,7+weekday-1);
    final m=Medication(id:'sample',name:'Sample',ingredient:'',instruction:'',hour:8,minute:0,weekdays:days,startDate:'2026-12-07',endDate:'2026-12-13');
    final expected=days.contains(weekday);
    final result=scheduleDay(date,[m],{m.doseKey(date)});
    expect(result.entries.length,expected?1:0);
    expect(result.logged,expected?1:0);
    expect(m.dueOn(DateTime(2026,12,6)),false);
    expect(m.dueOn(DateTime(2026,12,14)),false);
   });
  }
 }
 for(var year=2024;year<=2028;year++){
  for(var month=1;month<=12;month++){
   test('calendar layout $year/$month',(){
    final dates=monthDates(DateTime(year,month));
    expect(dates.first.weekday,1);expect(dates.last.weekday,7);
    expect(dates.length%7,0);
    expect(dates.where((d)=>d.month==month).length,DateTime(year,month+1,0).day);
   });
  }
 }
}
