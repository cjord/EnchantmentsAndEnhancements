# First client test | 0.0.3-dev

This is a Druid equipment and pricing test. Every ranking and recipe mapping is provisional. The HTML design study includes future controls.

1. Close the game before first installation. Run scripts/deploy-local.ps1 from the project, then launch Forever and enable Enchantments and Enhancements and Auctionator.
2. Enable Lua errors with /console scriptErrors 1 and /reload. Run /ee status. Record client build, interface, row count, API availability and glove link. Expected interface is 16001. If different, record it before changing the manifest.
3. Open /ee. Check Classic borders, readable text, dragging, Escape and reopening. Switch to Modern via Options. Select each specialization, page through gloves and switch slots. Reload and confirm the theme and specialization persist.
4. Check Cat gloves. Superior Strength and Agility share a tier. Utility entries appear across all specs. Click the row to expand materials and hover an ingredient for its quote.
5. Compare Advanced Skinning against Auctionator quotes for two Dream Dust and one Cured Rugged Hide. Scan in Auctionator and confirm the open browser refreshes automatically. Check the oldest ingredient age. Move a reagent into or out of carried bags. Only the held count/check should change. Revisit after item names load if an item ID appears.
6. Toggle price sorting. Missing quotes and unmapped recipes must show N/A and sort last. Disable Auctionator, reload and confirm the browser still works. Open the AH, click Scan auctions and compare stack unit costs. Confirm reload retains prices and closing the AH mid-scan keeps the prior snapshot. Re-enable Auctionator afterward.
7. Record first Lua error, steps, screenshot, UI scale, current theme and specialization. Restore your prior error setting.

No Enchanting character is needed for these checks. Recipe ownership, automatic level eligibility, equipped comparisons, full detail cards, consumables and complete market coverage are pending. Do not spend gold on the basis of these provisional entries.

## Data notes

Market.lua maps 14 glove recipes by slot and current catalog label to spell IDs and consumed item IDs. Numeric inputs were checked against the local ForeverArtisan Enchanting 0.9.59 recipe index. Confirm in client before publication. [Advanced Skinning](https://forevermastery.com/en/recipes/1248528-enchant-gloves-advanced-skinning) is the first verification target. Reusable rods, service tips and recipe costs are excluded. Auctionator age is in scan days. Only Auctionator price events update its login snapshot. Without Auctionator the player can initiate a full scan.

## Journal browser

Open /ee and check that terrain is hidden behind the brown Classic panel. Switch to Modern and back under Options. Select a class and specialization, then return to Druid to check the remembered selection.

Choose All enchants to browse the recorded catalog across slots. Search by slot or enchant name, use the mouse wheel to page, and clear the search with Escape while typing. Matching slot and name pairs appear once. Check provisional alternatives at level 57 on Protection Paladin wrists, chest and gloves. Confirm unidentified effects retain their numeric ID in the tooltip. Choose BiS by slot for the selected specialization's provisional level-60 list. Visibility does not guarantee equipment eligibility.

## Equipped gear and recipe checks

Double-click Install.cmd from the repository and restart Forever after the manifest change. Open /ee. Toggle My Gear, hover an equipped item, then click a supported slot. Swap gloves with the window open. The colored stripe and tier reflect the permanent enchant for the selected profile, independent of item rarity. None means no permanent enchant, Unknown means an unmapped ID, and Unranked means the effect is recognized without a tier for this profile. Record the tooltip ID and effect for unknown matches. Classic IDs remain provisional on Forever.

Click a recipe twice to expand and collapse it. Try the last row on a page. Check reagent tooltips, bag counts, missing prices, and the Material cost total. Compare Back / Agility with the supplied Forever screenshot (3 Greater Eternal Essence, 9 Illusion Dust, 1 Essence of Fire). The reusable rod is excluded. Slot should appear only in All enchants.

Additional provisional Classic quantities come from Keldurn spell records for [bracers](https://keldurn.com/en/classic/db/spell/20010-enchant-bracer-superior-strength), [chest](https://keldurn.com/en/classic/db/spell/20025-enchant-chest-greater-stats), [boot agility](https://keldurn.com/en/classic/db/spell/20023-enchant-boots-greater-agility) and [boot speed](https://keldurn.com/en/classic/db/spell/13890-enchant-boots-minor-speed). Check these against Forever before purchasing.

## Minimap and level preview

Left-drag the launcher around the minimap, release it, then reload to verify it keeps the same position. Left-click it to toggle the browser. With a square minimap layout, drag to a corner and check that the button stays on the rim.

Type a level from 1 to 60 in the field below the slot list and press Enter. Click Preview to return to your character's level. Check Forceful Thick Armor Kit at levels 39 and 40, and on equipped items at item levels 24 and 25. The gear panel still shows live equipment. Kit application checks are separate from Leatherworking skill. Entries without verified application requirements stay browseable.

Application data comes from the Forever item records, including [Forceful Thick](https://www.wowhead.com/forever/item=252463/forceful-thick-armor-kit), [Forceful Rugged](https://www.wowhead.com/forever/item=252488/forceful-rugged-armor-kit), and [Rugged](https://www.wowhead.com/forever/item=15564/rugged-armor-kit).

## Beta live acceptance matrix

Use the exact ZIP from `scripts/package-beta.ps1`. The scripted clean and upgrade installs prove file layout and preservation of saved preferences. They do not execute the game client.

| Scenario | Confirm in Forever |
|---|---|
| Manifest update | Restart, then open the minimap button and run `/ee status`. Record the addon version, interface and build. |
| Minimap | Drag to a different side, reload, then test opening and closing. Repeat with a resized or reshaped minimap if installed. |
| Equipped glove pair | Compare +7 Agility (1887), Greater Agility (8206) and Superior Agility (2564). Check detection, stat deltas and quotes before and after swapping. |
| Armor kit | Compare Forceful Thick on Grizzled Pelt (8488); test 39/40 character level and 24/25 item level. Confirm Mystic and Wild Leather effects with fixture gear. |
| Browse vs planning | Try 59/60 with Cat and a caster specialization. Keep real equipment visible, keep out-of-range entries browseable, and reset to My level. |
| Quest route | Check Voracity and Focus turn-ins, nonmarket requirements and any fee listed separately from the material subtotal. |
| Level 60 hit | Check full and partial credit using /ee hit 7 on Hunter and /ee hit 16 on Mage in Hyjal. Repeat at 8 and 17. Restore each with /ee hit auto. |
| Market and bags | Compare each reagent and a finished scroll to the Auctionator tooltip. Remove or bank a required reagent. Check a partial cache and an instance without Auctionator. |
| Professions | Open your own Enchanting or Leatherworking panel, then filter it, link another character's panel, and reload. Verified learned entries should survive filtered and linked views. Check an untrained character. |
| Consumables | Compare an entry before and at the use threshold. Compare food, a First Aid healing potion and a five-charge oil. Check buy price per use and a stone on a blunt weapon. |
| Navigation | Search each tab, switch tabs, use Full Details wheel and scrollbar, and switch back. Repeat at reduced UI scale with long recipe descriptions and other addons enabled. |
| Browser placement | Drag the window with My Gear visible. Drag near the left edge, resize the client, hide and show My Gear, then reload. Check the restored position and the gear panel bounds. |
| Shopping | Save two recipes with a shared reagent. Increase one craft count and remove the other. Compare combined bag deficits, copy the text, then import the separate Auctionator export and check quantity and exact search mode. |

Use `/ee gear` after swapping items to capture unresolved enchant IDs. Live status for this beta is pending. The installed local executable identifies as 1.60.1.71542.

### Verification recorded for 0.1.0-beta.1

| Check | Result |
|---|---|
| Lua 5.1 from the exact ZIP | Passed market, gear, profession, consumable and window fixtures. |
| Installed Auctionator API | Passed the real price and age functions with a controlled cache, including a missing input and a separate finished-item quote. |
| Catalog and deployment checks | Passed 239 catalog comparisons, manifest checks and backup validation. |
| Package upgrade | Installed the exact ZIP into a disposable client on top of a copy of the currently installed addon's runtime. Verified that the prior addon copy and per-character preferences survived. |
| Live Forever UI | Pending. The game folder denied writes from the workspace, so the current live installation was not updated. |

## Beta 7 layout checks

- Open and close the left panel from the first button. Verify both captions and the position at small UI scales.
- Toggle each visible column twice. Check both price directions with missing quotes and verify the Slot header disappears on individual slots. On Shopping, sort by missing quantity.
- Combine profession, eligibility and budget filters. Compare the summary and count, reset and switch tabs. Options should contain appearance settings only.
- With Any eligibility, check all four potion groups and All Potions. Compare XP Food by level and bonus, then switch the cost column between Buy and Craft. Check a red restriction against its tooltip.
- In Compact and Full Details, inspect one long recipe source and six ingredients. Check icon hovers, counts, gold, silver and copper in both themes and look for clipping or duplicate effect text.

## Beta 10 acceptance

1. Check both themes at 75%, 100% and 125% requested scale. Change browser and gear widths and reopen the addon. Automatic fit may cap the scale.
2. Equip an enchanted piece. Check its green strip and checkmark in both list and detail views. Click the title to collapse. Compare the item's live tooltip against the current enchant label. No numeric change line should appear.
3. Try Missing only with an empty slot, an unenchanted equipped piece and a relic. Hover to check the suggestion. Unknown effects, utility picks and BiS should not prompt replacement.
4. Scroll long lists and both shopping columns. Check both sorting directions, search clearing, filters and shopping export.
5. Inspect a six-material recipe, a quest with a fee, zero bag stock, missing prices and a fully stocked recipe. Compare the missing cost with the actual shopping total. Verify tooltip and currency icon rendering with the client fonts.
