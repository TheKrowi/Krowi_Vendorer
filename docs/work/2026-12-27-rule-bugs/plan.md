# Plan: auto sell rules that do what their page says
Brief: [brief.md](brief.md). Status: done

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
- In game, Retail 12.1.7, 2026-12-27, build of `8d80512`, on the rules saved by the released version:
  - Check 4: the sell list held 5 of the 105 items in the bags, before and after an empty rule was added, and again after a reload with that rule saved.
  - Check 5: the red line shows on the empty rule, goes when an item type is added ("This rule is not valid" takes its place) and comes back when it is deleted. Clicked on the page, seen on captures.
  - Check 6: with both Unusable Equipment switches off, both are off after a reload. With the account one on again, it is on and the character's still off after the next.
  - Check 8, on real data: one saved account rule still matched three armor sub types that were unticked on its page. After the run its matching list was right; the other rules' lists did not change.
  - `Read-GameErrors.ps1` after the client closed: 0 errors of the addon. The saved rules were put back, compared by value with the copy made before.
- Krowi's look at the new line, from a screenshot, 2026-12-27: "looks ok".
- Issue 31: `C_Item.GetItemInfo(link)` gave the same item level as `GetDetailedItemLevelInfo` and `GetCurrentItemLevel` for all 32 pieces of equipment worn and in the bags (levels 1 to 341, crafted ones included). This was outside Timewalking; the issue is about a rule inside a Timewalking dungeon, so it is neither confirmed nor ruled out, and stays open for a work item of its own.

## Follow-ups
None. The new text is on CurseForge since the merge (2026-12-27). The release, 0.33, is asked for on its own.

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| None (`/code-review`, medium, 2026-12-27) | | |
