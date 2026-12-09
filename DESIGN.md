# Whistle Documentation — Visual System (`DESIGN.md`)

## Visual world
**Whistle Aqua Liquid Glass & Concentric Mesh.** Anchored by Whistle's official **Mesh Lattice** monochrome brand mark (3-step luminance spectrum: `100% / 62% / 22%`) and strict 2-gradient color grammar (**G1** Whistle Aqua `#3DD6C1 → #00C4E8`, **G2** Calling Amber `#FF9429 → #FFD057`), pairing calm atmospheric surfaces with concentric rounded contours and high-contrast reading typography.

## Typography (self-hosted WOFF2 in `public/fonts/`)
- **Display & Headings:** `Space Grotesk` (tracking `-0.022em` to `-0.032em`, `text-wrap: balance`)
- **Reading Body:** `IBM Plex Sans` (measure `65–72ch`, `text-wrap: pretty`, contrast ≥ 7:1 on primary copy)
- **Code, CLI & Telemetry Labels:** `IBM Plex Mono` (`font-variant-numeric: tabular-nums`)

## Color tokens (Whistle Aqua Default)
- **Dark (default):** canvas `#070A0E`, sidebar `#0A0F15`, raised surface `#0F1620`, primary text `#F2F7F8`, secondary text `#9EB1BD`, G1 `#3DD6C1 → #00C4E8`, G2 `#FF9429 → #FFD057`, hairline `rgba(255, 255, 255, 0.09)`
- **Light:** canvas `#F1F6F6`, sidebar `#E8F0F0`, raised surface `#FFFFFF`, primary text `#0B1216`, secondary text `#3A4B56`, G1 `#0E8F80 → #0092B8`, G2 `#E07414 → #F2A824`, hairline `rgba(11, 18, 22, 0.10)`

## Brand & restraint rules
- Official mark is always rendered in the monochrome spectrum (`#FFFFFF` on dark, `#0B0F14` on light, or `currentColor` for palette adaptation) with `100% / 62% / 22%` opacity layers.
- Concentric contours (`28px` outer cards, `18px` inner wells, `14px` code blocks, `999px` interactive pills) — never zero-offset colored neon glows, never kickers/eyebrows above headings, never skipped heading levels (`h1` → `h2` → `h3`).
- Browser surfaces (`::selection`, `caret-color`, `:focus-visible`, scrollbars, underline offsets) carry the palette consistently.
