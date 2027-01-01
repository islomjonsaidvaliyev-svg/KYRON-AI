import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'core/theme/kyron_colors.dart';
import 'core/motion/kyron_motion.dart';
import 'features/chat/chat_screen.dart';
import 'features/home/kyron_core_orb.dart';
import 'features/onboarding/first_run_gate.dart';
import 'features/voice/voice_studio_screen.dart';
import 'features/tools/offline_tools_screen.dart';
import 'features/live/kyron_live_island.dart';
import 'features/live/live_monitor_screen.dart';
import 'core/network/network_status_service.dart';

void main() { WidgetsFlutterBinding.ensureInitialized(); runApp(const KyronApp()); }

class Section {
  const Section(this.name,this.desc,this.icon,this.group);
  final String name,desc,group; final IconData icon;
}
const sections=<Section>[
 Section('Home','Boshqaruv markazi',Icons.grid_view_rounded,'ASOSIY'),
 Section('AI Chat','AI bilan suhbat',Icons.forum_outlined,'ASOSIY'),
 Section('Voice Studio','Ovoz va nutq studiyasi',Icons.graphic_eq_rounded,'CREATIVE'),
 Section('Agents Center','Agentlarni boshqarish',Icons.hub_rounded,'AGENT OS'),
 Section('Agent City','Agentlar faoliyati xaritasi',Icons.travel_explore_rounded,'AGENT OS'),
 Section('Tools Center','Vositalar markazi',Icons.widgets_outlined,'AGENT OS'),
 Section('Skills Library','Ko‘nikmalar kutubxonasi',Icons.auto_awesome_mosaic_rounded,'AGENT OS'),
 Section('Workflow Automation','Avtomatlashtirish',Icons.account_tree_outlined,'AGENT OS'),
 Section('Memory Center','Xotira va bilimlar',Icons.memory_rounded,'DATA'),
 Section('Projects','Loyihalar maydoni',Icons.folder_copy_outlined,'DATA'),
 Section('Code Studio','Kod muharriri',Icons.code_rounded,'CREATIVE'),
 Section('Image Studio','Rasm yaratish',Icons.image_outlined,'CREATIVE'),
 Section('Video Studio','Video ishlab chiqish',Icons.movie_creation_outlined,'CREATIVE'),
 Section('Audio Studio','Audio laboratoriya',Icons.audio_file_outlined,'CREATIVE'),
 Section('File Manager','Fayllar boshqaruvi',Icons.folder_open_outlined,'DATA'),
 Section('Browser','Web tadqiqot',Icons.language_rounded,'TOOLS'),
 Section('Device Control','Android boshqaruvi',Icons.phone_android_rounded,'TOOLS'),
 Section('Telegram Center','Telegram integratsiyasi',Icons.send_rounded,'TOOLS'),
 Section('API Manager','API provayderlari',Icons.api_rounded,'PLATFORM'),
 Section('Database Manager','Ma’lumotlar bazasi',Icons.storage_rounded,'PLATFORM'),
 Section('Analytics','Tahlil va statistika',Icons.query_stats_rounded,'PLATFORM'),
 Section('Notifications','Bildirishnomalar',Icons.notifications_none_rounded,'PLATFORM'),
 Section('Settings','Ilova sozlamalari',Icons.tune_rounded,'PLATFORM'),
 Section('Security Center','Xavfsizlik markazi',Icons.shield_outlined,'PLATFORM'),
 Section('AI Model Hub','AI modellar markazi',Icons.psychology_alt_rounded,'AI PLATFORM'),
 Section('Prompt Studio','Prompt laboratoriyasi',Icons.edit_note_rounded,'AI PLATFORM'),
 Section('Knowledge Base','Bilimlar bazasi',Icons.menu_book_rounded,'DATA'),
 Section('Task Manager','Vazifalar boshqaruvi',Icons.checklist_rounded,'DATA'),
 Section('App Integrations','Ilova integratsiyalari',Icons.extension_rounded,'PLATFORM'),
 Section('Live Monitor','Jonli monitoring',Icons.monitor_heart_outlined,'PLATFORM'),
 Section('Backup & Restore','Zaxira va tiklash',Icons.cloud_sync_rounded,'PLATFORM'),
 Section('Extensions Market','Kengaytmalar bozori',Icons.storefront_outlined,'PLATFORM'),
 Section('Activity Logs','Faoliyat jurnali',Icons.receipt_long_rounded,'PLATFORM'),
 Section('Help Center','Yordam markazi',Icons.help_outline_rounded,'PLATFORM'),
];

final GlobalKey<NavigatorState> kyronNavigatorKey = GlobalKey<NavigatorState>();

class KyronApp extends StatelessWidget {
 const KyronApp({super.key});
 @override Widget build(BuildContext context)=>MaterialApp(
  title:'KYRON AI',debugShowCheckedModeBanner:false,navigatorKey:kyronNavigatorKey,
  theme:ThemeData(useMaterial3:true,brightness:Brightness.dark,scaffoldBackgroundColor:C.bg,
   colorScheme:ColorScheme.fromSeed(seedColor:C.violet,brightness:Brightness.dark,surface:C.surface),
   fontFamily:'Roboto',snackBarTheme:const SnackBarThemeData(behavior:SnackBarBehavior.floating)),
  home:FirstRunGate(
   openApiSettings:()=>kyronNavigatorKey.currentState?.push(
    MaterialPageRoute(builder:(_)=>const ApiStandalonePage()),
   ),
   child:const KyronShell(),
  ));
}
class KyronShell extends StatefulWidget { const KyronShell({super.key}); @override State<KyronShell> createState()=>_KyronShellState(); }
class _KyronShellState extends State<KyronShell> with WidgetsBindingObserver {
 int selected=0; bool expanded=false;
 final scaffoldKey=GlobalKey<ScaffoldState>();
 @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);NetworkStatusService.start();}
 @override void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.resumed)NetworkStatusService.refresh();}
 @override void dispose(){WidgetsBinding.instance.removeObserver(this);NetworkStatusService.stop();super.dispose();}
 void go(int i)=>setState(()=>selected=i);
 @override Widget build(BuildContext context) {
  final wide=MediaQuery.sizeOf(context).width>760;
  return Scaffold(
   key:scaffoldKey,
   drawer:wide?null:Drawer(backgroundColor:C.surface,child:SafeArea(child:SideMenu(selected:selected,onSelect:(i){go(i);Navigator.pop(context);}))),
   body:Stack(alignment:Alignment.bottomRight,children:[SafeArea(child:Row(children:[
    if(wide) AnimatedContainer(duration:KyronMotion.duration(context,KyronMotion.standard),curve:KyronMotion.emphasizedCurve,width:expanded?248:76,child:SideMenu(selected:selected,compact:!expanded,onSelect:go,onToggle:()=>setState(()=>expanded=!expanded))),
    Expanded(child:Column(children:[
     TopBar(title:sections[selected].name,onMenu:()=>wide?setState(()=>expanded=!expanded):scaffoldKey.currentState?.openDrawer(),onSettings:()=>go(22)),
     Expanded(child:AnimatedSwitcher(duration:KyronMotion.duration(context,KyronMotion.standard),transitionBuilder:(child,a){final curved=CurvedAnimation(parent:a,curve:KyronMotion.enterCurve);return FadeTransition(opacity:curved,child:SlideTransition(position:Tween(begin:const Offset(.018,0),end:Offset.zero).animate(curved),child:child));},
      child:selected==0?HomeScreen(key:const ValueKey('home'),onNavigate:go):selected==1?ChatScreen(key:const ValueKey('chat'),onConnectProvider:(){Navigator.push(context,MaterialPageRoute(builder:(_)=>const ApiStandalonePage()));}):selected==2?VoiceStudioScreen(key:const ValueKey('voice-studio'),onNavigate:go):(selected==5||selected==27)?const OfflineToolsScreen(key:ValueKey('offline-tools')):selected==29?const LiveMonitorScreen(key:ValueKey('live-monitor')):(selected==18||selected==24)?ApiScreen(key:ValueKey(selected)):WorkspaceScreen(section:sections[selected],key:ValueKey(selected)))),
    ])),
   ])),
    Positioned(
     right:12,
     bottom:12,
     child:KyronLiveIsland(
      onOpenVoice:()=>go(2),
      onOpenChat:()=>go(1),
      onOpenMonitor:()=>go(29),
     ),
    ),
   ]),
   bottomNavigationBar:wide?null:NavigationBar(height:67,backgroundColor:C.surface,indicatorColor:C.deep.withValues(alpha: .6),
    selectedIndex:selected==0?0:selected==1?1:selected==3?2:3,onDestinationSelected:(i)=>go([0,1,3,5][i]),
    destinations:const [NavigationDestination(icon:Icon(Icons.grid_view_rounded),label:'Home'),NavigationDestination(icon:Icon(Icons.forum_outlined),label:'Chat'),NavigationDestination(icon:Icon(Icons.hub_outlined),label:'Agents'),NavigationDestination(icon:Icon(Icons.widgets_outlined),label:'Tools')]),
  );
 }
}

class TopBar extends StatelessWidget {
 const TopBar({super.key,required this.title,required this.onMenu,required this.onSettings});
 final String title; final VoidCallback onMenu,onSettings;
 @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.fromLTRB(15,9,15,10),child:Row(children:[
  GlassButton(icon:Icons.menu_rounded,onTap:onMenu),const SizedBox(width:11),
  Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const Text('KYRON  /  AI WORKSPACE',style:TextStyle(fontSize:8,letterSpacing:2,color:C.muted,fontWeight:FontWeight.w800)),
   Text(title,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900,letterSpacing:-.4)),
  ])),
  const StatusPill(),const SizedBox(width:7),const NetworkPill(),const SizedBox(width:7),GlassButton(icon:Icons.notifications_none_rounded,onTap:()=>{}),const SizedBox(width:6),GlassButton(icon:Icons.settings_outlined,onTap:onSettings),
 ]));
}
class SideMenu extends StatelessWidget {
 const SideMenu({super.key,required this.selected,required this.onSelect,this.compact=false,this.onToggle});
 final int selected; final ValueChanged<int> onSelect; final bool compact; final VoidCallback? onToggle;
 @override Widget build(BuildContext context) {
  final groups=sections.map((e)=>e.group).toSet();
  return Container(decoration:const BoxDecoration(color:C.surface,border:Border(right:BorderSide(color:C.border))),child:Column(children:[
   Padding(padding:const EdgeInsets.fromLTRB(13,17,10,16),child:Row(children:[
    Container(width:42,height:42,decoration:BoxDecoration(borderRadius:BorderRadius.circular(14),gradient:const LinearGradient(colors:[C.violet,C.deep]),boxShadow:[BoxShadow(color:C.violet.withValues(alpha: .28),blurRadius:20)]),child:const Icon(Icons.all_inclusive_rounded,color:Colors.white,size:25)),
    if(!compact)...[const SizedBox(width:10),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('KYRON',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:2.2,fontSize:16)),Text('AGENT OPERATING SYSTEM',style:TextStyle(color:C.muted,fontSize:7,letterSpacing:1))]))],
   ])),
   if(!compact)const Padding(padding:EdgeInsets.symmetric(horizontal:12),child:SearchField()),
   Expanded(child:ListView(padding:const EdgeInsets.fromLTRB(8,10,8,18),children:[
    for(final group in groups)...[
     if(!compact)Padding(padding:const EdgeInsets.fromLTRB(10,15,8,7),child:Text(group,style:const TextStyle(color:C.muted,fontSize:8,letterSpacing:1.5,fontWeight:FontWeight.w800))),
     for(var i=0;i<sections.length;i++)if(sections[i].group==group)MenuItem(item:sections[i],active:selected==i,compact:compact,onTap:()=>onSelect(i)),
    ],
   ])),
   if(!compact)Padding(padding:const EdgeInsets.all(11),child:Container(padding:const EdgeInsets.all(11),decoration:BoxDecoration(color:C.bg,borderRadius:BorderRadius.circular(14),border:Border.all(color:C.border)),child:const Row(children:[Icon(Icons.cloud_off_rounded,color:C.amber,size:17),SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Cloud AI ulanmagan',style:TextStyle(fontSize:10,fontWeight:FontWeight.w800)),Text('API sozlash kerak',style:TextStyle(fontSize:9,color:C.muted))]))]))),
  ]));
 }
}
class SearchField extends StatelessWidget { const SearchField({super.key}); @override Widget build(BuildContext context)=>Container(height:39,decoration:BoxDecoration(color:C.bg,borderRadius:BorderRadius.circular(11),border:Border.all(color:C.border)),child:const TextField(decoration:InputDecoration(prefixIcon:Icon(Icons.search_rounded,size:17,color:C.muted),hintText:'Bo‘limlarni qidirish',hintStyle:TextStyle(fontSize:10,color:C.muted),border:InputBorder.none,contentPadding:EdgeInsets.only(top:9)))); }
class MenuItem extends StatelessWidget {
 const MenuItem({super.key,required this.item,required this.active,required this.compact,required this.onTap});
 final Section item;final bool active,compact;final VoidCallback onTap;
 @override Widget build(BuildContext context)=>Padding(
  padding:const EdgeInsets.symmetric(vertical:2),
  child:Tooltip(
   message:compact?item.name:'',
   child:MotionPressable(
    onTap:onTap,
    scale:.975,
    child:AnimatedContainer(
     duration:KyronMotion.duration(context,KyronMotion.fast),
     curve:KyronMotion.enterCurve,
     padding:EdgeInsets.symmetric(horizontal:compact?14:10,vertical:10),
     decoration:BoxDecoration(
      borderRadius:BorderRadius.circular(11),
      gradient:active?LinearGradient(colors:[C.deep.withValues(alpha:.65),C.violet.withValues(alpha:.12)]):null,
      border:Border.all(color:active?C.violet.withValues(alpha:.35):Colors.transparent),
     ),
     child:Row(children:[
      AnimatedScale(
       scale:active?1.08:1,
       duration:KyronMotion.duration(context,KyronMotion.fast),
       curve:KyronMotion.springCurve,
       child:Icon(item.icon,size:18,color:active?const Color(0xFFD9B3FF):C.muted),
      ),
      if(!compact)...[
       const SizedBox(width:10),
       Expanded(child:Text(item.name,maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:11,fontWeight:active?FontWeight.w800:FontWeight.w500,color:active?C.white:const Color(0xFFC4BEC9)))),
       if(active)Container(width:5,height:5,decoration:const BoxDecoration(color:C.violet,shape:BoxShape.circle)),
      ],
     ]),
    ),
   ),
  ),
 );
}

class HomeScreen extends StatelessWidget {
 const HomeScreen({super.key,required this.onNavigate});
 final ValueChanged<int> onNavigate;
 @override Widget build(BuildContext context) {
  final w=MediaQuery.sizeOf(context).width;final cols=w>1050?4:w>650?3:2;final reducedMotion=MediaQuery.of(context).disableAnimations;
  return SingleChildScrollView(padding:const EdgeInsets.fromLTRB(17,12,17,28),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Row(children:[const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Boshqaruv markazi',style:TextStyle(fontSize:24,fontWeight:FontWeight.w900,letterSpacing:-.7)),SizedBox(height:5),Text('Bugungi ishlaringizni bitta markazdan boshqaring.',style:TextStyle(color:C.muted,fontSize:11))])),GlassButton(icon:Icons.add_rounded,onTap:()=>toast(context,'Vidjetlarni moslashtirish moduli keyingi bosqichda.'))]),
   const SizedBox(height:19),reducedMotion?const CoreHero():const CoreHero().animate().fadeIn(duration:600.ms).slideY(begin:.08,end:0),
   const SizedBox(height:21),const SectionHeading('Tezkor ishga tushirish','QUICK ACTIONS'),const SizedBox(height:11),
   GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:cols,crossAxisSpacing:9,mainAxisSpacing:9,childAspectRatio:w<390?1.25:1.48,children: [
    QuickCard(icon:Icons.chat_bubble_outline_rounded,title:'Yangi chat',desc:'AI suhbat',color:C.violet,onTap:()=>onNavigate(1)),
    QuickCard(icon:Icons.hub_rounded,title:'Agentlar',desc:'14 mutaxassis',color:C.pink,onTap:()=>onNavigate(3)),
    QuickCard(icon:Icons.auto_awesome_rounded,title:'Ijod studiyasi',desc:'Rasm · video · audio',color:C.amber,onTap:()=>onNavigate(11)),
    QuickCard(icon:Icons.account_tree_rounded,title:'Workflow',desc:'Jarayon yaratish',color:Color(0xFF5CC8C0),onTap:()=>onNavigate(7)),
   ]),
   const SizedBox(height:21),const SectionHeading('Tizim holati','LIVE OVERVIEW'),const SizedBox(height:10),
   const Row(children:[Expanded(child:MetricCard(icon:Icons.cloud_off_rounded,label:'Cloud AI',value:'Ulanmagan',hint:'API talab qilinadi',warning:true)),SizedBox(width:9),Expanded(child:MetricCard(icon:Icons.hub_outlined,label:'Agentlar',value:'14',hint:'Arxitektura xaritasi'))]),
   const SizedBox(height:9),const Row(children:[Expanded(child:MetricCard(icon:Icons.memory_rounded,label:'Xotira',value:'0 yozuv',hint:'Hali ulanmagan')),SizedBox(width:9),Expanded(child:MetricCard(icon:Icons.security_outlined,label:'Xavfsizlik',value:'Faol',hint:'Approval-first'))]),
   const SizedBox(height:21),const SectionHeading('Ish maydoni','WORKSPACE'),const SizedBox(height:10),
   WorkspaceBanner(icon:Icons.folder_special_outlined,title:'Loyihalar markazi',subtitle:'Loyihalar, vazifalar va fayllar bir joyda.',onTap:()=>onNavigate(9)),
   const SizedBox(height:9),WorkspaceBanner(icon:Icons.shield_outlined,title:'Xavfsizlik markazi',subtitle:'Ruxsatlar, tasdiqlashlar va faoliyat jurnali.',onTap:()=>onNavigate(23)),
   const SizedBox(height:20),const Center(child:Text('KYRON AI  •  FOUNDATION BUILD',style:TextStyle(color:Color(0xFF5F5A65),fontSize:8,letterSpacing:1.5))),
  ]));
 }
}
class CoreHero extends StatelessWidget {
 const CoreHero({super.key});

 @override
 Widget build(BuildContext context) => Container(
  width:double.infinity,
  padding:const EdgeInsets.fromLTRB(17,18,17,16),
  decoration:BoxDecoration(
   borderRadius:BorderRadius.circular(26),
   gradient:const LinearGradient(
    begin:Alignment.topLeft,
    end:Alignment.bottomRight,
    colors:[Color(0xFF21142D),Color(0xFF100E14),Color(0xFF17121D)],
   ),
   border:Border.all(color:const Color(0xFF49345A)),
   boxShadow:[BoxShadow(color:C.violet.withValues(alpha:.12),blurRadius:34)],
  ),
  child:Column(children:[
   const Row(children:[
    LiveDot(),
    SizedBox(width:7),
    Text('KYRON NEURAL CORE',style:TextStyle(fontSize:8,letterSpacing:2,fontWeight:FontWeight.w800,color:Color(0xFFD5B5EF))),
    Spacer(),
    TinyTag('CLOUD MODE'),
   ]),
   const SizedBox(height:9),
   const SizedBox(height:148,child:Center(child:KyronCoreOrb(mode:CoreOrbMode.idle))),
   const Text('Intelligence, orchestrated.',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900,letterSpacing:-.4)),
   const SizedBox(height:5),
   const Text('Barcha agentlar uchun yagona boshqaruv markazi.',textAlign:TextAlign.center,style:TextStyle(color:C.muted,fontSize:10)),
   const SizedBox(height:13),
   const TinyTag('AI PROVIDER NOT CONNECTED'),
   const SizedBox(height:13),
   SizedBox(
    width:double.infinity,
    child:FilledButton.icon(
     onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ApiStandalonePage())),
     icon:const Icon(Icons.link_rounded,size:17),
     label:const Text('AI provayderini ulash'),
     style:FilledButton.styleFrom(
      backgroundColor:C.violet,
      foregroundColor:Colors.white,
      padding:const EdgeInsets.symmetric(vertical:13),
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(13)),
     ),
    ),
   ),
  ]),
 );
}

class ApiStandalonePage extends StatelessWidget { const ApiStandalonePage({super.key});@override Widget build(BuildContext context)=>Scaffold(backgroundColor:C.bg,appBar:AppBar(title:const Text('API Manager'),backgroundColor:C.bg),body:const ApiScreen()); }
class ApiScreen extends StatelessWidget {
  const ApiScreen({super.key});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('API Manager',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            const Text(
              'AI provayderini ulash ixtiyoriy. O‘tkazib yuborsangiz ham lokal funksiyalar ishlaydi.',
              style: TextStyle(color: C.muted, fontSize: 11, height: 1.5),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: C.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: C.border),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Provider adapter arxitekturasi',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  SizedBox(height: 7),
                  Text(
                    'Maqsad — yagona chat interfeysidan mos API formatidagi provayderlar va foydalanuvchining custom endpoint’larini boshqarish. Har bir provayder uchun alohida adapter, model ro‘yxati, connection test va quota nazorati bo‘ladi.',
                    style: TextStyle(color: C.muted, fontSize: 10, height: 1.55),
                  ),
                  SizedBox(height: 12),
                  _ApiCapability(icon: Icons.hub_outlined, title: 'Provider adapters', detail: 'OpenAI-compatible va boshqa formatlar uchun alohida adapterlar.'),
                  _ApiCapability(icon: Icons.link_rounded, title: 'Custom endpoint', detail: 'Mos endpoint’ni keyinchalik qo‘shish imkoniyati.'),
                  _ApiCapability(icon: Icons.security_outlined, title: 'Secret storage', detail: 'API key’lar oddiy chat tarixida saqlanmaydi.'),
                  _ApiCapability(icon: Icons.speed_rounded, title: 'Quota & fallback', detail: 'Limitlar, model tanlash va fallback boshqaruvi.'),
                ],
              ),
            ),
            const SizedBox(height: 13),
            const NoticeCard(
              text: 'Ushbu build’da API kalitini saqlash yoki tashqi so‘rov yuborish hali yoqilmagan. Bu ekranda hech qanday API ishlayapti deb ko‘rsatilmaydi. Keyingi provider bosqichida faqat foydalanuvchi foydalanishga haqli va provayder shartlariga mos xizmatlar ulanadi.',
            ),
          ],
        ),
      );
}

class _ApiCapability extends StatelessWidget {
  const _ApiCapability({required this.icon, required this.title, required this.detail});
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 11),
        child: Row(children: [
          Icon(icon, size: 17, color: const Color(0xFFD5AFFF)),
          const SizedBox(width: 9),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(detail, style: const TextStyle(fontSize: 9, color: C.muted)),
            ],
          )),
        ]),
      );
}

class WorkspaceScreen extends StatelessWidget{
 const WorkspaceScreen({super.key,required this.section});final Section section;
 String get description=>switch(section.name){
 'Agents Center'=>'Chief Agent va 13 ta mutaxassis agent: vazifalar, model tanlovi va ruxsatlar.',
 'Agent City'=>'Agentlar holati, vazifa oqimi va hamkorlik xaritasi uchun vizual maydon.',
 'Tools Center'=>'Brauzer, kod muharriri, fayllar, ma’lumotlar bazasi va integratsiyalar.',
 'Skills Library'=>'Skill paketlarini tekshirish, ruxsatlarni ko‘rish va boshqarish.',
 'Workflow Automation'=>'Trigger, shart, ketma-ketlik va tasdiqlash bosqichlari bilan avtomatlashtirish.',
 'Memory Center'=>'Foydalanuvchi tasdiqlagan xotiralar, qidiruv va bilimlar bazasi.',
 'Video Studio'=>'Text-to-video, image-to-video, timeline, multi-track, subtitr, dubbing va eksport.',
 'Image Studio'=>'Cloud image generation, tahrirlash, variantlar va eksport.',
 'Audio Studio'=>'Nutq sintezi, transkripsiya, audio yaratish va tahrirlash.',
 'Device Control'=>'Android funksiyalari faqat foydalanuvchi bergan ruxsatlar doirasida ishlaydi.',
 'Security Center'=>'Ruxsatlar, tasdiqlash navbati, audit jurnali va xavfsizlik holati.',
 _=>'Ushbu modul KYRON AI yagona ish maydoniga integratsiya qilinadi.'};
 @override Widget build(BuildContext context)=>SingleChildScrollView(padding:const EdgeInsets.all(17),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  Container(width:57,height:57,decoration:BoxDecoration(borderRadius:BorderRadius.circular(17),gradient:const LinearGradient(colors:[C.deep,C.raised]),border:Border.all(color:C.violet.withValues(alpha: .4))),child:Icon(section.icon,color:const Color(0xFFD5AEFF),size:26)),
  const SizedBox(height:16),Text(section.name,style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900)),
  const SizedBox(height:6),Text(description,style:const TextStyle(color:C.muted,fontSize:12,height:1.5)),
  const SizedBox(height:18),const NoticeCard(text:'Modul navigatsiya va dizayn tizimiga kiritildi. Haqiqiy ma’lumotlar va amallar backend, API hamda kerakli Android ruxsatlari ulangandan keyin faollashtiriladi.'),
  const SizedBox(height:19),const SectionHeading('Modul imkoniyatlari','PLANNED CAPABILITIES'),const SizedBox(height:9),
  const FeatureRow(icon:Icons.dashboard_customize_outlined,title:'Boshqaruv paneli',desc:'Holat, faoliyat va asosiy ko‘rsatkichlar.'),
  const FeatureRow(icon:Icons.tune_rounded,title:'Moslashtirish',desc:'Sozlamalar, filtrlar va foydalanuvchi tanlovlari.'),
  const FeatureRow(icon:Icons.history_rounded,title:'Tarix va audit',desc:'O‘zgarishlar va bajarilgan amallar jurnali.'),
  const FeatureRow(icon:Icons.verified_user_outlined,title:'Ruxsat nazorati',desc:'Tashqi yoki muhim amal oldidan aniq tasdiqlash.'),
 ]));
}

class GlassButton extends StatelessWidget{
 const GlassButton({super.key,required this.icon,required this.onTap});final IconData icon;final VoidCallback onTap;
 @override Widget build(BuildContext context)=>MotionPressable(
  onTap:onTap,
  child:ClipRRect(
   borderRadius:BorderRadius.circular(12),
   child:BackdropFilter(
    filter:ImageFilter.blur(sigmaX:12,sigmaY:12),
    child:Container(
     width:39,height:39,
     decoration:BoxDecoration(
      color:Colors.white.withValues(alpha:.045),
      borderRadius:BorderRadius.circular(12),
      border:Border.all(color:Colors.white.withValues(alpha:.09)),
     ),
     child:Icon(icon,size:19,color:const Color(0xFFD4C9DD)),
    ),
   ),
  ),
 );
}
class StatusPill extends StatelessWidget{const StatusPill({super.key});@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:7),decoration:BoxDecoration(color:C.amber.withValues(alpha: .08),borderRadius:BorderRadius.circular(20),border:Border.all(color:C.amber.withValues(alpha: .2))),child:const Row(children:[Icon(Icons.cloud_off_rounded,size:11,color:C.amber),SizedBox(width:4),Text('AI OFF',style:TextStyle(fontSize:8,color:C.amber,fontWeight:FontWeight.w800,letterSpacing:.7))]));}
class LiveDot extends StatelessWidget{const LiveDot({super.key});@override Widget build(BuildContext context)=>Container(width:7,height:7,decoration:const BoxDecoration(color:C.amber,shape:BoxShape.circle));}
class TinyTag extends StatelessWidget{const TinyTag(this.text,{super.key});final String text;@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:5),decoration:BoxDecoration(color:C.violet.withValues(alpha: .12),borderRadius:BorderRadius.circular(7),border:Border.all(color:C.violet.withValues(alpha: .25))),child:Text(text,style:const TextStyle(fontSize:7,color:Color(0xFFD4B0F2),fontWeight:FontWeight.w800,letterSpacing:.7)));}
class SectionHeading extends StatelessWidget{const SectionHeading(this.title,this.eyebrow,{super.key});final String title,eyebrow;@override Widget build(BuildContext context)=>Row(children:[Expanded(child:Text(title,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w800))),Text(eyebrow,style:const TextStyle(fontSize:7,color:C.muted,letterSpacing:1.1,fontWeight:FontWeight.w800))]);}
class QuickCard extends StatelessWidget{
 const QuickCard({super.key,required this.icon,required this.title,required this.desc,required this.color,required this.onTap});
 final IconData icon;final String title,desc;final Color color;final VoidCallback onTap;
 @override Widget build(BuildContext context){
  final card=MotionPressable(
   onTap:onTap,
   scale:.975,
   child:Container(
    padding:const EdgeInsets.all(12),
    decoration:BoxDecoration(color:C.surface,borderRadius:BorderRadius.circular(17),border:Border.all(color:C.border)),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
     Container(width:33,height:33,decoration:BoxDecoration(color:color.withValues(alpha:.13),borderRadius:BorderRadius.circular(10)),child:Icon(icon,size:17,color:color)),
     Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(title,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:11)),
      const SizedBox(height:3),
      Text(desc,style:const TextStyle(color:C.muted,fontSize:8)),
     ]),
    ]),
   ),
  );
  if(MediaQuery.of(context).disableAnimations) return card;
  return card.animate().fadeIn(duration:KyronMotion.entrance).slideY(begin:.035,end:0,curve:KyronMotion.enterCurve);
 }
}
class MetricCard extends StatelessWidget{const MetricCard({super.key,required this.icon,required this.label,required this.value,required this.hint,this.warning=false});final IconData icon;final String label,value,hint;final bool warning;@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:C.surface,borderRadius:BorderRadius.circular(16),border:Border.all(color:C.border)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,size:17,color:warning?C.amber:const Color(0xFFBD83F5)),const SizedBox(height:9),Text(label,style:const TextStyle(color:C.muted,fontSize:9)),const SizedBox(height:3),Text(value,style:TextStyle(fontSize:13,fontWeight:FontWeight.w800,color:warning?C.amber:C.white)),const SizedBox(height:3),Text(hint,style:const TextStyle(color:C.muted,fontSize:8))]));}
class WorkspaceBanner extends StatelessWidget{
 const WorkspaceBanner({super.key,required this.icon,required this.title,required this.subtitle,required this.onTap});
 final IconData icon;final String title,subtitle;final VoidCallback onTap;
 @override Widget build(BuildContext context)=>MotionPressable(
  onTap:onTap,
  scale:.985,
  child:Container(
   padding:const EdgeInsets.all(13),
   decoration:BoxDecoration(color:C.surface,borderRadius:BorderRadius.circular(15),border:Border.all(color:C.border)),
   child:Row(children:[
    Container(width:39,height:39,decoration:BoxDecoration(color:C.deep.withValues(alpha:.3),borderRadius:BorderRadius.circular(11)),child:Icon(icon,color:const Color(0xFFD4AEFF))),
    const SizedBox(width:11),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Text(title,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:11)),
     const SizedBox(height:3),
     Text(subtitle,style:const TextStyle(color:C.muted,fontSize:9)),
    ])),
    const Icon(Icons.arrow_forward_ios_rounded,size:12,color:C.muted),
   ]),
  ),
 ); 
}
class NoticeCard extends StatelessWidget{const NoticeCard({super.key,required this.text});final String text;@override Widget build(BuildContext context)=>Container(width:double.infinity,padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:C.amber.withValues(alpha: .07),borderRadius:BorderRadius.circular(13),border:Border.all(color:C.amber.withValues(alpha: .2))),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.info_outline_rounded,size:16,color:C.amber),const SizedBox(width:8),Expanded(child:Text(text,style:const TextStyle(color:Color(0xFFD4C5AF),fontSize:9,height:1.5)))]));}
class FeatureRow extends StatelessWidget{const FeatureRow({super.key,required this.icon,required this.title,required this.desc});final IconData icon;final String title,desc;@override Widget build(BuildContext context)=>Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:C.surface,borderRadius:BorderRadius.circular(13),border:Border.all(color:C.border)),child:Row(children:[Icon(icon,color:const Color(0xFFC08AF3),size:18),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w700)),const SizedBox(height:3),Text(desc,style:const TextStyle(color:C.muted,fontSize:9))]))]));}
void toast(BuildContext context,String message)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));

class NetworkPill extends StatelessWidget {
 const NetworkPill({super.key});

 @override
 Widget build(BuildContext context) => ValueListenableBuilder<NetworkSnapshot>(
   valueListenable: NetworkStatusService.status,
   builder: (context, snapshot, _) {
     final online = snapshot.state == InternetState.online;
     final checking = snapshot.state == InternetState.checking;
     final color = online ? const Color(0xFF68D6A4) : checking ? C.amber : C.muted;
     final description = switch (snapshot.state) {
       InternetState.online => 'Internet tasdiqlandi · ${snapshot.transport}${snapshot.metered ? ' · tarifli' : ''}',
       InternetState.offline => 'Internet mavjud emas',
       InternetState.checking => 'Internet holati tekshirilmoqda',
       InternetState.unsupported => 'Tarmoq holati Android’da mavjud',
     };
     return Tooltip(
       message: description,
       child: Container(
         width: 27,
         height: 27,
         decoration: BoxDecoration(
           color: color.withValues(alpha: .10),
           borderRadius: BorderRadius.circular(9),
           border: Border.all(color: color.withValues(alpha: .28)),
         ),
         child: Icon(
           online ? Icons.wifi_rounded : checking ? Icons.sync_rounded : Icons.wifi_off_rounded,
           color: color,
           size: 14,
         ),
       ),
     );
   },
 );
}
