# Plan: the list search finds what is in the list now
Brief: [brief.md](brief.md). Status: done

## Files that change
- `GUI/ScrollableList/ScrollableListMixin.lua`: the list keeps its items in `Items`; the data provider holds the matches.
- `docs/work/2026-12-23-review-fixes/repro.lua`: its search check calls the list through the real functions, since the search now asks the list.
- `_Packaging/Changelog.md`, `CLAUDE.md` (*Known debt*).

## Order of work
1. `repro.lua`, failing on `main`.
2. The fix.
3. In game, on Retail.
4. Review, merge.

## Risks
`GetItems` feeds the sell buttons: it must stay the rows shown, never more. `repro.lua` reads its results through it.

## Proof
- `& "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" docs\work\2026-12-24-list-search\repro.lua`: every line PASS. On `main` before the fix: 7 of 11 fail.
- The same for `docs\work\2026-12-23-review-fixes\repro.lua`: every line PASS.
- In game before the fix (0.31, Retail 12.1.7, 2026-12-24): two items bought with the vendor open, a search for either showed 0 rows, and so did the emptied box.
- In game after the fix (Retail 12.1.7, 2026-12-24, at Wulmort Jinglepocket): 31 checks, 0 failed: two items bought with the vendor open are found, a third bought during a search stays out until it matches, Sell All during a search sold the one row shown, the sold item did not come back, the box was empty and the list whole after reopening the vendor, and both sides of the Junk List tab and the bags side of the Ignore List tab search their 75 to 268 items. Bags, junk list and settings the same after as before, no Lua error.

- Taint: read by the session, not by `krowi:taint-reviewer`, which this session did not have. The change is Lua table work and calls on the addon's own list and search box; it adds no hook, no protected call and nothing on a Blizzard frame.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| On the Junk List and Ignore List tabs a change of the bags still empties the search, so the changelog line and check 3 were too wide | changelog, `brief.md`; the behaviour itself is older and left | `CLAUDE.md`, *Known debt* |
