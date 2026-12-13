import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/product_lookup.dart';
void main(){
 test('printed US NDC accepts supported hyphenated patterns without guessing',(){
  for(final value in ['1234-5678-90','12345-678-90','12345-6789-0','12345-6789-01'])expect(validPrintedNdc(value),true);
  for(final value in ['12345678901','1234567890123','123-456-789','12345-6789-01 x'])expect(validPrintedNdc(value),false);
 });
}
