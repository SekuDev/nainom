import 'dart:convert';
import 'package:flutter/material.dart';
import 'language.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'design.dart';
import 'privacy.dart';

class InventoryItem {
  final String id,name,unit,expiry;
  final int quantity,threshold;
  const InventoryItem({required this.id,required this.name,required this.quantity,required this.threshold,required this.unit,required this.expiry});
  bool get low=>quantity<=threshold;
  Map<String,dynamic> toJson()=>{'id':id,'name':name,'quantity':quantity,'threshold':threshold,'unit':unit,'expiry':expiry};
  factory InventoryItem.fromJson(Map<String,dynamic> v)=>InventoryItem(id:v['id'] as String,name:v['name'] as String,quantity:v['quantity'] as int,threshold:v['threshold'] as int,unit:v['unit'] as String,expiry:v['expiry'] as String);
}
class InventoryPage extends StatefulWidget{
  final SharedPreferences prefs;
  const InventoryPage({super.key,required this.prefs});
  @override State<InventoryPage> createState()=>_InventoryPageState();
}
class _InventoryPageState extends State<InventoryPage>{
  List<InventoryItem> items=[];
  bool busy=true,failed=false;
  @override void initState(){super.initState();load();}
  Future<void> load()async{try{final raw=await RecordStore.readTool(widget.prefs,'stock_v1');final next=(jsonDecode(raw) as List).map((e)=>InventoryItem.fromJson(Map<String,dynamic>.from(e as Map))).toList();if(mounted)setState(()=>items=next);}catch(_){if(mounted)setState(()=>failed=true);}finally{if(mounted)setState(()=>busy=false);}}
  Future<void> persist(List<InventoryItem> next)async{
    if(busy||failed)return;setState(()=>busy=true);
    try{await RecordStore.writeTool('stock_v1',jsonEncode(next.map((i)=>i.toJson()).toList()));if(mounted)setState(()=>items=next);}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not save inventory.')));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> edit([InventoryItem? item])async{
    final changed=await showModalBottomSheet<InventoryItem>(context:context,isScrollControlled:true,useSafeArea:true,builder:(_)=>InventoryEditor(item:item));
    if(changed!=null&&mounted)await persist(item==null?[...items,changed]:items.map((i)=>i.id==item.id?changed:i).toList());
  }
  @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    const SectionHero(eyebrow:'INVENTORYCORE',title:'Your medicine supply.',subtitle:'Track fictional stock, refill thresholds and expiry dates. Counts are manually maintained, not dosing instructions.',icon:Icons.inventory_2_outlined),
    const SizedBox(height:14),
    if(busy)const LinearProgressIndicator(),
    if(failed)const Text('Inventory could not be loaded. Changes are disabled.'),
    FilledButton.icon(onPressed:busy||failed?null:()=>edit(),icon:const Icon(Icons.add),label:const CareText('Add stock item')),
    const SizedBox(height:14),
    if(items.isEmpty&&!busy)const EmptyPanel(icon:Icons.inventory_2_outlined,title:'No stock entries',subtitle:'Add a test item to track supply.'),
    for(final item in items)Padding(padding:const EdgeInsets.only(bottom:12),child:Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Expanded(child:Text(item.name,style:Theme.of(context).textTheme.titleLarge)),if(item.low)const Icon(Icons.warning_amber_rounded)]),
      Text('${item.quantity} ${item.unit}',style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)),
      Text('Refill threshold: ${item.threshold} • Expiry: ${item.expiry.isEmpty?'Not recorded':item.expiry}'),
      if(item.low)const Text('Recorded stock is at or below your refill threshold. Review your supply.'),
      Wrap(spacing:8,children:[OutlinedButton.icon(onPressed:busy||failed?null:()=>edit(item),icon:const Icon(Icons.edit_outlined),label:const CareText('Edit')),TextButton(onPressed:busy||failed?null:()async{final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Remove this stock entry?'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const CareText('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const CareText('Remove'))]));if(yes==true&&mounted)await persist(items.where((i)=>i.id!=item.id).toList());},child:const CareText('Remove'))])
    ]))))
  ]);
}
class InventoryEditor extends StatefulWidget{
  final InventoryItem? item;
  const InventoryEditor({super.key,this.item});
  @override State<InventoryEditor> createState()=>_InventoryEditorState();
}
class _InventoryEditorState extends State<InventoryEditor>{
  final form=GlobalKey<FormState>();
  late final TextEditingController name,quantity,threshold,unit,expiry;
  @override void initState(){super.initState();final i=widget.item;name=TextEditingController(text:i?.name??'');quantity=TextEditingController(text:i?.quantity.toString()??'0');threshold=TextEditingController(text:i?.threshold.toString()??'0');unit=TextEditingController(text:i?.unit??'units');expiry=TextEditingController(text:i?.expiry??'');}
  @override void dispose(){name.dispose();quantity.dispose();threshold.dispose();unit.dispose();expiry.dispose();super.dispose();}
  String? number(String? v){final n=int.tryParse(v??'');return n==null||n<0||n>100000?'Enter 0 to 100000':null;}
  @override Widget build(BuildContext context)=>Padding(padding:EdgeInsets.fromLTRB(20,12,20,MediaQuery.viewInsetsOf(context).bottom+20),child:SingleChildScrollView(child:Form(key:form,child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Text(widget.item==null?'Add test stock':'Edit stock',style:Theme.of(context).textTheme.headlineSmall),
    const SizedBox(height:12),TextFormField(controller:name,decoration:const InputDecoration(labelText:'Item name'),validator:(v)=>v==null||v.trim().isEmpty?'Enter an item name':null),
    const SizedBox(height:10),TextFormField(controller:quantity,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Current quantity'),validator:number),
    const SizedBox(height:10),TextFormField(controller:unit,decoration:const InputDecoration(labelText:'Unit (e.g. tablets, bottles)'),validator:(v)=>v==null||v.trim().isEmpty?'Enter a unit':null),
    const SizedBox(height:10),TextFormField(controller:threshold,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Refill threshold'),validator:number),
    const SizedBox(height:10),TextFormField(controller:expiry,readOnly:true,decoration:InputDecoration(labelText:'Expiry (optional)',suffixIcon:IconButton(tooltip:'Clear expiry',onPressed:expiry.clear,icon:const Icon(Icons.close))),onTap:()async{final d=await showDatePicker(context:context,initialDate:DateTime.tryParse(expiry.text)??DateTime.now(),firstDate:DateTime(2020),lastDate:DateTime(2100));if(d!=null&&mounted)expiry.text='${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';}),
    const SizedBox(height:14),FilledButton(onPressed:(){if(form.currentState!.validate())Navigator.pop(context,InventoryItem(id:widget.item?.id??DateTime.now().microsecondsSinceEpoch.toString(),name:name.text.trim(),quantity:int.parse(quantity.text),threshold:int.parse(threshold.text),unit:unit.text.trim(),expiry:expiry.text));},child:const CareText('Save stock'))
  ]))));
}
