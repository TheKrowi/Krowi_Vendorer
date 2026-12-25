# Brief: the item tooltip says again whether an item is junk
Asked by Krowi (2026-12-25): "Fix the tooltip but only if it does not add taint." Source: *Known debt* in `CLAUDE.md`.
Status: signed (agent, 2026-12-25)

## What you want and why
The Auto Sell settings have a Tooltip tab that does nothing since Dragonflight. Hovering an item in the bags must say again whether the addon counts it as junk, without the addon leaving any taint on Blizzard's tooltip.

## Done when
1. Hovering an item in the bags (exceptions under *Decisions*) shows a small box of the addon's own under the tooltip (above it where there is no room, beside it where neither fits), with the addon's name and "This item is junk" or "This item is not junk". It goes when the tooltip goes or shows something else. The Tooltip tab's setting decides how much: None (nothing), Basic (the default: the verdict), Rules (each rule that is on, with its result, too), Detailed (each condition with its result too). Evidence: `repro.lua`; in game, a picture per level.
2. The verdict is what the auto sell list does with the item: the Ignore List comes first (not junk), then the Junk List (junk), then the rules. Evidence: `repro.lua`; in game, both compared for every bag slot that gets lines.
3. **No taint.** In game with every other addon off, after hovering every bag slot at every level: no field of `GameTooltip` and no global of its lines is marked as written by Krowi_Vendorer, whatever `main` shows, and there is no Lua error or blocked action. Evidence: a sweep with `issecurevariable`; the same sweep on `main` tells whether a mark is new.
4. In a place where the game keeps item data secret, no box shows and there is no error. Evidence: `repro.lua` only.

If 3 fails and no way without taint is found, nothing is merged and Krowi hears why.

## Root cause
- The lines are added only when the game's major version is 10 (`addon.IsDragonflightRetail`).
- Behind that, the code reads `profile.Tooltip.ShowAutoSellRules`, a setting that does not exist, so it would give an error on every hover.
- The verdict looked at the rules only, not at the two lists.

## Decisions
- **The lines have a box of their own; Blizzard's tooltip is only read.** The first version added them to `GameTooltip` through `TooltipDataProcessor.AddTooltipPostCall`, Blizzard's own way in for addons. Measured in game, every line the tooltip first needed for the addon kept its mark (94 names `GameTooltipTextLeft<n>` and `Right<n>`), so it was dropped.
- The post-call stays, only to learn which item shows. No line, field, script or hook on `GameTooltip`, and no `Show` or `Hide`; the box's own `OnUpdate` sees when to go.
- Only `GameTooltip`, and only an item in a bag or the bank: a link in chat, an item for sale and a worn item get no lines, as before.
- Basic stays the default, so every player who has not chosen None sees the lines after the update. The changelog says so.
- On the Ignore List or Junk List, the levels Rules and Detailed name that list instead of the rules.
- An item the game has no data for (a keystone), or none yet, gets no lines; the next hover or refresh adds them. A caged pet has a tooltip of its own and gets none. A type without a name reads "Unknown" instead of giving an error.
- An item without a sell price can be junk too: the auto sell list shows it as well, to destroy.
- A bank item gets the verdict it would have in the bags. Bank, vendor and combat take the same path and are not measured apart.
- Without any rule that is on, Rules and Detailed show the verdict only. A changed setting or list shows at the next hover or refresh.
- Item data is used only when the tooltip's data and its item id are both readable; the item calls behind it return no secret values in 12.1.7 (Blizzard's API documentation).
- "Type is", "Quality is", "Unknown" and their like stay English, as they were; the two verdicts become translatable.
- `securecall` around the added lines is not used: it takes no taint away.

Brief check: 2026-12-25, Sonnet, 41 cases, 7 conflicts, 11 gaps: all answered in the text.

## Rollout
1. A pull request into `main`, merged by the session once the measurement and the taint review are clean and Krowi has seen the pictures.
2. The release, later and on Krowi's go.

## Undo
Revert the PR's merge commit on `main`. A player who does not want the lines sets the level to None.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: the subject of this work, see *Done when* 3 and 4.
- Locales: two new English texts; the German file holds no translation yet.
- Every client the TOC claims (Retail only), saved variables, embedded libraries, data snapshots: checked, no change.

### Rules nothing enforces
The review before the merge, and Krowi's look.

## Needs you
A look at the pictures.

## Out of scope
- The Debug setting "Show auto-sell rules in item tooltips", which really adds raw item data at the levels Rules and Detailed. It only adds lines too.
- The release.