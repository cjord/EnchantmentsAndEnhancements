# CurseForge beta draft

**Enchantments and Enhancements 0.1.0-beta.21**

Compare WoW Forever enchants, armor kits, arcanums, and consumables without leaving the game. Browse level 60 PvE recommendations for all nine classes, check equipped effects, compare equipment and recipe requirements, and price ingredients with Auctionator or an optional manual auction scan. The separate Consumables tab lists food, potions, weapon coatings and other buffs with level checks and cost per use.

- Release channel: Beta.
- Target: World of Warcraft Forever, interface 16001. Local executable reports 1.60.1.71542. Confirm the client build and exact game version selector while staging the upload.
- Main file: `EnchantmentsAndEnhancements-0.1.0-beta.21.zip`. It contains one matching addon folder and its runtime manifest files.
- Suggested listing categories: professions, equipment and auction economy, subject to the available CurseForge categories.
- Default publication license proposal: All Rights Reserved. The project owner can confirm or select an open-source license during upload. The package bundles original addon code and links out to data evidence in the repository.
- Dependencies: Auctionator and Forever Leveling BiS are optional. List both as optional dependencies if the project form offers that relationship.
- Screenshots to capture from the live build: equipped gloves and two alternatives, recipe and price details, Consumables with level preview, and the draggable minimap launcher.
- Limitations: tiers are provisional, unrecognized enchants display their IDs, some recipes have unknown sources or inputs, and prices depend on local auction scans.

## Changelog

### Beta 21

Save finished items and recipes together. Search missing items in Auctionator or copy the list. [Shopping guide](Beta21.md).

### Beta 20.1

- Food groups XP food, non-XP buffs, mana drinks and health food. Fourteen new records cover basic recovery and two Argent Dawn items.
- Gourmand can adjust sustained food costs automatically. Click the rank to override per character.
- All Potions includes elixirs. Spell Healing is separate from direct recovery. Browse rogue poisons independently. Class weapon skills are hidden from the browser and For You.
- Beta 21 shopping changes remain [a proposal](Beta21.md).

### Beta 20

- Keep multiple navigation groups expanded. Scroll within the sidebar, with For You and All pinned.
- Filter any catalog category by type, effect and duration. Click Time to sort. Unspecified durations sort last.
- Auto pricing displays hourly upkeep for non-potion buffs lasting at least five minutes and per-use cost otherwise. Use Per use to compare on a consistent basis. Prices still follow the Buy or Craft selection.
- Full Details shows separate price columns, material counts, acquisition information and quote age when available. Softer highlights reduce glare.

### Beta 19

- Restart the client after installing. This version adds Effects.lua and a per-character saved variable.
- Adjust multiple bonuses, ranges, conditions, duration and categories in the offline editor. Validation lists uncertain effects and missing sources.
- Browse overlapping purposes, Scrolls, Healing and By type. Unverified effects remain descriptive and contribute no numeric stat score.
- Existing Beta 18 edits are inherited until the character saves a personal set. Use the Character control to keep separate offline drafts.

### Beta 18

- Renamed the addon and added account-wide update notes on first open after an upgrade. Use /ee changes to review releases.
- Add missing items and enchants, override individual stat weights per spec and restore browser drafts in Editor.html.
- For upgrades from beta 17 or older, close the client and run Install.cmd from the repository. The runtime ZIP alone does not migrate the former folder or settings.

### Beta 17

- Added a self-contained [offline editor](Editor.md) and account-wide data overrides. The editor runs outside the client. The addon imports text only.
- Added five Blasted Lands quest rewards, their acquisition requirements and ingredient lists. Check them under Other Buffs.
- Restart the client for the new manifest and saved variable before using /ee data.

### Beta 16

- Reviewed 28 Forever specialization guides. Added raid choices for hybrid builds, preferred coatings and potion overrides.
- Added 23 scrolls, seven Juju items, two alcohol buffs, Dragonbreath Chili and Winterfall Firewater.
- Added one-click recipe collection and one personal gear suggestion to For You.
- Added estimated level-60 health and mana values and raw Instant Poison damage per eligible hit. No aura tracking.

### Beta 15

- Added [For You](Recommendations.md) within Consumables. Compare leveling value below 60 and prepare a raid list at 60. Show bag counts, price per use, stacking hints and shopping checkboxes.
- Aligned Survival Hunter with the ranged Forever Leveling BiS profile and added Lesser Arcane Elixir. The catalog now contains 314 consumables.

### Beta 14

- Separate Health, Mana, Health + Mana, Healing Power and Risky heals. Best now compares the six Mender ranks by usable 30-second healing bonus. Combined recovery and delayed damage have no automatic pick.
- The [recommendations page](Recommendations.md) is a design proposal.

### Beta 13

- Score direct consumable bonuses alongside enchants. Cap level 60 physical hit at 8% and spell hit at 17%. Use matching Forever Leveling BiS hit totals or a per-profile override.
- Read Auctionator at login and on price notifications. Offer a manual full scan at the auction house when Auctionator is absent. Keep previous prices if the scan is interrupted.

### Beta 12

- Click the Best now line in XP Food, Healing or Mana to locate the top usable choice. Look for the green Value marker on cheaper alternatives.
- Added stat and type dropdowns, hover help, per-tier pricing and optional Forever Leveling BiS weights. The journal browser sits below dialog windows.
- Added 75 enchants, new scopes, blacksmithing upgrades, Core Armor Kit, 52 weapon buffs, 58 elixirs and flasks, and Major Rejuvenation Potion.
- Added optional local recipe auditing for all seven supported professions. See [source notes and open checks](Beta12.md).

### Beta 11

- Browse 108 XP foods and 73 potions. Filter weapon buffs by Melee, Casters, Healers or Other.
- Set Height under Options for two, three or four full entries, or six, nine or twelve compact rows. Shopping grows too.
- Use the List checkbox or right-click to save recipes. The footer confirms each change.
- Removed replacement, shortage and shared cooldown reminders. Hover ingredients to see bag counts and unit costs.
- Use /ee audit in a personal profession window to check visible recipes against [Forever data](ForeverConsumables.md).

### Beta 10

- Added highlighted equipped rows, a hover-only gear advisor, missing-only view and segmented enhancement count. Removed enchant stat deltas.
- Redesigned navigation, filters, search and details. Scroll by row, inspect ingredient costs and adjust scale and both widths under Options.
- Removed unsupported raid recommendations and two oils without a confirmed reputation path. Added three leveling oils. Corrected Medium Armor Kit, Mystery Stew and Sniper Scope.
- See [Forever catalog review](ForeverCatalog.md) for the checks and open live-client questions.

### Beta 9

- Added six potion ranks, recovery manual locations and warnings for four uncertain raid formulas.
- Show permanent enhancement coverage on equipped gear. Exclude empty and unsupported slots, relics and pending links.
- Show both gained and lost stats on replacement, with a base AP and crit comparison for level 60 Feral Cat.
- Grade comparable single-stat alternatives by magnitude and role. See [evidence and limits](Beta9Research.md).
- Shortened and right-aligned prices, grouped potion subcategories and highlighted the current selection.

### Beta 8

- Recognize Mithril and Iron shield spikes and seven additional shield enchants. Separate spike crafting from application requirements.
- Identify guide-backed options in tooltips and include off-hand weapon Agility.
- Add Chest Absorption, four Hyjal quest sources and 22 vendor formulas with Merchant's Favor costs.

### Beta 7

- Added provisional ratings for alternatives across 28 profiles, including lower-level characters and generic weapon effects.
- Added sortable headers, a dedicated Filters panel with an applied summary and a leftmost gear toggle.
- Grouped potions by use and added sortable level and bonus columns, larger icons, colored currency and revised details.

### Beta 6

- Added Crude and Standard Scopes for leveling and mapped the equipped Thorium Shield Spike effect.

- Added an Auctionator import for exact missing-reagent searches with quantities.
- Saved browser position after dragging and factored the open gear panel into screen clamping and scale.
- Added per-serving craft prices for Swiftstrike Steak and Savory Turtle Stew using the Forever recipe index's single-serving output.

- Added per-character Shopping lists with craft quantities, combined materials, bag counts and copyable missing ingredients.

- Published previously hidden recipes and added lower-skill cloak, weapon and shield enchants.
- Added a bag-readiness summary, ranged scope compatibility checks and exact comparison for the two weapon Agility variants.

- Added 28 specialization profiles, the BiS by slot view, and role-based buff browsing.
- Added hoverable icons for enhancement spells, buff items and their reagents.
- Added ranged scopes, separate shield and off-hand weapon slots, and more source and profession requirements.

- Draggable minimap button with saved position and minimap shape support.
- Expanded Forever effect IDs, recipe sources, armor kits, leveling enchants and libram turn-ins.
- Compare equipped and proposed effects, with numeric differences where the stats match.
- Price ingredients and finished items separately. Sort material cost both ways. Leave missing quotes last.
- Preview levels, check documented item restrictions, and filter the catalog by profession, ownership and budget.
- Track observed own-character recipe knowledge. Linked, guild and incomplete scans preserve learned entries.
- Browse XP food, potions, oils, stones, elixirs, flasks and a scroll in a separate tab.

## Release gates

1. Run the [live test matrix](Local-Test.md) on the exact ZIP with and without Auctionator. Record results and capture screenshots.
2. Confirm current Forever version tagging, name availability, final license, and original project art. Free addon distribution follows the [Blizzard addon policy](https://us.forums.blizzard.com/en/wow/t/ui-add-on-development-policy/24534).
3. Upload only after the owner approves publication. See the [CurseForge submission guide](https://support.curseforge.com/support/solutions/articles/9000199552) and [file settings](https://support.curseforge.com/support/solutions/articles/9000197241).

## Bug report fields

Include addon version and client build from `/ee status`, profile, character and preview level, slot, item or recipe, steps, expected and actual result, and any Lua error. For a missed enchant, include the relevant ID from `/ee gear`. For price differences, include the realm, auction house, cached quote age and whether you are comparing materials or a finished item. Omit account names and credentials.
