---
name: ui-design
description: Design, build, redesign, or review clean, sharp, well-structured UI for websites, web apps, dashboards, reports, decks, infographics, and visual/image UI. Encodes Apple HIG, Material Design 3, Fluent 2, IBM Carbon, Atlassian Design, and Ant Design layout/spacing standards plus anti-AI-slop rules and visual QA.
---

# UI Design Standards Playbook

Build crisp, structured, visually restrained interfaces across websites, web apps, admin dashboards, reports, and image/infographic UI. Pair with `plain-language` for all visible copy and microcopy, and with `report` when producing executive data reports.

## 1. Reference Design Systems (Choose by Surface)

Use the design system whose strength matches the current deliverable. Do not mix conflicting spacing grids or visual languages in the same screen.

| System | Reference | Core Standard to Apply | Best For |
|---|---|---|---|
| **Apple HIG** | [developer.apple.com/design/human-interface-guidelines](https://developer.apple.com/design/human-interface-guidelines) | **Clarity, Deference, Depth**: content leads while chrome recedes; sharp typographic hierarchy; generous whitespace; touch targets `>= 44x44px` (`>= 32px` desktop); restrained controls. | Consumer apps, marketing pages, macOS/iOS UI, clean editorial/visual UI |
| **Material Design 3** | [m3.material.io/foundations/layout/understanding-layout/overview](https://m3.material.io/foundations/layout/understanding-layout/overview) | **Adaptive multi-device layout**: Window Size Classes (`Compact <600px`, `Medium 600-839px`, `Expanded 840-1199px`, `Large 1200-1599px`, `XL >=1600px`); canonical panes (list-detail, supporting pane, feed); tonal surface hierarchy instead of heavy shadows/borders; `16px` compact / `24px` medium+ margins & pane gaps. | Responsive web apps, mobile + desktop dual-surface products |
| **Microsoft Fluent 2** | [fluent2.microsoft.design/layout](https://fluent2.microsoft.design/layout) | **4px spatial grid**: every padding, margin, gap, and control height snaps to `4px` steps (`4, 8, 12, 16, 20, 24, 32, 40, 48px`); clean alignment and calm productivity density. | Productivity tools, collaboration apps, desktop/web workbenches |
| **IBM Carbon** | [carbondesignsystem.com/building-blocks/spacing](https://carbondesignsystem.com/building-blocks/spacing) | **2px–64px component spacing scale**: `01: 2px`, `02: 4px`, `03: 8px`, `04: 12px`, `05: 16px`, `06: 24px`, `07: 32px`, `08: 40px`, `09: 48px`, `10: 64px`; micro gaps inside dense controls (`2–8px`), component padding (`12–24px`), section rhythm (`32–64px`); tabular numeric precision. | Data-dense enterprise UI, analytics tables, monitoring consoles |
| **Atlassian Design** | [atlassian.design/foundations/spacing](https://atlassian.design/foundations/spacing) | **Project-wide semantic spacing tokens**: tokenize spacing (`space.050: 4px`, `space.100: 8px`, `space.150: 12px`, `space.200: 16px`, `space.300: 24px`, `space.400: 32px`, `space.600: 48px`, `space.800: 64px`) so cards, forms, tables, and page shells share one consistent cadence across the whole repo. | Multi-page products, design-token architecture, team-maintained codebases |
| **Ant Design** | [ant.design/docs/spec/layout](https://ant.design/docs/spec/layout) | **24-column responsive grid**: divide content canvas into 24 columns with fixed gutters (`16px` compact / `24px` standard); predictable asymmetric splits (`16/8`, `18/6`, `6/18`); structured SaaS/admin page shells. | B2B SaaS, admin backends, dashboards, review/workflow consoles |

## 2. Layout, Grid & Spacing Rules

1. **One spatial scale per project.** Default to a `4px` base unit (`4 / 8 / 12 / 16 / 24 / 32 / 48 / 64px`, with `2px` allowed only for hairline/Carbon micro-gaps). Never invent random pixel gaps like `13px` or `22px`.
2. **Cap content width and center cleanly.** Use a deliberate max-width container (`1200–1440px` for marketing/dashboards, `60–72ch` for reading columns). On ultrawide screens, outer margins expand while reading measure stays stable.
3. **One clear focal point per screen/section.** Above the fold (`1280x800` / `1440x900`), the title, value statement or key status, and primary action must all be immediately visible without clutter.
4. **Stop nesting cards inside cards.** Use whitespace, subtle tonal surface steps, or `1px` dividers to group content instead of stacking bordered boxes inside bordered boxes.
5. **Align optical baselines.** Side-by-side cards, table columns, KPI strips, and button rows must align horizontally on shared baselines (pin card CTAs to the bottom when text lengths vary).
6. **Prevent layout overflow.** Use `overflow-x: clip` (not `100vw`), `min-height: 100dvh` (not `100vh`), `minmax(0, 1fr)` on grid tracks, and `min-width: 0` on flex/grid text containers.

## 3. Typography & Visual Hierarchy

1. **Establish 3–4 clear type roles** (Display/Page Title, Section Heading, Body, Caption/Meta) with unmistakable size and weight contrast (`400 / 500 / 600 / 700`). Never rely on color alone to signal hierarchy.
2. **Tighten headlines, breathe body text.** Display headings use tighter line-height (`1.1–1.25`) and subtle negative tracking (Latin); body text uses `1.5–1.7` line-height (`1.6–1.75` for CJK).
3. **Use tabular numbers everywhere numbers align or compare.** Apply `font-variant-numeric: tabular-nums` on KPIs, tables, badges, timestamps, and charts.
4. **Prevent ugly line breaks.** Use `text-wrap: balance` on headings and short callouts; check CJK titles, KPI labels, and table cells for single-character orphan wraps.
5. **Sentence case and restraint.** Avoid ALL-CAPS eyebrow spam, excessive bold-colon labels, and decorative emojis used as UI icons.

## 4. Color, Surfaces & Elevation

1. **Tokenize first.** Declare surface, text, border, accent, and semantic colors as CSS custom properties or theme tokens. Keep one neutral gray family (all cool or all warm, never mixed).
2. **One primary accent + semantic status colors only.** Brand accent drives primary actions and active states; reserve red/coral for errors and true bottlenecks, amber for warnings, green for healthy/success.
3. **No generic AI styling.** Never default to purple-to-blue gradients, neon glows on pure `#000000`, heavy drop shadows on every element, or random dark sections dropped into a light page.
4. **Ensure real contrast.** Body text `>= 4.5:1`, large text & UI controls `>= 3:1`. Avoid faint gray-on-gray text that looks sleek in theory but strains eyes in practice.

## 5. Interaction, States & Scope Discipline

1. **Design every real state:** default, hover, active/pressed, `:focus-visible`, disabled, loading (skeleton matching layout), empty (clear next step), and inline error.
2. **Animate only GPU-friendly properties.** Animate `transform` and `opacity` (`150–250ms` ease-out); never use `transition: all` or animate `width`, `height`, `top`, or `left`. Honor `prefers-reduced-motion: reduce`.
3. **Scope discipline — cut decorative noise.** Do not add unrequested fine print, definitions, algorithm notes, source/"approximate" disclaimers, or decorative wrappers (never delete existing UI the user did not ask to change). Keep required form labels and accessibility names (`aria-label`, `Semantics`/`tooltip`), and do not repeat in prose what the layout already shows.
4. **Pair copy with `plain-language`.** Every heading, tab, button, empty state, and tooltip must be concrete, short, and immediately scannable.

## 6. Image, Infographic & Report UI Specifics

When generating visual deliverables (HTML-to-PNG infographics, slides, PDF reports, social/product cards, mockups):

- **Design for the final viewing distance & viewport** (e.g. mobile IM scroll width `800–1080px` at `2x` DPR, or A4/16:9 canvas with clean outer safe margins `32–48px`).
- **Maintain strict grid alignment and breathing room** (at least 25–35% quiet whitespace so data and key visuals pop instead of feeling crammed).
- **Avoid fragile Unicode symbols in CJK renders.** Use clean SVG icons or styled CSS badges instead of emoji/glyphs that risk rendering as tofu boxes.

## 7. Mandatory Visual QA Gate (Before Delivery)

Before declaring any web page, UI screen, report, or visual asset complete:

1. **Render the actual output** in a real browser or headless renderer at the relevant viewports (e.g. desktop `1440x900` / `1280x800` and mobile `390x844`, or target PNG/PDF page size at `2x` DPR).
2. **Inspect every screenshot visually** and verify:
   - Hierarchy is obvious in 2 seconds (focal point, scan path, primary action).
   - Zero clipped/overlapping text, broken wrapping, horizontal scrollbars, or missing fonts/glyphs.
   - Spacing rhythm, card baselines, and column alignments are consistent.
   - Copy is concise, logical, and free of AI filler.
