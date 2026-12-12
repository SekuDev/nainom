import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/label_detail.dart';
void main(){
 const xml='<document xmlns="urn:hl7-org:v3"><setId root="sample"/><effectiveTime value="20261201"/><section><code code="34066-1"/><title>Warning</title><text><paragraph>Sample warning</paragraph></text></section><section><title>Additional information</title><text><paragraph>Sample text</paragraph><table><tr><td>10</td></tr></table></text></section></document>';
 test('SPL retains warning and unexpected narrative heading',(){final label=parseSplLabel(xml,'sample');expect(label.sourceName,'DailyMed SPL');expect(label.sections['boxed_warning']!.single,'Sample warning');expect(label.titles.values,contains('Additional information'));expect(label.sections.values.last.single,contains('consult the original label'));});
 test('rejects wrong identity and declarations',(){expect(()=>parseSplLabel(xml,'wrong'),throwsFormatException);expect(()=>parseSplLabel('<!DOCTYPE x>'+xml,'sample'),throwsFormatException);});
}
