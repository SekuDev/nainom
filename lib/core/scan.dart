import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'design.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});
  @override State<ScanPage> createState()=>_ScanPageState();
}
class _ScanPageState extends State<ScanPage>{
  bool scanning=false;
  String? code;
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Package scanner')),body:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
    const SectionHero(eyebrow:'SENSECORE',title:'Scan a package.',subtitle:'Read a printed barcode or QR code. A code does not identify the medicine, prove authenticity or confirm safety.',icon:Icons.qr_code_scanner),
    const SizedBox(height:14),
    if(scanning)ClipRRect(borderRadius:BorderRadius.circular(24),child:SizedBox(height:300,child:MobileScanner(onDetect:(capture){
      if(!scanning||!mounted)return;
      for(final b in capture.barcodes){final value=b.rawValue;if(value!=null&&value.isNotEmpty&&value.length<=2048){setState((){code=value;scanning=false;});break;}}
    }))),
    const SizedBox(height:12),
    FilledButton.icon(onPressed:()=>setState(()=>scanning=!scanning),icon:Icon(scanning?Icons.close:Icons.camera_alt_outlined),label:Text(scanning?'Close camera':'Open camera')),
    if(code!=null)...[const SizedBox(height:12),Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Scanned code',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),SelectableText(code!),const Text('Unverified raw data. Compare it with the package and pharmacist information.'),TextButton.icon(onPressed:()async{await Clipboard.setData(ClipboardData(text:code!));if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Code copied.')));},icon:const Icon(Icons.copy),label:const Text('Copy code'))])))],
    const SizedBox(height:12),const Text('Camera access is optional. No automatic product lookup or prescription OCR is implemented. Do not scan personal documents.')
  ])));
}
