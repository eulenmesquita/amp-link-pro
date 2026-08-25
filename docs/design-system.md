# Amp Link Pro visual design system

## Scope and provenance

This is the persistent visual specification for the Stitch project **Amp Link Pro** (`projects/17786930382972702004`), whose design system is named **Sonic Luxe**. It was extracted on 2026-08-25 from:

- the current project-level Stitch `designTheme` and its embedded `designMd`;
- the current generated screens: Controller Selection, Amplifier Connection, Footswitch Config, and M-Vave Chocolate Config;
- the Stitch-generated “Rig Link Design Export” and “Sonic Luxe Flutter Component Library” artifacts.

This file documents Stitch; it does not describe the repository's current Flutter implementation.

Evidence labels used below:

- **Explicit** — declared directly by the current project theme or its `designMd`.
- **Observed** — a literal value or utility present in current Stitch-generated screen markup.
- **Inferred** — interpretation needed because Stitch did not explicitly name or define a token. Inferences are never normative.
- **Not specified** — Stitch supplied no value. Do not create a token from the omission.

When Stitch artifacts disagree, use this precedence for visual implementation:

1. Current screen markup for reproducing an existing screen.
2. Current project `designTheme` / `designMd` for shared tokens and new screens.
3. Generated export/component-library prose only as supporting guidance.

## Design direction

**Explicit.** Sonic Luxe is a dark, premium, tactile interface inspired by boutique guitar amplifiers and professional studio hardware. The foundation is deep charcoal, with metallic gold used sparingly for actions, selection, active hardware, and brand emphasis. Hierarchy should come primarily from tonal surface layering. Hardware-like controls may use restrained highlights, inset depth, metallic gradients, and glow.

The intended personality is professional, sophisticated, focused, and tactile. High-quality gear imagery is a focal point. Labels often use uppercase tracking to resemble etched hardware legends.

## Color system

### Important gold distinction

The current Stitch theme contains two related but different golds. They are not interchangeable:

- `primary` is `#F2CA50`; current screens use this lighter gold for many text, icon, border, ring, and active-state utilities.
- `primary-container`, `brushed-gold`, the theme's `customColor`, and `overridePrimaryColor` are `#D4AF37`; this is the named brand “Brushed Gold” and commonly the lower/darker stop in gold gradients.

The generated Flutter Component Library instead assigns its `primary` constant to `#D4AF37`. That artifact conflicts with the current project theme and current screens; see [Known Stitch conflicts](#known-stitch-conflicts).

### Core and surface colors

All values in this table are **Explicit** Stitch theme tokens.

| Token | Exact value | Semantic meaning and observed use |
|---|---:|---|
| `deep-charcoal` | `#121212` | Named matte-black/deep-charcoal brand foundation. Used as the actual page/body canvas and top app bar in current screens. |
| `background` | `#131313` | General dark background token. |
| `on-background` | `#E5E2E1` | Foreground content intended for `background`. |
| `surface` | `#131313` | Base Material-style surface. |
| `surface-dim` | `#131313` | Dim surface tier; also the dark stop in physical-control gradients. |
| `surface-bright` | `#393939` | Brightest broad surface tier; used as the light stop in physical-control gradients. |
| `surface-container-lowest` | `#0E0E0E` | Deepest container tier; used behind nearby-amplifier thumbnails. |
| `surface-container-low` | `#1C1B1B` | Low-elevation/secondary container tier; used by the help panel and footswitch rims. |
| `surface-container` | `#201F1F` | Standard control/container tier; used by secondary buttons, unselected chips, and footswitch bodies. |
| `surface-container-high` | `#2A2A2A` | Higher interactive tier; used by device icon wells and nearby-amplifier rows. |
| `surface-container-highest` | `#353534` | Highest container tier; used by pedalboard wells and form fields. |
| `surface-variant` | `#353534` | Alternate surface; used for unavailable status dots and the scanning bar. Same value as `surface-container-highest`. |
| `surface-elevated` | `#1E1E1E` | Named elevated/card surface. Used by hero and configuration panels. |
| `on-surface` | `#E5E2E1` | Primary foreground on dark surfaces. Stitch explicitly avoids pure white for routine body text. |
| `on-surface-variant` | `#D0C5AF` | Muted/secondary foreground for descriptions, inactive icons, labels, and secondary statuses. |
| `surface-tint` | `#E9C349` | Gold surface-tint role. No direct use was observed in the inspected screens. |
| `inverse-surface` | `#E5E2E1` | Inverse light surface. No direct use was observed. |
| `inverse-on-surface` | `#313030` | Foreground on `inverse-surface`. No direct use was observed. |
| `clean-white` | `#F5F5F5` | Named high-emphasis brand white for typography. Current screen text normally uses `on-surface` instead. |

### Accent and foreground colors

All values in this table are **Explicit** Stitch theme tokens. “No observed use” means the token exists but the inspected screens do not demonstrate a component mapping for it.

| Token | Exact value | Semantic meaning and observed use |
|---|---:|---|
| `primary` | `#F2CA50` | Main interactive/active accent in current screens: highlighted text, icons, rings, selection borders, and upper gold gradient stop. |
| `on-primary` | `#3C2F00` | Foreground intended on `primary`; used by gold CTA text in current screen markup. |
| `primary-container` | `#D4AF37` | Stronger/darker brand-gold container color; also the named Brushed Gold value. |
| `on-primary-container` | `#554300` | Foreground intended on `primary-container`. No direct use was observed. |
| `inverse-primary` | `#735C00` | Inverse/dark gold accent; used as the lower stop of some current CTA gradients. |
| `primary-fixed` | `#FFE088` | Theme-stable light primary accent. No direct use was observed. |
| `primary-fixed-dim` | `#E9C349` | Dimmed theme-stable primary accent. No direct use was observed. |
| `on-primary-fixed` | `#241A00` | Foreground on `primary-fixed`. No direct use was observed. |
| `on-primary-fixed-variant` | `#574500` | Lower-emphasis foreground on fixed primary colors. No direct use was observed. |
| `brushed-gold` | `#D4AF37` | Named metallic brand accent. Explicitly reserved for active states, interactive knobs/hardware, brand highlights, and gold CTA gradients. |
| `secondary` | `#C8C6C5` | Secondary accent role. No direct use was observed. |
| `on-secondary` | `#313030` | Foreground intended on `secondary`. No direct use was observed. |
| `secondary-container` | `#474746` | Secondary container role. No direct use was observed. |
| `on-secondary-container` | `#B7B5B4` | Foreground on `secondary-container`. No direct use was observed. |
| `secondary-fixed` | `#E5E2E1` | Theme-stable secondary accent. No direct use was observed. |
| `secondary-fixed-dim` | `#C8C6C5` | Dimmed theme-stable secondary accent. No direct use was observed. |
| `on-secondary-fixed` | `#1C1B1B` | Foreground on `secondary-fixed`. No direct use was observed. |
| `on-secondary-fixed-variant` | `#474746` | Lower-emphasis foreground on fixed secondary colors. No direct use was observed. |
| `tertiary` | `#BFCDFF` | Tertiary accent role. No direct use was observed. |
| `on-tertiary` | `#082B72` | Foreground intended on `tertiary`. No direct use was observed. |
| `tertiary-container` | `#97B0FF` | Tertiary container role. No direct use was observed. |
| `on-tertiary-container` | `#254188` | Foreground on `tertiary-container`. No direct use was observed. |
| `tertiary-fixed` | `#DBE1FF` | Theme-stable tertiary accent. No direct use was observed. |
| `tertiary-fixed-dim` | `#B4C5FF` | Dimmed theme-stable tertiary accent. No direct use was observed. |
| `on-tertiary-fixed` | `#00174B` | Foreground on `tertiary-fixed`. No direct use was observed. |
| `on-tertiary-fixed-variant` | `#27438A` | Lower-emphasis foreground on fixed tertiary colors. No direct use was observed. |

### Borders and feedback colors

All named values are **Explicit** Stitch theme tokens.

| Token | Exact value | Semantic meaning and observed use |
|---|---:|---|
| `outline` | `#99907C` | Higher-emphasis outline role. No direct use was observed in current screen components. |
| `outline-variant` | `#4D4635` | Subtle control outline; used by form fields, chips, and secondary buttons. |
| `error` | `#FFB4AB` | Error feedback foreground/accent. |
| `on-error` | `#690005` | Foreground intended on `error`. |
| `error-container` | `#93000A` | Error container fill. |
| `on-error-container` | `#FFDAD6` | Foreground intended on `error-container`. |
| `signal-red` | `#E02020` | Explicitly reserved by the design narrative for recording states or error feedback. Current configuration screens nevertheless use it for a pulsing “Connected” dot; this contradiction must not be silently reinterpreted. |

### Screen-only color literals

These values are **Observed** in generated screens but are not declared project-level color tokens. Keep them component-local unless Stitch later promotes them to tokens.

| Exact value | Observed meaning/use |
|---:|---|
| `#151515` | Dark end of the device-card background gradient. |
| `#C49A2A` | Dark end of the pressed primary-button gradient. |
| `#10B981` | **Inferred** fill for Tailwind `emerald-500`, used for “Available to connect” status dots. Stitch does not pin the Tailwind default palette, but the adjacent literal glow uses the same RGB as `rgba(16, 185, 129, 0.5)`. |
| `#000000` | Shadow, recessed edge, and CTA foreground in generated supporting code; normally used with alpha. |
| `#FFFFFF` | Edge highlights and translucent state fills; normally used with alpha. The generated Flutter artifact also uses it as a solid `onSurface`, but that conflicts with the current theme. |

## Backgrounds and surfaces

### Tonal hierarchy

**Explicit.** Prefer tonal layering over ordinary drop-shadow elevation:

1. App canvas: `deep-charcoal` (`#121212`) in current screens.
2. Formal base surface/background: `#131313`.
3. Elevated cards/panels: `surface-elevated` (`#1E1E1E`).
4. Nested controls and regions: the `surface-container-*` ladder from `#0E0E0E` through `#353534`.
5. Active/interactive emphasis: gold borders, highlights, and glows.

### Exact observed fills and gradients

- Device card: `linear-gradient(145deg, #1E1E1E 0%, #151515 100%)`.
- Primary Connect button: `linear-gradient(180deg, #F2CA50 0%, #D4AF37 100%)`.
- Pressed Connect button: `linear-gradient(180deg, #D4AF37 0%, #C49A2A 100%)`.
- Connect Now and Save Mapping buttons: vertical gradient from `#D4AF37` to `#735C00`.
- Footswitch inner disc: vertical gradient from `#393939` to `#131313`.
- Device-icon sheen: top-left white at 5% to transparent.
- Configuration-panel sheen: top-left white at 5% to transparent, with the whole overlay at 50% opacity.
- Amplifier hero-image scrim: bottom-to-top gradient from `#121212` to transparent, with the overlay at 60% opacity.
- Bottom navigation in Controller Selection: `rgba(30, 30, 30, 0.7)` plus 20px backdrop blur.
- Other current bottom-navigation instances: `surface` at 90% opacity and a `backdrop-blur-xl` utility. Stitch did not emit the numeric blur behind that utility; the project-level design instruction specifies 20px for glass overlays.

## Typography

### Font families

**Explicit.** Fonts loaded by current screens:

- Headlines and titles: **Montserrat**, weights 500, 600, and 700.
- Body copy and labels: **Inter**, weights 400, 500, and 600.
- Icons: **Material Symbols Outlined**, variable weight 100–700 and fill 0–1. Selected navigation icons use `FILL: 1`; inactive icons remain outlined.

The Stitch project metadata also exposes Montserrat as the headline font and Inter as both body and label fonts. A supporting export says “Montserrat throughout,” but the current theme and screen markup use Inter for body and labels.

### Declared type scale

All entries are **Explicit** project-level tokens.

| Token | Family | Size | Weight | Line height | Letter spacing |
|---|---|---:|---:|---:|---:|
| `headline-xl` | Montserrat | 40px | 700 | 48px | `-0.02em` |
| `headline-lg` | Montserrat | 32px | 600 | 40px | Not specified |
| `headline-lg-mobile` | Montserrat | 24px | 600 | 32px | Not specified |
| `title-md` | Montserrat | 20px | 500 | 28px | Not specified |
| `body-lg` | Inter | 18px | 400 | 28px | Not specified |
| `body-md` | Inter | 16px | 400 | 24px | Not specified |
| `label-md` | Inter | 14px | 600 | 20px | `0.05em` |
| `label-sm` | Inter | 12px | 500 | 16px | Not specified |

### Typography usage and overrides

- Screen titles use `headline-lg-mobile` at mobile size and `headline-lg` at medium-and-up widths.
- Card titles use `title-md`.
- Paragraphs use `body-md`; prominent body copy may use `body-lg`.
- Controls use `label-md`; compact statuses/navigation labels use `label-sm`.
- Uppercase hardware-style labels use increased tracking. Current markup explicitly uses `tracking-wider` and `tracking-widest`; their numerical Tailwind-default interpretations (`0.05em` and `0.1em`) are **Inferred**, because Stitch does not pin a Tailwind version. The declared `label-md` tracking of `0.05em` remains **Explicit**.
- Some elements add `font-bold` (700) on top of a token, including selected navigation, the “Rig Link” app-bar title, and the selected learning switch label.
- One help paragraph adds Tailwind `text-sm` to `body-md`. The common Tailwind-default interpretation of `text-sm` as 14px is **Inferred**, because Stitch does not emit the utility's numeric definition. Treat it as an observed local utility, not a new type token.
- Some app-bar headings include conflicting size utilities (`headline-lg-mobile` and `title-md`) on the same element. Stitch does not supply a resolved computed style; do not create a token from that conflict.

## Spacing and layout

### Declared spacing tokens

All values are **Explicit**.

| Token | Exact value | Intended role |
|---|---:|---|
| `unit` | 8px | Base spacing rhythm. |
| `gutter` | 16px | Standard inter-card/grid gutter. |
| `margin-mobile` | 20px | Mobile page side margin. |
| `margin-desktop` | 40px | Tablet/desktop page side margin. |
| `container-max` | 1200px | Maximum content width. |

Stitch metadata also exposes `spacingScale: 2`, but does not define how that number maps to pixels. Do not use it as a standalone pixel multiplier; the named values above are authoritative.

### Grid and responsive behavior

- **Explicit:** mobile uses a single column with 20px side margins.
- **Explicit:** tablet/desktop uses a 12-column conceptual grid with 16px gutters and 40px side margins.
- **Observed:** Controller Selection becomes a two-column card grid at the `md` breakpoint.
- **Observed:** Amplifier Connection changes its hero card from stacked to horizontal at `md`.
- **Observed:** configuration screens use a three-column grid at `lg`, with the hardware visualizer spanning two columns and the assignment panel one.
- Main content is centered and capped at 1200px.

### Observed component spacing

The utilities themselves are **Observed**. Pixel conversions of ordinary Tailwind steps such as `p-5`, `gap-6`, or `h-16` are **Inferred from Tailwind defaults**, because the Stitch HTML loads an unversioned Tailwind CDN and does not emit those values. Custom Stitch spacing tokens and bracket literals remain **Explicit**.

| Value | Evidence | Current uses |
|---:|---|---|
| 4px | Inferred from Tailwind step | Tight status-dot/text gap. |
| 6px | Inferred from Tailwind step | Chip vertical padding. |
| 8px | Explicit base `unit`; also inferred from utilities | Icon-button/nav padding, compact gaps, label separation. |
| 12px | Inferred from Tailwind step | Scan-row gap, nearby-list gap, button vertical padding, chip horizontal padding. |
| 16px | Explicit `gutter`; also inferred from utilities | Standard gaps, device/icon gap, nav horizontal padding, card-grid gutter. |
| 20px | Explicit `margin-mobile`; card padding inferred from `p-5` | Device-card padding and mobile page margin. |
| 24px | Inferred from Tailwind step | Elevated-panel padding, larger gaps, mobile bottom-nav bottom padding. |
| 32px | Inferred from Tailwind step | Configuration visualizer padding, section separation, CTA horizontal padding. |
| 40px | Explicit `margin-desktop` | Desktop page margin. |
| 48px | Inferred from screen utilities; explicit in generated Flutter example | Help-section top separation and the generated component-library CTA minimum height. |
| 64px | Inferred from Tailwind `h-16` / `w-16` | App-bar height, device icon well, and current visual footswitch diameter. |
| 96px | Inferred from Tailwind `pt-24` / `pb-24` | Main top padding and mobile main bottom padding. |
| 120px | Explicit bracket literal `h-[120px]` | Multi-row function select height. |

**Explicit:** interactive knobs and sliders should have at least a 44px hit area. A supporting generated Flutter artifact uses a 48px minimum CTA height; that is an artifact-specific component metric, not a declared global token.

## Shape and border radii

### Declared radius scale

The project `designMd` explicitly declares the `rem` values below. The pixel equivalents assume the standard 16px root size and are therefore **Inferred conversions**; current Stitch HTML does not override the root size.

| Token | Exact Stitch value | Inferred px equivalent |
|---|---:|---:|
| `rounded-sm` | `0.25rem` | 4px |
| `rounded-DEFAULT` | `0.5rem` | 8px |
| `rounded-md` | `0.75rem` | 12px |
| `rounded-lg` | `1rem` | 16px |
| `rounded-xl` | `1.5rem` | 24px |
| `rounded-full` | 9999px | 9999px |

The project metadata also reports `ROUND_EIGHT` as the theme roundness.

### Current-screen radius mapping

Current generated screen markup locally overrides Tailwind radius names. The `rem` strings are exact; pixel equivalents are **Inferred** using a 16px root:

| Screen utility | Exact value in screen config | Inferred px equivalent | Observed use |
|---|---:|---:|---|
| `rounded` / `DEFAULT` | `0.25rem` | 4px | Small thumbnail containers. |
| `rounded-lg` | `0.5rem` | 8px | Buttons, form fields, icon wells, nearby rows, pedalboard well. |
| `rounded-xl` | `0.75rem` | 12px | Primary cards, panels, help section, selected nav backgrounds. |
| `rounded-full` | 9999px | 9999px | Pills, status dots, scanning rings, circular hardware controls. |

This conflicts with the project-level radius names above. To reproduce current screens, use the current-screen numeric values (cards 12px, controls 8px). For a new component governed only by the formal design system, use the declared scale. Do not infer unlisted radius aliases.

The prose design instruction calls primary cards/containers 16px and buttons/chips pill-shaped; current screens use 12px cards and a mixture of 8px buttons and full-radius chips. This is another explicit-versus-observed mismatch.

## Borders and dividers

- Formal input border: 1px dark border; focus transitions to Brushed Gold with a subtle 2px outer glow. The 2px glow has no explicit color/alpha/blur beyond “subtle.”
- Current page app bars: 1px white at 10% opacity.
- Current standard cards and elevated panels: 1px white at 5% opacity.
- Help icon and pedalboard well: 1px white at 10% opacity.
- Glass panel: top border 1px white at 5%; bottom border 1px black at 50%.
- Form fields, unselected chips, and secondary buttons: 1px `outline-variant` (`#4D4635`).
- Focused form field: `primary` border plus a 1px `primary` focus ring.
- Selected category chip: 1px `primary` border.
- Device card hover: border changes from white 5% to `rgba(212, 175, 55, 0.3)`.
- Nearby-amplifier row hover: border changes from white 5% to Brushed Gold at 30%.
- Disabled Connect button: 1px white at 10%.
- Physical footswitch outer ring: 4px `surface-container-low`; learning state replaces it with 4px `primary`.
- The design narrative specifies a faint top-edge highlight of 1px white at 10% for active/elevated hardware. The amplifier hero has this exact edge highlight.

There is no single global border token named in the project theme. The generated Flutter artifact defines `Color(0x1AFFFFFF)` (white with alpha byte `0x1A`, about 10.2%) as `border`; this is artifact-specific and close to, but not exactly the same representation as, CSS white at 10%.

## Elevation, shadows, and glows

### Design principle

**Explicit.** Use tonal layering first. Conventional drop shadows should be restrained. Floating navigation and overlays may use glass blur; active hardware may use inner/outer glow.

### Literal screen effects

All entries below are **Observed** literal CSS values.

| Element/state | Exact effect |
|---|---|
| Glass bottom panel | `inset 0 1px 0 rgba(255,255,255,0.05)`, `0 4px 12px rgba(0,0,0,0.5)` |
| Device card/rest | `4px 4px 10px rgba(0,0,0,0.3)`, `inset 1px 1px 0 rgba(255,255,255,0.02)` |
| Device card/hover | `0 8px 24px rgba(0,0,0,0.4)`, `inset 0 1px 0 rgba(255,255,255,0.05)`, `0 0 15px rgba(212,175,55,0.1)` |
| Primary Connect button/rest | `inset 0 1px 0 rgba(255,255,255,0.4)`, `0 2px 4px rgba(0,0,0,0.5)` |
| Primary Connect button/pressed | `inset 0 2px 5px rgba(0,0,0,0.4)` |
| Amplifier hero inner glow | `inset 0 0 10px rgba(212,175,55,0.1)` |
| Bottom navigation upward shadow | `0 -4px 12px rgba(0,0,0,0.5)` |
| Available status dot | `0 0 8px rgba(16,185,129,0.5)` |
| Active footswitch indicator | `0 0 8px rgba(242,202,80,0.6)` |
| Learning footswitch indicator | `0 0 12px rgba(242,202,80,0.8)` |
| Footswitch body | `0 4px 10px rgba(0,0,0,0.5)`, `inset 0 2px 4px rgba(255,255,255,0.1)` |
| Temporary footswitch active glow | `inset 0 2px 4px rgba(255,255,255,0.1)`, `0 0 15px rgba(212,175,55,0.3)` |

The screens also use Tailwind `shadow-sm`, `shadow-md`, `shadow-lg`, and `shadow-inner` presets without emitting their numeric definitions in Stitch output. They are observed effect choices, but their numeric values are **Not specified by Stitch** and are intentionally not converted into tokens here.

### Learning-state pulse

**Observed.** The learning footswitch border animation lasts 1.5 seconds and repeats infinitely:

- 0%: border `rgba(212,175,55,0.4)`; spread ring `0 0 0 0 rgba(212,175,55,0.4)`.
- 70%: border `rgba(212,175,55,1)`; spread ring `0 0 0 10px rgba(212,175,55,0)`.
- 100%: border `rgba(212,175,55,0.4)`; spread ring `0 0 0 0 rgba(212,175,55,0)`.

## Opacity inventory

This table records all meaningful alpha levels explicitly present in current Stitch guidance or inspected screens. These are not a declared global opacity scale.

| Opacity | Exact observed/explicit uses |
|---:|---|
| 100% | Normal content; solid learning border at its 70% keyframe. |
| 90% | Bottom-navigation `surface` fill. |
| 80% | Scanning label (`primary/80`); header-icon hover opacity. |
| 70% | Glass-panel `#1E1E1E` fill; idle nearby-amplifier thumbnail image. |
| 60% | Entire unavailable/out-of-range card; amplifier hero-image scrim. |
| 50% | Glass-panel black bottom edge and shadow; button shadow; several hardware shadows; pulse midpoint; configuration sheen overlay. |
| 40% | Resting learning border; primary-button inset highlight; hover-card shadow; pressed-button inset shadow. |
| 30% | Scanning ping ring; gold hover borders; active footswitch outer glow. |
| 20% | Selected chip/learning badge gold fill; Save Mapping shadow color. |
| 10% | App-bar border, several edges, input-focus glow guidance, gold hover/hero glow, white hardware inset highlight, inactive-nav hover fill. |
| 5% | Standard panel borders, selected-nav background, glass highlights, icon-well sheen. |
| 2% | Device-card inset highlight. |
| 0% | Transparent gradient endpoints and the expanded learning pulse ring. |

## Component specifications and states

In this section, component values written literally in Stitch CSS, custom theme keys, or bracket utilities are **Observed/Explicit**. Pixel conversions from ordinary Tailwind sizing utilities are **Inferred from Tailwind defaults** unless the same number is independently declared by the project theme. They are retained because they describe the current screen proportions, but they are not new design tokens.

### Top app bar

- Height: 64px.
- Fixed at top; z-index 50 in screen markup.
- Background: `deep-charcoal` (`#121212`).
- Bottom border: 1px white at 10%.
- Horizontal padding: 20px mobile, 40px at desktop where declared on the screen.
- Brand/title: Montserrat, normally gold; current screens add bold weight.
- Icon actions: inactive/secondary icon may use `on-surface-variant`; Bluetooth/active icon uses `primary`.
- Hover: 80% opacity.
- Pressed: scale to 95%.
- Transition: 200ms.

### Bottom navigation

- Mobile-only in current screens.
- Glass variant: `rgba(30,30,30,0.7)`, 20px backdrop blur, 1px top white 5%, 1px bottom black 50%, exact glass shadows listed above.
- Surface variant: `surface` at 90%, `backdrop-blur-xl`, 1px top white 5%, upward black shadow.
- Layout padding: 16px horizontal, 8px top, 24px bottom.
- **Selected:** `primary` text/icon, bold, white 5% background, 12px radius, 8px padding, filled Material Symbol (`FILL: 1`).
- **Unselected:** `on-surface-variant`, outline icon, transparent background.
- **Hover:** white 10% background and, in the configuration screen, icon/label becomes `primary`.
- **Pressed:** scale to 90%.
- Motion: 300ms ease-out where specified.

### Device selection card

- Card fill: exact 145° gradient `#1E1E1E` to `#151515`.
- Radius: 12px in current screen markup.
- Border: 1px white 5%.
- Padding: 20px; inter-card gap: 16px; bottom content gap: 24px.
- Icon well: 64×64px, `surface-container-high`, 8px radius, 1px white 5%, optional white-5%-to-transparent sheen.
- Rest/hover shadows: see exact effects table.
- Hover border: Brushed Gold at 30%.
- Hover transition: 300ms with `cubic-bezier(0.25, 0.8, 0.25, 1)`.
- Exported transition note: hover/active card may scale to 98%; the current card itself does not include this transform, while its button does.

Device availability states:

- **Available to connect:** 8px Tailwind `emerald-500` dot; its `#10B981` fill is **Inferred** from the unpinned Tailwind default and corroborated by the literal `0 0 8px rgba(16,185,129,0.5)` glow. Status text is `label-sm` in `on-surface-variant`; the primary Connect CTA is enabled.
- **Out of range / disabled:** entire card opacity 60%; 8px `surface-variant` dot; Connect control uses `surface-container`, 1px white 10% border, `on-surface-variant` text, and not-allowed cursor. There is no hover/pressed CTA treatment specified for this state.
- **Disconnected:** no dedicated state literally labeled “Disconnected” is provided by Stitch. “Available to connect,” “Ready to Connect,” and “Out of range” are the only pre-connection/unavailable visual states. Do not invent a separate disconnected color or token.

### Amplifier hero and nearby rows

- Hero: `surface-elevated`, 12px current-screen radius, 24px padding, 24px gap, 1px white 5% border, 1px top white 10%, inset gold 10% glow.
- Hero image container: 8px radius; square on mobile and aspect-video at desktop; dark scrim detailed above.
- **Ready to Connect:** Bluetooth icon and label use `primary`; no status dot is present.
- Connect Now CTA: `#D4AF37` to `#735C00` vertical gradient, `on-primary` text, 8px radius, 32px horizontal and 12px vertical padding.
- CTA hover: brightness 110%.
- CTA pressed: scale to 95%.
- Nearby row: `surface-container-high`, 8px radius, 16px padding, 1px white 5% border.
- Nearby-row image: 48×48px, 4px radius, `surface-container-lowest`, white 10% border; rest opacity 70%, hover opacity 100%.
- Nearby-row hover: border Brushed Gold at 30%; chevron changes from `on-surface-variant` to `primary`.
- Scanning bar: 64×4px, `surface-variant`, full radius. Pulse is 2 seconds, `cubic-bezier(0.4, 0, 0.6, 1)`, infinite; midpoint opacity 50% and scale 105%.

No screen showing a successfully connected amplifier or an amplifier connection failure is present. Do not infer those appearances.

### Primary and secondary buttons

Primary Connect button:

- Fill: `#F2CA50` to `#D4AF37` vertical gradient.
- Foreground: `#121212`.
- Radius: 8px.
- Vertical padding: 12px; full width in device cards.
- Label: `label-md`, weight 600.
- Rest and pressed shadows: exact values in the effects table.
- Pressed: gradient changes to `#D4AF37` to `#C49A2A`; scale to 98% on device cards.

Other gold CTAs (Connect Now, Save Mapping):

- Fill: `#D4AF37` to `#735C00` vertical gradient.
- Foreground: `on-primary` (`#3C2F00`).
- Radius: 8px.
- Pressed: scale to 95%.
- Save Mapping uses a Tailwind medium shadow colored `primary` at 20%; Stitch does not emit its numeric geometry.

Secondary/Cancel/Learn controls:

- Fill: `surface-container`.
- Foreground: `on-surface`.
- Border: 1px `outline-variant`.
- Radius: 8px.
- Hover: text and/or border becomes `primary`; Cancel fill changes to `surface-container-high`.

The formal design narrative additionally calls for ghost secondary buttons with gold borders. No exact global ghost-button padding, alpha, or hover fill is supplied.

### Form fields

- Fill: `surface-container-highest`.
- Border: 1px `outline-variant`.
- Radius: 8px.
- Horizontal padding: 16px; vertical padding: 12px.
- Text: `body-md` / `on-surface`.
- Label: `label-sm` / `on-surface-variant`, separated by 8px.
- Focus: remove default outline, set border to `primary`, add 1px `primary` ring.
- Dropdown indicator: `on-surface-variant`, 16px from the right.
- Multi-row select: 120px high.
- Scrollbar: 6px wide; track `#131313`; thumb `#353534` with 4px radius; hover thumb `#4D4635`.

No explicit disabled form-field style is provided.

### Category chips

- Pill radius (`9999px`).
- Padding: 12px horizontal, 6px vertical.
- Type: `label-sm`.
- **Unselected:** `surface-container` fill, `on-surface` text, 1px `outline-variant` border.
- **Unselected hover:** border becomes `primary`.
- **Selected:** `primary` at 20% fill, solid `primary` text, solid 1px `primary` border.

### Footswitch hardware control

- Current visual diameter: 64px; perfect circle.
- Body: `surface-container`; 4px `surface-container-low` rim.
- Center disc: 32×32px; `surface-bright` to `surface-dim` vertical gradient.
- Rest shadow: exact footswitch-body shadows listed above.
- Pressed: scale to 95%; rest controls switch to an inset-shadow preset whose numeric geometry is not emitted.
- Rest label: `label-md`, `on-surface-variant`.
- A supporting generated Flutter component uses an 80×80px footswitch and an 8×8px indicator. This does not match current screen markup; 80px is not a project-level size token.

Footswitch states:

- **Inactive/unselected:** dark rim, muted label, no gold indicator/glow.
- **Active indicator:** 8px `primary` dot with gold 60% 8px glow (shown for switch A in M-Vave screen).
- **Learning/selected:** 4px animated `primary` rim, selected label in bold `primary`, “Learning…” pill with `primary` at 20% fill and `primary` at 50% border, and an 8px pulsing `primary` dot with gold 80% 12px glow where the M-Vave screen includes the dot.
- **Temporary press/active flash:** adds the exact `switch-glow` for 200ms, then removes it unless learning remains active.
- **Bypassed:** the formal signal-chain guidance says bypassed items should be desaturated, but no exact filter amount, opacity, or footswitch-specific bypass appearance is supplied.
- **Disabled:** no explicit disabled footswitch appearance is supplied.

### Connected and connection-status treatments

- **Controller connected (configuration screen):** 8px pulsing `signal-red` (`#E02020`) dot plus uppercase `label-sm` text in `on-surface-variant` with wider tracking. This is the literal current-screen treatment even though the formal color semantics reserve Signal Red for recording/error.
- **Available device:** emerald dot and muted status text as detailed above.
- **Ready to connect amplifier:** gold Bluetooth icon and gold label.
- **Scanning controller:** 16×16px ring; solid 2px `primary` inner ring, 2px `primary` at 30% animated ping ring; uppercase `label-sm` in `primary` at 80% with widest tracking.
- **Scanning amplifier:** muted spinning sync icon/label plus the pulsing scanning bar.
- **Out of range:** 60%-opacity card, neutral `surface-variant` dot, disabled button.
- **Disconnected:** no dedicated literal treatment is supplied.
- **Connection error:** semantic error tokens exist, but no inspected screen maps them to a connection-error component.

### Cards, signal chain, knobs, sliders, and inputs from formal guidance

The following are **Explicit design instructions**, but not all are instantiated in current screens:

- Preset cards should include high-resolution gear imagery, a Montserrat title, and a Brushed Gold indicator when active.
- Signal-chain items form a horizontal sequence on larger screens; active items use a soft gold outer shadow and bypassed items are desaturated. Exact glow geometry and desaturation are not specified.
- Sliders should look recessed; thumbs should look metallic.
- Knobs should mimic physical hardware.
- Inputs use a dark fill and 1px border; focus changes the border to Brushed Gold with a subtle 2px outer glow. Exact glow blur/alpha is not specified.
- Genre chips use dark gray fill and white text, turning gold when selected. Current configuration chips provide the more exact selected/unselected treatment above.
- Primary cards/containers are described as 16px radius in prose, despite current screen markup using 12px.

## Motion and interaction timing

These values are **Observed** and help define visual states:

| Interaction | Exact value |
|---|---|
| App-bar/icon transition | 200ms |
| Device-card hover | 300ms, `cubic-bezier(0.25, 0.8, 0.25, 1)` |
| Footswitch transition | 150ms |
| Footswitch temporary active flash | 200ms |
| Bottom-navigation transition | 300ms ease-out |
| Learning border pulse | 1.5s, infinite |
| Amplifier scanning pulse | 2s, `cubic-bezier(0.4, 0, 0.6, 1)`, infinite |
| Standard pressed scale | 95% for header controls, footswitches, and major gold CTAs |
| Device-card CTA pressed scale | 98% |
| Bottom-navigation pressed scale | 90% |

The scanning controller ring uses Stitch/Tailwind `animate-ping`, the connected dot and learning indicator use `animate-pulse`, the scan icon uses `animate-spin`, and the learning badge uses `animate-bounce`. Stitch does not emit the numeric keyframes/durations for these framework presets, so no project tokens are assigned to them.

## Known Stitch conflicts

Do not erase these discrepancies when translating the design:

1. **Gold naming:** formal/current `primary` is `#F2CA50`, while Brushed Gold/custom primary is `#D4AF37`. The generated Flutter artifact calls `#D4AF37` primary.
2. **Canvas surface:** formal `surface` and `background` are `#131313`, while current body/app-bar canvas uses named `deep-charcoal` `#121212`.
3. **Generated Flutter colors:** that artifact substitutes `onSurface #FFFFFF`, `onSurfaceVariant #AAAAAA`, and `surfaceContainer #222222`; current project tokens are respectively `#E5E2E1`, `#D0C5AF`, and `#201F1F`.
4. **Radius names:** formal `rounded-lg` is 16px and `rounded-xl` is 24px, while current screen-local configuration maps `rounded-lg` to 8px and `rounded-xl` to 12px.
5. **Card radius prose:** formal prose says primary cards use 16px; current screens use 12px.
6. **Connected color:** formal semantics reserve Signal Red for recording/error; current controller configuration uses Signal Red for “Connected.”
7. **Typeface summary:** a supporting export says Montserrat throughout; current project typography explicitly uses Inter for body and labels.
8. **Footswitch size:** current screens render 64px controls; the generated Flutter component example renders 80px controls.

For existing-screen fidelity, preserve the observed screen values. For new shared tokens, use the current project theme and keep unresolved conflicts explicit rather than choosing a new value.

## Values Stitch does not specify

The following must remain unset until Stitch provides them or a future design decision explicitly defines them:

- a dedicated disconnected-state color/style;
- a successful amplifier-connected state;
- a connection-error component mapping;
- a global disabled opacity/token beyond the observed 60% out-of-range card;
- a disabled form-field or disabled footswitch style;
- exact numeric geometry for Tailwind `shadow-sm`, `shadow-md`, `shadow-lg`, and `shadow-inner` utilities;
- a numeric value for `backdrop-blur-xl` in the generated screen markup (the formal glass instruction is 20px);
- exact glow geometry for active signal-chain items;
- exact desaturation for bypassed signal-chain items;
- exact metallic/noise textures for knobs, sliders, and cards;
- exact gradient endpoint for the prose-only “slightly darker” gold primary button beyond the screen-specific gradients documented above;
- breakpoint pixel values; Stitch names `md` and `lg` utilities but does not declare breakpoint values in the project design system;
- a complete global elevation scale.

Do not invent these as design tokens.
