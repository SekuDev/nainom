import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nainom/core/visual.dart';
import 'package:nainom/core/medication.dart';
void main(){
 test('old records preserve appearance defaults',(){const m=Medication(id:'a',name:'Sample',ingredient:'',instruction:'',hour:8,minute:0);final j=m.toJson()..remove('artColor')..remove('artAccent');expect(Medication.fromJson(j).artAccent,10);});
 testWidgets('dose card shows actual logged state',(tester)async{await tester.pumpWidget(const MaterialApp(home:Scaffold(body:DoseSurface(med:Medication(id:'a',name:'Sample',ingredient:'',instruction:'',hour:8,minute:0),logged:false,enabled:false,onToggle:_noop))));expect(find.text('Not logged'),findsOneWidget);expect(tester.takeException(),isNull);});
}
void _noop(){}
