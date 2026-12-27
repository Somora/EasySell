# Changelog

## Version 1.1.0

- Serial, revalidated per-stack selling; count and exact gold confirmation before subsequent requests.
- Graphical sale preview with explicit per-stack selection, pagination and confirmed session totals.
- Optional coordinated vendor visits with EasyAutoRepair and EasyRestock; defaults unchanged.
- Lua 5.1 mock regressions; real game-client layout and secure execution not verified.

## Version 1.0.12

- Target Retail 12.1.7 (interface 120107); validated with mock regression tests, not in-game. Update existing Classic client interface values to their current builds.
- Label submitted sale proceeds and session totals as estimates, not confirmed vendor income.
- Include the existing repository license and exclude development tests from the runtime package.

## 1.0.11

- Declares support for WoW Forever 1.60.1 and handles the Forever edition of Zygor when it loads after login.

## 1.0.10

- Uses C_Item.IsBound for Retail binding checks instead of rendering and scanning tooltips; retains an older-client fallback that rejects secret tooltip text.
- Prevents item-use calls outside an open merchant or during combat lockdown.
- Releases the selling lock after container-call errors and before displaying summaries, so UI errors cannot permanently stop selling.
- Counts only submitted stacks if the merchant closes during a sale; totals remain estimates, not server-confirmed proceeds.
- Adds regression checks for these cases and documents the limits of secret/taint simulation.

## 1.0.9

- Replaces the deprecated options checkbox template with UICheckButtonTemplate, preserving checkbox dimensions.
- Adds Lua 5.1 compatibility scenarios covering modern Retail APIs without legacy globals and older Classic API fallbacks.

## 1.0.8

- Fixes options refresh, session totals, and vendor messages on Retail 12.1.5 by using C_CurrencyInfo.GetCoinTextureString with a fallback for older clients.

## 1.0.7

- Updates the Retail TOC interface version to 120105 for WoW 12.1.5.

## 1.0.6

- Fixes selling and preview errors on clients without the legacy global GetItemInfo API by using C_Item.GetItemInfo with a fallback for older clients.

## 1.0.5

- Updates the Retail TOC interface version to 120100.

## 1.0.4

- Updates the Retail TOC interface version to 120007.

## 1.0.3

- Replaces the provider selection StaticPopup with a custom EasySell dialog to avoid Blizzard protected popup taint during logout.

## 1.0.2

- Prevents the provider selection popup from reappearing only because Zygor is enabled on one character and disabled on another.
- Keeps provider drift detection active for real ElvUI or Zygor auto-sell setting changes.

## 1.0.1

- Adds provider selection for EasySell, ElvUI, and Zygor.
- Adds login/reload provider selection and drift detection when ElvUI or Zygor auto-sell settings change outside EasySell.
- Syncs ElvUI grey selling through ElvUI's current vendor grays setting.
- Preserves Zygor vendor tools state while handing grey selling to Zygor.

## 1.0.0

- Initial release.
- Splits the addon into Core, Items, Vendor, Options, and Commands modules.
- Automatically sells poor/grey vendor trash at merchants.
- Adds configurable rarity thresholds through `/esell`.
- Adds an options menu with a whitelist for protected items.
- Supports dragging items into the Whitelist options tab.
- Tracks session earnings with `/esell session`.
- Protects soulbound items above grey quality by default.
- Adds `/esell preview`, a Preview options button, and shift-click preview on the rarity dropdown.
- Replaces the rarity cycle button with a dropdown.
- Adds account-wide/per-character settings.
- Adds `/esell keep cursor`.
- Restricts automatic selling to grey junk and soulbound equipment by default so reagents, trade goods, BoE gear, and Warbound-until-equipped gear are ignored.
- Adds an opt-in unbound equipment setting.
- Adds a gold summary after selling.
