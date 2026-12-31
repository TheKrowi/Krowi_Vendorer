# Brief: One list of auto sell rules, in the shared options window
Asked by Krowi (2026-12-27, going through the audit of the auto sell rules item by item; go to build the same day). Source: the audit of 2026-12-27.
Status: signed (agent, 2026-12-31)

## What you want and why
The rules are hard to follow: the account and each character have a list of their own, the presets stand in both, and "off" on a character never overrode the account. The settings sit on pages in the game's Settings window and in profiles. This makes one list of rules for the whole account, each with an on/off for the account that any character can override, gives the presets a page of their own, and moves everything into the options window that Krowi's other addons share. Rules and settings a player has now come along, once.

## Done when
Words: *the account's switch* is a rule's on/off for every character. *A character's switch* is that character's own on/off for it; without one the character follows the account. A rule is *on here* when the logged-in character's switch says so, or, without one, the account's. *Own rules* are the player's, *presets* the three that come with the addon.

**Rules**
1. An item is on the auto sell list when it is not ignored and either junk-listed or matched by at least one own rule or preset that is on here. An empty rule (no item types and no conditions) and a rule with an unfinished part (an item type or condition without a kind, a list of choices with nothing chosen, an item level condition without a comparison or a number) match nothing, as in 0.33. Either half alone is fine. Check 8 comes before this one. Evidence: headless.
2. A rule made with *Add New Rule* has its account switch on and no character switches. Deleting a rule asks first and removes every character's switch for it. Evidence: headless.
3. Presets: Junk and Artifact Relic start off, Unusable Equipment starts on, for a new player. Unusable Equipment is made for the class that is logged in, and stays off once its account switch is turned off, until the player turns it on. Evidence: headless, for all 13 classes.

**Saving**
4. The conversion runs once, at the first load of the new version. For every character saved in the 0.33 file, each item then sells exactly when it sold with 0.33. Evidence: headless; 0.33's own evaluation (from the release commit) and the new one give the same answer for every item, rule and character of the made-up files.
5. A 0.33 rule of the account keeps its switch; two equal ones are on when either was. A 0.33 rule of a character becomes a rule that is off for the account and, when it was on, on for that character. Rules with the same name, item types and conditions become one; a character that had it on gets a switch only when the account's is off. A character's rule whose name another, different rule already has gets the character's name behind it, and a number when that is taken too; the account's rules keep their names. Evidence: headless.
6. The settings come from the profile of the character that is logged in when the conversion succeeds; a character without one gets the Default profile's. Other profiles are not converted. The ignore list, junk list and the minimap icon's place are kept. Evidence: headless.
7. A new install, a file from before 0.33 (the same shape, with older leftovers in it) and a second run of the conversion all work; a second run changes nothing. Evidence: headless.
8. When the conversion fails, or the file is from a newer version, nothing is on the sell list, junk-listed items included, the chat says so once per load whatever the chat setting, the file keeps the old data, and the conversion is tried again at the next load. Evidence: headless.
9. Only what the player chose is saved: no counters, no made-up lookups, no presets' contents, no setting that equals its default, no character without a switch. Evidence: headless, the saved table is compared whole.

**The options window**
10. The minimap icon's and the addon compartment's right click, and a button on the addon's page in the game's Settings, open the window on the Vendorer tab. The old pages in Settings are gone. Evidence: headless and in game.
11. *Rules* lists the own rules with their name, the account's switch, this character's switch, and buttons to open and delete one; a rule with a problem shows it in red. Opening one shows its name, both switches, its item types with sub types, its conditions, and the items in the bags it matches now. Every part of a 0.33 rule can be made and changed there. Evidence: headless and in game.
12. *Preset Rules* lists the presets with the same two switches and a button to look at one. Its page shows in words what it sells, read-only, the items in the bags it matches now, and *Copy to My Rules*. Evidence: headless and in game.
13. *Sell Preview* lists the items in the bags that would sell now, with the rule that says so. It follows a change of a rule and of the bags while it is open. Evidence: headless and in game.
14. The other settings of 0.33 are there: auto repair (3), chat messages, tooltip detail, item details in the tooltip, minimap icon. Each explains itself, shows when it differs from its default and can be set back. A section's Defaults never touches an own rule or its switches; that of *Preset Rules* puts the account's switches back and removes this character's. Evidence: headless.
15. Every text of the addon's own the window shows (not the game's names for types, slots and qualities) is in `enUS.lua` and `deDE.lua`. Evidence: headless.
16. With other Krowi addons loaded the tabs work next to each other, and Escape closes the window. No errors in the game. Evidence: in game on Retail.

## Decisions
By Krowi, 2026-12-27:
- One list of rules, all account-wide; each has an on/off for the account, and each character can turn it on or off. A new rule starts on for the entire account.
- The presets stay, on a page of their own with on/off and a way to look at each in detail, and a button that copies one into the own rules.
- Unusable Equipment is on for new players and stays off once turned off. An empty rule sells nothing.
- Profiles go. Losing some settings is fine in beta, with one migration, done once.
- The saved data follows Krowi_AchievementFilter's system (now in Krowi_Util, `SavedData/`).

Decided by the session:
- **New names for the new shape.** `KrowiV_SavedData` gets `SellRules`, `PresetSwitches` and `CharacterList` and a `Version` of 2; `Rules` and `Characters` go once converted, `IgnoredItems` and `JunkItems` stay. 0.33 knows no version, so after going back to it the lists work and the rules start empty, where the old names in a new shape would give errors.
- **Settings in `KrowiV_Settings`,** a new saved variable. `KrowiV_Options` stays in the TOC so a player who returns months later is still converted, and is emptied once converted.
- **A character's click that equals the account's switch removes the character's own,** so the character follows the account again. A click on the account's switch leaves the characters' own switches alone. The page of a rule or preset shows the three choices by name, Same as Account, On and Off, and saves the one picked, also when it equals the account's today.
- **A character of 0.33 whose preset was off while the account's was on** follows the account, because it sold there in 0.33 too (4). The other way round gives that character its own "on".
- **A copy of a preset** is no new rule in the sense of *on for the entire account*: it would sell what the player has off. It takes the preset's two switches, with one exception: Unusable Equipment depends on the class, so its copy is off for the account, on for this character when the preset is on here, and has the class in its name.
- **Sell Preview replaces two buttons,** Open Inventory and Open Auto Sell List. The new window is too wide to put the sell list beside it on a normal screen, and the preview shows the same items inside it. The sell list beside a vendor stays as it is.
- **Choices with many answers** (sub types, qualities, slots) are check boxes in three columns under an All / None line, from what Krowi_Options 2.2 can draw; the library has no list with several choices.
- **Item slots and qualities show the game's own words** ("Head", "Poor") instead of the code's ("IndexHeadType"); slots the game gives one name (the two chest slots) become one check box that sets them together; a converted rule with one of the two keeps it until that box is clicked.
- **The numbers saved for a condition's kind, its comparison and the tooltip detail** keep their 0.33 values and get names in the code; new kinds take the next number.
- **AceConfig, AceGUI, AceDB, AceDBOptions leave the addon,** with nothing left that uses them.
- **While the conversion waits,** the rule pages show why instead of rules. Changes to the junk and ignore list are not saved then; the other settings work and are saved, at their defaults until the conversion succeeds.
- **Going back to 0.33 and up again:** the new rules are still there; what was made in 0.33 meanwhile is not converted.
- **Names:** an empty name is refused, two rules may have the same name when the player types it. A rule the addon names itself gets a free one, with a number behind it.
- **The items on a rule's page** are what the rule matches, on or off; an ignored one is there with a mark. *Sell Preview* names the first rule that matches, own rules first, or the junk list, and marks an item no vendor buys. All follow the bags, the rules and the two lists while they show.
- **Opening the window** when it is open keeps it open and shows this tab; it works in combat. A question it asks (deleting a rule) goes with the window, without deleting. A rule with a problem, a new empty one too, is red in the list.

Brief check: 2026-12-31, Sonnet, 99 cases, 8 conflicts, 18 gaps: answered in *Done when* and *Decisions*.

## Rollout
1. Build, prove headless, review for taint, show Krowi the pages on Retail (look first). Krowi's saved file is copied aside before the first start and put back before each new try of the conversion.
2. After Krowi's OK: German texts, the full check in game, code review.
3. Krowi_Util 2.10 is released (Krowi's go), the submodule moves to it, merge.
4. The new texts go to CurseForge. Texts no code uses any more are deleted there on Krowi's OK.
5. The Vendorer beta, on Krowi's go; "Profile Support" leaves the description there.

## Undo
Before the release: drop the branch. After it: 0.33 reads the ignore and junk lists; its rules start empty and its settings at their defaults, so a fix goes forward instead.

## Areas of concern
- Data leaving the machine, money: none. Irreversible: the conversion empties the old rules and settings on the player's machine, only after the new ones are made and checked (4 to 8).
- Selling is real: 4 and 8 guard against selling something 0.33 kept.
- Taint: the window is the library's own frame; opening it leaves the game's Settings open. The taint review runs.
- Clients: Retail only.

### Rules nothing enforces
Look first, before the full checks. The Krowi_Util pointer goes on `main` only after its release. A real saved file never goes into this public repo; the test files are made up.

## Needs you
- The look of the pages, in the game.
- The release of Krowi_Util 2.10, then of the beta.

## Out of scope
New conditions (item name, vendor price, transmog, item level against worn), import and export of rules, the sell list, ignore list and junk list windows, issue 19's remaining wishes.
