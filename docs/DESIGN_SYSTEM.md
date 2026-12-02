# VELORA Design System

Premium, calm, cinematic. The interface is built from three materials: **ice**, **white** and **ink**, with a single **sky** accent. Nothing else competes.

## 1. Brand palette

| Token | Hex | Use |
| --- | --- | --- |
| `ink` | `#05080B` | Headlines, black hero cards, nav, primary CTAs |
| `white` | `#FFFFFF` | Light surfaces, cards, sheet |
| `iceTop` | `#F3F9FF` | Light canvas, top |
| `iceBottom` | `#DCEEFF` | Light canvas, bottom |
| `sky100` | `#DCF0FF` | Soft tint fills, chips |
| `sky400` | `#5CC8FF` | Dark primary, glow, highlights |
| `sky500` | `#2CA9F0` | Light primary, prices, selection |
| `sky600` | `#0C86CC` | Accessible light-theme accent text |
| `textSecondaryLight` | `#4B5B6B` | Light caption / secondary copy |
| `darkCanvas` | `#05080B` | Dark background |
| `darkSurface` | `#0E141A` | Dark card |
| `darkRaised` | `#141C24` | Dark raised surface / input |
| `darkText` | `#F4F9FF` | Dark text |
| `darkSecondary` | `#9BB0C2` | Dark caption / secondary copy |

Semantic colours are status-only and never decorative:

| Status | Hex |
| --- | --- |
| Success | `#16C784` |
| Warning | `#F5A524` |
| Danger | `#F0443A` |

Borders are hairlines: ink at **8%** in light, `#F4F9FF` at **8%** in dark.

## 2. Layout

- 8 pt spacing grid.
- Screen padding **20**.
- Section gaps **28–32**.
- Card radius **28**, hero cards **32**.
- Inputs **18**, sheets **32** (top).
- Buttons and chips are full pills.
- Scrollables end with **nav/bar height + 24** so the floating nav never covers content.
- `SafeArea` on every screen. `extendBody: true` under the floating nav.
- Minimum touch target **48×48**.

## 3. Typography

Both families are bundled assets — the app never fetches fonts at runtime.

- **Space Grotesk** — display, headings, prices, navigation labels.
- **Inter** — body, inputs, captions.

| Style | Size | Weight | Tracking |
| --- | --- | --- | --- |
| Display | 40 | 700 | -1.6 |
| H1 | 32 | 700 | -1.1 |
| H2 | 24 | 600 | -0.5 |
| H3 | 20 | 600 | -0.2 |
| Body | 16 | 400 | 0 |
| Caption | 13 | 400 | 0 |
| Overline | 11 | 600 | +1.6 |

Prices use `FontFeature.tabularFigures()`.

## 4. Elevation and depth

No Material grey shadows. Cards use layered blue-tinted shadows:

```
0 12 32 rgba(12,134,204,0.14)
0 2 6  rgba(5,8,11,0.06)
```

Ink cards use a deeper shadow plus a sky glow behind them. Glass bars use `BackdropFilter` blur with a solid fallback when blur is unavailable or motion is reduced.

## 5. Contrast pattern

- Ice gradient canvas (`#F3F9FF → #DCEEFF`) with soft radial sky glows.
- White cards on the gradient.
- Ink hero cards, nav bar and primary CTAs.
- Sky for highlights, prices, selected states and glows.
- Body copy meets WCAG AA (4.5:1): never use sky500 for small text on white; use sky600.

## 6. Components

Shared widgets live in `lib/core/widgets/`:

`VelButton`, `VelCard`, `VelChip`, `StatusPill`, `PriceTag`, `SpecTile`, `SectionHeader`, `BikeImage`, `ShimmerBox`, `EmptyState`, `ErrorState`, `FloatingNavBar`, `VelSheet`, `VelTextField`.

- `VelButton`: ink primary / glass secondary / ghost. Press scale 0.97 + haptic, morphing loader.
- `VelCard`: white or ink surface, 28 radius, hairline, layered shadow.
- `VelChip`: pill, animated selection.
- `StatusPill`: dot + label, semantic colours.
- `PriceTag`: tabular figures, optional `/h` and `/day`.
- `SpecTile`: mapped label, icon, value + unit.
- `SectionHeader`: title, optional subtitle, action.
- `BikeImage`: real render, Hero-ready, fade-in, blur placeholder, contact shadow and blue glow.
- `ShimmerBox`: sky-tinted skeleton.
- `EmptyState` / `ErrorState`: illustration, copy, CTA.
- `FloatingNavBar`: blur glass, morphing indicator.
- `VelSheet`: 32-radius sheet with glass header.
- `VelTextField`: glass fill, floating label, focus ring + glow, inline error, password eye.

## 7. Imagery

Real bike stills and the login turntable are rendered procedurally in Blender; no runtime 3D canvas or downloaded imagery is used for fleet art.

```
assets/images/bikes/<variant>_<finish>_<angle>.webp
assets/images/bike_turntable/f_01.webp … f_72.webp
```

Angles: `front` (3/4 front) and `side`.
Variants: `city`, `mountain`, `electric`.
Finishes: `sky`, `glacier`, `onyx`.

`BikeImage` uses an absolute backend `imageUrl` only when present, then the bundled render matched by type + colour, then the type default. It never falls back to a flat glyph. Bike Details can additionally display the bundled `assets/models/velora.glb` with a Blender still as poster fallback.

## 8. Motion

- Durations **250–450 ms**.
- Curve `Cubic(0.2, 0.8, 0.2, 1)` (`VelMotion.curve`).
- Springs for sheets and drags.
- Hero bike image card → details.
- Stagger entrances at 40 ms.
- Count-up numbers, parallax on hero/carousel, fade-through routes, shimmer skeletons, haptics on taps/selection/success.
- Honour `MediaQuery.disableAnimations` everywhere.

## 9. 3D viewer

`model_viewer_plus` with the bundled `.glb`, transparent background, neutral environment, `cameraOrbit: 35deg 72deg 105%`, auto-rotate with delay, shadows and a poster. The frame colour is driven through the `MAT_Frame_Paint` material in the viewer's JS API. If the model cannot load, the rendered poster is shown with a small “3D unavailable” note — never a primitive fallback.

## 10. Theming

`ThemeMode` follows the system by default and can be overridden in Profile. `SystemUiOverlayStyle` is set per active theme. Both themes are first-class: Bike Details uses the active theme too.
