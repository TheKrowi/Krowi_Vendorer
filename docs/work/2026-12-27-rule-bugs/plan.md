# Plan: auto sell rules that do what their page says
Brief: [brief.md](brief.md). Status: in work

## Files that change
- `Objects/AutoSellRule.lua`: `MakeQuickItemTypes` rewritten, `IsEmpty` new.
- `Data/AutoSell.lua`: an empty rule matches nothing, in the list and in the tooltip.
- `Options/AutoSell.lua`: the empty rule's line, Unusable Equipment keeps its switch, the matching lists made anew at login.
- `Localization/enUS.lua`, `_Packaging/Changelog.md`, `CLAUDE.md`.
- `docs/work/2026-12-25-tooltip/repro.lua`: its stand-in for the rule object gets `IsEmpty`.

## Order of work
1. `repro.lua`, failing on `main`.
2. The fixes.
3. Review.
4. In game, on Retail, once the client is free; Krowi's look at the new line.
5. Merge, export the new text to CurseForge.

## Risks
- A wrong matching list sells the wrong items: `repro.lua` checks the list and the tooltip against each other for every case, through the page's own controls.
- Rules saved by 0.32: `repro.lua` logs in on such rules, good ones included.

## Proof
- `& "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" docs\work\2026-12-27-rule-bugs\repro.lua`: every line PASS. On `main` before the fix: 18 of 48 fail.
- The older `repro*.lua` files: every line PASS.
- In game: to do.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
