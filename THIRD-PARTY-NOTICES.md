# Third-Party Notices & Acknowledgments

**Bloodstained** is an independent, community-built pure-Blood UI framework. It is **not** affiliated with, sponsored by, or endorsed by Anomaly (`anomaly.co`).

Bloodstained builds directly on top of and draws design inspiration from the following open-source projects:

## Blood (`anomalyco/blood`)
- **Repository:** https://github.com/anomalyco/blood
- **License:** MIT
- **Role:** Bloodstained is written in Blood and layers directly on top of Blood's native standard library (`std`) and first-party packages (`pkg/ui`, `pkg/ui.app`, `pkg/svg`, `pkg/image`, `pkg/audio`, `pkg/md`, `pkg/diff`, `pkg/syntax`, `pkg/ansi`, `pkg/mermaid`, `pkg/math.tex`).

## Rune (`anomalyco/rune`)
- **Repository:** https://github.com/anomalyco/rune
- **License:** MIT
- **Role:** Bloodstained is a clean-room Blood port of the higher-level UI primitives, headless WAI-ARIA state machines, shell layouts, kit controls, rich editing/justification, studio widgets, i18n, and agent devtools found in Anomaly's Rust **Rune** UI framework that are not built natively into Blood's `pkg/ui`.
- The `OpenCodeDark` and `OpenCodeLight` palette presets in `pkg/themes/palette.blood` reference the semantic color tokens published in `anomalyco/rune`'s MIT-licensed `themes/opencode` package.
- No Rust source code from `anomalyco/rune` is copied or vendored in this repository.
