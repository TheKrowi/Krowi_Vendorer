# Plan: rules and the auto sell list never sell gear the player means to keep
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Objects/CriteriaType.lua`: an upper limit or exact item level is never met while scaled down.
- `GUI/ScrollableList/ScrollableListMixin.lua`: `RemoveSameListItems`, every row of an item; passed on by the three frame mixins; used by the auto sell list and the left lists.
- `Localization/enUS.lua`, `_Packaging/Changelog.md`.

## Order of work
1. `repro.lua`, failing on `main`.
2. The fix, review.
3. In game, on Retail, outside Timewalking.
4. Merge, export the new text to CurseForge.

## Risks
A rule that stops selling outside Timewalking: `repro.lua` runs every operator at the own level and in a normal dungeon, and the game run compares the list before and after.

## Proof
- `repro.lua`: 0 of 101 fail; on `main` 20 of 101 fail. The seven older ones: no FAIL.
- In game, Retail 12.1.7, 2026-12-27, a warlock next to no vendor (the list opened by script, the click called through the row's own handler):
  - The auto sell list holds the same 5 items on `main` and on the fix.
  - An item in two bag slots, put on the junk list: 7 rows. After ignoring it: 5 rows, also when the list is made anew. The saved lists were put back.
  - No Lua error that names Krowi_Vendorer.
- Inside Timewalking it is not tested, since that takes a dungeon with other players. Sell All Items was not run at a vendor after the ignore.
- The same run, for [issue 30](https://github.com/TheKrowi/Krowi_Vendorer/issues/30) (a list row's hover marks `GameTooltipMoneyFrame`), by a real mouse hover and `issecurevariable`: the game writes the price as a text line now and makes no money frame. After the hover of a helm with 32 lines, 0 of 66 `GameTooltipText` lines and no field of `GameTooltip` are marked as Krowi_Vendorer's. The 10 marked lines and 2 marked fields are BlizzMove's, Auctionator's and CanIMogIt's.
- The game has no gamepad interface style on Retail: the CVar `InputDeviceInterfaceStyle` does not exist and `Blizzard_Gamepad` is not loaded. So that open point of `2026-12-25-overlaps` is gone.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| None (`/code-review`, medium, 2026-12-27) | | |