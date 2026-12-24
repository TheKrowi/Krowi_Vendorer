# Plan: four small faults players can see
Brief: [brief.md](brief.md). Status: draft

## Files that change
- `GUI/AutoSellListFrame/AutoSellListFrameMixin.lua`: the row click checks the slot; the tooltip goes.
- `GUI/MerchantFrame/MerchantFrame.lua`: the hooks hide only the lists whose tab is not open.
- `GUI/ScrollableList/ScrollableList.xml`: Blizzard's own `OnTextChanged` runs too.
- `_Packaging/Changelog.md`, `CLAUDE.md` (*Known debt*).

## Order of work
1. `repro.lua`, failing on `main`.
2. The fixes.
3. In game, on Retail, with Krowi's Extended Vendor UI and without.
4. Review, merge.

## Risks
The lists were refreshed by being hidden and shown; now only `BAG_UPDATE`, a click and opening the tab refresh them. A bag change must still reach the open list: the in-game test buys an item on the tab.

## Proof
- `& "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" docs\work\2026-12-24-small-faults\repro.lua`: every line PASS.
- The two older `repro.lua` files: every line PASS.
- In game: to do.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
