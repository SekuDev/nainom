import 'package:flutter/material.dart';
import 'motion.dart';
import 'language.dart';
import 'medicine_query.dart';
import 'package:url_launcher/url_launcher.dart';

class LabelRule {
  final String a,b,level,reason,setId;
  const LabelRule(this.a,this.b,this.level,this.reason,this.setId);
  Uri get source=>Uri.https('dailymed.nlm.nih.gov','/dailymed/drugInfo.cfm',{'setid':setId});
}
const labelRules=<LabelRule>[
  LabelRule('sildenafil','nitroglycerin','Contraindication in US label','Organic nitrates can markedly increase the blood-pressure-lowering effect of sildenafil.','1ed2420b-478a-ca9c-0330-85c845acdd32'),
  LabelRule('sildenafil','isosorbide mononitrate','Contraindication in US label','Organic nitrates can markedly increase the blood-pressure-lowering effect of sildenafil.','1ed2420b-478a-ca9c-0330-85c845acdd32'),
  LabelRule('sildenafil','isosorbide dinitrate','Contraindication in US label','Organic nitrates can markedly increase the blood-pressure-lowering effect of sildenafil.','1ed2420b-478a-ca9c-0330-85c845acdd32'),
  LabelRule('dofetilide','trimethoprim','Contraindication in US label','Trimethoprim increases dofetilide exposure, increasing the concern for dangerous heart rhythms.','26de5f8c-8cec-46f6-a468-69451758a278'),
  LabelRule('dofetilide','verapamil','Contraindication in US label','Verapamil is listed as contraindicated with dofetilide.','5758b429-7970-b7f1-e063-6394a90ac843'),
  LabelRule('dofetilide','hydrochlorothiazide','Contraindication in US label','Hydrochlorothiazide is listed as contraindicated with dofetilide.','5758b429-7970-b7f1-e063-6394a90ac843'),
  LabelRule('simvastatin','clarithromycin','Contraindication in US label','Clarithromycin can raise simvastatin exposure and increase the risk of serious muscle injury.','d0a66646-6774-4fc6-9b26-a98c3a5df274'),
  LabelRule('lovastatin','clarithromycin','Contraindication in US label','Clarithromycin can raise lovastatin exposure and increase the risk of serious muscle injury.','d0a66646-6774-4fc6-9b26-a98c3a5df274'),
  LabelRule('warfarin','ibuprofen','Bleeding risk in US label','Concurrent use increases the risk of serious bleeding.','8eddba53-19c4-411b-b0d4-cb2f948ba125'),
  LabelRule('warfarin','naproxen','Bleeding risk in US label','Concurrent use increases bleeding risk.','8eddba53-19c4-411b-b0d4-cb2f948ba125'),
  LabelRule('warfarin','diclofenac','Bleeding risk in US label','Concurrent use increases bleeding risk.','8eddba53-19c4-411b-b0d4-cb2f948ba125'),
];
String canonicalIngredient(String s){
 final v=cleanMedicineName(s);
 return const {'sildenafil citrate':'sildenafil','warfarin sodium':'warfarin'}[v]??normalizeMedicineName(v);
}
Set<String> enteredIngredientNames(String value){
 final q=MedicineQuery.parse(value);
 if(!q.valid)return {};
 return q.ingredients.map(canonicalIngredient).toSet();
}
class IngredientOverlap{
 final int first,second;final Set<String> shared;
 const IngredientOverlap(this.first,this.second,this.shared);
}
List<IngredientOverlap> ingredientOverlaps(List<String> entries){
 final normalized=entries.map(enteredIngredientNames).toList(),result=<IngredientOverlap>[];
 for(var a=0;a<normalized.length;a++)for(var b=a+1;b<normalized.length;b++){
  final shared=normalized[a].intersection(normalized[b]);
  if(shared.isNotEmpty)result.add(IngredientOverlap(a,b,shared));
 }
 return result;
}
List<LabelRule> reviewLabelRules(Iterable<String> ingredients){
 final names=ingredients.expand(enteredIngredientNames).toSet();
 return labelRules.where((r)=>names.contains(r.a)&&names.contains(r.b)).toList();
}
class SafetyRulePanel extends StatelessWidget{
 final List<String> ingredients;
 const SafetyRulePanel({super.key,required this.ingredients});
 @override Widget build(BuildContext context){
 final matches=reviewLabelRules(ingredients);
 final scheme=Theme.of(context).colorScheme;
 return Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 CareText('Label-based interaction review',style:Theme.of(context).textTheme.titleLarge),
 const SizedBox(height:6),
 Text('Checks ${labelRules.length} selected pairs against entered generic ingredient names. It does not account for all brands, doses, timing, conditions or interactions.'),
 const SizedBox(height:10),
 if(matches.isEmpty)const Text('No listed pair matched. All other combinations remain unassessed. This is not a safety clearance.'),
 for(final r in matches)Padding(padding:const EdgeInsets.only(top:10),child:Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:scheme.errorContainer,borderRadius:BorderRadius.circular(16)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Text('${r.a} + ${r.b}',style:TextStyle(fontWeight:FontWeight.w800,color:scheme.onErrorContainer)),
 Text(r.level,style:TextStyle(fontWeight:FontWeight.w700,color:scheme.onErrorContainer)),
 Text(r.reason,style:TextStyle(color:scheme.onErrorContainer)),
 const Text('Contact a pharmacist or prescriber promptly for advice before using the combination. Do not independently stop or change prescribed treatment.'),
 TextButton.icon(onPressed:()async{try{if(!await launchUrl(r.source,mode:LaunchMode.externalApplication))throw StateError('Unavailable');}catch(_){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Source could not be opened.')));}},icon:const Icon(Icons.open_in_new),label:const CareText('Read source label'))
 ]))),
 if(matches.isNotEmpty)Padding(padding:const EdgeInsets.only(top:12),child:MatchedPairsMap(pairs:matches)),
 const SizedBox(height:8),const Text('Source: selected US DailyMed labels reviewed December 12, 2026. Rules are not independently clinically validated. A pharmacist should review the complete medication list.')
 ])));
 }
}

class MatchedPairsMap extends StatelessWidget{
 final List<LabelRule> pairs;
 const MatchedPairsMap({super.key,required this.pairs});
 @override Widget build(BuildContext context){
 final c=Theme.of(context).colorScheme;
 return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 const Text('Matched pairs only. Unlisted pairs are not assessed.'),
 for(final r in pairs)Padding(padding:const EdgeInsets.only(top:8),child:Row(children:[
 Expanded(child:Text(r.a,textAlign:TextAlign.end)),const SizedBox(width:6),
 TweenAnimationBuilder<double>(tween:Tween(begin:0,end:1),duration:MotionCore.duration(context,340),builder:(context,t,_)=>SizedBox(width:48,height:24,child:CustomPaint(painter:_PairLine(t,c.error)))),
 const SizedBox(width:6),Expanded(child:Text(r.b))
 ]))
 ]);
 }
}
class _PairLine extends CustomPainter{
 final double t;final Color color;
 _PairLine(this.t,this.color);
 @override void paint(Canvas c,Size s){final p=Paint()..color=color..strokeWidth=2..strokeCap=StrokeCap.round;final a=Offset(3,s.height/2),b=Offset(s.width-3,s.height/2);c.drawLine(a,Offset.lerp(a,b,t)!,p);c.drawCircle(a,3,p);c.drawCircle(b,3,p);}
 @override bool shouldRepaint(covariant _PairLine old)=>old.t!=t||old.color!=color;
}
