import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/workspace.dart';
void main(){
 test('schedule groups partition all 24 hours without changing time',(){
  expect(List.generate(24,periodForHour).where((p)=>p==SchedulePeriod.overnight).length,6);
  expect(periodForHour(6),SchedulePeriod.morning);
  expect(periodForHour(12),SchedulePeriod.afternoon);
  expect(periodForHour(18),SchedulePeriod.evening);
  expect(periodForHour(23),SchedulePeriod.evening);
 });
}
