import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/motion_lab.dart';
void main(){test('all planned named previews are present and distinct',(){expect(motionCatalog.length,44);expect(motionCatalog.toSet().length,44);});}
