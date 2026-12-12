import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/knowledge.dart';
void main(){
 test('DailyMed response preserves title and date and rejects malformed ids',(){
  final result=parseLabels('{"data":[{"title":"Fictional label","setid":"12345678-1234-1234-1234-123456789abc","published_date":"2026-01-01"},{"title":"Invalid","setid":"wrong"}]}');
  expect(result.length,1);expect(result.first.published,'2026-01-01');expect(result.first.url.host,'dailymed.nlm.nih.gov');
 });
 test('empty results stay empty',(){expect(parseLabels('{"data":[]}'),isEmpty);});
}
