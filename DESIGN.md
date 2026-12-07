# Whistle Documentation — Visual System (`DESIGN.md`)

## Visual world
**Precision Technical Field Manual / Pocket Flight Deck.** Derived directly from Whistle's Cipher W app icon: deep slate ink ground (`#0b0f14`), phosphor teal signal accent (`#2dd4bf` dark / `#0f766e` light), sharp hairline borders, tabular numerals, and calm, unobstructed reading columns.

## Typography (self-hosted WOFF2 in `public/fonts/`)
- **Display & Headings:** `Space Grotesk` (tracking `-0.025em` to `-0.03em`, `text-wrap: balance`)
- **Reading Body:** `IBM Plex Sans` (measure `65–72ch`, `text-wrap: pretty`, contrast ≥ 7:1 on primary copy)
- **Code, CLI & Telemetry Labels:** `IBM Plex Mono` (`font-variant-numeric: tabular-nums`)

## Color tokens
- **Dark (default):** ground `#0b0f14`, sidebar `#0e141c`, raised surface `#121a24`, primary text `#e6edf3`, secondary text `#9fb0c3`, accent `#2dd4bf`, hairline `rgba(159, 176, 195, 0.16)`
- **Light:** ground `#f9fbfc`, sidebar `#f1f5f8`, raised surface `#ffffff`, primary text `#0f172a`, secondary text `#475569`, accent `#0f766e`, hairline `rgba(15, 23, 42, 0.10)`

## Elevation & restraint rules
- Declare elevation **once** (hairline `1px` border OR soft neutral shadow — never both, and **never** zero-offset colored neon glows).
- No generic rounded-square icon boxes above card headings; no eyebrows/kickers above headings; no skipped heading levels (`h1` → `h2` → `h3`).
- Browser surfaces (`::selection`, `caret-color`, `:focus-visible`, scrollbars, underline offsets) carry the palette consistently.
