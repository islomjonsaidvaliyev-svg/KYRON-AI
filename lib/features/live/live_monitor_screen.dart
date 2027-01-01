import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/theme/kyron_colors.dart';
import 'live_capture_bridge.dart';

class LiveMonitorScreen extends StatefulWidget {
  const LiveMonitorScreen({super.key});

  @override
  State<LiveMonitorScreen> createState() => _LiveMonitorScreenState();
}

class _LiveMonitorScreenState extends State<LiveMonitorScreen> {
  Uint8List? _frame;
  bool _busy = false;
  bool _overlayEnabled = false;
  String? _message;
  Timer? _frameTimer;

  @override
  void initState() {
    super.initState();
    LiveCaptureBridge.isActive.addListener(_onCaptureChanged);
    LiveCaptureBridge.refreshStatus().then((active) {
      if (active) _startFramePolling();
    });
  }

  void _onCaptureChanged() {
    if (LiveCaptureBridge.isActive.value) {
      _startFramePolling();
    } else {
      _frameTimer?.cancel();
      _frameTimer = null;
      if (mounted) setState(() => _frame = null);
    }
  }

  void _startFramePolling() {
    if (_frameTimer != null) return;
    _refreshFrame();
    _frameTimer = Timer.periodic(const Duration(milliseconds: 800), (_) {
      _refreshFrame();
    });
  }

  @override
  void dispose() {
    LiveCaptureBridge.isActive.removeListener(_onCaptureChanged);
    _frameTimer?.cancel();
    super.dispose();
  }

  Future<void> _toggleCapture(bool active) async {
    if (_busy) return;
    setState(() { _busy = true; _message = null; });
    try {
      if (active) {
        await LiveCaptureBridge.stop();
        if (mounted) setState(() => _frame = null);
      } else {
        final started = await LiveCaptureBridge.start();
        if (!started && mounted) {
          setState(() => _message = 'Ruxsat berilmadi yoki sessiya boshlanmadi.');
        }
      }
    } catch (error) {
      if (mounted) setState(() => _message = 'Ekran sessiyasini boshlashda xatolik: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleOverlay() async {
    if (_overlayEnabled) {
      await LiveCaptureBridge.stopIslandOverlay();
      if (mounted) setState(() => _overlayEnabled = false);
      return;
    }
    final allowed = await LiveCaptureBridge.hasOverlayPermission();
    if (!allowed) {
      await LiveCaptureBridge.requestOverlayPermission();
      if (mounted) setState(() => _message = 'Android sozlamalarida KYRON uchun “Boshqa ilovalar ustida ko‘rsatish” ruxsatini yoqing, so‘ng qayta bosing.');
      return;
    }
    final started = await LiveCaptureBridge.startIslandOverlay();
    if (mounted) {
      setState(() {
        _overlayEnabled = started;
        _message = started ? 'Live Island boshqa ilovalar ustida yoqildi.' : 'Overlay ishga tushmadi.';
      });
    }
  }

  Future<void> _refreshFrame() async {
    final frame = await LiveCaptureBridge.latestFrame();
    if (mounted && frame != null) setState(() => _frame = frame);
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: LiveCaptureBridge.isActive,
        builder: (context, active, _) => ListView(
          padding: const EdgeInsets.all(17),
          children: [
            const Text('Live Monitor', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            const Text('Android ekran sessiyasi — faqat siz ruxsat berganingizda.', style: TextStyle(color: C.muted, fontSize: 11)),
            const SizedBox(height: 16),
            Container(
              height: 230,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: const Color(0xFF100D15),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: active ? const Color(0xFF68D6A4) : C.violet.withValues(alpha: .35)),
              ),
              child: _frame != null
                  ? Image.memory(_frame!, fit: BoxFit.contain, gaplessPlayback: true)
                  : Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(active ? Icons.screen_share_rounded : Icons.screen_share_outlined, size: 38, color: const Color(0xFFD5B5F5)),
                      const SizedBox(height: 12),
                      Text(active ? 'SCREEN SESSION ACTIVE' : 'SCREEN SESSION OFF', style: const TextStyle(fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 5),
                      Text(active ? 'Ekran oqimi ishga tushdi' : 'Ekran oqimi boshlanmagan', style: const TextStyle(color: C.muted, fontSize: 9)),
                    ])),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: FilledButton.icon(
                onPressed: _busy ? null : () => _toggleCapture(active),
                icon: Icon(active ? Icons.stop_rounded : Icons.screen_share_rounded),
                label: Text(_busy ? 'Kutilmoqda…' : active ? 'Sessiyani to‘xtatish' : 'Ekranni ulash'),
                style: FilledButton.styleFrom(backgroundColor: active ? const Color(0xFF8B343F) : C.violet, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
              )),
              if (active) ...[
                const SizedBox(width: 8),
                IconButton.filledTonal(onPressed: _refreshFrame, icon: const Icon(Icons.refresh_rounded), tooltip: 'Oxirgi kadrni olish'),
              ],
            ]),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _toggleOverlay,
              icon: Icon(_overlayEnabled ? Icons.visibility_off_rounded : Icons.open_in_new_rounded),
              label: Text(_overlayEnabled ? 'Floating Island’ni o‘chirish' : 'Boshqa ilovalar ustida ko‘rsatish'),
            ),
            if (_message != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_message!, style: const TextStyle(color: C.amber, fontSize: 10))),
            const SizedBox(height: 14),
            _requirement(Icons.verified_user_outlined, 'Android ruxsati', 'Har bir yangi ekran sessiyasi uchun Android tasdiqlash oynasi chiqadi.'),
            _requirement(Icons.notifications_active_outlined, 'Doimiy bildirishnoma', 'Sessiya davomida KYRON foreground service bildirishnomasi ko‘rinadi; unda STOP mavjud.'),
            _requirement(Icons.lock_outline_rounded, 'Kadrlar maxfiyligi', 'Kadrlar faqat qurilma xotirasida vaqtincha ushlanadi va sessiya tugaganda tozalanadi.'),
            const SizedBox(height: 10),
            const Text('Eslatma: bu modul ekranning kadrini qurilmada ko‘rsatadi. AI orqali tushuntirish yoki bosish/yozish avtomatizatsiyasi alohida ruxsatli bosqich sifatida ulanadi.', style: TextStyle(color: C.muted, fontSize: 10, height: 1.5)),
          ],
        ),
      );

  Widget _requirement(IconData icon, String title, String detail) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: C.surface, borderRadius: BorderRadius.circular(13), border: Border.all(color: C.border)),
        child: Row(children: [
          Icon(icon, color: const Color(0xFFD4B0F2), size: 18),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text(detail, style: const TextStyle(color: C.muted, fontSize: 9)),
          ])),
        ]),
      );
}
