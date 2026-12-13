import 'package:flutter/material.dart';

class CarePalette {
 final String name;
 final Color deep,mid,light;
 const CarePalette(this.name,this.deep,this.mid,this.light);
}
const carePalettes=[
 CarePalette('Azure',Color(0xff0b3f9e),Color(0xff1559c9),Color(0xffa2dcff)),
 CarePalette('Lagoon',Color(0xff07515d),Color(0xff097582),Color(0xff91e4e6)),
 CarePalette('Jade',Color(0xff14543f),Color(0xff167a56),Color(0xff9ee7c9)),
 CarePalette('Iris',Color(0xff46317e),Color(0xff6550b6),Color(0xffd8c8ff)),
 CarePalette('Rosewood',Color(0xff79334c),Color(0xffa34362),Color(0xffffc8d8)),
 CarePalette('Slate',Color(0xff31465d),Color(0xff49647e),Color(0xffb9d5ec)),
 CarePalette('Indigo',Color(0xff303b91),Color(0xff4f61be),Color(0xffc6d2ff)),
 CarePalette('Copper',Color(0xff783d24),Color(0xffa2532c),Color(0xffffd0a8)),
 CarePalette('Pine',Color(0xff315337),Color(0xff4d7650),Color(0xffc1e1b8)),
 CarePalette('Midnight',Color(0xff192b52),Color(0xff354c83),Color(0xffb5c9fa)),
];
const careMaterials=['Crystal','Frost','Porcelain','Satin','Ink'];
const careMotions=['Signature','Swift','Cinematic','Soft','Precision'];
const careAmbiences=['Aurora','Orbit','Tidal','Still'];
class CareStyle {
 final int palette,material,motion,ambience;
 const CareStyle({this.palette=0,this.material=0,this.motion=0,this.ambience=0}):assert(palette>=0&&palette<10),assert(material>=0&&material<5),assert(motion>=0&&motion<5),assert(ambience>=0&&ambience<4);
 static const total=1000;
 CarePalette get colors=>carePalettes[palette];
 double get durationFactor=>const [1.0,.65,1.3,.9,.48][motion];
 double get pressDepth=>const [1.0,.85,1.18,.60,.35][motion];
 double get surfaceRadius=>const [26.0,28.0,22.0,24.0,20.0][material];
 double get glassSigma=>const [14.0,20.0,0.0,8.0,0.0][material];
 double get tint=>const [.30,.18,.035,.13,.08][material];
 bool get glossy=>material==0||material==1;
 int get id=>(((palette*5+material)*5+motion)*4+ambience);
 factory CareStyle.fromId(int id){
  if(id<0||id>=total)return const CareStyle();
  return CareStyle(palette:id~/100,material:id~/20%5,motion:id~/4%5,ambience:id%4);
 }
 CareStyle copyWith({int? palette,int? material,int? motion,int? ambience})=>CareStyle(palette:palette??this.palette,material:material??this.material,motion:motion??this.motion,ambience:ambience??this.ambience);
}
class StyleScope extends InheritedWidget{
 final CareStyle style;final bool haptics;final ValueChanged<CareStyle>? onStyle;final ValueChanged<bool>? onHaptics;
 const StyleScope({super.key,required this.style,this.haptics=true,this.onStyle,this.onHaptics,required super.child});
 static StyleScope? maybeOf(BuildContext context)=>context.dependOnInheritedWidgetOfExactType<StyleScope>();
 static CareStyle of(BuildContext context)=>maybeOf(context)?.style??const CareStyle();
 static bool tactile(BuildContext context)=>maybeOf(context)?.haptics??true;
 @override bool updateShouldNotify(covariant StyleScope old)=>old.style.id!=style.id||old.haptics!=haptics;
}
