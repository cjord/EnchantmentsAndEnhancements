# Enchantments and Enhancements

**Beta 20.1** adds [Food and Gourmand](docs/Food.md), separates rogue poisons and moves Offense, Defense and Spell Healing under All Potions. All Potions includes elixirs. Utility includes skill bonuses, selectable under All stats. The [Beta 21 shopping plan](docs/Beta21.md) is pending review.

Beta 20 updated the Consumables browser. Expand several groups at once and use the mouse wheel over the sidebar to browse them. For You and All remain pinned. The toolbar filters by type, effect and duration. Select the first menu option to clear that filter. Changing categories clears all three. For You uses its own recommendation rules.

**Cost: Auto** shows hourly upkeep for non-potion buffs lasting at least five minutes under continuous use. Other items show cost per use. Buy and Craft select the source. Sorting compares displayed amounts even when units differ. Choose **Cost: Per use** for a single basis. Missing quotes and unspecified durations sort last. The price preference and expanded groups are saved per character.

Beta 19 added structured consumable effects, multiple categories per item and personal edits per character. In Editor.html, choose a character draft and import that character's /ee data before editing. Use Validation to inspect uncertain effects and Edit effects and categories to change bonuses. The in-game browser shows each item once in All.

Upgrading from before the Beta 18 rename? Close WoW and run Install.cmd from the repository to migrate settings and back up the old folder. Avoid running both versions. Export your old browser draft before changing paths. Open the addon once after an upgrade to see release notes. Use /ee changes to reopen them.

Open Editor.html to add custom entries, adjust per-spec stat weights or restore recent browser drafts.

The catalog covers 292 permanent slot choices and 367 consumables (including 29 hidden class imbues). Open **Editor.html** in the addon folder to search the offline catalog, revise recipes and adjust spec tiers. Use **Copy for WoW**, paste into `/ee data`, click **Save edits**, then `/reload`. This replaces only the current character's edit set. [Editor guide and audit](docs/Editor.md). Open **Consumables > For You** for value-focused leveling picks below 60 or a raid list at 60. Hover for stacking rules. Use **Add recipes** to add one craft of every matching recommendation across pages, preserving existing quantities. A gear suggestion above the footer can be saved separately. Use **All types** to find Scrolls, Alcohol, Juju or Extras.

Green leveling alternatives require comparable quotes no more than three days old. Choose XP Food and use All stats to filter by bonus. Click Best now to jump to the top usable food for the selected spec and level. Green Value rows cost less, keep at least 60% of its benefit and return at least 25% more benefit per gold. Buy and Craft compare different costs. See [the scoring rules and source index](docs/Beta12.md).

In Consumables, choose Healing Power for the strongest usable Mender potion, Health or Mana for immediate recovery, Health + Mana for combined recovery, or Risky heals for Discolored potions. All Potions still includes all 74 entries. See the [recommendation rules and research](docs/Recommendations.md).

Under Enchantments, open Filters and check Cheapest per tier for one fully priced choice per slot and tier. Forever Leveling BiS is optional and supplies weights through its API. Tier order remains curated. Scores sort within tiers and Match spec compares active stat bonuses, without modeling uptime, procs or target-specific damage. Hyjal flask secondary stats count in the named English zones only.

At level 60, physical hit stops scoring at 8% and spell hit at 17%. Matching Forever Leveling BiS profiles supply unbuffed hit. A question mark means the current total is unknown and scores assume full hit benefit. Use `/ee hit 7.5` to enter your total including equipment for the selected profile. Use `/ee hit auto` to restore automatic detection. Overrides persist per character and profile. Local weights are approximate.

Auctionator prices load at login and refresh on its search and full scan price events. With older versions lacking notifications, reload after scanning. Without Auctionator, open the auction house, click **Scan auctions** and let it finish before searching. The game controls the full scan cooldown. Each successful scan replaces the character's realm and faction snapshot with the lowest buyout per unit for listed catalog items and ingredients.

Open your own crafting profession window and run /ee audit or enable Auto audit in Options to compare available recipe data with the catalog. Reports stay in per-character saved variables. Unlisted crafts can include items outside the scope of this addon.


A WoW Forever reference for comparing equipped enchants, permanent enhancements, recipe costs and consumables. The beta includes provisional level 60 PvE recommendations for 28 profiles across all nine classes.

## Install and open

1. Double-click **Install.cmd** from this checkout, or use `powershell -ExecutionPolicy Bypass -File .\scripts\deploy-local.ps1`.
2. Restart WoW when installing for the first time or updating the manifest. A Lua-only update can use `/reload`.
3. Open `/ee` or click the minimap launcher. Left-drag the launcher to move it around the rim.

The installer defaults to `D:\World of Warcraft\_forever_`. Use `-GameRoot` for a different installation. It copies the manifest files, verifies the copy, and keeps the prior version outside AddOns. SavedVariables stay in the game profile. Roll back by closing WoW, moving the new version aside, and restoring the printed backup at `Interface\AddOns\EnchantmentsAndEnhancements`.

## Browse and compare

- **Enchantments** includes **BiS by slot**, equipped gear, recipe sources, profession skill, material costs, and finished-item quotes when recorded. Hover enhancement and reagent icons for tooltips, or click an enhancement to expand its materials. Use **Filters** for tier, eligibility, profession, recipe knowledge, skill and cost. The footer lists active filters. **Options** switches between Classic and Modern. **Show My Gear** and **Hide My Gear** control the left panel.
- **Consumables** starts at items usable at your selected level. Browse XP food, potions, weapon buffs and other buffs. Click a header to sort and click again to reverse. **Bonus / type** groups XP food by stat and strength. **Prices** switches between buy and craft cost per use. **Match spec** prioritizes preferred stats. Potion groups include healing, mana, offense and defense. Use **Guide buffs** to see only the recommendations for that profile.
- **Shopping** saves recipes for this character. Use the List checkbox or right-click an enchantment or craftable buff to add or remove it. Change the number of crafts and check combined reagent needs against carried bags. Select **Copy missing** for plain text or **Auctionator export** for exact searches with quantities, then press Ctrl+C. Pasting into Auctionator Shopping's import updates the `EE Missing Reagents` list.
- Enter a level in the lower-left field and press Enter to preview. Click **Preview** to return to your actual level. Equipped gear always shows the real character.
- Open your own profession window to populate recipe knowledge. The addon scans recognized self-owned windows and displays recorded data for that character.
- Auctionator is optional. Prices are cached estimates. Use `/ee status` for client and market diagnostics and `/ee gear` for recognized and unresolved equipped enchant IDs. `/ee restoration gloves` still searches the enchant catalog in chat.

## Test and package

Run from the checkout root with Lua 5.1 and PowerShell.

```powershell
lua scripts/test-market.lua
lua scripts/test-guides.lua
lua scripts/test-shopping.lua
lua scripts/test-professions.lua
lua scripts/test-consumables.lua
lua scripts/test-window.lua
lua scripts/test-weights.lua
lua scripts/test-prices.lua
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/package-beta.ps1
```

For an optional integration test, run `lua scripts/test-auctionator.lua "D:/World of Warcraft/_forever_/Interface/AddOns/Auctionator/Source"`. It uses the installed price and age functions with a controlled cache and checks the import of an exported shopping list. Live auction prices still need an in-game comparison.

The package script builds a runtime-only ZIP in `dist`, then validates that exact archive against a temporary clean installation and an upgrade with a SavedVariables fixture. See the [live test matrix](docs/Local-Test.md) and [release draft](docs/Release.md).

[Development plan](docs/Plan.md) ? [Tier evidence](docs/Tiers.md) ? [Consumable evidence](docs/Consumables.md) ? [Design](docs/Design.md)
[All-class guide sources](docs/ClassGuides.md)

[Current gaps and verification status](docs/Gaps.md)
