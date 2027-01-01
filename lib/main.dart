import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KyronApp());
}

class KyronApp extends StatelessWidget {
  const KyronApp({super.key});

  @override
  Widget build(BuildContext context) {
    const violet = Color(0xFF9B30FF);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KYRON AI',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF060508),
        colorScheme: ColorScheme.fromSeed(
          seedColor: violet,
          brightness: Brightness.dark,
          surface: const Color(0xFF1A191D),
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const KyronHomePage(),
    );
  }
}

class KyronHomePage extends StatelessWidget {
  const KyronHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF9B30FF), Color(0xFF4A0E78)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('KYRON', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: 2.2)),
                            Text('AI WORKSPACE', style: TextStyle(fontSize: 9, color: Color(0xFF8A8891), letterSpacing: 2)),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.notifications_none_rounded),
                        tooltip: 'Bildirishnomalar',
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.settings_outlined),
                        tooltip: 'Sozlamalar',
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  const Text('Xush kelibsiz', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  const Text(
                    'Sizning AI ish maydoningiz tayyorlanmoqda.',
                    style: TextStyle(color: Color(0xFF8A8891), fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  const _CoreCard(),
                  const SizedBox(height: 18),
                  const _SectionTitle(title: 'Tezkor amallar'),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      Expanded(child: _ActionCard(icon: Icons.chat_bubble_outline_rounded, title: 'Yangi chat', subtitle: 'AI bilan suhbat')),
                      SizedBox(width: 12),
                      Expanded(child: _ActionCard(icon: Icons.hub_outlined, title: 'Agentlar', subtitle: 'Agentlarni boshqarish')),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const _SectionTitle(title: 'Ish maydoni'),
                  const SizedBox(height: 12),
                  const _FeatureTile(icon: Icons.auto_awesome_mosaic_outlined, title: 'Tools Center', subtitle: 'Barcha vositalar va integratsiyalar'),
                  const _FeatureTile(icon: Icons.memory_rounded, title: 'Memory Center', subtitle: 'Xotira va bilimlar bazasi'),
                  const _FeatureTile(icon: Icons.account_tree_outlined, title: 'Workflow Automation', subtitle: 'Jarayonlar va avtomatlashtirish'),
                  const _FeatureTile(icon: Icons.palette_outlined, title: 'Creative Studio', subtitle: 'Rasm, video va audio vositalari'),
                  const SizedBox(height: 18),
                  const Text(
                    'Boshlang‘ich prototip • v0.1.0',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF66636D), fontSize: 11),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF111014),
        indicatorColor: const Color(0x334A0E78),
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.chat_outlined), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.groups_2_outlined), label: 'Agents'),
          NavigationDestination(icon: Icon(Icons.apps_rounded), label: 'Tools'),
        ],
      ),
    );
  }
}

class _CoreCard extends StatelessWidget {
  const _CoreCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFF39313F)),
        gradient: const LinearGradient(
          colors: [Color(0xFF21152C), Color(0xFF121015), Color(0xFF17131B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                colors: [Color(0xFFB76BFF), Color(0xFF7020B8), Color(0xFF24112F)],
              ),
              boxShadow: const [BoxShadow(color: Color(0x559B30FF), blurRadius: 34, spreadRadius: 5)],
              border: Border.all(color: const Color(0x887F42A8), width: 1.5),
            ),
            child: const Icon(Icons.all_inclusive_rounded, size: 54, color: Colors.white),
          ),
          const SizedBox(height: 18),
          const Text('KYRON CORE', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 2)),
          const SizedBox(height: 7),
          const Text('Cloud AI ulanmagan', style: TextStyle(color: Color(0xFFFFC46B), fontSize: 13)),
          const SizedBox(height: 14),
          const Text(
            'AI funksiyalarini ishlatish uchun avval API provayderini ulang.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFB8B8B8), fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.link_rounded, size: 18),
            label: const Text('API ulash'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF7B20C8),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      );
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF17151A),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFF302C34)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFB76BFF), size: 23),
          const SizedBox(height: 14),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Color(0xFF8A8891), fontSize: 11)),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: const Color(0xFF151318),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF29252E)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: const Color(0xFF2A1935), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: const Color(0xFFB76BFF), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 3),
                Text(subtitle, style: const TextStyle(color: Color(0xFF8A8891), fontSize: 11)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF77717D)),
        ],
      ),
    );
  }
}
