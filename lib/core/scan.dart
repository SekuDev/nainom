import 'package:flutter/material.dart';
import 'language.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'design.dart';
import 'experience.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});
  @override State<ScanPage> createState()=>_ScanPageState();
}
class _ScanPageState extends State<ScanPage>{
  bool scanning=false;
  String? code;
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const CareText('Package scanner')),body:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
    const SectionHero(eyebrow:'SENSECORE',title:'Scan a package.',subtitle:'Read a printed barcode or QR code. A code does not identify the medicine, prove authenticity or confirm safety.',icon:Icons.qr_code_scanner),
    const SizedBox(height:14),
    if(scanning)ClipRRect(borderRadius:BorderRadius.circular(24),child:SizedBox(height:300,child:MobileScanner(onDetect:(capture){
      if(!scanning||!mounted)return;
      for(final b in capture.barcodes){final value=b.rawValue;if(value!=null&&value.isNotEmpty&&value.length<=2048){setState((){code=value;scanning=false;});break;}}
    }))),
    const SizedBox(height:12),
    FilledButton.icon(onPressed:()=>setState(()=>scanning=!scanning),icon:Icon(scanning?Icons.close:Icons.camera_alt_outlined),label:Text(scanning?'Close camera':'Open camera')),
    if(code!=null)...[const SizedBox(height:12),Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Scanned code',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),SelectableText(code!),const Text('Unverified raw data. Compare it with the package and pharmacist information.'),TextButton.icon(onPressed:()async{await Clipboard.setData(ClipboardData(text:code!));if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Code copied.')));},icon:const Icon(Icons.copy),label:const Text('Copy code'))])))],
    const SizedBox(height:12),OutlinedButton.icon(onPressed:scanning?null:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const OcrPage())),icon:const Icon(Icons.document_scanner_outlined),label:const CareText('Read printed text from a photo')),
    const SizedBox(height:12),const Text('Camera access is optional. Codes and recognized text do not establish product identity or authenticity.')
  ])));
}

class OcrPage extends StatefulWidget{
 const OcrPage({super.key});
 @override State<OcrPage> createState()=>_OcrPageState();
}
class _OcrPageState extends State<OcrPage>{
 static const channel=MethodChannel('com.nainom.app/ocr');
 final text=TextEditingController();bool busy=false;String? error;
 @override void dispose(){text.dispose();super.dispose();}
 Future<void> pick()async{
  if(busy)return;
  setState((){busy=true;error=null;});
  try{final result=await channel.invokeMethod<String>('pickText');if(mounted&&result!=null){text.text=result;if(result.trim().isEmpty)setState(()=>error='No readable text was found. Try a clearer photo.');}}
  catch(_){if(mounted)setState(()=>error='Could not read this photo. Try another image.');}
  finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const CareText('Read printed text')),body:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
 const SectionHero(eyebrow:'TEXT SCANNER',title:'Read a label or sample prescription',subtitle:'Select a photo. Printed text is recognized on the device. Handwriting, decimal points and medicine names can be misread.',icon:Icons.document_scanner_outlined),
 const SizedBox(height:12),const Text('Use sample images without patient identifiers. Compare every character with the original. This tool does not create a dose or schedule automatically.'),
 const SizedBox(height:12),FilledButton.icon(onPressed:busy?null:pick,icon:const Icon(Icons.photo_library_outlined),label:const CareText('Choose photo')),
 if(busy)const LoadingSkeleton(label:'Reading image'),
 if(error!=null)Text(error!),const SizedBox(height:14),
 TextField(controller:text,maxLines:10,decoration:const InputDecoration(labelText:'Recognized text (editable)',alignLabelWithHint:true)),
 const SizedBox(height:10),
 OutlinedButton.icon(onPressed:busy?null:()=>setState(text.clear),icon:const Icon(Icons.clear),label:const CareText('Clear text')),
 TextButton.icon(onPressed:busy?null:()async{if(text.text.trim().isEmpty)return;final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Copy unverified text?'),content:const Text('Clipboard contents may be accessible to other apps. Check the text and remove identifying information first.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const CareText('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const CareText('Copy'))]));if(yes==true&&mounted){await Clipboard.setData(ClipboardData(text:text.text));if(mounted)careToast(context,'Text copied');}},icon:const Icon(Icons.copy),label:const CareText('Copy reviewed text'))
 ])));
}
