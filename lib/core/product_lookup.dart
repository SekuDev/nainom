import 'package:flutter/material.dart';
import 'knowledge.dart';
import 'medicine_query.dart';
import 'label_detail.dart';
import 'glass.dart';

/// No guessing of an NDC from a barcode, and no automatic conversion between
/// 10- and 11-digit forms. Exact characters are passed to the source.
bool validPrintedNdc(String value)=>RegExp(r'^(?:\d{4}-\d{4}-\d{2}|\d{5}-\d{3}-\d{2}|\d{5}-\d{4}-\d|\d{5}-\d{4}-\d{2})$').hasMatch(value);
class ProductLookup extends StatefulWidget{
 const ProductLookup({super.key});
 @override State<ProductLookup> createState()=>_ProductLookupState();
}
class _ProductLookupState extends State<ProductLookup>{
 final controller=TextEditingController();
 bool byId=false,busy=false;
 int generation=0,page=1;String? error,submitted;
 IndexPageData? result;
 @override void dispose(){controller.dispose();super.dispose();}
 void reset(bool id){generation++;controller.clear();setState((){byId=id;busy=false;error=null;result=null;submitted=null;page=1;});}
 Future<void> find({int requested=1})async{
  final value=requested==1?controller.text.trim():submitted??'';
  final id=byId;
  if(id?!exactSetId(value):!validPrintedNdc(value)){
   generation++;setState((){busy=false;result=null;error=id?'Enter a complete DailyMed SET ID.':'Enter the exact hyphenated US NDC printed on the product.';});return;
  }
  final ticket=++generation;
  FocusScope.of(context).unfocus();
  setState((){busy=true;error=null;result=null;submitted=value;page=requested;});
  try{
   final data=await fetchIndex('',page:requested,names:false,ndc:id?null:value,setId:id?value:null);
   if(mounted&&ticket==generation)setState(()=>result=id?IndexPageData(total:data.total,pages:data.pages,labels:data.labels.where((row)=>row.setId.toLowerCase()==value.toLowerCase()).toList()):data);
  }catch(_){if(mounted&&ticket==generation)setState(()=>error='Could not retrieve product records. Try again when online.');}
  finally{if(mounted&&ticket==generation)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  GlassPanel(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Text('Exact product lookup',style:Theme.of(context).textTheme.headlineSmall),
   const SizedBox(height:6),const Text('US reference identifiers only. A match does not establish Philippine registration, authenticity, or product equivalence.'),
   const SizedBox(height:12),
   Wrap(spacing:8,runSpacing:6,children:[ChoiceChip(label:const Text('Printed US NDC'),selected:!byId,onSelected:(_)=>reset(false)),ChoiceChip(label:const Text('DailyMed SET ID'),selected:byId,onSelected:(_)=>reset(true))]),
   const SizedBox(height:8),TextField(controller:controller,maxLength:40,textInputAction:TextInputAction.search,onSubmitted:(_)=>find(),decoration:InputDecoration(labelText:byId?'Complete label UUID':'Hyphenated US NDC',helperText:byId?'The ID shown on a DailyMed label':'Do not enter an ordinary UPC or EAN barcode.',helperMaxLines:3)),
   FilledButton.icon(onPressed:busy?null:()=>find(),icon:const Icon(Icons.search),label:const Text('Find exact reference')),
   if(busy)const LinearProgressIndicator(),
   if(error!=null)Padding(padding:const EdgeInsets.only(top:8),child:Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)))
  ])),
  if(result!=null)...[
   const SizedBox(height:12),Text('Source results for $submitted',style:Theme.of(context).textTheme.titleLarge),
   const SizedBox(height:5),
   if(result!.labels.isEmpty)const Text('No matching label returned. Verify the printed identifier and local product; no result does not establish absence.'),
   for(final r in result!.labels)Padding(padding:const EdgeInsets.only(top:8),child:GlassPanel(child:ListTile(title:Text(r.title),subtitle:Text('DailyMed · ${r.published}'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>LabelDetailPage(title:r.title,setId:r.setId,published:r.published,source:r.url)))))),
   if(result!.pages>1)Wrap(alignment:WrapAlignment.spaceBetween,crossAxisAlignment:WrapCrossAlignment.center,children:[TextButton(onPressed:page>1?(){controller.text=submitted??'';find(requested:page-1);}:null,child:const Text('Previous')),Text('$page / ${result!.pages}'),TextButton(onPressed:page<result!.pages?()=>find(requested:page+1):null,child:const Text('Next'))])
  ]
 ]);
}
