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