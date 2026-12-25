# Bloodstained

**Bloodstained** is an independent, pure-Blood UI companion framework that ports the higher-level UI primitives, controls, studio widgets, i18n, and devtools from **Anomaly's Rust [Rune](https://github.com/anomalyco/rune) UI framework** that are **not** built natively into **[Blood](https://github.com/anomalyco/blood)** (`pkg/ui` and `pkg/*`).

> **Acknowledgments & Disclaimer:**
> Bloodstained is built directly on top of the extraordinary work of the creator of **Blood** ([`anomalyco/blood`](https://github.com/anomalyco/blood), MIT) and **Anomaly** ([anomaly.co](https://anomaly.co) / [`anomalyco/rune`](https://github.com/anomalyco/rune), MIT). Bloodstained is an independent, clean-room community port written in 100% pure Blood (zero C/Objective-C FFI in Bloodstained itself, and no Rust code copied from Rune). It is **not** an official Anomaly project or affiliated with Anomaly. See [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md) and [LICENSE](LICENSE).

---

## Why Bloodstained?

Blood already ships a fast native GPU-rendered UI toolkit (`pkg/ui` with a 4-phase retained slab engine, analytic springs, Metal/wgpu/D3D12/Web/iOS/Android hosts, and ~20 base controls) plus first-party engines (`md`, `mermaid`, `math.tex`, `diff`, `syntax`, `ansi`, `svg`, `image`, `audio`).

**Bloodstained** does **not** re-implement Blood's renderer, layout kernel, or parsers. Instead, it fills the gap between Blood's native `pkg/ui` and Rune's broader application framework (`rune-core`, `rune-headless`, `rune-kit-core`, `rune-edit`, `rune-justify`, `rune-i18n`, `rune-knobs`, `rune-perf-monitor`, `rune-devtools`, and `themes/opencode`).

## Workspace Packages (10 packages · 145 tests)

| Package | Namespace | Ported Rune Capabilities (Beyond Native Blood `pkg/ui`) |
|---|---|---|
| `pkg/core` | `bloodstained_core` | `Seq`/`Attempt` fencing tokens, `Effects<E>`, `Latest<R>`, `Live<T>`, `Debouncer`, JSON `Prefs`, `AppDirs` |
| `pkg/themes` | `bloodstained_themes` | `OpenCodeDark` / `OpenCodeLight` (referencing `anomalyco/rune/themes/opencode`), `WarmPaper` / `StudyLamp` editorial themes, `register_editorial_fonts` (`Charter`/`Georgia`), radii, type roles, `BtnKind`, `ShadowPreset` |
| `pkg/headless` | `bloodstained_headless` | Design-system-agnostic WAI-ARIA state machines & geometry: `Roving`, `ListNav`, `DismissStack`, `compute_floating` (flip/clamp), `MenuAim`, `DragState`, `SplitDrag`, `ZoomPanState`, `NavStack`, `TabStripState`, `TableState`, `TreeState`, `ComboboxState`, `SortableState`, `SwipeRowState`, `NumberFieldState`, `DateTimeState`, `ToastQueue`, `DialogGeom` |
| `pkg/shell` | `bloodstained_shell` | `Ribbon` (tab bar + grouped command band), spring `Sidebar`, `SplitPane`, `MasterDetail`, `Toolbar`, `TabStrip`, `Modal`, `Sheet`, `Popover`, `PopupMenu`, `DockGroup`, `DockWorkspace`, `HoverCard` |
| `pkg/kit` | `bloodstained_kit` | Rune-style buttons, `SegmentedControl`, pills, keycaps, callouts, progress bars, 24 Lucide-style SVG icons (`svg.render` + canvas fallback), vector board arrows/rings/highlights, `WrapFlow`, `RichFlow` (wrapped inline chips + prose), `RichText`, sortable `DataTable`, `Tree`, `SearchBar`/`FindBar`, `ColorPicker`, `DatePicker`, `RangeSlider`, `Combobox`, `ShortcutRecorder`, `ZoomPanControls`, `EditableGrid`, `WheelPicker`, `NumberPad`, `TimeField`, `RollingText`, `ImageZoom`, `SortableList`, `SwipeRow`, `ToastStack`, `MovableDialog`, procedural `SoundCue` |
| `pkg/edit` | `bloodstained_edit` | Knuth–Plass total-fit paragraph justification (`justify_paragraph`), multi-caret `RichEditor`, inline `TextMark`s, folding `DisplayMap`, bounded `UndoHistory`, find/replace, secure masking |
| `pkg/studio` | `bloodstained_studio` | High-level studio widgets wired to Blood's native engines: `MarkdownView` (`md`), `StreamingMarkdown`, `CodeEditor` (`syntax` + `RichEditor`), `DiffViewer` (Unified & Split via `diff`), `MathView` (`math.tex`), `BarChart` & `LineChart`, `AnsiLogView` (`ansi`), `MermaidView` (`mermaid` + `svg`), `NodeGraph`, `Timeline` |
| `pkg/i18n` | `bloodstained_i18n` | BCP-47 `Locale` + fallback chains, CLDR cardinal & ordinal plurals, locale number/currency/compact/list/relative-time formatting, `MessageCatalog` |
| `pkg/devtools` | `bloodstained_devtools` | `HeadlessRunner`, `diff_rgba` + standalone `png_diff` CLI & crimson diff heatmap generator (`bloodstained_devtools.main`), live `KnobRegistry` + `draw_knobs_panel`, `PerfMonitor` + `draw_perf_overlay` |
| `pkg/showcase` | `bloodstained_showcase` | Runnable 5-tab native gallery app (`Kit`, `Pickers`, `Studio`, `Diagrams`, `DevTools & i18n`) with `--scene`, `--theme`, and `--snap <out.png>` headless Metal capture |

## Known Upstream Blood `pkg/ui` Gaps (Out of Scope for Pure Blood)

A small set of OS-host features belong upstream in [`anomalyco/blood`](https://github.com/anomalyco/blood) rather than in a pure-Blood library and are already tracked there:
- Right & middle mouse clicks (`anomalyco/blood#168`, PRs `#299`, `#1604`)
- System tray & native menu bar (`anomalyco/blood#169`)
- OS file drag-and-drop (`anomalyco/blood#166`)
- Text selection/copy across rich text spans (`anomalyco/blood#477`)

## Quick Start

Requires Blood `v0.0.22+` (`blood` on `PATH`).

```sh
# Type-check and run all 145 tests across all 10 packages
blood check
blood test

# Run the interactive Bloodstained Showcase app
blood run bloodstained_showcase.main

# Capture headless Retina Metal PNGs from the showcase
blood build bloodstained_showcase.main -o /tmp/bloodstained-showcase
/tmp/bloodstained-showcase --scene studio --theme opencode_dark --snap /tmp/showcase-studio.png
/tmp/bloodstained-showcase --scene pickers --theme warm_paper --snap /tmp/showcase-pickers.png

# Diff any two PNG snapshots and emit a visual crimson diff heatmap
blood build bloodstained_devtools.main -o /tmp/bloodstained-snap-diff
/tmp/bloodstained-snap-diff a.png b.png --tolerance 8 --max-diff-pct 5.0 --heatmap diff.png

# Sync vendored Bloodstained packages into an external Blood app workspace
scripts/sync-vendor.sh /path/to/your-blood-app
```

## License

MIT — see [LICENSE](LICENSE).
