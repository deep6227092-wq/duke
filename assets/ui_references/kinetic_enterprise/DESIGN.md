---
name: Kinetic Enterprise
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
  on-surface-variant: '#434655'
  inverse-surface: '#213145'
  inverse-on-surface: '#eaf1ff'
  outline: '#737686'
  outline-variant: '#c3c6d7'
  surface-tint: '#0053db'
  primary: '#004ac6'
  on-primary: '#ffffff'
  primary-container: '#2563eb'
  on-primary-container: '#eeefff'
  inverse-primary: '#b4c5ff'
  secondary: '#006b5f'
  on-secondary: '#ffffff'
  secondary-container: '#6df5e1'
  on-secondary-container: '#006f64'
  tertiary: '#943700'
  on-tertiary: '#ffffff'
  tertiary-container: '#bc4800'
  on-tertiary-container: '#ffede6'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#dbe1ff'
  primary-fixed-dim: '#b4c5ff'
  on-primary-fixed: '#00174b'
  on-primary-fixed-variant: '#003ea8'
  secondary-fixed: '#71f8e4'
  secondary-fixed-dim: '#4fdbc8'
  on-secondary-fixed: '#00201c'
  on-secondary-fixed-variant: '#005048'
  tertiary-fixed: '#ffdbcd'
  tertiary-fixed-dim: '#ffb596'
  on-tertiary-fixed: '#360f00'
  on-tertiary-fixed-variant: '#7d2d00'
  background: '#f8f9ff'
  on-background: '#0b1c30'
  surface-variant: '#d3e4fe'
typography:
  display-lg:
    fontFamily: Inter
    fontSize: 57px
    fontWeight: '700'
    lineHeight: 64px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
    letterSpacing: '0'
  headline-lg-mobile:
    fontFamily: Inter
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 36px
  title-lg:
    fontFamily: Inter
    fontSize: 22px
    fontWeight: '500'
    lineHeight: 28px
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-md:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.5px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  unit: 4px
  xs: 4px
  sm: 8px
  md: 16px
  lg: 24px
  xl: 32px
  gutter: 24px
  margin-mobile: 16px
  margin-desktop: 40px
---

## Brand & Style

The design system is engineered for high-stakes enterprise environments, prioritizing security, operational clarity, and industrial-grade reliability. The brand personality is "The Silent Orchestrator"—calm, precise, and authoritative. It targets operations managers and technical leads who require instant cognitive processing of complex workforce data.

The visual style blends **Modern Corporate** reliability with **Glassmorphism** accents. It leverages Material 3's logic for interaction and state but elevates the aesthetic through sophisticated transparency, subtle blurs, and high-contrast typography. The emotional response is one of controlled power: the user should feel like they are operating a high-end, responsive instrument rather than a legacy administrative tool.

## Colors

The palette is anchored by a corporate Blue for authority and a Teal secondary for modern flair. The system uses a strict semantic mapping to ensure safety-critical information (Success, Danger, Warning) is never misinterpreted.

In **Light Mode**, the background uses a subtle blue tint (#F8FAFC) to reduce eye strain compared to pure white. In **Dark Mode**, the Navy Dark (#0F172A) provides deep contrast for luminous data points. Surface colors in both modes should utilize varying opacities of the primary color for "tinted surfaces," ensuring the UI feels cohesive and premium rather than using flat grays.

## Typography

This design system utilizes **Inter** for its exceptional legibility in data-heavy enterprise dashboards. The type scale is designed to create a clear hierarchy between high-level metrics and granular worker details.

- **Display & Headlines:** Use semi-bold or bold weights with slight negative letter-spacing to create a "locked-in," professional look.
- **Body Text:** Uses a standard 16px/14px scale to ensure readability during long operational shifts.
- **Labels:** Uppercase and semi-bold for utility elements like status tags and table headers.
- **Accessibility:** All color/type combinations must maintain a minimum 4.5:1 contrast ratio. On mobile, headlines scale down to prevent awkward wrapping in dense layouts.

## Layout & Spacing

The layout follows a **Fluid Grid** model based on a 4px baseline shift. For desktop, a 12-column grid is used with generous 24px gutters to allow for "breathable" data density.

- **Desktop (1440px+):** 40px outer margins, 12 columns.
- **Tablet (768px - 1439px):** 24px outer margins, 8 columns.
- **Mobile (Up to 767px):** 16px outer margins, 4 columns.

The spacing rhythm prioritizes grouping: elements within a component use `sm` (8px), while distinct components use `lg` (24px) or `xl` (32px) to signify a change in context. Content should reflow logically, with sidebars collapsing into bottom navigation on mobile devices.

## Elevation & Depth

The design system uses a sophisticated **Glassmorphic Tonal Layering** approach. Rather than traditional heavy drop shadows, it uses:

1.  **Backdrop Blurs:** Overlays and dropdowns use a 12px-20px Gaussian blur with a semi-transparent surface (15% opacity of white or primary blue).
2.  **Inner Glows:** To simulate a premium glass edge, cards should have a subtle 1px white or light-blue border with 10-20% opacity.
3.  **Soft Ambient Shadows:** For high-elevation elements like modals, use a "diffused" shadow with a large spread and very low opacity (e.g., `0px 20px 50px rgba(0, 0, 0, 0.1)`), tinted slightly by the primary color in dark mode.
4.  **Z-Index Logic:** Lower levels (0-1) are flat against the background; interactive cards (2) use a slight elevation; floating actions and modals (3-4) use the most intense blur and shadow effects.

## Shapes

The shape language is defined by a consistent **22px corner radius** for all primary cards, buttons, and containers. This "super-ellipse" feel provides a modern, approachable aesthetic that contrasts with the traditional rigidity of enterprise software.

- **Small Components:** Checkboxes and small tags use a smaller 4px-8px radius to maintain structural integrity.
- **Main Cards/Modals:** 22px (Fixed).
- **Buttons:** Fully rounded (Pill-shaped) or 12px depending on the hierarchy.
- **Active States:** When an item is selected, consider a slight "squishy" scale animation (98%) to reinforce the tactile nature of the UI.

## Components

### Buttons
- **Primary:** Solid Primary Blue (#2563EB) with white text. 22px radius or pill-shaped.
- **Secondary:** Transparent with a 1px border of Teal (#14B8A6).
- **Glass Action:** Semi-transparent white/navy with a heavy backdrop blur for use over images or maps.

### Cards (The Core Unit)
Cards are the primary container for data. They must feature:
- Background: Surface-level transparency (80-90%).
- Border: 1px subtle stroke.
- Radius: 22px.
- Padding: 24px (Standard) or 16px (Dense).

### Lists & Tables
- **Data Tables:** Use a 48px row height for standard density and 64px for high-importance lists.
- **Zebra Striping:** Avoid lines; use alternating subtle tonal shifts in the background color.

### Input Fields
- Underlined or outlined Material 3 style. Focus states must use a 2px Primary Blue border with a soft outer glow.

### Motion
- **Hero Transitions:** When moving from a list to a detail view, use shared element transitions where the card expands to fill the screen.
- **Feedback:** Use "spring" physics for button presses to create a responsive, high-end feel.