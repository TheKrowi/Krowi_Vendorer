# Plan: Vendorer sells and destroys only what the player meant
Brief: [brief.md](brief.md). Status: done

## Files that change
`GUI/AutoSellListFrame/AutoSellListFrameMixin.lua`, `GUI/ScrollableList/ScrollableListMixin.lua`, `_Packaging/Changelog.md`

## Order of work
The fixes were built and tested in game first; the test and this folder were added before the merge. A departure from test first, made good by running the test against `main` without the fixes.

## Risks
A guard that stops too early would sell, buy or show less than asked: the uninterrupted cases in the proof cover that.

## Proof
- `& "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" docs\work\2026-12-23-review-fixes\repro.lua`: every line PASS. On `main` before the fixes: 9 of 11 fail.
- In game: Retail 12.1.7, 2026-12-23, at Macey Jinglepocket: every case above except the click without a vendor. After the review's fix, again: 12 of 25 equal stacks sold; the vendor closed midway, 10 of 13 sold and 3 full stacks left; Sell All sold those. No new addon error.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| Sell 12 Items could still sell more than 12: equal stacks shared one retry count, and an item given up on could still sell | `GetRoundSize`, `EvaluateSellRound` | `repro.lua` covers equal stacks and a very slow server |
| `CLAUDE.md` still named the shared list as known debt | `CLAUDE.md` | none: the line is gone |
| Older: after a search, the next key brings back rows already sold, and a row click does not check the item in the slot | not touched here | `CLAUDE.md`, *Known debt* |