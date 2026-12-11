# Changelog — Whistle Docs

Internal engineering changelog for `whistle-docs` (Astro + Starlight documentation site, landing page, `llms-full.txt` agent corpus, and hosted `install.sh` / setup bundle).
Stored at repo root (outside `src/content/docs/`) so it stays internal and is not published as a docs page.

> **Maintenance rule:** Log meaningful landing-page, theme, screenshot, docs content, and setup-bundle sync changes under `## [Unreleased]` (or the current date section) with commit hashes.

## [Unreleased]

## [2026-12-10] — Full Feature Parity, Docs-First Home Redesign & Setup Sync
- **Simplified Copy Prompt hero, investor-ready framing & expandable technical drawers:** Led the hero with a 1-click **Copy setup prompt** experience ("Easiest way to install") plus an unmistakably labeled inline **Prefer to run it yourself in Terminal?** drawer (`macOS / Linux` & `Windows WSL2`, `Inspect install.sh`, `SHA-256 checksums`); framed Whistle clearly as the local-first, multi-CLI mobile control plane (5 CLIs, zero cloud custody, native iOS & Android); and organized deep reference into 4 high-scent expandable `<details>` drawers (first drawer `open` by default + **Expand all drawers** toggle, explicit `Show details` / `Hide` pills and rotating chevrons). Verified `0` warnings / `0` advisories on `impeccable detect` across source, desktop, and mobile.
- **Docs-first home declutter & Impeccable audit fixes (`a044ef6`):** Rebuilt `src/pages/index.astro` into a calm docs-first home screen (~60% shorter): moved the 3-tab installer (`macOS / Linux`, `Windows (WSL2)`, `Agent Prompt`) + `Inspect install.sh` / `SHA-256` + app prerequisites above the fold, added a 4-card Documentation Directory, consolidated the 4 app screenshots into a single WAI-ARIA tabbed showcase, replaced the wide architecture SVG with a responsive HTML flow, removed the top palette bar / duplicate wire simulator / 16 static tag pills / comparison table, added a skip link and mobile nav menu, and fixed Light-mode WCAG AA contrast in both `index.astro` and `src/styles/custom.css` (`0` warnings / `0` advisories across source, desktop, and mobile `impeccable detect`).
- **Setup bundle sync & docs (`whistle` `41ad89c`):** Published updated `public/setup/` scripts (`whistle-setup.sh`, `add-herdr-session.sh`, `VERSION`, `SHA256SUMS`) with Codex & Grok Herdr integration hooks, Codex/Grok data directories, and crisp PNG QR pairing for iOS & Android; updated `install.mdx`, `pair.md`, and `public/llms-full.txt`.
- **Theme, interactive hero & screenshots (`492b61a`):**
  - Replaced obsolete pre-revamp screenshots (`demo-*.webp`) with 4 fresh 2× Retina screenshots (`screen-home.webp`, `screen-subsession.webp`, `screen-diff.webp`, `screen-android.webp`) paired with 4 alternating Feature Spotlight bands.
  - Added live 6-palette switcher (Whistle Aqua, Sovereign Zero, Midnight Silk, Cyber Orchid, Obsidian Plasma, Tokyo Ghost) synced across both the landing page and Starlight docs pages (`whistle-docs-palette`).
  - Added interactive Living Whistle × Tailscale Agent Mesh in the hero and 4-channel interactive console (`Slide-to-Approve`, `@CLI Thread`, `Diff | File`, `Live Status`).
- **Docs content & corpus refresh (`a4defd9`):** Updated 15 docs files and regenerated `public/llms-full.txt` for full iOS + Android parity, all 5 CLIs (`Claude`, `Antigravity`, `Codex`, `Gemini`, `Grok`), inline `@CLI` sub-sessions, mid-flight `Send Now`, pinned last-10 `Diff | File` tray, Lock Screen Live Status, and Cross-Chat Triage.

## [2026-12-09] — Mesh Lattice Brand Refresh
- Updated docs site to the official monochrome Mesh Lattice brand mark and Whistle Aqua Liquid Glass tokens (`7e3925f`).

## [2026-12-06 – 2026-12-08] — Interactive Landing Page, AgentX Corpus & Relay rc.12–rc.20 Sync
- **Landing page & architecture docs:** Replaced Starlight splash with bespoke interactive Whistle landing page, 4-tab OS installer, self-hosted fonts, Protocol Reference, `llms-full.txt`, and OG card (`fdfcef9`, `4900cf0`, `f914302`, `0babe59`, `d699c1e`, `c8575e8`).
- **Host setup syncs:** Synced `whistle` setup scripts and docs through relay `0.25.8-rc.12` to `rc.20` covering APNs push gateway, `workspace/name` agent-mail addressing, phone session picks, `send --ask`, self-updating `whistle setup`, and Herdr question rules for Claude Code and Antigravity (`c6b3530`..`8e63474`).

## [2026-12-02 – 2026-12-05] — Initial Docs Site & One-Line Installer
- Launched Whistle Astro Starlight docs site with SHA-256-verified one-line installer, Tailscale setup guide, pairing guide, agent runbooks (`agent-guide.md`), Windows WSL2 guide, Privacy Policy, and cross-machine agent-mail documentation (`af29029`..`969da3b`).
