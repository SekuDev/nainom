import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/label_metadata.dart';
void main(){
 test('history validates exact set identity',(){
 final body='{"metadata":{"total_pages":"2"},"data":{"spl":{"setid":"sample"},"history":[{"spl_version":"3","published_date":"2026-01-01"}]}}';
 final result=parseLabelMeta(body,'sample',history:true);
 expect(result.pages,2);expect(result.rows.single.value,'3');
 expect(()=>parseLabelMeta(body,'other',history:true),throwsFormatException);
 });
 test('product codes stay in original format',(){
 final result=parseLabelMeta('{"metadata":{"total_pages":"1"},"data":{"setid":"sample","ndcs":[{"ndc":"00000-012-03"}]}}','sample',history:false);
 expect(result.rows.single.value,'00000-012-03');
 });
}
