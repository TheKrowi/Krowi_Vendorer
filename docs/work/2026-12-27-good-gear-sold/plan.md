# Plan: rules and the auto sell list never sell gear the player means to keep
Brief: [brief.md](brief.md). Status: in work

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
- In game: to do. Inside Timewalking it is not tested, since that takes a dungeon with other players.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| None (`/code-review`, medium, 2026-12-27) | | |