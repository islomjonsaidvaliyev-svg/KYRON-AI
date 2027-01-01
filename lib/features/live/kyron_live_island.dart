import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/kyron_colors.dart';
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
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Material(
      color: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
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
                        const Text(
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
  Widget build(BuildContext context) {
    final dot = Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: active ? const Color(0xFF68D6A4) : C.muted,
          shape: BoxShape.circle,
        ),
      );
    return MediaQuery.of(context).disableAnimations
        ? dot
        : dot.animate(
            onPlay: (controller) => controller.repeat(reverse: true),
          ).fade(begin: .45, end: 1, duration: 900.ms);
  }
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
