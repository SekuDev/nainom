import 'package:flutter/material.dart';
import 'motion.dart';

class Azure {
  static const blue=Color(0xff0879df), deep=Color(0xff07489e), sky=Color(0xff39bdf5), navy=Color(0xff081a32);
  static ThemeData theme(Brightness brightness){
    final dark=brightness==Brightness.dark;
    final scheme=ColorScheme.fromSeed(seedColor:blue,brightness:brightness).copyWith(primary:dark?const Color(0xff83c9ff):deep,secondary:dark?sky:blue,surface:dark?const Color(0xff12243c):Colors.white,onSurface:dark?const Color(0xffedf6ff):navy,primaryContainer:dark?const Color(0xff12365b):const Color(0xffe2f1ff),onPrimaryContainer:dark?Colors.white:deep,outline:dark?const Color(0xff38516f):const Color(0xffc6d9eb),outlineVariant:dark?const Color(0xff243b54):const Color(0xffe2ecf5));
    final base=ThemeData(useMaterial3:true,brightness:brightness,colorScheme:scheme,scaffoldBackgroundColor:dark?const Color(0xff071525):const Color(0xfff0f6fd));
    return base.copyWith(
      textTheme:base.textTheme.copyWith(headlineMedium:base.textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w800,letterSpacing:-1.2),titleLarge:base.textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w700,letterSpacing:-.4),bodyMedium:base.textTheme.bodyMedium?.copyWith(height:1.4)),
      cardTheme:CardThemeData(color:scheme.surface,elevation:0,margin:EdgeInsets.zero,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24),side:BorderSide(color:scheme.outlineVariant))),
      appBarTheme:AppBarTheme(backgroundColor:base.scaffoldBackgroundColor,surfaceTintColor:Colors.transparent,elevation:0,scrolledUnderElevation:0),
      navigationBarTheme:NavigationBarThemeData(backgroundColor:scheme.surface,indicatorColor:scheme.primaryContainer,elevation:0,height:72,labelTextStyle:WidgetStatePropertyAll(base.textTheme.labelSmall?.copyWith(fontWeight:FontWeight.w700))),
      filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(minimumSize:const Size(48,48),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)))),
      outlinedButtonTheme:OutlinedButtonThemeData(style:OutlinedButton.styleFrom(minimumSize:const Size(48,44),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14)))),
      floatingActionButtonTheme:FloatingActionButtonThemeData(backgroundColor:deep,foregroundColor:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)),elevation:3),
      inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:scheme.surface,border:OutlineInputBorder(borderRadius:BorderRadius.circular(15)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:BorderSide(color:scheme.outline)),contentPadding:const EdgeInsets.all(16)),
      bottomSheetTheme:BottomSheetThemeData(backgroundColor:scheme.surface,shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(30))),showDragHandle:true),
    );
  }
}
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});
  @override Widget build(BuildContext context)=>Row(children:[const ContinuumMark(size:48),const SizedBox(width:10),Flexible(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[Text('nainom.',style:Theme.of(context).textTheme.titleLarge?.copyWith(color:Theme.of(context).colorScheme.primary,fontWeight:FontWeight.w900,letterSpacing:-1.1,fontSize:25)),Text('Your daily dose of care',style:Theme.of(context).textTheme.labelSmall)]))]);
}
class SectionHero extends StatelessWidget {
  final String eyebrow,title,subtitle; final IconData icon;
  const SectionHero({super.key,required this.eyebrow,required this.title,required this.subtitle,required this.icon});
  @override Widget build(BuildContext context)=>Container(clipBehavior:Clip.antiAlias,decoration:BoxDecoration(borderRadius:BorderRadius.circular(26),gradient:const LinearGradient(colors:[Azure.deep,Azure.blue,Color(0xff128dc9)],begin:Alignment.topLeft,end:Alignment.bottomRight)),child:Stack(children:[const Positioned(right:-22,top:-44,child:OrbitDecoration()),Padding(padding:const EdgeInsets.all(22),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Icon(icon,color:Colors.white,size:20),const SizedBox(width:8),Expanded(child:Text(eyebrow,style:const TextStyle(color:Color(0xffd5efff),fontSize:12,fontWeight:FontWeight.w700,letterSpacing:1.6)))]),const SizedBox(height:14),Text(title,style:const TextStyle(color:Colors.white,fontSize:27,fontWeight:FontWeight.w800,height:1.12,letterSpacing:-.7)),const SizedBox(height:9),Text(subtitle,style:const TextStyle(color:Color(0xffedf8ff),height:1.35))]))]));
}
class OrbitDecoration extends StatelessWidget {
  const OrbitDecoration({super.key});
  @override Widget build(BuildContext context)=>IgnorePointer(child:Container(width:190,height:190,padding:const EdgeInsets.all(21),decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:Colors.white24,width:2)),child:Container(padding:const EdgeInsets.all(19),decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:Colors.white24,width:1.5)),child:Container(decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:Colors.white24))))));
}
class EmptyPanel extends StatelessWidget {
  final IconData icon;final String title,subtitle;final String? action;final VoidCallback? onAction;
  const EmptyPanel({super.key,required this.icon,required this.title,required this.subtitle,this.action,this.onAction});
  @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(24),child:Column(children:[Container(width:72,height:72,decoration:BoxDecoration(color:Theme.of(context).colorScheme.primaryContainer,borderRadius:BorderRadius.circular(24)),child:Icon(icon,size:36,color:Theme.of(context).colorScheme.onPrimaryContainer)),const SizedBox(height:14),Text(title,style:Theme.of(context).textTheme.titleLarge,textAlign:TextAlign.center),const SizedBox(height:7),Text(subtitle,textAlign:TextAlign.center),if(action!=null&&onAction!=null)...[const SizedBox(height:14),FilledButton.icon(onPressed:onAction,icon:const Icon(Icons.add),label:Text(action!))]])));
}
class ToolTile extends StatelessWidget {
  final IconData icon;final String title,subtitle;final VoidCallback onTap;
  const ToolTile({super.key,required this.icon,required this.title,required this.subtitle,required this.onTap});
  @override Widget build(BuildContext context)=>Card(child:InkWell(borderRadius:BorderRadius.circular(24),onTap:onTap,child:Padding(padding:const EdgeInsets.all(15),child:Row(children:[Container(width:49,height:49,decoration:BoxDecoration(color:Theme.of(context).colorScheme.primaryContainer,borderRadius:BorderRadius.circular(16)),child:Icon(icon,color:Theme.of(context).colorScheme.onPrimaryContainer)),const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.w700)),Text(subtitle,style:Theme.of(context).textTheme.bodySmall)])),const Icon(Icons.chevron_right_rounded)]))));
}
class DateStrip extends StatelessWidget {
  final DateTime selected; final ValueChanged<DateTime> onChange;
  const DateStrip({super.key,required this.selected,required this.onChange});
  @override Widget build(BuildContext context){
    final scheme=Theme.of(context).colorScheme;
    final first=DateTime(selected.year,selected.month,selected.day-selected.weekday+1);
    return Card(child:Padding(padding:const EdgeInsets.fromLTRB(10,10,10,12),child:Column(children:[
      Row(children:[IconButton(tooltip:'Previous week',onPressed:()=>onChange(DateTime(selected.year,selected.month,selected.day-7)),icon:const Icon(Icons.chevron_left)),Expanded(child:Text(MaterialLocalizations.of(context).formatFullDate(selected),textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.w700))),IconButton(tooltip:'Next week',onPressed:()=>onChange(DateTime(selected.year,selected.month,selected.day+7)),icon:const Icon(Icons.chevron_right))]),
      Row(children:List.generate(7,(i){final day=DateTime(first.year,first.month,first.day+i);final active=day.day==selected.day&&day.month==selected.month&&day.year==selected.year;return Expanded(child:Semantics(selected:active,button:true,label:MaterialLocalizations.of(context).formatFullDate(day),child:InkWell(borderRadius:BorderRadius.circular(14),onTap:()=>onChange(day),child:AnimatedContainer(duration:MotionCore.duration(context),margin:const EdgeInsets.symmetric(horizontal:2),padding:const EdgeInsets.symmetric(vertical:9),decoration:BoxDecoration(color:active?scheme.primary:scheme.surface,borderRadius:BorderRadius.circular(14)),child:Column(children:[Text(['M','T','W','T','F','S','S'][i],style:TextStyle(fontSize:11,color:active?scheme.onPrimary:scheme.onSurface)),const SizedBox(height:5),Text('${day.day}',style:TextStyle(fontWeight:FontWeight.w800,color:active?scheme.onPrimary:scheme.onSurface))])))));})),
      TextButton(onPressed:()=>onChange(DateTime.now()),child:const Text('Return to today'))
    ])));
  }
}
class BrandSplash extends StatelessWidget {
  final Widget child;
  const BrandSplash({super.key,required this.child});
  @override Widget build(BuildContext context)=>Stack(children:[child,Positioned.fill(child:IgnorePointer(child:TweenAnimationBuilder<double>(tween:Tween(begin:0,end:1),duration:MotionCore.duration(context,820),builder:(context,t,_) {
    if(t>=1)return const SizedBox.shrink();
    return Opacity(opacity:t<.55?1:(1-t)/.45,child:ColoredBox(color:Theme.of(context).scaffoldBackgroundColor,child:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Transform.scale(scale:.85+.15*t,child:const ContinuumMark(size:138)),const SizedBox(height:14),Text('nainom.',style:TextStyle(fontSize:40,letterSpacing:-2,fontWeight:FontWeight.w900,color:Theme.of(context).colorScheme.primary)),const Text('Your daily dose of care')]))));
  })))]);
}
