import 'package:flutter/material.dart';
import 'style.dart';
import 'glass.dart';
import 'motion.dart';
import 'intro.dart';
import 'visual.dart';

class AppearanceStudio extends StatefulWidget{
 const AppearanceStudio({super.key});
 @override State<AppearanceStudio> createState()=>_AppearanceStudioState();
}
class _AppearanceStudioState extends State<AppearanceStudio>{
 int previewTab=0;
 bool sampleLogged=false;
 @override Widget build(BuildContext context){
  final scope=StyleScope.maybeOf(context),style=StyleScope.of(context);
  final set=scope?.onStyle;
  final c=Theme.of(context).colorScheme;
  return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Text('Make it yours',style:Theme.of(context).textTheme.headlineMedium),
   const SizedBox(height:6),const Text('Changes apply immediately across the app. Your records and reminders are not affected.'),
   const SizedBox(height:15),
   GlassPanel(padding:const EdgeInsets.all(15),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Text('Live preview',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:9),
    PulseDashboard(done:sampleLogged?3:2,total:3,date:'Sample appearance',next:'Tap to explore the sample day',onOpen:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const SampleDay()))),
    const SizedBox(height:8),OutlinedButton.icon(onPressed:(){setState(()=>sampleLogged=!sampleLogged);navigationHaptic(context);},icon:MotionStatus(active:sampleLogged,normal:Icons.play_arrow,confirmed:Icons.refresh),label:Text(sampleLogged?'Reset sample animation':'Preview recorded-state animation')),
    const SizedBox(height:10),
    Row(children:[KapBuddy(size:64,gaze:(previewTab-1).toDouble(),alert:previewTab==2),const SizedBox(width:8),Expanded(child:Text('${style.colors.name} · ${careMaterials[style.material]} · ${careMotions[style.motion]}',style:Theme.of(context).textTheme.titleMedium))]),
    SizedBox(height:48,child:Stack(children:[Positioned.fill(child:GelIndicator(slot:previewTab,count:3)),Row(children:[for(var n=0;n<3;n++)Expanded(child:Semantics(selected:n==previewTab,button:true,label:['Preview home','Preview medicines','Preview tools'][n],child:MotionSurface(onTap:(){setState(()=>previewTab=n);navigationHaptic(context);},child:Padding(padding:const EdgeInsets.symmetric(vertical:10),child:Icon([Icons.home_outlined,Icons.medication_outlined,Icons.grid_view_rounded][n])))))])]))
   ])),
   const SizedBox(height:18),Text('Color palette',style:Theme.of(context).textTheme.titleLarge),
   const SizedBox(height:8),
   Wrap(spacing:8,runSpacing:8,children:[for(var n=0;n<carePalettes.length;n++)ChoiceChip(avatar:CircleAvatar(backgroundColor:carePalettes[n].mid),label:Text(carePalettes[n].name),selected:n==style.palette,onSelected:set==null?null:(_)=>set(style.copyWith(palette:n)))]),
   const SizedBox(height:18),Text('Surface material',style:Theme.of(context).textTheme.titleLarge),
   const SizedBox(height:8),Wrap(spacing:8,runSpacing:8,children:[for(var n=0;n<careMaterials.length;n++)ChoiceChip(label:Text(careMaterials[n]),selected:n==style.material,onSelected:set==null?null:(_)=>set(style.copyWith(material:n)))]),
   const SizedBox(height:18),Text('Motion character',style:Theme.of(context).textTheme.titleLarge),
   const SizedBox(height:5),const Text('Signature is our default. Android reduced-motion settings always take priority.'),
   const SizedBox(height:8),Wrap(spacing:8,runSpacing:8,children:[for(var n=0;n<careMotions.length;n++)ChoiceChip(label:Text(careMotions[n]),selected:n==style.motion,onSelected:set==null?null:(_)=>set(style.copyWith(motion:n)))]),
   const SizedBox(height:18),Text('Atmosphere',style:Theme.of(context).textTheme.titleLarge),
   const SizedBox(height:8),Wrap(spacing:8,runSpacing:8,children:[for(var n=0;n<careAmbiences.length;n++)ChoiceChip(label:Text(careAmbiences[n]),selected:n==style.ambience,onSelected:set==null?null:(_)=>set(style.copyWith(ambience:n)))]),
   const SizedBox(height:15),GlassPanel(child:SwitchListTile(title:const Text('Touch feedback'),subtitle:const Text('Tactile response for navigation, time wheels and record feedback'),value:scope?.haptics??true,onChanged:scope?.onHaptics)),
   const SizedBox(height:12),
   OutlinedButton.icon(onPressed:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const _IntroReplay())),icon:const Icon(Icons.play_circle_outline),label:const Text('Replay startup animation')),
   TextButton.icon(onPressed:set==null?null:()=>set(const CareStyle()),icon:const Icon(Icons.restore),label:const Text('Restore signature appearance')),
   const SizedBox(height:4),Text('1,000 appearance combinations from 10 palettes, 5 materials, 5 motion profiles and 4 atmospheres.',style:TextStyle(color:c.onSurfaceVariant))
  ]);
 }
}
class _IntroReplay extends StatefulWidget{
 const _IntroReplay();
 @override State<_IntroReplay> createState()=>_IntroReplayState();
}
class _IntroReplayState extends State<_IntroReplay>{
 int replay=0;
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Startup preview'),actions:[IconButton(tooltip:'Replay',onPressed:()=>setState(()=>replay++),icon:const Icon(Icons.replay))]),body:ContinuumIntro(key:ValueKey(replay),message:'Startup preview',reduced:MediaQuery.disableAnimationsOf(context)));
}
