# Plan: the item tooltip says again whether an item is junk
Brief: [brief.md](brief.md). Status: done, merged with this folder

## Files that change
- `GUI/ItemTooltip/ItemTooltip.lua`: registers on every Retail, shows the lines in a box of its own, only reads `GameTooltip`, probes for secret values.
- `Data/AutoSell.lua`: the verdict looks at the two lists first; a type without a name gives no error.
- `Objects/CriteriaType.lua`: the same for a quality or slot without a name.
- `Krowi_Vendorer.lua`: the version check only the tooltip used goes.
- `Localization/enUS.lua`: the two verdicts.
- `_Packaging/Changelog.md`, `CLAUDE.md` (*Known debt*).

## Order of work
1. `repro.lua`, failing on `main`, and the fix.
2. The review by a separate reader, for taint and for mistakes.
3. In game on Retail with every other addon off: the taint sweep on `main` and on the fix. Then with Krowi's addons on: errors and pictures.
4. Krowi's look; merge; the new texts to CurseForge.

## Risks
A line of `GameTooltip` first made for the addon could stay marked as the addon's. It did (see *Proof*), so the lines went into a box of the addon's own.

## Proof
- `& "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" docs\work\2026-12-25-tooltip\repro.lua`: 34 lines PASS. The first version's 23 checks failed 17 times on `main`.
- The four older `repro.lua` files: every line PASS.
- In game, Retail 12.1.7, 2026-12-25, a temporary test addon that let the real mouse hover bag items and then looked for marks with `issecurevariable` on `GameTooltip`, its lines, the comparison tooltips and the shared tooltip tables:

| Build | Marks of Krowi_Vendorer |
|---|---|
| `main` (no lines), other addons off | 0 |
| First version (lines on `GameTooltip`), other addons off | **94** |
| The box, other addons off, after 40 hovers and every bag slot twice | 0 |
| The box, Krowi's usual addons on, 12 hovers | 0 |
| The box with its last placement, other addons off, 40 hovers and every bag slot twice | 0 |

- The same run: 105 of 105 items have the verdict the auto sell list gives; the box never lies over the tooltip or below the screen, and is gone when the tooltip hides. The test's own writes were found, so the sweep works.
- Lua errors: none that name Krowi_Vendorer. Two in Blizzard's own settings code at login, with nearly all addons off, on `main` too.
- The last build also: no box and no error for a chat link and a worn item; the box above a low tooltip, and beside one that fills the screen, on its left and on its right; clear of the comparison tooltips of a shield in the bags.
- Not tested in game: combat and instances (secret values), a bank and a vendor.

Krowi's look: 2026-12-25, a thumbs up on the pictures of the levels Basic, Rules and Detailed.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| Taint review of the first version (a separate reader, on the kit's `taint-reviewer` instructions): no leak in the source; lines first made for the addon are the one open question | measured, and it leaked: the box | `GameTooltip_InsertFrame` anchors to a line, so a marked line could reach the #300 error |
| The same: "no Blizzard function" said too much, item getters are called | the comment, `CLAUDE.md`, the brief | |
| Review of the box: with too little room above and below, it covered the item's tooltip | it goes beside the tooltip then; `repro.lua` | ask for room on every side, not only the first |
| The same: the hidden box stayed anchored to `GameTooltip` | `ClearAllPoints` on hide; `repro.lua` | |
| The same: a box wider than the tooltip can run under a comparison tooltip on its right | not changed: only with bags on the left half of the screen; on the right it stays clear (pictured in game) | |