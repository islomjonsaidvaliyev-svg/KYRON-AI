# KYRON AI — Design System

## Visual direction
Original Obsidian Violet identity: near-black surfaces, restrained violet light, layered glass, subtle borders and sparse magenta accents. Designed mobile-first and expanded into a rail-based workspace on wider displays.

## Tokens
- Background #060508
- Surface #121015 / #1A191D
- Border #302B36
- Primary #9B30FF
- Deep violet #4A0E78
- Accent #D938A8 (rare)
- Text #F7F4FA
- Muted #8A8891
- Warning #FFC46B

## Motion
- Page transitions: fade with small displacement.
- Dashboard cards: restrained fade/scale entrance with tactile press feedback.
- AI Core: isolated custom-painted orbital rings, radial glow, pulsing center and particles; explicit Idle, Listening, Thinking and Responding visual modes.
- Controls: reusable scale feedback, animated active state and practical tap targets.
- Reduced-motion: respect the Android/Flutter system preference for transitions and continuous orbital motion.
- State visuals must only be connected to real voice/task state; never imply a live connection that is not present.

## Responsive layout
- Mobile: drawer navigation and four-item bottom navigation.
- Wide layouts: collapsible section rail and persistent top bar.
- Dashboard cards adapt between two, three and four columns.

## Product integrity
- Never show an unconfigured cloud model as connected.
- Distinguish planned modules from live functionality.
- Consequential external actions require explicit approval.
- Do not collect real API credentials until encrypted storage and provider adapters exist.

## Research consulted
- Flutter animation system: https://docs.flutter.dev/ui/animations
- Flutter implicit animations: https://docs.flutter.dev/ui/animations/implicit-animations
- Flutter staggered animations: https://docs.flutter.dev/ui/animations/staggered-animations
- Flutter rendering performance: https://docs.flutter.dev/perf/rendering-performance
- flutter_animate: https://pub.dev/documentation/flutter_animate/latest/
