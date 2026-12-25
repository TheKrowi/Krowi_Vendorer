# Plan: nothing lies over anything in the vendor window
Brief: [brief.md](brief.md). Status: in progress

## Files that change
- `GUI/MerchantFrame/MerchantFrame.lua`: one function hides everything of the Merchant tab for both list tabs; the repair buttons are hidden again after a money change.
- `GUI/SingleItemListFrame/SingleItemListFrame.xml`, `GUI/AutoSellListFrame/AutoSellListFrameMixin.lua`: room for the hint text above the search box.
- `docs/work/2026-12-24-small-faults/repro.lua`: stand-ins for the newly read frames.
- `_Packaging/Changelog.md`, `CLAUDE.md` (*Known debt*).

## Order of work
1. The fix, with `repro.lua`, which fails on `main`.
2. In game on Retail, with and without Krowi's Extended Vendor UI, `main` and the fix: an overlap check and pictures of every tab, and the settings pages.
3. Review; Krowi's look; merge.

## Risks
A control hidden on a list tab must come back on the Merchant tab: `repro.lua` compares the tab before and after.

## Proof
- `& "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" docs\work\2026-12-25-overlaps\repro.lua`: 27 lines PASS; on `main` 12 of 27 fail.
- The three older `repro.lua` files: every line PASS.
- In game: to do.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| `/code-review` medium: the room for the hint text was set in the template's `OnLoad`, which the Auto Sell List replaces, so it never ran | the window's own `OnLoad` | a window's `<OnLoad>` replaces its template's; only the game shows the layout |