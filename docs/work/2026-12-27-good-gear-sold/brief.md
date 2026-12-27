# Brief: rules and the auto sell list never sell gear the player means to keep
Asked by Krowi (maintainer), 2026-12-27, about [issue 31](https://github.com/TheKrowi/Krowi_Vendorer/issues/31): "You should look at it." [Issue 26](https://github.com/TheKrowi/Krowi_Vendorer/issues/26) (its reporter: Krowi) was found to have the same outcome and is fixed with it.
Status: signed (agent, 2026-12-27)

## What you want and why
In a Timewalking dungeon the game scales the player's gear down. A rule such as "item level below 300" can then match everything worn or carried, and a vendor on a mount sells it all. The other way to lose gear: ignoring an item in the auto sell list takes away one row, while a second one of it stays on the list and Sell All Items sells it. Neither may happen in 0.33.

## Done when
"Scaled down" means: the player is in a Timewalking dungeon or raid (difficulty 24, 33 or 151), or the player's effective level is below the real level, as in Party Sync.

1. While scaled down, a condition "item level `<`, `<=` or `==` a number" is not met, whatever level the game gives for the item, so a rule with one sells nothing. Evidence: `repro.lua`.
2. While scaled down, `>=` and `>` work as before, Unusable Equipment included, which has "item level > 1". Rules without an item level condition work as before. Evidence: `repro.lua`.
3. When not scaled down, every condition gives the result it gave before. Evidence: `repro.lua`; in game, the auto sell list holds the same items as before the fix.
4. The item tooltip (Rules and Detailed) agrees with the list, and while scaled down its Detailed line for such a condition says that it is never met then. The Rules level shows the rule as not selling, without a reason, as for any rule. Evidence: `repro.lua`.
5. Ignoring an item in the auto sell list takes every row of that item off the list at once, also the rows a search hides, and Sell All Items started after it does not sell it. Evidence: `repro.lua`; in game.
6. Adding an item to the ignore list or the junk list from the left list of its tab takes every row of that item off that left list, and adds one row on the right. Evidence: `repro.lua`.

## Root cause
- **31:** `addon.GetItemInfo` (`Globals.lua:32`) takes the item level of `C_Item.GetItemInfo(link)`, and `ItemLevel_Func` (`Objects/CriteriaType.lua`) compares it as it is. That this level is scaled inside Timewalking is the reporter's finding of 2023. It could not be measured: it takes a dungeon with other players. Blizzard's API files and warcraft.wiki.gg do not say which call scales.
- **26:** `ItemOnClick` (`GUI/AutoSellListFrame/AutoSellListFrameMixin.lua`) and `LeftItemOnClick` (`GUI/ItemList/ItemListFrame.lua`) remove the clicked row only, though the ignore and junk lists hold item ids, so every stack of the item is meant.

## Decisions
Decided by the session:
- The fix does not rely on which call scales: while scaled down no upper limit on the item level is trusted. The cost: in a Timewalking dungeon such a rule sells nothing until the player is out. Selling too little there is the safe side.
- `>=` and `>` stay: scaling down only lowers a level, so an item that is above the number scaled is above it unscaled too.
- Scaling up (some battlegrounds) can only make an upper limit match less. A lower limit can then match more; nobody reported it, and it is left out.
- The text on the rule page does not change. The tooltip says why.
- A row the player clicks to ignore is matched by item id, as the saved lists are. A row moved back by a right click on the right list still adds one row on the left, until the list is made anew.
- A sale that is already running goes on with the rows it started with, as before, also when an item is ignored or scaling starts during it. It is over in seconds.
- A list made before scaling started was made with the real levels, so its rows are right and may be sold. A list made while scaled down stays short until it is made anew (the bags change or the window opens again).
- An item ignored or put on the junk list from its own tab already makes the auto sell list anew; that stays.
- The five operators above are all the addon has.

Brief check: 2026-12-27, Sonnet, 44 cases, 4 conflicts, 6 gaps: all answered in the text, none for Krowi

## Rollout
1. A pull request into `main`, merged by the session: no new or moved control, one tooltip text, and rows that go when their item is ignored.
2. The release (0.33), on Krowi's go. **Gated.**

## Undo
Revert the merge commit. Nothing is saved differently.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: selling is irreversible for the player in part; both changes only make it sell less.
- Saved variables, Blizzard frames, embedded libraries, other clients: checked, no change.
- Taint, secret values: `GetInstanceInfo`, `UnitLevel` and `UnitEffectiveLevel` are only read, and Blizzard's API files mark none of their returns as secret.
- Locales: one new text in `enUS.lua`; `deDE.lua` is empty.

### Rules nothing enforces
None

## Needs you
The release.

## Out of scope
- The new rules page and conditions. "Item level against worn" must follow check 1 when it is built.
- A right click that puts an item back on the left list as one row.