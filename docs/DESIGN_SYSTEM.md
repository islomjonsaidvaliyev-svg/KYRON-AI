# KYRON AI — Design System & UI Engineering Notes

## Visual direction
KYRON uses an original Obsidian Violet visual language: near-black surfaces, restrained violet light, low-contrast borders, layered glass, and a sparse magenta accent. The interface is designed for an Android phone first and expands into a rail-based workspace on larger screens.

## Design tokens
- Background: #060508
- Surface: #121015 / #1A191D
- Border: #302B36
- Primary: #9B30FF
- Deep violet: #4A0E78
- Accent (rare): #D938A8
- Text: #F7F4FA
- Muted: #8A8891
- Warning: #FFC46B

## Interaction and motion
- Page changes: short fade + small horizontal/vertical displacement.
- Cards: restrained fade/scale entrance; avoid animating large layout dimensions.
- AI Core: custom-painted orbital rings, radial gradient, pulsing core and orbiting particles.
- Controls: clear active state, accessible tap area, tooltip labels on compact navigation.
- Motion must respect reduced-motion preferences in a later accessibility pass; avoid motion that blocks task completion.

## Responsive behavior
- Narrow screens: drawer navigation and four-item bottom navigation.
- Wide screens: collapsible section rail and persistent top bar.
- Dashboard cards use adaptive columns and scroll naturally.

## Component principles
- Reuse shared tokens and small UI primitives.
- Keep status visible; never represent an unconfigured cloud model as connected.
- Distinguish planned modules from live capabilities.
- Any action with external effects must have a review/approval step.
- Do not collect or persist API credentials until encrypted storage and provider adapters are implemented.

## Library research used
- flutter_animate 4.5.2: effects and animation composition. Official API: https://pub.dev/documentation/flutter_animate/latest/
- Flutter package guidance: https://docs.flutter.dev/packages-and-plugins/using-packages
