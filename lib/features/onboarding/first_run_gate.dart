import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/kyron_colors.dart';

class FirstRunGate extends StatefulWidget {
  const FirstRunGate({
    super.key,
    required this.child,
    required this.openApiSettings,
  });

  final Widget child;
  final VoidCallback openApiSettings;

  @override
  State<FirstRunGate> createState() => _FirstRunGateState();
}

class _FirstRunGateState extends State<FirstRunGate> {
  static const _completedKey = 'kyron.first_run.completed.v1';
  SharedPreferences? _preferences;
  bool? _completed;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final completed = preferences.getBool(_completedKey) ?? false;
      if (!mounted) return;
      _preferences = preferences;
      setState(() => _completed = completed);
    } catch (_) {
      if (mounted) setState(() => _completed = false);
    }
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    final preferences = _preferences ?? await SharedPreferences.getInstance();
    await preferences.setBool(_completedKey, true);
    if (!mounted) return;
    setState(() {
      _completed = true;
      _saving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_completed == null) {
      return const Scaffold(
        backgroundColor: C.bg,
        body: Center(
          child: CircularProgressIndicator(color: C.violet, strokeWidth: 2),
        ),
      );
    }
    if (_completed!) return widget.child;

    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [C.violet, C.deep, C.surface],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: C.violet.withValues(alpha: .24),
                          blurRadius: 36,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.all_inclusive_rounded,
                      size: 44,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'KYRON AI',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Shaxsiy AI ish maydoningizga xush kelibsiz.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: C.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 26),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: C.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: C.border),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI provayderini ulash',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 7),
                        Text(
                          'API ulash ixtiyoriy. Hozir ulashing yoki keyinroq API Manager bo‘limidan sozlang.',
                          style: TextStyle(
                            color: C.muted,
                            fontSize: 11,
                            height: 1.55,
                          ),
                        ),
                        SizedBox(height: 15),
                        _OfflineFeature(icon: Icons.check_circle_outline, text: 'API’siz ishlaydigan lokal vositalar'),
                        _OfflineFeature(icon: Icons.mic_none_rounded, text: 'Qurilmadagi ovoz imkoniyatlari'),
                        _OfflineFeature(icon: Icons.wifi_off_rounded, text: 'Internet bo‘lmaganda lokal ma’lumotlar'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _saving
                          ? null
                          : () {
                              widget.openApiSettings();
                              _finish();
                            },
                      icon: const Icon(Icons.link_rounded),
                      label: const Text('API sozlamalarini ko‘rish'),
                      style: FilledButton.styleFrom(
                        backgroundColor: C.violet,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _saving ? null : _finish,
                    child: const Text(
                      'O‘tkazib yuborish — offline davom etish',
                      style: TextStyle(color: C.muted),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Bu tanlovni keyin Settings’dan o‘zgartirish mumkin.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: C.muted, fontSize: 9),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OfflineFeature extends StatelessWidget {
  const _OfflineFeature({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 9),
        child: Row(
          children: [
            Icon(icon, size: 16, color: const Color(0xFFB98BEA)),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(color: C.muted, fontSize: 10),
              ),
            ),
          ],
        ),
      );
}
