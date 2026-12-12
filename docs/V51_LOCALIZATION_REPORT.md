# V51 Localization Report (ID/EN)

## System
Stable string keys in the `TRANSLATIONS` table with `id`/`en` values,
looked up via `_tr(key)`. Language choice (`set_language`, default `id`)
persists in `user://settings.cfg` and applies immediately (panels rebuild
on toggle). Fallback: missing key → English → raw key (never shown in the
covered UI paths).

## Translated this pass (verified by smoke + screenshot)
- Main menu buttons and subtitle, lobby start button, panel titles
  (Menu/Crafting/Building/Map/Journal/Trading Post/Storage Chest/
  Inspect/Character/Skills/Lobby/World Map), pause-menu entry buttons,
  buy/sell/deposit/withdraw/tint/train labels, settings group headers and
  every settings toggle label (incl. ON/OFF), quest tracker texts and
  quest-advance notifications, tutorial hints, loading phases/tip/abort,
  downed dialog, cutscene subtitles (intro/storm/night/ending), world-map
  buttons, MP lobby buttons (host/join/ready/character/vote/reconnect/
  kick/stop).
- Smoke: language cycles ID→EN→ID and settings panel rebuilds with
  localized group headers (screenshot: Pengaturan/TAMPILAN/GRAFIS).

## Still hardcoded (PARTIAL, honestly remaining)
- Recipe/item names from data tables (`_recipes()` name fields, `ITEM_DESCS`
  descriptions, `_item_label`) remain English in both languages.
- Many one-off `notify()` combat/event messages (hits, harvests, repairs).
- Credits panel body text and a few lobby status lines.
These are enumerated here rather than hidden; moving them to keys is
mechanical follow-up work. No raw keys are shown to players in-game
(fallback returns the English string from the table).
Numbers/units: temperatures use `°C`, distances `m`, time `HH:MM` in both
languages; long Indonesian strings were screenshot-checked in the
settings panel for clipping (none observed at 960x540).
