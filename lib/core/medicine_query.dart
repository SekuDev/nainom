import 'dart:convert';
import 'dart:io';

const medicineAliases=<String,String>{
 'paracetamol':'acetaminophen','salbutamol':'albuterol','cefalexin':'cephalexin',
 'chlorphenamine':'chlorpheniramine','glyceryl trinitrate':'nitroglycerin',
 'co-amoxiclav':'amoxicillin + clavulanate potassium',
 'co-trimoxazole':'sulfamethoxazole + trimethoprim',
};
String cleanMedicineName(String s)=>s.trim().toLowerCase().replaceAll(RegExp(r'\s+'),' ');
String normalizeMedicineName(String s){final clean=cleanMedicineName(s);return medicineAliases[clean]??clean;}
class MedicineQuery{
 final String original;
 final List<String> ingredients;
 const MedicineQuery(this.original,this.ingredients);
 factory MedicineQuery.parse(String text){
  final normalized=normalizeMedicineName(text);
  final pieces=normalized.split(RegExp(r'\s*(?:\+|/|,|;)\s*',caseSensitive:false));
  return MedicineQuery(text.trim(),pieces.expand((s)=>normalizeMedicineName(s).split(RegExp(r'\s*\+\s*'))).where((s)=>s.isNotEmpty).toSet().toList());
 }
 bool get combination=>ingredients.length>1;
 String get sourceTerm=>ingredients.join(' / ');
 String get rxTerm=>([...ingredients]..sort()).join(' / ');
 bool get renamed=>cleanMedicineName(original)!=sourceTerm;
 bool get valid=>ingredients.isNotEmpty&&ingredients.length<=5&&ingredients.every((s)=>RegExp(r'^[a-z0-9 .()\-]{1,100}$').hasMatch(s));
}
class SourceCandidate{
 final String id,title,effective;final List<String> substances;
 const SourceCandidate(this.id,this.title,this.effective,this.substances);
}
bool exactSetId(String s)=>RegExp(r'^[a-fA-F0-9]{8}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{12}$').hasMatch(s);
List<String> strings(dynamic x)=>x is List?x.whereType<String>().where((s)=>s.trim().isNotEmpty).toList():const [];
String combinationExpression(MedicineQuery q){
 if(!q.combination||!q.valid)throw const FormatException('Invalid ingredient combination');
 return q.ingredients.map((s)=>'openfda.substance_name:"$s"').join(' AND ');
}
class CombinationPage{
 final List<SourceCandidate> candidates;final int sourceTotal;
 const CombinationPage(this.candidates,this.sourceTotal);
}
CombinationPage parseCombination(String body,MedicineQuery q){
 final j=jsonDecode(body) as Map<String,dynamic>;
 final results=j['results'];
 if(results is! List)throw const FormatException('Missing source results');
 final required=q.ingredients.toSet(),seen=<String>{},rows=<SourceCandidate>[];
 for(final r in results.whereType<Map<String,dynamic>>()){
  final id=r['set_id'];
  final fields=r['openfda'];
  if(id is! String||!exactSetId(id)||fields is! Map)continue;
  final substances=strings(fields['substance_name']);
  final actual=substances.map(normalizeMedicineName).toSet();
  // Never return a single ingredient or an extra-ingredient product as an exact combination.
  if(actual.length!=required.length||!actual.containsAll(required)||!seen.add(id.toLowerCase()))continue;
  final brand=strings(fields['brand_name']),generic=strings(fields['generic_name']);
  final title=brand.isNotEmpty?brand.first:generic.isNotEmpty?generic.first:substances.join(' + ');
  rows.add(SourceCandidate(id,title,r['effective_time']?.toString()??'Not supplied',substances));
 }
 final meta=j['meta'],paging=meta is Map?meta['results']:null;
 final total=paging is Map?int.tryParse(paging['total'].toString())??results.length:results.length;
 return CombinationPage(rows,total);
}
Future<CombinationPage> fetchCombination(MedicineQuery q,int page)async{
 if(page<1||page>40)throw const FormatException('Invalid page');
 final expression=combinationExpression(q);
 final client=HttpClient()..connectionTimeout=const Duration(seconds:10);
 try{
  final url=Uri.https('api.fda.gov','/drug/label.json',{'search':expression,'limit':'25','skip':'${(page-1)*25}'});
  final req=await client.getUrl(url).timeout(const Duration(seconds:15));req.followRedirects=false;
  final res=await req.close().timeout(const Duration(seconds:15));
  final bytes=<int>[];
  await for(final chunk in res.timeout(const Duration(seconds:15))){bytes.addAll(chunk);if(bytes.length>12000000)throw const FormatException('Source response too large');}
  final body=utf8.decode(bytes);
  if(res.statusCode==404){
   final j=jsonDecode(body);
   if(j is Map&&j['error'] is Map&&j['error']['code']=='NOT_FOUND')return const CombinationPage([],0);
  }
  if(res.statusCode!=200)throw HttpException('openFDA unavailable: ${res.statusCode}');
  return parseCombination(body,q);
 }finally{client.close(force:true);}
}
class RxName{
 final String id,name,type;
 const RxName(this.id,this.name,this.type);
}
List<RxName> parseRxNames(String body){
 final j=jsonDecode(body) as Map<String,dynamic>;
 final group=j['drugGroup'];
 final groups=group is Map?group['conceptGroup']:null;
 if(groups is! List)return [];
 final result=<RxName>[],seen=<String>{};
 for(final g in groups.whereType<Map<String,dynamic>>()){
  if(!const ['SCD','SBD','GPCK','BPCK'].contains(g['tty']))continue;
  final props=g['conceptProperties'];if(props is! List)continue;
  for(final r in props.whereType<Map<String,dynamic>>()){
   final id=r['rxcui'],name=r['name'];
   if(id is String&&RegExp(r'^\d{1,12}$').hasMatch(id)&&name is String&&name.isNotEmpty&&seen.add(id))result.add(RxName(id,name,g['tty'] as String));
  }
 }
 return result;
}
Future<List<RxName>> fetchRxNames(String term)async{
 final c=HttpClient()..connectionTimeout=const Duration(seconds:10);
 try{
  final req=await c.getUrl(Uri.https('rxnav.nlm.nih.gov','/REST/drugs.json',{'name':term})).timeout(const Duration(seconds:15));req.followRedirects=false;
  final res=await req.close().timeout(const Duration(seconds:15));
  if(res.statusCode!=200)throw HttpException('RxNorm unavailable');
  final bytes=<int>[];await for(final chunk in res.timeout(const Duration(seconds:15))){bytes.addAll(chunk);if(bytes.length>3000000)throw const FormatException('Source response too large');}
  return parseRxNames(utf8.decode(bytes));
 }finally{c.close(force:true);}
}

// Local names are navigation suggestions, not inferred product identities.
List<String> localMedicineSuggestions(String input,Iterable<String> names,{int limit=6}){
 final key=cleanMedicineName(input);
 if(key.length<2||MedicineQuery.parse(key).combination)return [];
 final rows=names.where((n)=>cleanMedicineName(n).contains(key)&&cleanMedicineName(n)!=key).toSet().toList();
 rows.sort((a,b){final ap=cleanMedicineName(a).startsWith(key)?0:1,bp=cleanMedicineName(b).startsWith(key)?0:1;return ap==bp?a.compareTo(b):ap.compareTo(bp);});
 return rows.take(limit).toList();
}
