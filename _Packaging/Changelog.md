# Changelog
All notable changes to this project will be documented in this file.

## 0.34
### Added
- An options window of its own, shared with the other Krowi addons, with a search over all settings; the page in the game's Settings has a button that opens it
- Preset Rules has a page of its own: turn a preset on or off, see exactly what it sells, or copy it to your own rules to change it
- Sell Preview shows what in your bags would be sold right now, and which rule or list says so
- The page of a rule shows which items in your bags it matches

### Changed
- Account Rules and Character Rules are one list: a rule is on or off for your whole account, and each character can have its own choice. Your rules, lists and settings are brought over once, and sell the same items as before
- A rule that is empty or unfinished is shown in red in the list, with what is missing on its page
- Profiles are gone; the settings are the same for all your characters
- Krowi_Util library updated to 2.10

## 0.33 - 2026-12-31
### Fixed
- Deselecting a sub type in an auto sell rule now stops the rule from selling it
- A rule that lists the same item type twice no longer gives an error at every login, and sells what either of the two selects
- A rule without item types but with conditions applies to all item types again after you delete its last item type, as its page says
- Unusable Equipment stays off when you turn it off; Account Rules and Character Rules each have their own switch for it
- Auto sell rules for items below or at an item level no longer sell your gear in Timewalking and Party Sync, where item levels are scaled down
- Ignoring an item in the auto sell list also takes the other stacks of it off the list, so Sell All Items no longer sells them

### Changed
- A rule without item types and conditions sells nothing, and its page says so; before, a rule you just added put everything in your bags on the auto sell list
- Krowi_Util library updated to 2.9

## 0.32 - 2026-12-26
### Fixed
- Searching the item lists also finds items that were added after you opened the vendor
- Items you sold no longer come back in the item lists when you change the search
- The auto sell list keeps showing only what you searched for when your bags change
- The search on the Ignore List and Junk List tabs is no longer emptied when your bags change
- The word "Search" no longer stays visible under the text you type in the item lists
- Clicking an item in the auto sell list no longer sells another item that moved to its bag slot in the meantime
- Sell All Items no longer shows a tooltip about a Shift-click that does not exist
- The Ignore List and Junk List tabs no longer show the vendor's filter menu, repair buttons and sell junk button on top of the lists and their search boxes
- The Ignore List and Junk List tabs no longer show the filter menu, search box and empty boxes of Krowi's Extended Vendor UI
- The search box of the auto sell list no longer covers the help text above it
- Hovering an item in your bags shows again whether it is junk, now in a small box next to the tooltip; Tooltip in the Auto Sell settings sets how much it shows, or turns it off

## 0.31 - 2026-12-24
### Fixed
- Closing the vendor while the auto sell list is selling stops the sale, instead of using or equipping the items still in the list
- Clicking an item in the auto sell list next to the settings no longer uses or equips it
- Sell 12 Items sells at most 12 items, so all of them can be bought back
- Confirming to destroy an item no longer destroys another item that moved to its bag slot in the meantime
- Searching the item lists finds items when you type capital letters

### Changed
- Support for WoW 12.1.7
- Krowi_Menu library updated to 2.3
- Krowi_PopupDialog library updated to 2.1
- Krowi_Util library updated to 2.8

## 0.30 - 2026-10-14
### Changed
- Support for WoW 12.1.5

### Fixed
- The addon no longer gives errors on WoW 12.1.5, and the auto sell list works again

## 0.29 - 2026-03-11
### Changed
- Support for WoW 12.0.1
- Updated Krowi_Util and Krowi_Menu libraries

## 0.28 - 2026-01-15
### Changed
- Support for WoW 12.0.0 (Midnight)
- Library rework changes integrated (dev note: this change affects all addons and is a preparation for a better unified system for long term support)

## 0.27 - 2025-12-29
### Changed
- Menu generation and handling (dev note: for classic user this should be an invisible change; for mainline users this should reflect in modern looking drop down menus)

## 0.26 - 2025-12-27
### Fixed
- Pop up dialogs should work again

## 0.25 - 2025-12-08
### Changed
- Packaging

## 0.24 - 2025-11-03
### Fixed
- Links in the pop up window should once again be full length

## 0.23 - 2024-10-28
### Fixed
- Destroying multiple items in a single loop should now be resumed without having to press the sell button again

## 0.22 - 2024-10-27
### Fixed
- Initialization order bug

## 0.10 - 2024-07-24
### Fixed
- Several bugs due to The War Within changes

## 0.8 - 2023-08-11
### Added
- Now uses the Addon compartment (minimap button is still available for those who use it)
- Introduced Profiles

### Changed
- Lots of backend code is now shared between all my addons