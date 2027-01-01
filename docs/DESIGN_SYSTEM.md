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
- Dashboard cards: restrained fade/scale entrance.
- AI Core: custom-painted orbital rings, radial glow, pulsing center and orbit particles.
- Controls: visible active state and practical tap targets.
- Later accessibility pass must respect reduced-motion settings.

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
- flutter_animate 4.5.2: https://pub.dev/documentation/flutter_animate/latest/
- Flutter package guidance: https://docs.flutter.dev/packages-and-plugins/using-packages
