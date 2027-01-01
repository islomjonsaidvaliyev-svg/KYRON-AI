# KYRON AI — Motion System

## Principles
- Motion explains state changes; it is not decoration.
- Use one shared timing and curve vocabulary.
- Keep touch feedback short and restrained.
- Respect Android's system reduced-animation preference.
- Keep continuously animated regions isolated from surrounding layout.

## Shared motion tokens
Implemented in `lib/core/motion/kyron_motion.dart`:
- Instant: 100 ms — touch feedback.
- Fast: 180 ms — selected navigation state.
- Standard: 280 ms — page and layout transitions.
- Deliberate: 420 ms — larger emphasis transitions.
- Entrance: 560 ms — staged dashboard content.
- Curves: easeOutCubic, easeInCubic, easeInOutCubic and easeOutBack.

## Implemented interactions
- `MotionPressable`: reusable tactile scale response for navigation, glass controls, quick actions and workspace shortcuts.
- Reduced motion: shared duration helper reads `MediaQueryData.disableAnimations`; orbital animation is muted through `TickerMode`.
- Navigation: shared fade and slight horizontal movement, with a consistent curve.
- Sidebar: animated width and selection state.
- Active menu icon: subtle scale emphasis.
- Quick action cards: stagger-friendly entrance motion and press response.
- Core orb: custom-painted orbital rings, radial glow and particles; wrapped in `RepaintBoundary` to isolate repaint work.

## Performance rules
- Prefer implicit animations for simple property changes.
- Use explicit controllers only where continuous or state-driven motion is needed.
- Avoid rebuilding unrelated sections every animation frame.
- Use lazy lists for long collections.
- Validate smoothness in profile/release builds on the target Android device; debug performance is not representative.
- Do not promise 60 FPS without profiling on real hardware.

## Next motion work
- Give the orb explicit Idle, Listening, Thinking and Responding states driven by real voice/chat state.
- Add a reusable modal and bottom-sheet transition system.
- Add animated streaming cursor and message arrival transitions.
- Add a settings toggle for motion intensity while always respecting system reduced-motion.
- Profile blur, glow and particle effects on low/mid-range Android hardware.
