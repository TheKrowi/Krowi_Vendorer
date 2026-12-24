# Brief: four small faults players can see
Asked by the project's coordinator session, on the project's rule that sessions decide on code. Source: *Known debt* in `CLAUDE.md`, found during the tests of 0.31 and the clean-up after it.
Status: done, signed (agent, 2026-12-24)

## What you want and why
Four faults in the item lists should be gone before 0.32: a click that can sell the wrong item, a search that is lost while you use it, a search box that is hard to read, and a tooltip that promises what does not exist.

## Done when
1. At a vendor, a left-click on a row of the auto sell list sells the item of that row, or nothing. When the bag slot no longer holds that item (another item is in it, or none), nothing is sold, no question opens, and the list refreshes, as it does when the bags change. An equal item in the slot counts as the item (*Decisions*). Evidence: `repro.lua`; in game, an item moved while its row was still in the list.
2. On the Ignore List and Junk List tabs, the text in both search boxes stays, and the lists keep showing only the matches, while that tab is open: when the bags change, and when a row is clicked to add or remove an item. Evidence: `repro.lua`; in game, an item bought during a search on the tab.
3. Leaving such a tab (another tab, or closing the vendor) empties its search boxes, as now. Evidence: `repro.lua` for which list hides; in game.
4. The grey word "Search" shows only in an empty search box, in all item lists. Evidence: in game.
5. Pointing at Sell All Items shows no tooltip, as at Sell 12 Items. Evidence: in game.

## Root cause
- **1:** `ItemOnClick` in `GUI/AutoSellListFrame/AutoSellListFrameMixin.lua` uses the bag slot the row was made with, without looking what is in it. The list follows the bags 0.1 s late, and later when item data has to load.
- **2:** `GUI/MerchantFrame/MerchantFrame.lua` hooks both of Blizzard's update functions and hides both lists there, also the one of the open tab, which it shows again right after. A search box empties when it hides.
- **4:** `ScrollableList.xml` replaces the `OnTextChanged` of Blizzard's `SearchBoxTemplate`, which hides the word and shows the clear button.
- **5:** the tooltip was a sketch: its Shift-click was never made, and its last line is a note to the developer.

## Decisions
None for Krowi. Decided by the session:
- A click that sells nothing gives no message: the row disappears or moves, which says enough.
- An item is recognised by its item link, as the sell loop and the destroy question do. A row whose slot now holds an equal item (same link) sells that one: the player cannot tell them apart.
- While the slot still holds the item, a click on a row whose item is locked, or that no vendor buys, does what it does now. So does a right-click (ignore), which goes by the item and not by the slot.
- The list of the open tab stays visible during an update of the vendor window; the other list is hidden. When the bags change, the list refreshes itself, as now. Its scroll position on a refresh stays as now. The auto sell list already keeps its search on a refresh ([2026-12-24-list-search](../2026-12-24-list-search/brief.md)); a refresh after a click does the same, and an item that loads late shows only when it matches.
- Fixing 4 also brings back the small cross that empties the box, which is part of Blizzard's search box. It shows while the box has text or the cursor is in it. The word shows in every empty box, also with the cursor in it, as in Blizzard's own.
- The Shift-click is not built: Sell 12 Items does the same.

Brief check: 2026-12-24, Sonnet, 34 cases, 3 conflicts, 4 gaps: all answered in the text; an item that loads late or twice stays out of scope.

## Rollout
1. A pull request into `main`, merged by the session once the review is clean.
2. The release, later and on Krowi's go.

## Undo
Revert the PR's merge commit on `main`. Nothing is live for players until a release; a local client gets the old code back with `Deploy.ps1`.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none in the rollout. In play, check 1 only makes selling stricter.
- Taint, hooks on Blizzard frames, protected calls: the two existing hooks on `MerchantFrame_Update*` stay and do less; they read `MerchantFrame.selectedTab`, as one of them already does. No new hook, no new write on a Blizzard frame.
- Every client the TOC claims (Retail only), saved variables, embedded libraries, data snapshots: checked, no change. Locales: the removed tooltip was never translated.

### Rules nothing enforces
The review before the merge.

## Needs you
None now. The release is asked for when it is next.

## Out of scope
- The item tooltip lines ("This item is junk"), which do not run on the current game version.
- An item still loading when a list refreshes can join late or twice, until the next refresh.
- The release.
