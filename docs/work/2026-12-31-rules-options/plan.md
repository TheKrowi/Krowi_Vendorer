# Plan: One list of auto sell rules, in the shared options window
Brief: [brief.md](brief.md). Status: building

## Files that change
- `Libs/`: Krowi_Util to its unreleased `main` (`SavedData/`), Krowi_Options 2.2 new, the four Ace settings libraries gone.
- `Settings/` (new): the settings, the owner of `KrowiV_SavedData`, the two migration steps.
- `Objects/AutoSellRule.lua`, `Data/Rules.lua` (new), `Data/AutoSell.lua`: a rule's shape, the one list with its switches, the matching.
- `Options/Window/` (new) in place of the AceConfig pages.
- `GUI/`, `Icon.lua`, `Globals.lua`, `Krowi_Vendorer.lua`: read the new settings and saved data.
- `Localization/enUS.lua`, `deDE.lua`; `CLAUDE.md`; `_Packaging/Changelog.md`.

## Order of work
1. Saving, conversion, rules and matching, with `test-conversion.lua`.
2. The options window, with `test-window.lua`.
3. Taint review, then Krowi looks at it on Retail.
4. German texts, the full check in game, code review.
5. Krowi_Util 2.10 released, submodule moved to it, merge, strings to CurseForge.

## Risks
- Selling something 0.33 kept: the comparison runs 0.33's own code next to the new one, item by item.
- Krowi's own rules lost in a try of the conversion: `SavedVariables\Krowi_Vendorer.lua` and its `.bak` are copied aside with the client closed, and put back before each new try.
- Krowi_Util's `SavedData/` has never run in the game: it does here first, before its release.

## Proof
- `git archive 38e5de7 Objects Data Options Globals.lua Krowi_Vendorer.lua` into a folder, then `lua51\lua.exe docs\work\2026-12-31-rules-options\test-conversion.lua <folder>`: 848 of 848 pass (Done when 1 to 9).
- `lua51\lua.exe docs\work\2026-12-31-rules-options\test-window.lua`: 1156 of 1156 pass.
- The conversion on a copy of Krowi's own saved file: 4 rules, 49 ignored and 265 junk items and the settings carried over; 57,000 item checks over 38 characters, none different from 0.33.

## Follow-ups
None yet. After the beta: the four new conditions Krowi wants (item name, vendor price, transmog known, item level against worn), as a work item of its own.

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| Taint review: no new taint, no secret values. An item that loads at once emptied the bag list in the middle of its reading | `Options/Window/BagItems.lua` | A load callback can run inside the call that asks for it: let it set a flag, never change what the caller is filling |
| Taint review: an item that cannot load was asked for without end | `Options/Window/BagItems.lua` | An item's load callback also runs on failure: read its second argument |
| Taint review: a rule change read the bags for a list the vendor had closed | `Options/Window/Window.lua` | `IsShown` stays true under a hidden parent, `IsVisible` does not |
| Taint review: the About links open a `StaticPopup`, as in 0.33 | not here | Belongs in Krowi_PopupDialog |