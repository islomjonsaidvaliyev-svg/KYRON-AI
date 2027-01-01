import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KyronApp());
}

abstract final class K {
  static const bg = Color(0xFF060508);
  static const panel = Color(0xFF121015);
  static const panel2 = Color(0xFF1A191D);
  static const line = Color(0xFF302B36);
  static const muted = Color(0xFF8A8891);
  static const violet = Color(0xFF9B30FF);
  static const deep = Color(0xFF4A0E78);
  static const pink = Color(0xFFD938A8);
  static const white = Color(0xFFF7F4FA);
  static const amber = Color(0xFFFFC46B);
}

class AppSection {
  const AppSection(this.name, this.subtitle, this.icon, this.group);
  final String name, subtitle, group;
  final IconData icon;
}

const sections = <AppSection>[
  AppSection('Home', 'Boshqaruv markazi', Icons.grid_view_rounded, 'Asosiy'),
  AppSection('AI Chat', 'AI bilan suhbat', Icons.forum_outlined, 'Asosiy'),
  AppSection('Voice Studio', 'Ovoz va nutq studiyasi', Icons.graphic_eq_rounded, 'Ijod'),
  AppSection('Agents Center', 'Agentlarni boshqarish', Icons.hub_rounded, 'Agent OS'),
  AppSection('Agent City', 'Agentlar faoliyati xaritasi', Icons.travel_explore_rounded, 'Agent OS'),
  AppSection('Tools Center', 'Vositalar markazi', Icons.widgets_outlined, 'Agent OS'),
  AppSection('Skills Library', 'Ko‘nikmalar kutubxonasi', Icons.auto_awesome_mosaic_rounded, 'Agent OS'),
  AppSection('Workflow Automation', 'Avtomatlashtirish', Icons.account_tree_outlined, 'Agent OS'),
  AppSection('Memory Center', 'Xotira va bilimlar', Icons.memory_rounded, 'Ma’lumot'),
  AppSection('Projects', 'Loyihalar maydoni', Icons.folder_copy_outlined, 'Ma’lumot'),
  AppSection('Code Studio', 'Kod muharriri', Icons.code_rounded, 'Ijod'),
  AppSection('Image Studio', 'Rasm yaratish', Icons.image_outlined, 'Ijod'),
  AppSection('Video Studio', 'Video ishlab chiqish', Icons.movie_creation_outlined, 'Ijod'),
  AppSection('Audio Studio', 'Audio laboratoriya', Icons.audio_file_outlined, 'Ijod'),
  AppSection('File Manager', 'Fayllar boshqaruvi', Icons.folder_open_outlined, 'Ma’lumot'),
  AppSection('Browser', 'Web tadqiqot', Icons.language_rounded, 'Vositalar'),
  AppSection('Device Control', 'Android boshqaruvi', Icons.phone_android_rounded, 'Vositalar'),
  AppSection('Telegram Center', 'Telegram integratsiyasi', Icons.send_rounded, 'Vositalar'),
  AppSection('API Manager', 'API provayderlari', Icons.api_rounded, 'Tizim'),
  AppSection('Database Manager', 'Ma’lumotlar bazasi', Icons.storage_rounded, 'Tizim'),
  AppSection('Analytics', 'Tahlil va statistika', Icons.query_stats_rounded, 'Tizim'),
  AppSection('Notifications', 'Bildirishnomalar', Icons.notifications_none_rounded, 'Tizim'),
  AppSection('Settings', 'Ilova sozlamalari', Icons.tune_rounded, 'Tizim'),
  AppSection('Security Center', 'Xavfsizlik markazi', Icons.shield_outlined, 'Tizim'),
  AppSection('AI Model Hub', 'AI modellar markazi', Icons.psychology_alt_rounded, 'AI Platform'),
  AppSection('Prompt Studio', 'Prompt laboratoriyasi', Icons.edit_note_rounded, 'AI Platform'),
  AppSection('Knowledge Base', 'Bilimlar bazasi', Icons.menu_book_rounded, 'Ma’lumot'),
  AppSection('Task Manager', 'Vazifalar boshqaruvi', Icons.checklist_rounded, 'Ma’lumot'),
  AppSection('App Integrations', 'Ilova integratsiyalari', Icons.extension_rounded, 'Tizim'),
  AppSection('Live Monitor', 'Jonli monitoring', Icons.monitor_heart_outlined, 'Tizim'),
  AppSection('Backup & Restore', 'Zaxira va tiklash', Icons.cloud_sync_rounded, 'Tizim'),
  AppSection('Extensions Market', 'Kengaytmalar bozori', Icons.storefront_outlined, 'Tizim'),
  AppSection('Activity Logs', 'Faoliyat jurnali', Icons.receipt_long_rounded, 'Tizim'),
  AppSection('Help Center', 'Yordam markazi', Icons.help_outline_rounded, 'Tizim'),
];

class KyronApp extends StatelessWidget {
  const KyronApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'KYRON AI',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: K.bg,
      colorScheme: ColorScheme.fromSeed(seedColor: K.violet, brightness: Brightness.dark, surface: K.panel),
      fontFamily: 'Roboto',
      snackBarTheme: const SnackBarThemeData(backgroundColor: K.panel2, behavior: SnackBarBehavior.floating),
    ),
    home: const KyronShell(),
  );
}

class KyronShell extends StatefulWidget {
  const KyronShell({super.key});
  @override
  State<KyronShell> createState() => _KyronShellState();
}

class _KyronShellState extends State<KyronShell> {
  int selected = 0;
  bool railOpen = false;
  void go(int index) => setState(() { selected = index; railOpen = false; });
  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width > 760;
    return Scaffold(
      drawer: isWide ? null : Drawer(
        backgroundColor: K.panel,
        child: SafeArea(child: _SideMenu(selected: selected, onSelect: go)),
      ),
      body: SafeArea(
        child: Row(children: [
          if (isWide) AnimatedContainer(
            duration: 280.ms, width: railOpen ? 250 : 76,
            child: _SideMenu(selected: selected, onSelect: go, compact: !railOpen, onToggle: () => setState(() => railOpen = !railOpen)),
          ),
          Expanded(child: Column(children: [
            _TopBar(title: sections[selected].name, onMenu: () {
              if (isWide) { setState(() => railOpen = !railOpen); }
              else { Scaffold.of(context).openDrawer(); }
            }, onSettings: () => go(22)),
            Expanded(child: AnimatedSwitcher(
              duration: 360.ms,
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(position: Tween(begin: const Offset(.025, 0), end: Offset.zero).animate(animation), child: child),
              ),
              child: selected == 0 ? const HomeScreen(key: ValueKey('home'))
                : selected == 1 ? const ChatScreen(key: ValueKey('chat'))
                : selected == 18 || selected == 24 ? ApiScreen(key: ValueKey(selected))
                : WorkspaceScreen(section: sections[selected], key: ValueKey(selected)),
            )),
          ])),
        ]),
      ),
      bottomNavigationBar: isWide ? null : NavigationBar(
        height: 68, backgroundColor: K.panel, indicatorColor: K.deep.withValues(alpha: .55),
        selectedIndex: selected == 0 ? 0 : selected == 1 ? 1 : selected == 3 ? 2 : 3,
        onDestinationSelected: (i) => go([0,1,3,5][i]),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.forum_outlined), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.hub_outlined), label: 'Agents'),
          NavigationDestination(icon: Icon(Icons.widgets_outlined), label: 'Tools'),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.onMenu, required this.onSettings});
  final String title; final VoidCallback onMenu, onSettings;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
    child: Row(children: [
      _GlassButton(icon: Icons.menu_rounded, onTap: onMenu),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('KYRON  /  AI WORKSPACE', style: TextStyle(fontSize: 9, letterSpacing: 2.1, color: K.muted, fontWeight: FontWeight.w700)),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -.3)),
      ])),
      const _StatusPill(),
      const SizedBox(width: 8),
      _GlassButton(icon: Icons.notifications_none_rounded, onTap: () {}),
      const SizedBox(width: 7),
      _GlassButton(icon: Icons.settings_outlined, onTap: onSettings),
    ]),
  );
}

class _SideMenu extends StatelessWidget {
  const _SideMenu({required this.selected, required this.onSelect, this.compact = false, this.onToggle});
  final int selected; final ValueChanged<int> onSelect; final bool compact; final VoidCallback? onToggle;
  @override
  Widget build(BuildContext context) {
    final groups = sections.map((e) => e.group).toSet();
    return Container(
      decoration: const BoxDecoration(color: K.panel, border: Border(right: BorderSide(color: K.line))),
      child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(14, 18, 12, 18), child: Row(children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(colors: [K.violet, K.deep]),
            boxShadow: [BoxShadow(color: K.violet.withValues(alpha: .35), blurRadius: 22)],
          ), child: const Icon(Icons.all_inclusive_rounded, color: Colors.white, size: 25)),
          if (!compact) ...[const SizedBox(width: 11), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('KYRON', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2.4, fontSize: 16)),
            Text('AGENT OPERATING SYSTEM', style: TextStyle(color: K.muted, fontSize: 7, letterSpacing: 1.1)),
          ]))],
          if (compact && onToggle != null) const SizedBox.shrink(),
        ])),
        if (!compact) Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: _SearchBox()),
        Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(9, 12, 9, 18), children: [
          for (final group in groups) ...[
            if (!compact) Padding(padding: const EdgeInsets.fromLTRB(10, 15, 8, 7), child: Text(group.toUpperCase(), style: const TextStyle(color: K.muted, fontSize: 9, letterSpacing: 1.5, fontWeight: FontWeight.w800))),
            for (var i = 0; i < sections.length; i++) if (sections[i].group == group)
              _MenuItem(item: sections[i], active: selected == i, compact: compact, onTap: () => onSelect(i)),
          ],
        ])),
        if (!compact) Padding(padding: const EdgeInsets.all(12), child: Container(
          padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: K.bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: K.line)),
          child: const Row(children: [Icon(Icons.cloud_outlined, color: K.amber, size: 18), SizedBox(width: 9), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Cloud AI ulanmagan', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
            Text('API sozlash talab qilinadi', style: TextStyle(fontSize: 9, color: K.muted)),
          ]))]),
        )),
      ]),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.item, required this.active, required this.compact, required this.onTap});
  final AppSection item; final bool active, compact; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Tooltip(message: compact ? item.name : '', child: InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(duration: 220.ms, padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 11, vertical: 11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: active ? LinearGradient(colors: [K.deep.withValues(alpha: .65), K.violet.withValues(alpha: .13)]) : null,
          border: Border.all(color: active ? K.violet.withValues(alpha: .35) : Colors.transparent),
        ),
        child: Row(children: [
          Icon(item.icon, size: 19, color: active ? const Color(0xFFD7A7FF) : K.muted),
          if (!compact) ...[const SizedBox(width: 11), Expanded(child: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, fontWeight: active ? FontWeight.w800 : FontWeight.w500, color: active ? K.white : const Color(0xFFC3BEC9))))],
          if (active && !compact) Container(width: 5, height: 5, decoration: const BoxDecoration(color: K.violet, shape: BoxShape.circle)),
        ]),
      ),
    )),
  );
}

class _SearchBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    height: 40, decoration: BoxDecoration(color: K.bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: K.line)),
    child: const TextField(decoration: InputDecoration(
      prefixIcon: Icon(Icons.search_rounded, size: 17, color: K.muted),
      hintText: 'Bo‘limlarni qidirish', hintStyle: TextStyle(fontSize: 11, color: K.muted),
      border: InputBorder.none, contentPadding: EdgeInsets.only(top: 10),
    )),
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final cols = width > 1050 ? 4 : width > 650 ? 3 : 2;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Boshqaruv markazi', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: -.8)),
            const SizedBox(height: 5),
            Text('Bugungi ishlaringizni bitta markazdan boshqaring.', style: TextStyle(color: K.muted, fontSize: 12)),
          ])),
          _GlassButton(icon: Icons.add_rounded, onTap: () => _toast(context, 'Yangi vidjet sozlamasi keyingi bosqichda qo‘shiladi')),
        ]),
        const SizedBox(height: 20),
        const _CoreHero().animate().fadeIn(duration: 650.ms).slideY(begin: .08, end: 0),
        const SizedBox(height: 22),
        const _SectionHeader('Tezkor ishga tushirish', 'BIR BOSISHDA'),
        const SizedBox(height: 12),
        GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: cols, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: width < 390 ? 1.25 : 1.5,
          children: const [
            _QuickCard(icon: Icons.chat_bubble_outline_rounded, title: 'Yangi chat', desc: 'AI suhbat', color: K.violet),
            _QuickCard(icon: Icons.hub_rounded, title: 'Agentlar', desc: '14 ta mutaxassis', color: K.pink),
            _QuickCard(icon: Icons.auto_awesome_rounded, title: 'Ijod studiyasi', desc: 'Rasm · video · audio', color: K.amber),
            _QuickCard(icon: Icons.account_tree_rounded, title: 'Workflow', desc: 'Jarayon yaratish', color: Color(0xFF5CC8C0)),
          ],
        ),
        const SizedBox(height: 22),
        const _SectionHeader('Tizim holati', 'LIVE OVERVIEW'),
        const SizedBox(height: 12),
        const Row(children: [
          Expanded(child: _MetricCard(icon: Icons.cloud_done_outlined, label: 'Cloud AI', value: 'Ulanmagan', hint: 'API kerak', warning: true)),
          SizedBox(width: 10),
          Expanded(child: _MetricCard(icon: Icons.hub_outlined, label: 'Agentlar', value: '14', hint: 'Arxitektura tayyor')),
        ]),
        const SizedBox(height: 10),
        const Row(children: [
          Expanded(child: _MetricCard(icon: Icons.memory_rounded, label: 'Xotira', value: '0 yozuv', hint: 'Hali ulanmagan')),
          SizedBox(width: 10),
          Expanded(child: _MetricCard(icon: Icons.security_outlined, label: 'Xavfsizlik', value: 'Faol', hint: 'Approval-first')),
        ]),
        const SizedBox(height: 22),
        const _SectionHeader('Ish maydoni', 'WORKSPACE'),
        const SizedBox(height: 12),
        const _WorkspaceBanner(icon: Icons.folder_special_outlined, title: 'Loyihalar markazi', subtitle: 'Loyihalar, vazifalar va fayllar bir joyda.'),
        const SizedBox(height: 10),
        const _WorkspaceBanner(icon: Icons.shield_outlined, title: 'Xavfsizlik markazi', subtitle: 'Ruxsatlar, tasdiqlashlar va faoliyat jurnali.'),
        const SizedBox(height: 22),
        const Center(child: Text('KYRON AI  •  FOUNDATION BUILD', style: TextStyle(color: Color(0xFF5F5A65), fontSize: 9, letterSpacing: 1.5))),
      ]),
    );
  }
}

class _CoreHero extends StatefulWidget {
  const _CoreHero();
  @override
  State<_CoreHero> createState() => _CoreHeroState();
}
class _CoreHeroState extends State<_CoreHero> with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(vsync: this, duration: const Duration(seconds: 7))..repeat();
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity, padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(27),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF21142D), Color(0xFF100E14), Color(0xFF17121D)]),
      border: Border.all(color: const Color(0xFF49345A)),
      boxShadow: [BoxShadow(color: K.violet.withValues(alpha: .12), blurRadius: 35, spreadRadius: 1)],
    ),
    child: Column(children: [
      Row(children: [
        const _LiveDot(), const SizedBox(width: 7),
        const Text('KYRON NEURAL CORE', style: TextStyle(fontSize: 9, letterSpacing: 2, fontWeight: FontWeight.w800, color: Color(0xFFD5B5EF))),
        const Spacer(), const _TinyTag('CLOUD MODE'),
      ]),
      const SizedBox(height: 12),
      SizedBox(height: 150, child: AnimatedBuilder(animation: controller, builder: (context, _) {
        return CustomPaint(size: Size.infinite, painter: _OrbPainter(controller.value));
      })),
      const Text('Intelligence, orchestrated.', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -.4)),
      const SizedBox(height: 6),
      const Text('Barcha agentlar uchun yagona boshqaruv markazi.', textAlign: TextAlign.center, style: TextStyle(color: K.muted, fontSize: 11)),
      const SizedBox(height: 15),
      Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9), decoration: BoxDecoration(color: K.bg.withValues(alpha: .65), borderRadius: BorderRadius.circular(12), border: Border.all(color: K.line)),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.cloud_off_rounded, size: 15, color: K.amber), SizedBox(width: 7),
          Text('AI provayder ulanmagan', style: TextStyle(color: K.amber, fontSize: 10, fontWeight: FontWeight.w700)),
        ]),
      ),
      const SizedBox(height: 13),
      SizedBox(width: double.infinity, child: FilledButton.icon(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ApiStandalonePage())),
        icon: const Icon(Icons.link_rounded, size: 17), label: const Text('AI provayderini ulash'),
        style: FilledButton.styleFrom(backgroundColor: K.violet, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 13), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
      )),
    ]),
  );
}

class _OrbPainter extends CustomPainter {
  _OrbPainter(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final pulse = .92 + .08 * (1 + mathSin(t * 6.283)) / 2;
    final glow = Paint()..shader = RadialGradient(colors: [K.violet.withValues(alpha: .28), K.deep.withValues(alpha: .12), Colors.transparent]).createShader(Rect.fromCircle(center: c, radius: 76 * pulse));
    canvas.drawCircle(c, 76 * pulse, glow);
    for (var i = 0; i < 3; i++) {
      final p = Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = K.violet.withValues(alpha: .25 + i * .08);
      canvas.save(); canvas.translate(c.dx, c.dy); canvas.rotate(t * 6.283 * (i.isEven ? 1 : -.7) + i);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 120 + i * 20, height: 37 + i * 15), p); canvas.restore();
    }
    final core = Paint()..shader = const RadialGradient(colors: [Color(0xFFE3C5FF), Color(0xFFB45CFF), Color(0xFF6416A0), Color(0xFF180E22)], stops: [0, .25, .67, 1]).createShader(Rect.fromCircle(center: c, radius: 43));
    canvas.drawCircle(c, 40 * pulse, core);
    canvas.drawCircle(c, 43 * pulse, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = const Color(0x99D8A8FF));
    final dotPaint = Paint()..color = const Color(0xFFDDBBFF);
    for (var i = 0; i < 12; i++) {
      final a = t * 6.283 + i * 6.283 / 12;
      canvas.drawCircle(Offset(c.dx + 68 * mathCos(a), c.dy + 35 * mathSin(a)), 1.6, dotPaint);
    }
  }
  @override
  bool shouldRepaint(covariant _OrbPainter old) => old.t != t;
}
double mathSin(double x) => _sinApprox(x);
double mathCos(double x) => _sinApprox(x + 1.57079632679);
double _sinApprox(double x) {
  while (x > 3.14159265) { x -= 6.2831853; }
  while (x < -3.14159265) { x += 6.2831853; }
  return 1.27323954 * x - 0.405284735 * x * x.sign * x;
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}
class _ChatScreenState extends State<ChatScreen> {
  final input = TextEditingController();
  final messages = <String>[];
  @override
  void dispose() { input.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Column(children: [
    Expanded(child: messages.isEmpty ? Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 74, height: 74, decoration: BoxDecoration(shape: BoxShape.circle, color: K.deep.withValues(alpha: .3), border: Border.all(color: K.violet.withValues(alpha: .5))), child: const Icon(Icons.forum_outlined, size: 32, color: Color(0xFFD6A8FF))),
      const SizedBox(height: 18), const Text('Suhbatni boshlang', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
      const SizedBox(height: 7), const Text('KYRON sizning vazifangizni kerakli agentga yo‘naltiradi.', textAlign: TextAlign.center, style: TextStyle(color: K.muted, fontSize: 12)),
      const SizedBox(height: 16), const _TinyTag('CLOUD AI CONNECTION REQUIRED'),
    ]))) : ListView(padding: const EdgeInsets.all(18), children: [
      for (final m in messages) Align(alignment: Alignment.centerRight, child: Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(13), constraints: const BoxConstraints(maxWidth: 290), decoration: BoxDecoration(color: K.deep.withValues(alpha: .35), borderRadius: BorderRadius.circular(17), border: Border.all(color: K.violet.withValues(alpha: .35))), child: Text(m))),
      const _NoticeCard(text: 'Xabar saqlandi. Javob olish uchun API Manager orqali cloud AI provayderini ulang.'),
    ])),
    Container(padding: const EdgeInsets.fromLTRB(13, 10, 13, 12), decoration: const BoxDecoration(color: K.panel, border: Border(top: BorderSide(color: K.line))),
      child: Column(children: [
        Row(children: const [_TinyTag('CHIEF AGENT'), SizedBox(width: 8), _TinyTag('AUTO ROUTING'), Spacer(), Text('Approval-first', style: TextStyle(color: K.muted, fontSize: 9))]),
        const SizedBox(height: 9),
        Row(children: [
          _GlassButton(icon: Icons.add_rounded, onTap: () => _toast(context, 'Fayl biriktirish moduli keyingi bosqichda')),
          const SizedBox(width: 8),
          Expanded(child: TextField(controller: input, minLines: 1, maxLines: 4, decoration: InputDecoration(hintText: 'KYRON’ga vazifa bering...', hintStyle: const TextStyle(color: K.muted, fontSize: 12), filled: true, fillColor: K.bg, contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: K.line)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: K.line))))),
          const SizedBox(width: 8),
          IconButton.filled(onPressed: () { if (input.text.trim().isNotEmpty) { setState(() { messages.add(input.text.trim()); input.clear(); }); } }, icon: const Icon(Icons.arrow_upward_rounded), style: IconButton.styleFrom(backgroundColor: K.violet)),
        ]),
      ]),
    ),
  ]);
}

class ApiStandalonePage extends StatelessWidget {
  const ApiStandalonePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(backgroundColor: K.bg, appBar: AppBar(title: const Text('API Manager'), backgroundColor: K.bg), body: const ApiScreen());
}
class ApiScreen extends StatefulWidget {
  const ApiScreen({super.key});
  @override
  State<ApiScreen> createState() => _ApiScreenState();
}
class _ApiScreenState extends State<ApiScreen> {
  String provider = 'Google Gemini';
  final keyController = TextEditingController();
  bool obscure = true;
  @override
  void dispose() { keyController.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Cloud ulanish', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
    const SizedBox(height: 6), const Text('AI imkoniyatlarini yoqish uchun provayder API kalitini ulang.', style: TextStyle(color: K.muted, fontSize: 12)),
    const SizedBox(height: 18),
    const _NoticeCard(text: 'Xavfsizlik: haqiqiy ulanish va shifrlangan saqlash hali integratsiya qilinmagan. Hozircha bu onboarding interfeysi. Kalitni ushbu prototipga kiritmang.'),
    const SizedBox(height: 18),
    const _SectionHeader('Provayder tanlang', 'MODEL PROVIDER'),
    const SizedBox(height: 10),
    Wrap(spacing: 8, runSpacing: 8, children: ['Google Gemini','OpenAI','Anthropic Claude','xAI Grok','DeepSeek','OpenRouter','Groq','Custom API'].map((p) => ChoiceChip(label: Text(p), selected: provider == p, onSelected: (_) => setState(() => provider = p), selectedColor: K.deep, side: BorderSide(color: provider == p ? K.violet : K.line))).toList()),
    const SizedBox(height: 20),
    const Text('API key', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
    const SizedBox(height: 8),
    TextField(controller: keyController, obscureText: obscure, decoration: InputDecoration(hintText: 'Hozircha demo maydon — kalit kiritmang', hintStyle: const TextStyle(fontSize: 11, color: K.muted), filled: true, fillColor: K.panel, suffixIcon: IconButton(onPressed: () => setState(() => obscure = !obscure), icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined)), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: K.line)))),
    const SizedBox(height: 14),
    SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: () => _toast(context, 'API ulash backend va secure storage tayyor bo‘lgach faollashadi.'), icon: const Icon(Icons.verified_user_outlined), label: const Text('Ulanishni tekshirish'), style: FilledButton.styleFrom(backgroundColor: K.violet, padding: const EdgeInsets.symmetric(vertical: 14)))),
    const SizedBox(height: 18),
    const _SectionHeader('Qo‘llab-quvvatlash rejasi', 'ADAPTER ARCHITECTURE'),
    const SizedBox(height: 10),
    const _FeatureRow(icon: Icons.hub_outlined, title: 'Bir nechta provayder', desc: 'Turli API adapterlarini alohida boshqarish.'),
    const _FeatureRow(icon: Icons.alt_route_rounded, title: 'Model routing', desc: 'Vazifa turiga qarab model tanlash.'),
    const _FeatureRow(icon: Icons.speed_rounded, title: 'Quota va fallback', desc: 'Bepul limit tugaganda pullik billingni yoqmasdan to‘xtash.'),
  ]));
}

class WorkspaceScreen extends StatelessWidget {
  const WorkspaceScreen({super.key, required this.section});
  final AppSection section;
  String get description => switch (section.name) {
    'Agents Center' => 'Chief Agent va 13 ta mutaxassis agentni boshqarish, vazifalarni taqsimlash va ruxsatlarni ko‘rish.',
    'Agent City' => 'Agentlar holati, vazifa oqimi va hamkorlik xaritasi uchun vizual boshqaruv maydoni.',
    'Tools Center' => 'Brauzer, kod muharriri, fayllar, ma’lumotlar bazasi va boshqa vositalar.',
    'Skills Library' => 'Ko‘nikmalarni ko‘rish, tekshirish, ruxsatlarini baholash va boshqarish.',
    'Workflow Automation' => 'Trigger, shart, ketma-ketlik va tasdiqlash bosqichlari bilan avtomatlashtirish.',
    'Memory Center' => 'Foydalanuvchi tasdiqlagan xotiralar, qidiruv va bilimlar bazasi.',
    'Video Studio' => 'Text-to-video, image-to-video, timeline, multi-track, subtitr, dubbing va eksport.',
    'Image Studio' => 'Cloud image generation, image editing, variantlar va eksport.',
    'Audio Studio' => 'Nutq sintezi, transkripsiya, audio yaratish va tahrirlash.',
    'Device Control' => 'Android imkoniyatlari faqat foydalanuvchi bergan ruxsatlar doirasida ishlaydi.',
    'Security Center' => 'Ruxsatlar, tasdiqlash navbati, audit jurnali va xavfsizlik holati.',
    _ => 'Ushbu modul KYRON AI platformasining yagona ish maydoniga integratsiya qilinadi.',
  };
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Container(width: 58, height: 58, decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), gradient: const LinearGradient(colors: [K.deep, K.panel2]), border: Border.all(color: K.violet.withValues(alpha: .4))), child: Icon(section.icon, color: const Color(0xFFD5AEFF), size: 27)),
    const SizedBox(height: 17),
    Text(section.name, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
    const SizedBox(height: 7), Text(description, style: const TextStyle(color: K.muted, fontSize: 13, height: 1.5)),
    const SizedBox(height: 20),
    const _NoticeCard(text: 'Modul interfeys xaritasiga kiritildi. Haqiqiy ma’lumotlar va amallar tegishli backend, API hamda Android ruxsatlari ulangandan keyin faollashtiriladi.'),
    const SizedBox(height: 20),
    const _SectionHeader('Modul imkoniyatlari', 'PLANNED CAPABILITIES'),
    const SizedBox(height: 10),
    _FeatureRow(icon: Icons.dashboard_customize_outlined, title: 'Boshqaruv paneli', desc: 'Holat, faoliyat va asosiy ko‘rsatkichlar.'),
    _FeatureRow(icon: Icons.tune_rounded, title: 'Moslashtirish', desc: 'Sozlamalar, filtrlar va foydalanuvchi tanlovlari.'),
    _FeatureRow(icon: Icons.history_rounded, title: 'Tarix va audit', desc: 'O‘zgarishlar va bajarilgan amallar jurnali.'),
    _FeatureRow(icon: Icons.verified_user_outlined, title: 'Ruxsat nazorati', desc: 'Tashqi yoki muhim amal oldidan aniq tasdiqlash.'),
  ]));
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.icon, required this.onTap});
  final IconData icon; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(12), child: ClipRRect(borderRadius: BorderRadius.circular(12), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12), child: Container(width: 39, height: 39, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .045), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withValues(alpha: .09))), child: Icon(icon, size: 19, color: const Color(0xFFD4C9DD))))));
}
class _StatusPill extends StatelessWidget {
  const _StatusPill();
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7), decoration: BoxDecoration(color: K.amber.withValues(alpha: .08), borderRadius: BorderRadius.circular(20), border: Border.all(color: K.amber.withValues(alpha: .2))), child: const Row(children: [Icon(Icons.cloud_off_rounded, size: 12, color: K.amber), SizedBox(width: 5), Text('OFFLINE AI', style: TextStyle(fontSize: 8, color: K.amber, fontWeight: FontWeight.w800, letterSpacing: .7))]));
}
class _LiveDot extends StatelessWidget {
  const _LiveDot();
  @override
  Widget build(BuildContext context) => Container(width: 7, height: 7, decoration: const BoxDecoration(color: K.amber, shape: BoxShape.circle));
}
class _TinyTag extends StatelessWidget {
  const _TinyTag(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: K.violet.withValues(alpha: .12), borderRadius: BorderRadius.circular(7), border: Border.all(color: K.violet.withValues(alpha: .25))), child: Text(text, style: const TextStyle(fontSize: 8, color: Color(0xFFD4B0F2), fontWeight: FontWeight.w800, letterSpacing: .8)));
}
class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title, this.eyebrow);
  final String title, eyebrow;
  @override
  Widget build(BuildContext context) => Row(children: [Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))), Text(eyebrow, style: const TextStyle(fontSize: 8, color: K.muted, letterSpacing: 1.2, fontWeight: FontWeight.w800))]);
}
class _QuickCard extends StatelessWidget {
  const _QuickCard({required this.icon, required this.title, required this.desc, required this.color});
  final IconData icon; final String title, desc; final Color color;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: K.panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: K.line)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Container(width: 34, height: 34, decoration: BoxDecoration(color: color.withValues(alpha: .13), borderRadius: BorderRadius.circular(11)), child: Icon(icon, size: 18, color: color)), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)), const SizedBox(height: 3), Text(desc, style: const TextStyle(color: K.muted, fontSize: 9))])])).animate().fadeIn(duration: 450.ms).scale(begin: const Offset(.97,.97));
}
class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.icon, required this.label, required this.value, required this.hint, this.warning = false});
  final IconData icon; final String label, value, hint; final bool warning;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: K.panel, borderRadius: BorderRadius.circular(17), border: Border.all(color: K.line)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, size: 18, color: warning ? K.amber : const Color(0xFFBD83F5)), const SizedBox(height: 10), Text(label, style: const TextStyle(color: K.muted, fontSize: 10)), const SizedBox(height: 3), Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: warning ? K.amber : K.white)), const SizedBox(height: 3), Text(hint, style: const TextStyle(color: K.muted, fontSize: 9))]));
}
class _WorkspaceBanner extends StatelessWidget {
  const _WorkspaceBanner({required this.icon, required this.title, required this.subtitle});
  final IconData icon; final String title, subtitle;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: K.panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: K.line)), child: Row(children: [Container(width: 40, height: 40, decoration: BoxDecoration(color: K.deep.withValues(alpha: .3), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: const Color(0xFFD4AEFF))), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)), const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: K.muted, fontSize: 10))])), const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: K.muted)]));
}
class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(width: double.infinity, padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: K.amber.withValues(alpha: .07), borderRadius: BorderRadius.circular(14), border: Border.all(color: K.amber.withValues(alpha: .2))), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.info_outline_rounded, size: 17, color: K.amber), const SizedBox(width: 9), Expanded(child: Text(text, style: const TextStyle(color: Color(0xFFD4C5AF), fontSize: 10, height: 1.5)))]));
}
class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.icon, required this.title, required this.desc});
  final IconData icon; final String title, desc;
  @override
  Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: K.panel, borderRadius: BorderRadius.circular(14), border: Border.all(color: K.line)), child: Row(children: [Icon(icon, color: const Color(0xFFC08AF3), size: 19), const SizedBox(width: 11), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)), const SizedBox(height: 3), Text(desc, style: const TextStyle(color: K.muted, fontSize: 10))]))]));
}
void _toast(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
