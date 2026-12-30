---
name: report
description: Produce executive and client-facing reports, PDF briefs, long-image infographics, decks, and before/after data analyses. Use automatically whenever generating, redesigning, or polishing a report, PDF brief, data comparison, performance review, or business deliverable (生成报告、出报告、PDF简报、长图报告、数据对比报告、效果复盘、汇报材料).
---

# Executive & Client Report Playbook

Pure structural, analytical, visual, and verification logic for building decision-ready reports across any domain. Pair with `plain-language` (for human-voice expression) and `humanizer` (to remove AI writing tells).

## 1. Data & Caliber Gate (Before Any Copy or Chart)

1. **Cross-verify before claiming drops, zeros, or stops.** Never conclude an entity stopped or volume fell based on a single surface API or partial view. Cross-check full-stream, raw-event, or database sources to verify whether items shifted channels, visibility, or status.
2. **Run a 4-point entity-anomaly check** before marking any entity zero, inactive, or anomalous:
   - Identity mapping and mid-period renames.
   - Scope or content-type filters that silently exclude valid records.
   - Collection, ingestion, or API failures (stale cursors, HTTP errors, auth expiry, missed jobs).
   - Exact start/end cutoffs for the policy, launch, or measurement window.
3. **Align partial periods explicitly.** Never compare an incomplete period directly against a complete period without adjustment. Either project the partial period transparently or compare complete aligned sub-periods (e.g., full natural weeks).
4. **Enforce single-source dynamic math.** Compute every KPI, chart value, status count, table cell, and footnote from one data object/script so rounded totals, percentages, and annotations never contradict each other across sections or pages.

## 2. Decision-First Analytical Architecture

Organize the report around the sequence of questions decision-makers actually ask. Keep only the sections that add decision value; respect explicit user cuts.

1. **Hero Banner**: Clear title + brand wordmark + compact 1–2 line metadata strip (period, comparison basis, coverage scope).
2. **Top-Line Verdict Strip (optional — omit if the user drops conclusions or KPI cards suffice)**:
   - One compact callout: status pill + one-line headline verdict + at most 3 short bullets covering:
     1. **Macro outcome** (aggregate + key primary segment).
     2. **Misconception debunked** (why surface perception differs from reality).
     3. **Real local bottleneck** (specific lag, backlog, or un-onboarded gap).
3. **Part I — Macro Period Comparison**:
   - **3-Column KPI Strip**: Baseline (tinted card) | Current Period (highlighted primary brand card) | Net Change (status-tinted card). When a primary business segment diverges from the aggregate, display the segment trend explicitly alongside the total.
   - **Paired Time-Series Charts on Stakeholder Grain**: Match the exact time grain stakeholders track (e.g., monthly + weekly); never inject unasked derived grains (such as daily averages).
   - **1-Line Caliber Footnote**: Place source, deduplication, and date-window definitions in one muted line at the bottom of the card rather than inside titles or KPI labels.
4. **Part II — Root-Cause Split & Priority Actions**:
   - **Paired Diagnostic Charts**: Place two complementary charts side by side — one proving why surface metrics looked worse than reality (structural/composition split), and one isolating where operational friction actually lives (distribution against an explicit SLA or target threshold).
   - **2-Column Attribution Contrast ("False Alarms vs Real Bottlenecks")**:
     - Left column (neutral/positive cue): Apparent drops caused by external factors, seasonality, format shifts, or entity self-changes unrelated to the initiative.
     - Right column (alert cue): Real bottlenecks actually caused or exposed by the initiative, backed by concrete counts and rates.
   - **High-Contrast Action Banner**: 2–3 numbered priority actions directly tied to the real bottlenecks, naming concrete levers, exact targets, and measurable goals.
5. **Part III — Scannable Granular Breakdown Table**:
   - **Top Distribution Strip**: Color-coded bucket count pills directly above the table so readers see the population distribution before scanning individual rows.
   - **Table Hygiene**:
     - Sort by primary volume or impact descending.
     - Highlight high-risk rows subtly (pale row tint + inline status pill next to the entity name).
     - Use compact semantic status badges.
     - **Collapse inactive or zero-activity tail rows** into one aggregated summary row with brief attribution rather than printing empty rows.
     - Keep the rightmost notes column to ultra-short telegraphic phrases with concrete numbers.

## 3. Chart & Data-Ink Grammar

- **Partial-period projection**: Render actual volume as a solid bar and the projected remainder as a dashed/outlined cap directly on top of the same bar, labeled clearly.
- **Trend context**: Overlay a dashed baseline-average reference line and light shaded phase bands (e.g., peak promotion vs formal launch window) directly on time-series charts.
- **Bottleneck threshold**: On latency, SLA, or backlog charts, draw a clear threshold line and color-code bars exceeding the threshold in alert red/amber while keeping healthy bars in brand/neutral tones.
- **Zero chart clutter**: Direct data labels on key points/bars, faint horizontal gridlines, no heavy borders, no redundant legends when inline annotations are clearer.

## 4. Language & Voice

- Always apply `plain-language` and `humanizer` before finalizing copy.
- Match stakeholder terminology; translate internal technical metrics and units into intuitive business language.
- Prefer scannable short phrases over multi-clause prose paragraphs; honor explicit requests to remove full sentences or redundant conclusion sections.

## 5. Visual System & Output Format

- **Brand identity first**: Adopt the client's or organization's official palette, typography, and logo/wordmark rather than generic default blues/grays.
- **Clean card hierarchy**: Soft neutral canvas (`#F4F6F5`), pure white elevated cards (`12–16px` radius, thin `1px` border, minimal shadow), anchored by dark brand hero and action banners for clear visual rhythm.
- **Semantic color discipline**: Reserve red/coral strictly for true bottlenecks, SLA breaches, and high-risk alerts; amber for mild watch items; brand green/mint for healthy/growth; neutral gray for baseline/inactive.
- **Format choice**:
  - **Single-scroll long image (HTML → high-DPI PNG)** when shared in IM (WeChat/Feishu) or optimized for uninterrupted executive scanning.
  - **Paged 2–3 page PDF (HTML/CSS `@page`)** when a formal printable attachment is requested; stay strictly within the page budget with no awkward trailing stub pages.

## 6. Mandatory Rendered Visual QA Gate

Never deliver a PDF, PNG, or HTML report without visual inspection:

1. Render every page/view to PNG (`pdftoppm -png -r 150` for PDF, or headless browser screenshot at `2x` DPR for HTML).
2. Inspect **every rendered PNG** via `read_file`.
3. Confirm all four checks pass before replying:
   - Zero overlapping labels (especially peak values near titles, axes, or threshold lines).
   - Zero widow single-character line wraps in headings, KPI subtitles, or table cells.
   - Zero missing Unicode glyphs / tofu / broken symbols in CJK fonts (use CSS pills or plain text instead of fragile Unicode icons).
   - 100% numeric reconciliation across KPIs, charts, distribution pills, table rows, and footnotes.
