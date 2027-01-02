import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../../core/theme/kyron_colors.dart';
import '../../core/network/network_status_service.dart';
import 'live_capture_bridge.dart';

class KyronLiveIsland extends StatefulWidget {
  const KyronLiveIsland({
    super.key,
    required this.onOpenVoice,
    required this.onOpenChat,
    required this.onOpenMonitor,
  });

  final VoidCallback onOpenVoice;
  final VoidCallback onOpenChat;
  final VoidCallback onOpenMonitor;

  @override
  State<KyronLiveIsland> createState() => _KyronLiveIslandState();
}

class _KyronLiveIslandState extends State<KyronLiveIsland>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  bool _expanded = false;
  Timer? _statusTimer;
  Timer? _focusTimer;
  int _focusSeconds = 25 * 60;
  bool _focusRunning = false;

  @override
  void initState() {
    super.initState();
    LiveCaptureBridge.refreshStatus();
    _statusTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      LiveCaptureBridge.refreshStatus();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _pulse.stop();
      _pulse.value = .35;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    _focusTimer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  void _toggleFocusTimer() {
    if (_focusRunning) {
      _focusTimer?.cancel();
      setState(() => _focusRunning = false);
      return;
    }
    if (_focusSeconds <= 0) _focusSeconds = 25 * 60;
    setState(() => _focusRunning = true);
    _focusTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_focusSeconds <= 1) {
        timer.cancel();
        setState(() {
          _focusSeconds = 0;
          _focusRunning = false;
        });
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(content: Text('Fokus sessiyasi yakunlandi. Qisqa tanaffus qiling.')),
        );
      } else {
        setState(() => _focusSeconds--);
      }
    });
  }

  void _resetFocusTimer() {
    _focusTimer?.cancel();
    setState(() {
      _focusSeconds = 25 * 60;
      _focusRunning = false;
    });
  }

  String _formatFocusTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainder = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainder';
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Material(
      color: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        verticalDirection: VerticalDirection.up,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AnimatedSize(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 360),
            curve: Curves.easeOutCubic,
            alignment: Alignment.bottomRight,
            child: _expanded
                ? Container(
                    width: 246,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: const Color(0xF21A171F),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: const Color(0xFF9B30FF).withValues(alpha: .42),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: C.violet.withValues(alpha: .22),
                          blurRadius: 28,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.auto_awesome, color: Color(0xFFD8B5FF), size: 16),
                            SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                'KYRON LIVE',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 10,
                                  letterSpacing: 1.4,
                                ),
                              ),
                            ),
                            ValueListenableBuilder<bool>(
                              valueListenable: LiveCaptureBridge.isActive,
                              builder: (context, active, _) => _LiveStatusDot(active: active),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tezkor boshqaruv',
                          style: TextStyle(color: C.muted, fontSize: 9),
                        ),
                        const SizedBox(height: 10),
                        _IslandAction(
                          icon: Icons.mic_rounded,
                          label: 'Voice Studio',
                          onTap: widget.onOpenVoice,
                        ),
                        _IslandAction(
                          icon: Icons.chat_bubble_outline_rounded,
                          label: 'Yangi chat',
                          onTap: widget.onOpenChat,
                        ),
                        _IslandAction(
                          icon: Icons.screen_search_desktop_rounded,
                          label: 'Live Monitor',
                          onTap: widget.onOpenMonitor,
                        ),
                        const SizedBox(height: 6),
                        ValueListenableBuilder<bool>(
                          valueListenable: LiveCaptureBridge.isActive,
                          builder: (context, active, _) => _IslandAction(
                            icon: active ? Icons.stop_circle_outlined : Icons.screen_share_outlined,
                            label: active ? 'Ekran sessiyasini to‘xtatish' : 'Ekranni ulash',
                            onTap: () async {
                              try {
                                if (active) {
                                  await LiveCaptureBridge.stop();
                                } else {
                                  await LiveCaptureBridge.start();
                                }
                              } catch (_) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Android ekran ruxsati berilmadi yoki sessiya boshlanmadi.')),
                                  );
                                }
                              }
                            },
                          ),
                        ),
                        _IslandAction(
                          icon: Icons.layers_rounded,
                          label: 'Boshqa ilovalarda ko‘rsatish',
                          onTap: () async {
                            var allowed = await LiveCaptureBridge.hasOverlayPermission();
                            if (!allowed) {
                              await LiveCaptureBridge.requestOverlayPermission();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Android sozlamalarida overlay ruxsatini yoqing, so‘ng qayta bosing.')),
                                );
                              }
                              return;
                            }
                            final started = await LiveCaptureBridge.startIslandOverlay();
                            if (!started && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Tashqi Live Island ishga tushmadi.')),
                              );
                            }
                          },
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF100D15),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: C.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.timer_outlined, size: 15, color: Color(0xFFD8B5FF)),
                                  const SizedBox(width: 7),
                                  const Expanded(
                                    child: Text('FOCUS TIMER', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                                  ),
                                  Text(_formatFocusTime(_focusSeconds), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, fontFeatures: [FontFeature.tabularFigures()])),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(5),
                                child: LinearProgressIndicator(
                                  value: _focusSeconds / (25 * 60),
                                  minHeight: 4,
                                  backgroundColor: C.border,
                                  color: C.violet,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(_focusRunning ? 'Diqqat rejimi faol' : '25 daqiqalik fokus sessiyasi', style: const TextStyle(fontSize: 8, color: C.muted)),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    constraints: const BoxConstraints.tightFor(width: 30, height: 30),
                                    tooltip: _focusRunning ? 'Pauza' : 'Boshlash',
                                    onPressed: _toggleFocusTimer,
                                    icon: Icon(_focusRunning ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 17),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    constraints: const BoxConstraints.tightFor(width: 30, height: 30),
                                    tooltip: 'Taymerni qayta boshlash',
                                    onPressed: _resetFocusTimer,
                                    icon: const Icon(Icons.refresh_rounded, size: 15),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 7),
                        ValueListenableBuilder<NetworkSnapshot>(
                          valueListenable: NetworkStatusService.status,
                          builder: (context, network, _) => Row(
                            children: [
                              Icon(
                                network.state == InternetState.online ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                                size: 12,
                                color: network.state == InternetState.online ? const Color(0xFF68D6A4) : C.amber,
                              ),
                              const SizedBox(width: 6),
                              Text('Tarmoq: ${network.label} · ${network.transport.toUpperCase()}', style: const TextStyle(fontSize: 8, color: C.muted)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Ekran ko‘rish faqat siz boshlagan Android Screen Capture sessiyasida ishlaydi.',
                          style: TextStyle(
                            color: C.muted,
                            fontSize: 8,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: AnimatedBuilder(
              animation: _pulse,
              builder: (context, child) {
                final glow = reduceMotion ? .12 : .08 + _pulse.value * .12;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xF20D0B11),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: C.violet.withValues(alpha: .52),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: C.violet.withValues(alpha: glow),
                        blurRadius: 22,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: child,
                );
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.all_inclusive_rounded,
                    color: Color(0xFFD8B5FF),
                    size: 17,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'LIVE',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.3,
                    ),
                  ),
                  const SizedBox(width: 7),
                  AnimatedRotation(
                    turns: _expanded ? .5 : 0,
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 240),
                    child: const Icon(
                      Icons.keyboard_arrow_up_rounded,
                      color: C.muted,
                      size: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveStatusDot extends StatelessWidget {
  const _LiveStatusDot({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) => Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: active ? const Color(0xFF68D6A4) : C.muted,
          shape: BoxShape.circle,
          boxShadow: active
              ? [
                  BoxShadow(
                    color: const Color(0xFF68D6A4).withValues(alpha: .55),
                    blurRadius: 9,
                    spreadRadius: 1,
                  ),
                ]
              : const [],
        ),
      );
}

class _IslandAction extends StatelessWidget {
  const _IslandAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
            child: Row(
              children: [
                Icon(icon, size: 16, color: const Color(0xFFD4B0F2)),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 10,
                  color: C.muted,
                ),
              ],
            ),
          ),
        ),
      );
}
