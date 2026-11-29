---
name: Serene Utility
colors:
  surface: '#f8f9ff'
  surface-dim: '#cbdbf5'
  surface-bright: '#f8f9ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#eff4ff'
  surface-container: '#e5eeff'
  surface-container-high: '#dce9ff'
  surface-container-highest: '#d3e4fe'
  on-surface: '#0b1c30'
  on-surface-variant: '#464554'
  inverse-surface: '#213145'
  inverse-on-surface: '#eaf1ff'
  outline: '#767586'
  outline-variant: '#c7c4d7'
  surface-tint: '#494bd6'
  primary: '#4648d4'
  on-primary: '#ffffff'
  primary-container: '#6063ee'
  on-primary-container: '#fffbff'
  inverse-primary: '#c0c1ff'
  secondary: '#855300'
  on-secondary: '#ffffff'
  secondary-container: '#fea619'
  on-secondary-container: '#684000'
  tertiary: '#006577'
  on-tertiary: '#ffffff'
  tertiary-container: '#008096'
  on-tertiary-container: '#f9fdff'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#e1e0ff'
  primary-fixed-dim: '#c0c1ff'
  on-primary-fixed: '#07006c'
  on-primary-fixed-variant: '#2f2ebe'
  secondary-fixed: '#ffddb8'
  secondary-fixed-dim: '#ffb95f'
  on-secondary-fixed: '#2a1700'
  on-secondary-fixed-variant: '#653e00'
  tertiary-fixed: '#acedff'
  tertiary-fixed-dim: '#4cd7f6'
  on-tertiary-fixed: '#001f26'
  on-tertiary-fixed-variant: '#004e5c'
  background: '#f8f9ff'
  on-background: '#0b1c30'
  surface-variant: '#d3e4fe'
typography:
  display:
    fontFamily: Plus Jakarta Sans
    fontSize: 34px
    fontWeight: '700'
    lineHeight: 41px
    letterSpacing: -0.02em
  display-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 30px
    fontWeight: '700'
    lineHeight: 36px
    letterSpacing: -0.015em
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 34px
    letterSpacing: -0.015em
  headline-lg-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 30px
    letterSpacing: -0.012em
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 25px
    letterSpacing: -0.01em
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 17px
    fontWeight: '600'
    lineHeight: 22px
    letterSpacing: -0.008em
  body-lg:
    fontFamily: Inter
    fontSize: 17px
    fontWeight: '400'
    lineHeight: 24px
    letterSpacing: -0.005em
  body-md:
    fontFamily: Inter
    fontSize: 15px
    fontWeight: '400'
    lineHeight: 20px
    letterSpacing: 0em
  body-sm:
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 18px
    letterSpacing: 0.005em
  label-md:
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.01em
  label-sm:
    fontFamily: Inter
    fontSize: 11px
    fontWeight: '600'
    lineHeight: 13px
    letterSpacing: 0.04em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  gutter-sm: 0.75rem
  margin: 1rem
  margin-lg: 1.5rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.25rem
  space-xl: 2rem
---

## Brand & Style

This design system establishes an authentic iOS-native environment rooted in Apple’s Human Interface Guidelines, SwiftUI materials, and restrained minimalism. The aesthetic mirrors the quiet clarity of modern system utilities: focused, calm, frictionless, and respectful of cognitive space.

### Brand Personality & Tone
- **Calm & Unobtrusive:** The interface acts as a silent companion, intervening only with necessary, high-signal micro-interactions.
- **Precision & Intent:** Every layout choice, spacer, and visual container exists solely to clarify tasks and reduce screen fatigue.
- **Gentle Guidance:** Messaging and microcopy are helpful, modest, and human, avoiding gamified urgency or visual clutter.

### Visual Aesthetic
The style combines **Apple Human Interface Guidelines (HIG)** sensibilities with **System Materials Blur / Glassmorphism**. Surfaces leverage translucent background materials (`systemThinMaterial` and `systemUltraThinMaterial`), subtle zinc/slate boundaries, hairline borders, and an ethereal, high-depth hierarchy that lets wallpaper tones softly tint the experience.

## Colors

The palette embraces native Apple zinc and slate foundations, accented by a serene, focused soft indigo and purposeful functional hues.

### Palette Architecture
- **Primary (`#6366F1` - Soft Indigo):** Anchors primary actionable elements, active states, key toggles, and critical confirmations. Evokes focus and composure.
- **Secondary (`#F59E0B` - Warm Amber):** Reserved for contextual reminders, streak or time-sensitive cues, and gentle nudges requiring warmth without panic.
- **Tertiary (`#06B6D4` - Muted Sky):** Applied to auxiliary markers, informational badges, and low-priority progress indicators.
- **Neutral (`#64748B` - Slate/Zinc):** Governs structural hierarchy, inactive states, border hairline tints, and typography contrast scales.

### System Surface Tiers
- **Canvas Base:** Soft neutral tint (`#F8FAFC` in Light Mode, `#090A0F` in Dark Mode).
- **Material Containers:** Neutral zinc blends running at variable opacity tiers (92% for modal sheets, 65% for cards, 40% for subtle recessed backgrounds).
- **Hairline Dividers:** Neutral slate at 12% opacity in light mode and 18% in dark mode, emulating iOS native separator color tokens.

## Typography

Typography takes inspiration from San Francisco (SF Pro), prioritizing legible proportional figures, tight tracking on large headings, and comfortable reading rhythms.

### Hierarchy & Pairing
- **Headings (Plus Jakarta Sans):** Selected for its balanced geometry and refined proportions that echo native iOS large titles while infusing soft, modern precision.
- **Body & Functional Labels (Inter):** Highly neutral and technical with optical adjustments tailored for high density, data tables, list rows, and iOS form headers.

### Rules of Rhythm
- Keep tracking tight (`-0.02em` to `-0.01em`) on titles above 20px to preserve cohesive visual weight.
- Subheaders and section overlines (`label-sm`) must use uppercase transformations with expanded letter spacing (`+0.04em`) to establish visual separation before grouped content blocks.

## Layout & Spacing

The layout philosophy adapts the iOS fluid inset grouping model:
- **Phone Screens (<600px):** Single-column stacked lists or multi-card sequences with `16px` (`margin`) outer edge gutters and full integration with device safe areas.
- **Tablet & Split-View (600px - 1024px):** Dual-column sidebar and detail architecture. Sidebars adhere to a 320px fixed track, while the main canvas adopts a 2-column or 3-column fluid grid with `24px` (`margin-lg`) gutters.
- **Desktop / Large Displays (>1024px):** Max-width centered stage of `1140px` with persistent navigation, matching macOS/iPadOS multi-window layouts.

### Vertical Rhythm
- Grouped card collections apply `space-sm` (`8px`) vertical gaps.
- Standalone cards and semantic sections use `space-lg` (`20px`) for restful visual cadence.
- Component-internal padding adheres strictly to `16px` (`space-md`) vertical and horizontal breathing room.

## Elevation & Depth

Visual depth follows the physical metaphor of Apple's vibrant translucent materials rather than heavy drop shadows.

### Material Tiers
1. **Tier 0 (Base Canvas):** Solid non-interactive backdrop.
2. **Tier 1 (Vibrant Grouping Cards):** Background blur (backdrop-filter: `blur(20px)`), background color at `rgba(255, 255, 255, 0.72)` in light mode and `rgba(30, 41, 59, 0.65)` in dark mode, coupled with a 0.5px solid boundary (`rgba(255, 255, 255, 0.6)` light / `rgba(255, 255, 255, 0.08)` dark).
3. **Tier 2 (Floating Overlays, Modals, Action Sheets):** `blur(32px)`, `rgba(255, 255, 255, 0.88)` light, paired with an ambient tinted shadow: `0 8px 32px rgba(15, 23, 42, 0.06)`.
4. **Tier 3 (Floating Action & Toast Indicators):** Crisp 1px translucent border, subtle shadow `0 12px 36px rgba(99, 102, 241, 0.12)`, dynamic spring scaling on press.

Avoid deep drop shadows or opaque borders. All definition arises from material contrast, hairlines, and ambient environmental lighting.

## Shapes

The design adopts continuous corner smoothing (iOS squircle geometry).

- **Standard Cards & Modals:** Built using `rounded-xl` (`1.5rem` / `24px`) to preserve the signature Apple card profile.
- **Action Buttons & Inputs:** Form elements leverage `rounded-lg` (`1rem` / `16px`) or full pill-rounding depending on role.
- **Badges, Tags, & Segmented Pickers:** Use full circular/capsule geometry (`rounded-full`) to differentiate metadata from primary surfaces.
- **Continuous Curvature:** Ensure high-order bezier continuity across all container surfaces to avoid rigid geometric box corners.

## Components

### Buttons
- **Primary:** Filled with Soft Indigo (`#6366F1`), white text, 48px standard height, `rounded-lg` (16px), subtle scale-down spring on press (`transform: scale(0.97)`).
- **Secondary / Ghost:** Translucent background (`rgba(99, 102, 241, 0.08)`), Soft Indigo text, no visible border, flat resting elevation.
- **Pill Utility:** Small contextual button, 32px height, full pill radius, `Inter` Medium 13px.

### Cards & Inset Groups
- Styled according to SwiftUI Inset Grouped layout. 
- Minimum padding: `16px`. Corner radius: `22px` to `24px`.
- Surrounded by an ultra-fine 0.5px outline with light inner stroke highlight (`rgba(255, 255, 255, 0.4)` top-edge).

### Switches & Toggles
- Authentic Apple switch proportions: 51px width by 31px height.
- Off state: Slate zinc track (`rgba(100, 116, 139, 0.2)`).
- On state: Smooth gradient fill matching Primary Soft Indigo (`#6366F1`).
- Thumb: Pure `#FFFFFF` circle, floating with 2px inset and subtle dual-point ambient shadow (`0 2px 4px rgba(0, 0, 0, 0.12)`).

### Text Input Fields
- Height: 44px min touch target.
- Background: Subdued translucent slate fill (`rgba(148, 163, 184, 0.1)`), zero heavy borders.
- Active Focus State: A 1px glowing ring tinted with Soft Indigo (`rgba(99, 102, 241, 0.35)`).

### List Rows & Dividers
- Lists employ horizontal separators indented by 16px from the leading edge to preserve alignment with text labels.
- Leading icon containers feature a 30px x 30px squircle base with gentle pastel tints matching the respective SF Symbol category.

### Segmented Controls
- Encased in a soft zinc rail (`rgba(148, 163, 184, 0.16)`) with 8px radius.
- Active tab features an elevated white or dark slate pill surface with `0 2px 6px rgba(0, 0, 0, 0.08)` shadow and spring transition.

### Iconography
- Icons adhere strictly to SF Symbols proportions: 20px optical size, 2px stroke, smooth terminal ends, dynamic tinting through semantic foreground colors.