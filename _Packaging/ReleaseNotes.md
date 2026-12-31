### Added
- Now uses the Addon compartment (minimap button is still available for those who use it)
- Introduced Profiles

### Changed
- Lots of backend code is now shared between all my addons

### Fixed (0.10)
- Several bugs due to The War Within changes

### Fixed (0.22)
- Initialization order bug

### Fixed (0.23)
- Destroying multiple items in a single loop should now be resumed without having to press the sell button again

### Fixed (0.24)
- Links in the pop up window should once again be full length

### Changed (0.25)
- Packaging

### Fixed (0.26)
- Pop up dialogs should work again

### Changed (0.27)
- Menu generation and handling (dev note: for classic user this should be an invisible change; for mainline users this should reflect in modern looking drop down menus)

### Changed (0.28)
- Support for WoW 12.0.0 (Midnight)
- Library rework changes integrated (dev note: this change affects all addons and is a preparation for a better unified system for long term support)

### Changed (0.29)
- Support for WoW 12.0.1
- Updated Krowi_Util and Krowi_Menu libraries

### Changed (0.30)
- Support for WoW 12.1.5

### Fixed (0.30)
- The addon no longer gives errors on WoW 12.1.5, and the auto sell list works again

### Fixed (0.31)
- Closing the vendor while the auto sell list is selling stops the sale, instead of using or equipping the items still in the list
- Clicking an item in the auto sell list next to the settings no longer uses or equips it
- Sell 12 Items sells at most 12 items, so all of them can be bought back
- Confirming to destroy an item no longer destroys another item that moved to its bag slot in the meantime
- Searching the item lists finds items when you type capital letters

### Changed (0.31)
- Support for WoW 12.1.7
- Krowi_Menu library updated to 2.3
- Krowi_PopupDialog library updated to 2.1
- Krowi_Util library updated to 2.8

### Fixed (0.32)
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

### Fixed (0.33)
- Deselecting a sub type in an auto sell rule now stops the rule from selling it
- A rule that lists the same item type twice no longer gives an error at every login, and sells what either of the two selects
- A rule without item types but with conditions applies to all item types again after you delete its last item type, as its page says
- Unusable Equipment stays off when you turn it off; Account Rules and Character Rules each have their own switch for it
- Auto sell rules for items below or at an item level no longer sell your gear in Timewalking and Party Sync, where item levels are scaled down
- Ignoring an item in the auto sell list also takes the other stacks of it off the list, so Sell All Items no longer sells them

### Changed (0.33)
- A rule without item types and conditions sells nothing, and its page says so; before, a rule you just added put everything in your bags on the auto sell list
- Krowi_Util library updated to 2.9