import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'glass.dart';

class FrameSample{
 final int buildMicros,rasterMicros;
 const FrameSample(this.buildMicros,this.rasterMicros);
 double get slowestMs=>(buildMicros>rasterMicros?buildMicros:rasterMicros)/1000;
}
class FrameReport{
 final int count,overBudget;final double p95;
 const FrameReport(this.count,this.overBudget,this.p95);
 factory FrameReport.from(List<FrameSample> items,double budget){
  if(items.isEmpty)return const FrameReport(0,0,0);
  final sorted=items.map((e)=>e.slowestMs).toList()..sort();
  return FrameReport(sorted.length,sorted.where((x)=>x>budget).length,sorted[((sorted.length*.95).ceil()-1).clamp(0,sorted.length-1).toInt()]);
 }
}
class PerformanceCheck extends StatefulWidget{
 const PerformanceCheck({super.key});
 @override State<PerformanceCheck> createState()=>_PerformanceCheckState();
}
class _PerformanceCheckState extends State<PerformanceCheck> with SingleTickerProviderStateMixin{
 final samples=<FrameSample>[];
 late final AnimationController motion;
 bool measuring=false;
 int generation=0;
 @override void initState(){super.initState();motion=AnimationController(vsync:this,duration:const Duration(seconds:3));}
 void collect(List<ui.FrameTiming> timing){
  if(!measuring)return;
  for(final t in timing){if(samples.length<600)samples.add(FrameSample(t.buildDuration.inMicroseconds,t.rasterDuration.inMicroseconds));}
 }
 Future<void> start()async{
  if(measuring)return;
  final ticket=++generation;
  samples.clear();setState(()=>measuring=true);
  SchedulerBinding.instance.addTimingsCallback(collect);
  motion.forward(from:0);
  await Future<void>.delayed(const Duration(seconds:4));
  if(!mounted||generation!=ticket)return;
  SchedulerBinding.instance.removeTimingsCallback(collect);
  setState(()=>measuring=false);
 }
 @override void dispose(){generation++;if(measuring)SchedulerBinding.instance.removeTimingsCallback(collect);motion.dispose();super.dispose();}
 @override Widget build(BuildContext context){
 final display=View.of(context).display.refreshRate;
 final rate=display.isFinite&&display>0?display:60.0;
 final budget=1000/rate,report=FrameReport.from(samples,budget);
 return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 Text('Motion performance',style:Theme.of(context).textTheme.headlineSmall),
 const SizedBox(height:8),const Text('Run a short synthetic rendering sample on this phone. Results stay in memory. This is not a full device benchmark.'),
 const SizedBox(height:12),
 GlassPanel(padding:const EdgeInsets.all(16),child:Column(children:[
 SizedBox(height:90,child:Stack(alignment:Alignment.center,children:[
 AnimatedBuilder(animation:motion,builder:(context,_)=>GelIndicator(slot:(motion.value*4).floor().clamp(0,3).toInt(),count:4)),
 const Icon(Icons.speed,size:30)
 ])),
 const SizedBox(height:8),Text('Display: ${rate.toStringAsFixed(0)} Hz'),
 Text('Frame budget: ${budget.toStringAsFixed(1)} ms'),
 if(!measuring&&report.count>0)...[
 const SizedBox(height:8),Text('${report.count} frames sampled',style:Theme.of(context).textTheme.titleMedium),
 Text('95th percentile build/raster stage: ${report.p95.toStringAsFixed(1)} ms'),
 Text('${report.overBudget} frames exceeded the stage budget')
 ],
 if(measuring)const LinearProgressIndicator(),
 if(!measuring&&report.count==0)const Text('No frame samples yet.'),
 const SizedBox(height:12),
 FilledButton.icon(onPressed:measuring||MediaQuery.disableAnimationsOf(context)?null:start,icon:const Icon(Icons.play_arrow),label:Text(measuring?'Measuring…':'Run motion sample')),
 if(MediaQuery.disableAnimationsOf(context))const Text('Reduced motion is enabled. Animation benchmark is unavailable.')
 ]))
 ]);
 }
}
