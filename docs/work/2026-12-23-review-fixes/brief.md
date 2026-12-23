# Brief: Vendorer sells and destroys only what the player meant
Asked by Krowi. Source: a review of the addons on 2026-12-23, asked for together with its fixes.
Status: done, signed (agent, 2026-12-23)

## What you want and why
Selling could use or equip items after the vendor closed, Sell 12 Items could sell more than 12, the destroy question could destroy another item that had moved into the slot, and the list search missed a name when the player typed capitals. Each must do what its button or text says.

## Done when
1. Closing the vendor midway uses or equips nothing, and a left click in the list without a vendor does nothing. Evidence: `repro.lua`; in game, 8 of 25 sold and the other stacks stayed full. The click without a vendor is proven by `repro.lua` only.
2. Sell 12 Items sells at most 12, on a slow server too. Evidence: `repro.lua`; in game, 12 of 14 stacks.
3. The destroy question destroys the named item, or nothing when the slot holds another. Evidence: `repro.lua`; in game, both cases.
4. The list search ignores case. Evidence: `repro.lua`; in game, "HOLIDAY" and "CheeseW".

## Root cause
`GUI/AutoSellListFrame/AutoSellListFrameMixin.lua`: the sell loop never checked for a vendor, and `C_Container.UseContainerItem` uses or equips an item without one; a round took a fixed number of items, whatever was left of the maximum; the loop walked the list's own table while selling removed rows from it; the question kept a bag and slot, not the item. `GUI/ScrollableList/ScrollableListMixin.lua` lowered the name but not the search text.

## Decisions
None for Krowi: each fix makes the addon do what its own text already says. Decided by the session, because each keeps the change small or does what the game already does:
- A fix merges when it ran in game; a part of it that could not be reached there is proven by its test alone, and *Done when* says so.
- A vendor closed and opened again during a run: the run stays stopped, the player starts a new one.
- A question to destroy an item may still show after the vendor closed: destroying needs no vendor, and the question asks first.
- Sell 12 reaches 12 on a slow server as long as enough items sell. An item offered to the vendor and still there after 10 checks is given up on and takes one of the 12 places, since a slow server can still sell it, so fewer can sell. Never more than 12.
- Selling pressed again during a run: ignored, with the message the addon already prints.
- An item no vendor buys, met in a sell run, gets a destroy question instead and does not count as sold until it is gone.
- The slot is empty at Yes: nothing is destroyed. Another stack with the same item link in that slot counts as the named item.
- Capitals outside plain English letters are matched as before: Lua's `lower` leaves them alone.

Brief check: 2026-12-23, Sonnet, 25 cases, 1 conflicts, 8 gaps: each fixed in the text or answered under *Decisions*. Run again on the revised text: 30 cases, 1 conflicts, 6 gaps: the conflict reworded, the gaps are behaviour this work does not touch (*Out of scope*)

## Rollout
1. A pull request into `main`, merged by the session once the review is clean.
2. The release, later and on Krowi's go.

## Undo
Revert the PR's merge commit on `main`. Nothing is live for players until a release; a local client gets the old code back with `Deploy.ps1`.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none in the rollout.
- `UseContainerItem` and `DeleteCursorItem` are protected in part and run from the same clicks and timers as before. Selling and destroying can't be undone in play: every change makes the addon do less, never more.
- Every client the TOC claims, other addons on the same frames, saved variables, locales, data snapshots: checked, no change beyond what is named above; no text shown in game changes.

### Rules nothing enforces
The review before the merge.

## Needs you
None now. The release is asked for when it is next.

## Out of scope
- What this work leaves as it was: the order and timing of destroy questions, also after the vendor closed or a No; a click on a row during a run, which sells that row on top of the run; what a run does after an item is skipped or while a question is open.
- The release.