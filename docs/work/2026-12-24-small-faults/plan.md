# Plan: four small faults players can see
Brief: [brief.md](brief.md). Status: done

## Files that change
- `GUI/AutoSellListFrame/AutoSellListFrameMixin.lua`: the row click checks the slot; the tooltip goes.
- `GUI/MerchantFrame/MerchantFrame.lua`: the hooks hide only the lists whose tab is not open.
- `GUI/ScrollableList/ScrollableList.xml`: Blizzard's own `OnTextChanged` runs too.
- `_Packaging/Changelog.md`, `CLAUDE.md` (*Known debt*).

## Order of work
1. `repro.lua`, failing on `main`.
2. The fixes.
3. In game, on Retail, with Krowi's Extended Vendor UI and without.
4. Review, merge.

## Risks
The lists were refreshed by being hidden and shown; now only `BAG_UPDATE`, a click and opening the tab refresh them. A bag change must still reach the open list: the in-game test buys an item on the tab.

## Proof
- `& "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" docs\work\2026-12-24-small-faults\repro.lua`: every line PASS. On `main` before the fix: 10 of 21 fail.
- The two older `repro.lua` files: every line PASS.
- In game (Retail 12.1.7, 2026-12-24, at Wulmort Jinglepocket): 25 checks with Krowi's Extended Vendor UI and 25 without, all as wanted; the first run had one wrong expectation in the test itself (the character owns a second item whose name holds "snow"), corrected for the second. Two items swapped slots and the click on the old row sold nothing, a good row sold its item, the word and the cross follow the text, both tabs kept their search when an item was bought and when a row was clicked, and emptied it on leaving. Bags and the player's lists the same after as before (only the preset rules' ids differ, which every load makes anew), no Lua error.
- The row clicks and the tooltip were run through the rows' and the button's own scripts, not with the mouse.
- Taint: read by the session, not by `krowi:taint-reviewer`, which this session did not have. The two existing hooks do less and read `MerchantFrame.selectedTab`; no new hook, and no write on a Blizzard frame.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| `/code-review` medium: none | | |
| Seen in the pictures, older than this work: other controls cover the right search box on both tabs | left | `CLAUDE.md`, *Known debt* |
