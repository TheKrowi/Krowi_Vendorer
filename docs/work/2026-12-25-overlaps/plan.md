# Plan: nothing lies over anything in the vendor window
Brief: [brief.md](brief.md). Status: done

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
- In game (Retail 12.1.7, 2026-12-25, at Wulmort Jinglepocket), every shown control and the hint text compared on all four tabs, after a money change, on a second visit, and next to the settings: `main` has overlaps in every step, the fix none, both with Krowi's Extended Vendor UI 24.9 and without. The Merchant and Buyback tabs look as before. The Auto Sell and Auto Repair settings pages, looked at in pictures, had no overlaps. No Lua error; saved data as before, except the preset rules' ids, which every load makes anew.
- Repair buttons after a money change (2026-12-26): `repro-repair.lua` runs Blizzard's own `MerchantFrame.lua` (12.1.7.71586) under the addon's file: 65 of 65 PASS, 12 FAIL without the `MerchantFrame_UpdateRepairButtons` hook. In game (Retail 12.1.7) at Jeeves, a vendor that repairs, with Krowi's Extended Vendor UI and without: with the repair hammer on, two purchases on each list tab made Blizzard show the buttons, and they stayed hidden; the Merchant tab showed them again. A real click on a row of the auto sell list sold that item only. The junk box showed at the vendor and at the bank without covering the tooltip. No Lua error, bags as before.
- Not seen in game: the guild repair button (`repro-repair.lua` covers it), the gamepad interface style, and the junk box in combat and in instances.
- Look: Krowi saw the before and after pictures and approved them (2026-12-25).
- Taint: `krowi:taint-reviewer` on `0.31..HEAD` (2026-12-25): the hook is safe, nothing blocking.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| `/code-review` medium: the room for the hint text was set in the template's `OnLoad`, which the Auto Sell List replaces, so it never ran | the window's own `OnLoad` | a window's `<OnLoad>` replaces its template's; only the game shows the layout |