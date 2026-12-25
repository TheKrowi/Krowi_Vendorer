# Plan: the item tooltip says again whether an item is junk
Brief: [brief.md](brief.md). Status: in progress

## Files that change
- `GUI/ItemTooltip/ItemTooltip.lua`: registers on every Retail, only adds lines, probes for secret values.
- `Data/AutoSell.lua`: the verdict looks at the two lists first; a type without a name gives no error.
- `Objects/CriteriaType.lua`: the same for a quality or slot without a name.
- `Krowi_Vendorer.lua`: the version check only the tooltip used goes.
- `Localization/enUS.lua`: the two verdicts.
- `_Packaging/Changelog.md`, `CLAUDE.md` (*Known debt*).

## Order of work
1. `repro.lua`, failing on `main`, and the fix.
2. The taint review by a separate reader, and `/code-review`.
3. In game on Retail with every other addon off: the taint sweep on `main` and on the fix. Then with Krowi's addons on: errors and pictures.
4. Krowi's look; merge; the new texts to CurseForge.

## Risks
`GameTooltip` starts with two lines; the game makes the others when they are first needed. A line first made for the addon could stay marked as the addon's. Only the sweep tells. If it is so, the lines go into a small tooltip of the addon's own below Blizzard's.

## Proof
- `& "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" docs\work\2026-12-25-tooltip\repro.lua`: 23 lines PASS; on `main` 17 of 23 fail.
- The four older `repro.lua` files: every line PASS.
- In game: to do.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| Taint review (a separate reader, on the kit's `taint-reviewer` instructions): no leak in the source; lines first made for the addon are the one open question | the sweep checks the lines' globals and objects | `GameTooltip_InsertFrame` anchors to a line, so a marked line could reach the #300 error |
| The same: "no Blizzard function" said too much, item getters are called | the comment, `CLAUDE.md`, the brief | |