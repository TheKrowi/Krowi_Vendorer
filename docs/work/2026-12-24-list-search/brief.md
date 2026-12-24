# Brief: the list search finds what is in the list now
Asked by the project's coordinator session, on the project's rule that sessions decide on code. Source: the in-game test of 0.31 on 2026-12-24.
Status: done, signed (agent, 2026-12-24)

## What you want and why
Vendorer's item lists (the auto sell list, and both sides of the ignore and junk lists) have a search box. It searches the items the list held when the vendor opened, not the items it holds now. An item that joined the list since is not found, a sold one comes back, and emptying the box restores the old list. The search must always work on the current list.

## Done when
1. Typing shows exactly the items now in the list whose name contains the text, in any case of plain English letters. Emptying the box shows the whole current list. Evidence: `repro.lua`; in game, two items bought with the vendor open.
2. A sold, destroyed or ignored item does not come back when the text changes. Evidence: `repro.lua`; in game, one item sold during a search.
3. The auto sell list, when it refreshes during a search (the bags changed), keeps the text and shows only the matches. Evidence: `repro.lua`; in game, an item bought during a search.
4. Whenever the box hides during a search (the vendor closes, another tab opens, the whole interface is hidden, or the bags change on the Ignore List or Junk List tab, see *Decisions*), it empties, as now, and the list shows all its rows when it is back. Evidence: `repro.lua`; in game.

## Root cause
`GUI/ScrollableList/ScrollableListMixin.lua:93`: the first text change keeps the list's collection of that moment in `TempCollection`, until the box hides. The game sends a first text change when the box first shows, often before the list is filled. Each refresh of a list starts with `Flush`, which gives the data provider a new table (`Blizzard_SharedXML/DataProvider.lua:267`), so the kept table is outdated from then on. `AppendListItem` and `RemoveListItem` do not know about a running search.

## Decisions
None for Krowi. Decided by the session:
- The list keeps all its items itself and shows the ones that match; a refresh, an added and a removed item go through both. The rows' look, order and scrolling stay as they are.
- Sell All Items and Sell 12 Items sell the rows shown, as they do now when a search is typed and nothing refreshed since. After a refresh they sold everything although the box still held a text; now they keep to what the player sees. An item that was missing from the search before is now shown, and so sold too. A sale never starts with a row the player does not see.
- A sale already running goes on with the rows shown when it started, whatever is typed since, so also with one a later search hides: as now.
- On the Ignore List and Junk List tabs a change of the bags still empties the search, as now: the addon hides and shows those lists on every update of the vendor window, and a hidden box empties. The box and the rows agree, so nothing misleads. Changing it means changing how the addon follows Blizzard's window, which is its own work (`CLAUDE.md`, *Known debt*).
- An item whose data the game still has to load joins the list when it is loaded, as now, and shows at once when it matches the text in the box. What happens when it left the bags or the list refreshed before it was loaded is as now (*Out of scope*).
- Capitals outside plain English letters match as before.

Brief check: 2026-12-24, Sonnet, 33 cases, 1 conflicts, 2 gaps: the conflict reworded, the gaps answered in the text. Run again: 51 cases, 1 conflicts, 2 gaps: the same. A third time: 44 cases, 0 conflicts, 1 gaps: answered in the text.

## Rollout
1. A pull request into `main`, merged by the session once the review is clean.
2. The release, later and on Krowi's go.

## Undo
Revert the PR's merge commit on `main`. Nothing is live for players until a release; a local client gets the old code back with `Deploy.ps1`.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none in the rollout. In play, selling follows the shown rows (*Decisions*).
- Taint, secret values, hooks on Blizzard frames, protected calls: the file touches only the addon's own frames, and no new call is added.
- Every client the TOC claims (Retail only), saved variables, locales, embedded libraries, data snapshots: checked, no change.

### Rules nothing enforces
The review before the merge.

## Needs you
None now. The release is asked for when it is next.

## Out of scope
- A click on a row sells what is in its bag slot without checking the item (`CLAUDE.md`, *Known debt*).
- An item still loading when it leaves the bags, or when the list refreshes, can join late or twice, until the next refresh. The sell loop checks each slot before it sells.
- The word "Search" stays visible under the typed text; a change of look needs Krowi's eye.
- The release.
