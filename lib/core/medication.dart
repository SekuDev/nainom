String normalizeIngredient(String value) => value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

String dateKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

class Medication {
  final String id, name, ingredient, instruction;
  final String strength, form, startDate, endDate, artForm, reason, doseText, mealNote;
  final int hour, minute, artColor, artAccent, intervalDays;
  final List<int> weekdays;
  const Medication({required this.id, required this.name, required this.ingredient, required this.instruction, required this.hour, required this.minute, this.weekdays = const [1,2,3,4,5,6,7], this.strength='', this.form='', this.startDate='', this.endDate='', this.artColor=0, this.artAccent=10, this.artForm='', this.reason='', this.doseText='', this.mealNote='',this.intervalDays=0});
  String get displayForm=>artForm.isEmpty?form:artForm;
  bool activeOn(DateTime date){final key=dateKey(date);return (startDate.isEmpty||key.compareTo(startDate)>=0)&&(endDate.isEmpty||key.compareTo(endDate)<=0);}
  bool dueOn(DateTime date){
    if(!activeOn(date))return false;
    if(intervalDays==0)return weekdays.contains(date.weekday);
    final anchor=DateTime.tryParse(startDate);
    if(anchor==null||intervalDays<2||intervalDays>30)return false;
    final elapsed=DateTime.utc(date.year,date.month,date.day).difference(DateTime.utc(anchor.year,anchor.month,anchor.day)).inDays;
    return elapsed>=0&&elapsed%intervalDays==0;
  }
  String get recurrenceLabel=>intervalDays>0?'Every $intervalDays days':weekdays.length==7?'Every day':weekdays.map((d)=>const ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'][d-1]).join(', ');

  String doseKey(DateTime date) => '$id:${dateKey(date)}';
  Map<String,dynamic> toJson()=>{'id':id,'name':name,'ingredient':ingredient,'instruction':instruction,'hour':hour,'minute':minute,'weekdays':weekdays,'strength':strength,'form':form,'startDate':startDate,'endDate':endDate,'artColor':artColor,'artAccent':artAccent,'artForm':artForm,'reason':reason,'doseText':doseText,'mealNote':mealNote,'intervalDays':intervalDays};
  factory Medication.fromJson(Map<String,dynamic> j)=>Medication(id:j['id'] as String,name:j['name'] as String,ingredient:j['ingredient'] as String,instruction:j['instruction'] as String,hour:j['hour'] as int,minute:j['minute'] as int,weekdays:List<int>.from(j['weekdays'] as List),strength:j['strength'] as String? ?? '',form:j['form'] as String? ?? '',startDate:j['startDate'] as String? ?? '',endDate:j['endDate'] as String? ?? '',artColor:j['artColor'] as int? ?? 0,artAccent:j['artAccent'] as int? ?? 10,artForm:j['artForm'] as String? ?? '',reason:j['reason'] as String? ?? '',doseText:j['doseText'] as String? ?? '',mealNote:j['mealNote'] as String? ?? '',intervalDays:j['intervalDays'] as int? ?? 0);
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
