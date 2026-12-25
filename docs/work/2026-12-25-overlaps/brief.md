# Brief: nothing lies over anything in the vendor window
Asked by Krowi ("I know things were overlapping"), after the clean-up for 0.32. Source: *Known debt* in `CLAUDE.md` and the screenshots of 2026-12-24.
Status: signed (agent, 2026-12-25)

## What you want and why
In Vendorer's windows some controls lie on top of others, so a player cannot read or click them. On Vendorer's own tabs and in its Auto Sell List window, no control or text may cover another, with Krowi's Extended Vendor UI and without it.

## Done when
1. On the Ignore List and Junk List tabs both search boxes, the one over the left list and the one over the right, are free. The vendor's filter menu, and with the Extended Vendor UI its filter menu, search box and gear, do not show there (one exception under *Decisions*). Evidence: in game, an overlap check over every shown control, and before and after pictures.
2. On those tabs no button of the Merchant tab lies over a list: Blizzard's button that sells all junk, and the repair buttons, also right after the player's money changes. Evidence: `repro.lua`; in game for the first.
3. With the Extended Vendor UI, those tabs show no empty boxes under the lists; the lists end just above the money, as the Buyback tab does. Without it the lists keep their height. Evidence: pictures.
4. The Merchant and Buyback tabs look as before, also after a visit to a list tab: everything hidden there is back. Evidence: `repro.lua`, pictures.
5. In the Auto Sell List window the hint text (left-click, right-click) and the search box are both free, at the vendor and next to the settings. Evidence: as 1.

## Root cause
- **1 to 3:** the two list tabs run Blizzard's update of the Merchant tab first and then hide parts of it by name. The list of names misses the filter menu, the sell-junk button and what the Extended Vendor UI added since. Blizzard also shows the repair buttons by themselves when money changes (`MerchantFrame_OnEvent`), without the update.
- **5:** the window reserves 36 px between its title and its list; the text takes two lines and the search box one.

## Decisions
Krowi sees before and after pictures of every visual change before the merge. Decided by the session:
- The hidden controls act on what the vendor sells, which the list tabs do not show, so hiding them loses nothing there. Selling all junk stays on the Merchant tab.
- The hint text stays above the search box. The Auto Sell List window keeps its size; its list starts 22 px lower.
- Money, and the currencies of the vendor, stay visible on every tab.
- The Extended Vendor UI is not changed: it shows its parts again itself on the Merchant tab. An older version that lacks one of them is left alone for that one.
- While a list tab is open and the player switches the gear on in the Extended Vendor UI's settings, it can show until the next update of the window; accepted. Its filter menu and search box have no such setting.
- An overlap is two shown controls, or the hint text and a control, that share more than 1 px in both directions. Touching edges and what belongs to one control (the cross in a search box) are none.
- Blizzard's own Buyback tab can show the repair buttons after a money change; that is Blizzard's and stays.
- Repair mode (the hammer cursor) that is on when the player opens a list tab stays on, as on Blizzard's Buyback tab.
- The hint has room for three lines. In a language where it takes more it is cut off, never laid over the search box. No translation exists yet.
- The list scrolls, so 22 px less only shows less of it at once.

Brief check: 2026-12-25, Sonnet, 39 cases, 2 conflicts, 9 gaps: all answered in the text.

## Rollout
1. A pull request into `main`, merged by the session once the review is clean and Krowi has seen the pictures.
2. The release, later and on Krowi's go.

## Undo
Revert the PR's merge commit on `main`. Nothing is live for players until a release; a local client gets the old code back with `Deploy.ps1`.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint, hooks on Blizzard frames, protected calls: one new post-hook, on `MerchantFrame_UpdateRepairButtons`; it only hides, as the existing hooks do. The Extended Vendor UI already hides the same filter menu.
- Every client the TOC claims (Retail only), locales, saved variables, embedded libraries, data snapshots: checked, no change.

### Rules nothing enforces
The review before the merge, and Krowi's look.

## Needs you
A look at the before and after pictures.

## Out of scope
- `KrowiV_JunkListFrame`, a separate junk list window that no code ever shows.
- The release.
