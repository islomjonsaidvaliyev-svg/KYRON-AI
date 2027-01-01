import 'package:flutter/material.dart';

import '../../core/theme/kyron_colors.dart';

class LiveMonitorScreen extends StatelessWidget {
  const LiveMonitorScreen({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(17),
        children: [
          const Text(
            'Live Monitor',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          const Text(
            'KYRON faoliyati va ekran yordamchisi holati.',
            style: TextStyle(color: C.muted, fontSize: 11),
          ),
          const SizedBox(height: 16),
          Container(
            height: 190,
            decoration: BoxDecoration(
              color: const Color(0xFF100D15),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: C.violet.withValues(alpha: .35)),
            ),
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.screen_share_outlined,
                    size: 38,
                    color: Color(0xFFD5B5F5),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'SCREEN SESSION OFF',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Ekran oqimi boshlanmagan',
                    style: TextStyle(color: C.muted, fontSize: 9),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: C.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: C.border),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ekran yordamchisi',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 7),
                Text(
                  'Maqsad: foydalanuvchi “Ekranni ulash” tugmasini bosganda Android’ning rasmiy screen-capture tasdiqlash oynasi chiqadi. Ruxsat berilgandan keyingina KYRON ekran oqimini ko‘radi, foydalanuvchi istalgan payt Stop bilan tugatadi.',
                  style: TextStyle(color: C.muted, fontSize: 10, height: 1.55),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const _MonitorRequirement(
            icon: Icons.verified_user_outlined,
            title: 'Har safar aniq ruxsat',
            detail: 'Yashirin yoki ruxsatsiz ekran kuzatuvi bo‘lmaydi.',
          ),
          const _MonitorRequirement(
            icon: Icons.notifications_active_outlined,
            title: 'Doimiy foreground indikator',
            detail: 'Faol sessiyada Android ko‘rsatadigan xizmat bildirishnomasi bo‘ladi.',
          ),
          const _MonitorRequirement(
            icon: Icons.stop_circle_outlined,
            title: 'Darhol to‘xtatish',
            detail: 'Ilova ichidagi Stop va Android tizimining screen-share nazorati sessiyani tugatadi.',
          ),
          const SizedBox(height: 13),
          const _MonitorNotice(),
        ],
      );
}

class _MonitorRequirement extends StatelessWidget {
  const _MonitorRequirement({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: C.surface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: C.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFD4B0F2), size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    detail,
                    style: const TextStyle(color: C.muted, fontSize: 9),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _MonitorNotice extends StatelessWidget {
  const _MonitorNotice();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: C.amber.withValues(alpha: .07),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: C.amber.withValues(alpha: .22)),
        ),
        child: const Text(
          'Hozirgi repository’da Android native platform papkasi mavjud emas. Shu sababli bu ekran ruxsat oqimi va xavfsizlik talablarini ko‘rsatadi, lekin hali haqiqiy screen capture boshlamaydi. Native Android modul qo‘shilib, qurilmada tekshirilgandan keyingina bu funksiya faol deb belgilanadi.',
          style: TextStyle(color: Color(0xFFD4C5AF), fontSize: 9, height: 1.55),
        ),
      );
}
