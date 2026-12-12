import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/health.dart';
void main(){test('health record round trips without clinical interpretation',(){const r=HealthEntry(id:'1',kind:'labs',title:'Sample',value:'4.5',note:'Sample',date:'2026-12-12',unit:'units');final copy=HealthEntry.fromJson(r.toJson());expect(copy.value,'4.5');expect(copy.unit,'units');});}
