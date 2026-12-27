# Brief: auto sell rules that do what their page says
Asked by Krowi (maintainer), 2026-12-27, after going through [the audit of the auto sell rules](https://claude.ai/artifact/UXFxKfYnwgNyJeYmw468XX): "All looks fine as suggested or recommended, and the things we settled on."
Source: the audit's *Bugs to fix first* and *A new rule matches everything*. This is step 1 of its recommended order.
Status: done (merged 2026-12-27, PR 53)

## What you want and why
A rule should sell what its page says and nothing else. Today unticking a sub type changes nothing, one combination of item types breaks the addon at every login, Unusable Equipment cannot be turned off, and a rule that was just added puts everything in the bags on the sell list. The fixes go to players before the new rules page, on the current page and in the current saved format.

## Done when
"Matches" means: an enabled, valid rule picks the item for the sell list, and the item tooltip says the same.

1. A sub type that is unticked no longer matches through that entry, while the other ticked ones still do. With none ticked the rule is not valid and matches nothing, as now. Evidence: `repro.lua`.
2. A rule may list the same item type more than once, in any order. It matches when any of the entries does: an entry whose *Select sub type* is off covers the whole type. No error when it is made, and none at login. Evidence: `repro.lua`, the login included.
3. After its last item type is deleted, a rule that still has a condition applies to all item types, as the page says. A rule saved in that state by an older version does so from the next login. Evidence: `repro.lua`.
4. A rule without item types and without conditions matches nothing, whether it was just added, was emptied, or was saved so by an older version. Evidence: `repro.lua`; in game.
5. The page of such an empty rule says that it sells nothing until an item type or condition is added, and no longer says that it applies to all items. The line goes once there is one, and comes back when the last is deleted. Evidence: `repro.lua` for when it shows; in game, a screenshot.
6. Unusable Equipment that a player turned off stays off after a reload or login, in the account rules and in the character rules, each with its own switch. It is on for a new player. Evidence: `repro.lua`; in game, over a reload.
7. A character that logs in with the addon for the first time gets Unusable Equipment, in its character rules, as the account rule stands: off when that is off. Evidence: `repro.lua`.
8. A rule damaged by the old faults works after a login without the player doing anything: its saved matching list is made anew from its item types. Evidence: `repro.lua` with saved rules of 0.32.

## Root cause
- **1, 2:** `MakeQuickItemTypes` (`Objects/AutoSellRule.lua:56-68`) adds every key of `SubTypes`, also those set to `false` by an untick (`SetSubItemType`, line 73). For a second entry of the same type it writes into the first one's value, which is `true` for a whole type (the error, line 63), and it keeps a first entry's sub types when the second is the whole type. At login the error comes from `PostLoad` (`Options/AutoSell.lua:489`), so the rest of the start-up in `Krowi_Vendorer.lua` does not run.
- **3:** with no item types left the matching list is an empty table, which `CheckRule` (`Data/AutoSell.lua:14`) reads as "no type allowed". It is saved with the rule, and at login only an item type's own table makes it anew.
- **4:** `CheckRule` returns true when nothing objected, and nothing does.
- **6:** `AddUnusableEquipmentRule` (`Options/AutoSell.lua:448`) sets `IsDisabled = false` on every load, with the comment "for now".

## Decisions
Krowi, 2026-12-27:
- An empty rule sells nothing ("That's okay.").
- Unusable Equipment is on for new players and stays off once turned off ("Home for new players.", dictated, read as "on"; told Krowi so).

Decided by the session:
- An empty rule is not marked invalid in red with "Check the errors below": there is no error, it is unfinished. It gets a line of its own, in the same red.
- The item tooltip leaves an empty rule out, as it does a disabled or invalid one.
- Check 3 can make a saved rule sell where it sold nothing since its last item type was deleted. The page has said all along that it applies to all items, the items show in the list first, and nothing is sold without a click. The changelog says so.
- Check 7: without it, someone who turned the rule off would find it on again on each new character.
- Characters that were logged in before keep the character rule's own switch, on, unless it was turned off in the last session before the update, as the old version left it. Turning off the account rule does not touch it: the two are separate until the new rules page, which has one switch with a choice per character. The changelog names both places.
- The saved format does not change. The derived fields go with the new saved format, the next step.

- "Empty" means no item type entry and no condition entry. An entry that is added but not filled in counts: the rule is then invalid, matches nothing and shows "Check the errors below", as now. So a rule shows one of the two lines, never both.
- The presets always have an item type or a condition, so checks 4 and 5 never reach them.
- Rules, Unusable Equipment included, are outside the profiles: switching or resetting a profile changes none of them.
- "For the first time" in check 7 means that the character has no Unusable Equipment rule saved. An on or off that is saved, also by 0.32, is kept.

Brief check: 2026-12-27, Sonnet, 48 cases, 4 conflicts, 6 gaps: all answered in the text, none for Krowi

## Rollout
1. A pull request into `main`, merged by the session once the review is clean and Krowi has seen the new line on the page.
2. The release (0.33), on Krowi's go. **Gated.**

## Undo
Revert the PR's merge commit on `main`. Nothing is live for players until the release; a local client gets the old code back with `Deploy.ps1`. Version 0.32 reads the rules this version saves, with its own faults: a rule that lists a type whole and then with sub types gives its login error again.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none in the rollout. In play, checks 1 and 4 only make selling stricter; checks 2 and 3 widen it to what the page says.
- Saved variables: same fields and meaning.
- Locales: one new text in `enUS.lua`; `deDE.lua` is empty.
- Taint, secret values, Blizzard frames, embedded libraries, data snapshots, other clients (Retail only): checked, no change.

### Rules nothing enforces
Krowi's look at the page and the review, before the merge.

## Needs you
- The look at the new line on the rule page.
- The release, when it is next.

## Out of scope
- The new rules page, the new saved format, dropping profiles, new conditions: the next steps of the audit.
- Which item level a rule compares ([issue 31](https://github.com/TheKrowi/Krowi_Vendorer/issues/31)): measured during the in-game test, a work item of its own if it is wrong.
- Item level texts such as `1e9`, and the presets' dropdowns that open but do nothing: gone with the new page.
