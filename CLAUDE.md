# CLAUDE.md

Krowi's Vendorer (prefix `KrowiV`, acronym `KV`) is a World of Warcraft addon in Lua 5.1 + WoW XML that adds to the merchant frame: an auto-sell list driven by user rules, a junk list, an ignore list and auto-repair. The workspace-wide rules (tooling traps, the game loop, taint, git, release safety, how Krowi wants choices presented) load from `../CLAUDE.md` and `Krowi_ClaudeKit/WowAddons.md`; this file adds only what is specific to this repo.

There is no build or lint step; two headless tests cover the rules and the options window (Architecture, `Options/Window/`), the game is the harness for the rest. The `krowi` plugin (enabled in `.claude/settings.json`) syntax-checks every edited `.lua` with Lua 5.1 and guards the known tooling traps. The repo is public, but `.claude/settings.json` points at the private kit by absolute path, so the plugin loads only on Krowi's machine; that is intended.

## Clients and loading

- One TOC, `Krowi_Vendorer.toc`, Retail only: `## Interface: 120107` (12.1.7). No Classic support.
- `## LoadWith: Blizzard_MerchantFrame`; saved variables `KrowiV_Settings, KrowiV_SavedData` (account-wide), and `KrowiV_Options`, 0.33's AceDB, read once by the conversion. A new saved variable must be added to that line or it is lost on logout.
- Load order is the TOC: `Libs\Files.xml` (submodules, then bundled Ace libs, then `Libs.lua`), `Localization\Files.xml`, `Krowi_Vendorer.lua`, `Globals.lua`, `Objects\Files.xml`, `Settings\Files.xml`, `Data\Files.xml`, `Options\Files.xml`, `Libs\Krowi_Util\Icon.lua`, `Icon.lua`, `GUI\Files.xml`. A file only sees what earlier files defined, and a new `.lua` must be listed in its folder's `Files.xml` or it never loads.
- Boot is a single `ADDON_LOADED` for `Krowi_Vendorer` in `Krowi_Vendorer.lua`: `Objects.ItemType.Load()`, `addon.Settings.Migrations.Load()` (saved data and settings, converted when they are of an older version), `addon.Icon.LoadFromSettings()`, `addon.GUI.ItemTooltip.Load()`. `MERCHANT_SHOW` is handled only by `Data/AutoRepair.lua`.

## Libraries

- Submodules under `Libs/`: `Krowi_Util`, `Krowi_Menu`, `Krowi_PopupDialog`, `Krowi_Options` (develop and release them in `../Krowi_Libraries/<lib>`, never here). Bundled, not submodules: CallbackHandler, LibDataBroker, LibDBIcon. LibStub and AceLocale come from Krowi_Util.
- `Libs/Libs.lua` calls `KROWI_LIBMAN:NewAddon(...)`, which sets `addon.Util` (Krowi_Util_2), `addon.Metadata` (TOC fields) and `addon.Localization`. Krowi_Util's `Icon.lua`, loaded into this addon's namespace, sets `addon.Icon`; it reads an AceDB, which `Icon.lua` stands in for from the settings. Krowi_Menu is loaded but unused; `addon.MenuBuilder` is never set.

## Architecture

- `Settings/`: `Declarations.lua` (every setting: key, type, default), `SavedData.lua` (the owner of `KrowiV_SavedData`, the only code that touches that global), `Migrations.lua` (one step per format, run once; when a step fails or the data is of a newer version `Migrations.OnHold` is set and no rule sells). The store, owners and runner are Krowi_Util's `SavedData/`. A saved table's format never changes without a step here.
- `Objects/`: enums and value objects built with `addon.Util.Enum2{...}` (EqualityOperator, ItemQuality, InventoryType, ItemType, CriteriaType, TooltipDetail; their numbers are saved, so never change one) and `AutoSellRule` (create, modify, validate and match functions for plain rule tables).
- **Rules are plain tables in saved data**, one list for the account (`SellRules`): `{Id, Name, IsEnabled, ItemTypes[], Conditions[]}`. `IsEnabled` is the account's switch; a character's own choice is in `CharacterList[UnitGUID("player")].RuleSwitches[rule.Id]` (nil follows the account). `Data/Rules.lua` is the only way to list, switch, add or remove them, and calls `OnChange` listeners. Presets (Junk, Artifact Relic, Unusable Equipment) are code there, only their switches are saved; Unusable Equipment is made from `Data/AutoSell.lua`'s class matrix. A rule without item types and conditions matches nothing.
- Evaluation (`Data/AutoSell.lua`): a rule matches when its item type matches and every condition passes; an item is sold when any rule that is on for this character matches. The sell list (`GUI/AutoSellListFrame/AutoSellListFrameMixin.lua`) scans the bags, skips `IgnoredItems`, always includes `JunkItems`, and applies the rules otherwise.
- Selling is started only by the player (the Sell All / Sell 12 buttons, or a click on a row): rounds of up to 5 `C_Container.UseContainerItem` calls, re-evaluated every 0.2 s by `C_Timer.After`; unsellable items go through confirmation popups that destroy them.
- Auto-repair (`Data/AutoRepair.lua`) is a coroutine: guild funds first, personal funds when the guild bank cannot pay.
- `GUI/MerchantFrame/MerchantFrame.lua` reshapes Blizzard's merchant frame: `hooksecurefunc` on `MerchantFrame_UpdateMerchantInfo`, `MerchantFrame_UpdateBuybackInfo` and `MerchantFrame:Show`, two extra tabs (`MerchantFrameTab3`/`4`, bumping `MerchantFrame.numTabs`), frame resizing and embedded junk/ignore lists. It yields to Krowi's Extended Vendor UI when `KrowiEVU_MerchantItemsContainer` exists.
- `Options/Window/`: the addon's tab in the window all Krowi addons share (Krowi_Options). `Sections.lua` lists the sections, `RulePages.lua` makes the rule lists and pages, `BagItems.lua` their lists of bag items, `SettingsPage.lua` the one page in Blizzard's Settings. The rows are read again on every change, so options are made once and kept, and a table row's `Key` holds every text it shows. Headless checks: `docs/work/2026-12-31-rules-options/test-window.lua` and `test-conversion.lua`.

## Taint-sensitive areas

Everything in `GUI/MerchantFrame/`, the sell and destroy loop, and the item tooltip post-call touch Blizzard frames or protected actions. The post-call only reads `GameTooltip` and shows its lines in a tooltip of the addon's own: a line that `AddLine` first makes on `GameTooltip` stays marked as the addon's (measured, `docs/work/2026-12-25-tooltip`). Run the `krowi:taint-reviewer` agent after changing any of them. Existing debt there: accidental globals `StartEventDrivenSellLoop`, `ProcessDestroyQueue`, `TriggerSellRound` and `EvaluateSellRound` in `AutoSellListFrameMixin.lua`, and the unprefixed popup keys `CONFIRM_CURSOR_CLEAR` and `CONFIRM_DESTROY_ITEM`; addon code calls `MerchantFrame_UpdateMerchantInfo()` itself.

## Localization

`Localization/enUS.lua`, `deDE.lua` (empty) and `Shared.lua`. In `enUS.lua` the code is above the `AUTOGENTOKEN` marker (line 4) and the CurseForge export below it; 0.29 appended its new string at the end of the file. New strings go below the marker; a merged work item's new strings then go to CurseForge with `krowi:localization`, without asking (`Krowi_ClaudeKit/WowPlaybook.md`, *Standing permissions*). `Shared.lua` aliases Blizzard global strings and finally sets `addon.L`.

## Code style

Match the file you are editing; this repo's style is older than Krowi_AchievementFilter's and must not be converted to it:

- 4-space indentation (except `GUI/MerchantFrame/MerchantFrame.lua`, which uses tabs).
- Statements end with `;` in the older files (`Krowi_Vendorer.lua`, `Options/`, `Objects/`, `GUI/`); the localization files and the Krowi_Util code do not.
- Double quotes, except `Localization/Shared.lua` (single quotes).
- Line 1 is `-- [[ Namespaces ]] --`, then `local _, addon = ...;`. Sections use `do -- [[ Name ]]` blocks.
- Module tables are PascalCase on `addon.*` with a camelCase local alias; functions PascalCase, locals camelCase; globals, mixins and templates `KrowiV_<Name>`.
- CRLF on disk (LF in git, `core.autocrlf=true`), no BOM, no final newline. `.vscode/settings.json` lists the globals the Lua language server accepts. The Ketho WoW API extension writes the `Lua.runtime.*` and `Lua.workspace.library` keys there and adds or prunes WoW API globals itself, so add only addon and library globals by hand.
- Do not restyle lines you are not otherwise changing.

## Testing in game

Before an in-game check, run the kit's `Deploy.ps1 -WhatIf` and deploy, then `/reload` and `Read-GameErrors.ps1` (see `WowAddons.md`, Closing the loop with the game). Open a merchant to exercise everything; selling and destroying are real actions, so test with junk.

## Git and release

- `main` is the only long-lived branch and the release branch. Releases 0.24 to 0.28 were cut on `dev` and merged to `main` through PRs, 0.29 directly on `main`; `dev` was merged into `main` and removed on 2026-10-18. Branch new work from `main` and open PRs against it.
- Release only with the plugin's `krowi:release` skill; releases are cut on `main`.
- Vendorer ships as beta, `--stability beta`: every upload from 0.24 to 0.29 is a Beta file on CurseForge and a pre-release on GitHub. It has never been released as stable.
- Branches `master`, `new-rules-window` (unmerged, 2023) and `10-auto-repair-when-visiting-vendor` (merged) are old.

## Known debt (verified 2026-10-14)

- The sell loop handles `BAG_UPDATE_DELAYED` but never registers it, so only the 0.2 s timer drives it.
- The Ignore List and Junk List tabs hide the Merchant tab's controls by name (`HideMerchantInfo` in `GUI/MerchantFrame/MerchantFrame.lua`): a control Blizzard or Krowi's Extended Vendor UI adds there later shows over the lists until its name is added.
- `JunkListFrameMixin.lua` and `IgnoreListFrameMixin.lua` keep one file-level `frame` that every frame's `OnLoad` overwrites.
- Four texts used in code are missing from `enUS.lua`, so they cannot be translated: the list hints ("Left-click an item to add it to the ignore list." and its like). `enUS.lua` also keeps 9 texts no code uses.
- The unfinished Auto Junk (junk by instance) and vendor grid code was removed on 2026-12-24; the last commit that holds it is `17b34eb`.