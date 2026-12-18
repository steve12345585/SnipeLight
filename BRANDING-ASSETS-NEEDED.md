# SnipeLight — branding assets needed / pending

Status of the rebrand asset pass. Mirrors `SnipeVector/BRANDING-ASSETS-NEEDED.md`.

## Done (this pass)

- `assets/app-icon/` — regenerated from `logo-assets-export/Craft/SNIPElight-icon.png`
  (metallic "SL" monogram + scope emblem): `snipelight.svg`, `snipelight-small.svg`,
  `snipelight-1024.png`, `snipelight-macos-512.png`, `hicolor/` 16→512, `.ico`, `.icns`.
- `docs/brand/` — `snipelight-wordmark.png` (from `SNIPESLIGHT-WORD.png`),
  `snipelight-icon.png`, `LICENSE-brand.txt` (Snipe Group Limited terms).
  The 8 upstream `artcraft-*` marks were removed (recoverable via git history).
- `NOTICE`, `ATTRIBUTION.md`, `assets/app-icon/{LICENSE.txt,README.md}` rewritten for
  the new art + Snipe marks.
- No document format to dual-register: SnipeLight is a DAM (catalog DB lives in the
  config dir); media is imported by path, so no extension work was needed.
- LightCraft-era profile/settings compat: `config_dir_with` falls back to an existing
  `LightCraft` folder, `LIGHTCRAFT_CONFIG_DIR` env alias, `LightCraft.portable` marker
  and `LightCraftData` portable dir.

## Pending — asset multipass (needs a built app)

- `assets/app-icon/snipelight-nightly-*` — still upstream nightly art (renamed only).
  Re-render from the new masters when a real nightly icon variant is designed.
- `docs/images/shot-*.png`, `art-*.png` — upstream screenshots; retake from a SnipeLight
  build.
- `snipelight.svg`/`snipelight-small.svg` embed the raster master (interim). A true vector
  trace replaces them when the SVG masters exist.
- Localized README art refs — same multipass.
- `plugins/examples/*/snipelight-plugin.json` — renames done; plugin SDK docs may
  reference the old names in prose not covered by the sweep exclusions.
- `i18n` — `crates/ui-egui/locales/*.toml` swept; Snipe-i18n shipped filenames still
  follow upstream names (embedded by name, works; future rename pass).

## Deliberately kept upstream (provenance)

- `NOTICE`/`ATTRIBUTION.md`/`LICENSE-MIT` ArtCraft contributor copyright lines.
- `docs/` prose that cites upstream issue numbers and the LightCraft heritage.
- `.fig` (Figma) import strings and `craft_lightcraft_format` crate names.
