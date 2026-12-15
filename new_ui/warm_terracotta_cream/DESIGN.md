---
name: Warm Terracotta & Cream
colors:
  surface: '#fff8f0'
  surface-dim: '#dfd9d0'
  surface-bright: '#fff8f0'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f9f3ea'
  surface-container: '#f4ede4'
  surface-container-high: '#eee7de'
  surface-container-highest: '#e8e2d9'
  on-surface: '#1e1b16'
  on-surface-variant: '#54433f'
  inverse-surface: '#33302a'
  inverse-on-surface: '#f7f0e7'
  outline: '#86736e'
  outline-variant: '#d9c1bb'
  surface-tint: '#904b37'
  primary: '#743523'
  on-primary: '#ffffff'
  primary-container: '#914c38'
  on-primary-container: '#ffcfc2'
  inverse-primary: '#ffb5a0'
  secondary: '#70594f'
  on-secondary: '#ffffff'
  secondary-container: '#f8d9cc'
  on-secondary-container: '#755e53'
  tertiary: '#3f4a3e'
  on-tertiary: '#ffffff'
  tertiary-container: '#566255'
  on-tertiary-container: '#d0ddcc'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#ffdbd1'
  primary-fixed-dim: '#ffb5a0'
  on-primary-fixed: '#3a0a01'
  on-primary-fixed-variant: '#733422'
  secondary-fixed: '#fbdccf'
  secondary-fixed-dim: '#dec0b4'
  on-secondary-fixed: '#281810'
  on-secondary-fixed-variant: '#574239'
  tertiary-fixed: '#d9e6d5'
  tertiary-fixed-dim: '#bdcaba'
  on-tertiary-fixed: '#131e14'
  on-tertiary-fixed-variant: '#3e4a3d'
  background: '#fff8f0'
  on-background: '#1e1b16'
  surface-variant: '#e8e2d9'
typography:
  display-lg:
    fontFamily: Be Vietnam Pro
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Be Vietnam Pro
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 32px
    letterSpacing: -0.01em
  headline-md:
    fontFamily: Be Vietnam Pro
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  headline-sm:
    fontFamily: Be Vietnam Pro
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  title-lg:
    fontFamily: Be Vietnam Pro
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 22px
  body-lg:
    fontFamily: Be Vietnam Pro
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Be Vietnam Pro
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  body-sm:
    fontFamily: Be Vietnam Pro
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 18px
  label-lg:
    fontFamily: Be Vietnam Pro
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
  label-md:
    fontFamily: Be Vietnam Pro
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
  label-sm:
    fontFamily: Be Vietnam Pro
    fontSize: 11px
    fontWeight: '500'
    lineHeight: 14px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  margin: 1.25rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

This design system is crafted for an offline-first Vietnamese personal expense tracker, receipt scanner, and special-day reminder mobile application. It evokes warmth, comfort, and daily delight—turning routine financial tracking into a calm, approachable ritual rather than a stressful chore.

The visual language blends **airy minimalism** with **soft tactile warmth**:
- **Generous whitespace** on a warm cream canvas keeps dense financial data and Vietnamese diacritics effortless to scan.
- **Soft roundedness** (16px–24px card radii) and subtle warm borders create a friendly, cozy, and approachable feel.
- **Clear hierarchy** ensures primary actions, VND currency totals, and budget statuses stand out immediately without visual clutter.

## Colors

The palette pairs a warm cream canvas with pure white elevated surfaces, terracotta accents, and soft pastel highlights:

- **Background & Surfaces:** Cream `#FFF8EF` serves as the primary app canvas, while pure white `#FFFFFF` is reserved for cards, input fields, and modal sheets.
- **Brand & Accents:** Terracotta brown `#914C38` anchors primary CTAs (paired with `#FFFFFF` text). Peach pink `#F8D9CC` and soft sage green `#DCE9D8` highlight secondary containers, category badges, and special-day reminders.
- **Typography:** Primary dark espresso `#352921` for headings, currency amounts, and body copy; secondary warm brown `#6E5D53` for timestamps, helper text, and muted labels.
- **Status Colors (Progress Bars & Alerts):**
  - Healthy: `#4A7C59`
  - Warning: `#D97706`
  - Alert: `#C53030`

## Typography

**Be Vietnam Pro** is used across all levels for its crisp geometric warmth and complete support for Vietnamese diacritics.

- **Currency Formatting:** All VND amounts (e.g., `120.000 ₫`) must use `font-variant-numeric: tabular-nums` so numbers align cleanly in expense lists, budgets, and receipt breakdowns.
- **Mobile Scale:** Designed for a 390×844pt viewport, display and headline sizes stay within 18px–32px to preserve generous breathing room around stacked Vietnamese accents.

## Layout & Spacing

The layout uses a **4-column fluid grid** tailored for a 390×844pt mobile viewport, with `20px` (`1.25rem`) outer horizontal margins and `16px` (`1rem`) gutters between columns.

- **Airy Rhythm:** Cards and major sections are separated by `16px` (`space-md`) to `24px` (`space-lg`) vertical gaps, keeping the cream canvas visible between white surfaces.
- **Touch Targets:** Every interactive element—buttons, icon triggers, list rows, and chips—must maintain a minimum `44×44pt` hit area.
- **Adaptation:** On wider viewports (tablet/desktop), content remains centered in a comfortable max-width container (`480px`–`600px`) or expands into a 2-column card grid while preserving `24px` outer margins.

## Elevation & Depth

Depth is conveyed through **tonal layering** and **low-contrast warm outlines** rather than heavy drop shadows:

- **Tonal Separation:** Pure white `#FFFFFF` cards sit directly on the `#FFF8EF` cream canvas, creating immediate, calm visual separation.
- **Subtle Warm Borders:** Cards, inputs, and secondary containers use a `1px` solid warm border (`rgba(110, 93, 83, 0.14)`) to define edges crisply without harshness.
- **Ambient Shadows:** Reserved only for floating action buttons or bottom sheets, using a soft, warm-tinted shadow (`0 8px 24px rgba(53, 41, 33, 0.08)`).

## Shapes

The design system uses a **Rounded** shape language (`roundedness: 2`) to reinforce its friendly, cozy personality:

- **Cards & Sheets:** `16px` (`rounded-lg`) to `24px` (`rounded-xl`) corners.
- **Buttons & Inputs:** `12px`–`16px` corners for primary CTAs and text fields.
- **Chips & Badges:** Pill-shaped (`9999px`) for category tags, filter chips, and status indicators.

## Components

- **Unified Header:** Fixed top bar on `#FFF8EF` with a round Corgi face icon + `"Sổ Cún"` title on the left, and `"Mục tiêu"` + `"Trang chủ"` pill/text buttons on the right. No user profile icon is shown.
- **Buttons:**
  - *Primary CTA:* `#914C38` terracotta fill, `#FFFFFF` text, `44pt` minimum height, `16px` radius.
  - *Secondary / Ghost:* `#F8D9CC` peach pink or `#DCE9D8` sage green fill with `#352921` text, or transparent with a `1px` warm border.
- **Cards:** `#FFFFFF` background, `16px`–`24px` border radius, `1px` subtle warm border, `16px`–`20px` internal padding. Used for budget summaries, receipt scan previews, and special-day countdowns.
- **Progress Bars:** `8px`–`10px` height, fully rounded track in `#FFF8EF` or `#F8D9CC` (30% opacity), filled with `#4A7C59` (healthy), `#D97706` (warning), or `#C53030` (alert).
- **Expense List Rows:** Minimum `44pt` height, category icon in a soft `#F8D9CC` or `#DCE9D8` circle on the left, title/note in `#352921` and timestamp in `#6E5D53`, and right-aligned VND amount using `tabular-nums`.
- **Chips:** Pill-shaped (`9999px`), `32px`–`36px` visual height (with `44pt` tap target), using `#F8D9CC` or `#DCE9D8` for active states.
- **Input Fields:** `#FFFFFF` fill, `1px` warm border, `14px`–`16px` radius, `48pt` height, `#352921` input text, and `#6E5D53` placeholder.
- **Checkboxes & Radio Buttons:** `22px`–`24px` visual control inside a `44×44pt` touch target, using `#914C38` when selected.