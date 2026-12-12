import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/command_center.dart';
import 'package:nainom/core/performance.dart';
void main(){
 test('tool search matches tokens',(){
 final d=AppDestination('Medicine index','Official drug labels','generic brand',Icons.search,(){});
 expect(d.matches('GENERIC labels'),true);expect(d.matches('generic alarm'),false);expect(d.matches(''),true);
 });
 test('frame report measures actual samples',(){
 expect(FrameReport.from([],16.7).count,0);
 final report=FrameReport.from([const FrameSample(1000,2000),const FrameSample(18000,1000)],16.7);
 expect(report.count,2);expect(report.overBudget,1);expect(report.p95,18);
 });
}
