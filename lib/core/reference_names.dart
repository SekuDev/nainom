import 'package:flutter/material.dart';
import 'motion.dart';

// Search seeds extracted from the original user-provided web app. Names only.
// No clinical instructions, brand equivalences, registrations, or compatibility
// assertions are imported from its manually maintained guide.
const referenceNames=<String>["Acarbose","Alendronate","Allopurinol","Alprazolam","Ambroxol","Amlodipine","Amlodipine + Losartan","Amoxicillin","Apixaban","Ascorbic acid","Aspirin","Atenolol","Atorvastatin","Azithromycin","Betahistine","Bisacodyl","Bisoprolol","Budesonide + Formoterol","Butamirate","Calcium + Vitamin D","Captopril","Carbocisteine","Carvedilol","Cefalexin","Cefixime","Cefuroxime","Celecoxib","Cetirizine","Chlorphenamine","Ciprofloxacin","Clarithromycin","Clonazepam","Clonidine","Clopidogrel","Clotrimazole","Co-amoxiclav","Co-trimoxazole","Colchicine","Dabigatran","Dapagliflozin","Diazepam","Diclofenac","Digoxin","Diphenhydramine","Domperidone","Donepezil","Doxycycline","Empagliflozin","Enalapril","Escitalopram","Esomeprazole","Etoricoxib","Ezetimibe","Famotidine","Febuxostat","Fenofibrate","Ferrous sulfate","Finasteride","Fluoxetine","Fluticasone + Salmeterol","Folic acid","Furosemide","Gabapentin","Glibenclamide","Gliclazide","Glimepiride","Guaifenesin","Hydralazine","Hydrochlorothiazide","Hydrocortisone cream","Hyoscine butylbromide","Ibuprofen","Ibuprofen + Paracetamol","Indapamide","Insulin","Irbesartan","Isosorbide dinitrate","Isosorbide mononitrate","Lactulose","Lagundi","Levofloxacin","Levothyroxine","Linagliptin","Lisinopril","Loperamide","Loratadine","Losartan","Losartan + Hydrochlorothiazide","Mebendazole","Mefenamic acid","Meloxicam","Memantine","Metformin","Methyldopa","Metoprolol","Metronidazole","Montelukast","Mupirocin","Naproxen","Nifedipine","Nitrofurantoin","Nitroglycerin","Olmesartan","Omeprazole","Oral rehydration salts","Pantoprazole","Paracetamol","Perindopril","Phenylephrine + Chlorphenamine + Paracetamol","Pioglitazone","Potassium chloride","Prednisone","Pregabalin","Propranolol","Rivaroxaban","Rosuvastatin","Sacubitril + Valsartan","Salbutamol","Sambong","Sertraline","Sildenafil","Simvastatin","Sitagliptin","Spironolactone","Spironolactone + Furosemide","Tadalafil","Tamsulosin","Telmisartan","Tiotropium","Tramadol","Tranexamic acid","Trimetazidine","Valsartan","Vildagliptin","Vitamin B complex","Vitamin D3","Warfarin","Zinc","Zolpidem"];
class ReferenceNames extends StatefulWidget{
 const ReferenceNames({super.key});
 @override State<ReferenceNames> createState()=>_ReferenceNamesState();
}
class _ReferenceNamesState extends State<ReferenceNames>{
 String q='';
 @override Widget build(BuildContext context){
 final rows=referenceNames.where((v)=>v.toLowerCase().contains(q)).toList();
 return SafeArea(child:Padding(padding:EdgeInsets.only(bottom:MediaQuery.viewInsetsOf(context).bottom),child:LayoutBuilder(builder:(context,box)=>SizedBox(height:box.maxHeight*.86,child:ListView(padding:const EdgeInsets.all(16),keyboardDismissBehavior:ScrollViewKeyboardDismissBehavior.onDrag,children:[
 Text('Quick medicine search',style:Theme.of(context).textTheme.headlineSmall),
 const SizedBox(height:5),const Text('Names from the original Nainom list. Select a search term, then confirm the exact official label. A name here does not establish registration or equivalence.'),
 const SizedBox(height:12),TextField(onChanged:(v)=>setState(()=>q=v.trim().toLowerCase()),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Search names')),
 const SizedBox(height:8),Text('${rows.length} names',style:Theme.of(context).textTheme.labelLarge),
 const SizedBox(height:5),if(rows.isEmpty)const Text('No matching shortcuts.'),for(final name in rows)ListTile(title:Text(name),trailing:const Icon(Icons.arrow_outward_rounded,size:18),onTap:()=>Navigator.pop(context,name))
 ])))));
 }
}
