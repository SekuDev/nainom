String normalizeIngredient(String value) => value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

String dateKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

class Medication {
  final String id, name, ingredient, instruction;
  final int hour, minute;
  final List<int> weekdays;
  const Medication({required this.id, required this.name, required this.ingredient, required this.instruction, required this.hour, required this.minute, this.weekdays = const [1,2,3,4,5,6,7]});
  bool dueOn(DateTime date) => weekdays.contains(date.weekday);
  String doseKey(DateTime date) => '$id:${dateKey(date)}';
  Map<String,dynamic> toJson()=>{'id':id,'name':name,'ingredient':ingredient,'instruction':instruction,'hour':hour,'minute':minute,'weekdays':weekdays};
  factory Medication.fromJson(Map<String,dynamic> j)=>Medication(id:j['id'] as String,name:j['name'] as String,ingredient:j['ingredient'] as String,instruction:j['instruction'] as String,hour:j['hour'] as int,minute:j['minute'] as int,weekdays:List<int>.from(j['weekdays'] as List));
}

List<List<Medication>> matchingIngredients(List<Medication> meds) {
  final result = <List<Medication>>[];
  for (var i=0;i<meds.length;i++) {
    final a=normalizeIngredient(meds[i].ingredient);
    if(a.isEmpty) continue;
    for(var j=i+1;j<meds.length;j++){
      if(a==normalizeIngredient(meds[j].ingredient)) result.add([meds[i],meds[j]]);
    }
  }
  return result;
}
