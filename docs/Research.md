# Enchantments and Enhancements | Research archive
Historical naming and scoring suggestions below are superseded by Plan.md. See Local-Test.md for current scope.
# WoW Forever enhancement addon | Research
4 December 2026 • Feasibility, competitors and evidence

## Product opportunity

A leveling Druid should be able to compare every glove enhancement, see what changes versus equipped gear, and decide whether moving up a tier justifies the extra gold. Support future gear planning without requiring a talent swap. The strongest candidate differentiator is a complete, explainable ranking with comparable prices at every level.

## CurseForge landscape

Based on published descriptions. Feature gaps require hands-on comparison.

| Project | Documented overlap |
|---|---|
| [Enchant Advisor](https://www.curseforge.com/wow/addons/enchant-advisor) | Closest competitor. Forever equipment checks, talent and level recommendations, kits, acquisition, shopping and leveling versus performance modes. Name and /ea already taken. |
| [GearWise](https://www.curseforge.com/wow/addons/gearwise-enchants-item-enhancements-auctionator) | Forever enhancement coverage, missing enchants, Auctionator prices and shopping lists. |
| [WoW Forever BiS List](https://www.curseforge.com/wow/addons/wow-forever-bis-list) | Spec guides, alternatives and acquisition information. |
| ForeverArtisan Enchanting | Installed locally. Profession progression, crafting plans and materials. Test coexistence. |

Before expanding beyond gloves, compare the first two using identical gear and auction data. Record whether each exposes every alternative, future levels, Cat versus Bear without respec, mixed quote ages and reasons for sidegrades. If overlap is extensive, prioritize deeper Druid evidence and comparison over shopping features.

## Names

1. Enchant Almanac — recommended working title. Fits a Classic reference book and future classes.
2. Enchant Ladder — emphasizes tier order.
3. Gilded Grimoire — strongest fantasy identity.
4. Slot Scholar — broad enough for nonprofession rewards.
5. Enchant Compass — emphasizes guidance.

Suggested subtitle: WoW Forever PvE enchants, armor kits and arcanums by spec and price. Recheck names, project slugs and slash commands before branding. Availability is unconfirmed.

## Local technical findings

Client directory D:\World of Warcraft\_forever_. Installed ForeverArtisan Enchanting 0.9.59 declares interface 16001. Confirm with GetBuildInfo in game. Use independently authored data and code.

[Auctionator](https://www.curseforge.com/wow/addons/auctionator) version 358 is installed. Its local Lua exposes Auctionator.API.v1 functions below. Use addon name as caller ID and optional dependency loading.

| Function | Finding |
|---|---|
| GetAuctionPriceByItemID(callerID, itemID) | Cached item quote, possibly nil. Verify currency units against tooltip. |
| GetAuctionAgeByItemID(callerID, itemID) | Current scan day minus latest item history day. May be unavailable independently of price. |
| CreateShoppingList(callerID, name, searchStrings) | Candidate later export. Test quantity syntax and duplicates first. |

A partial scan can leave some quotes old. Display age per ingredient and oldest known age per total. Explicitly flag incomplete age coverage. Never invent a clock time or present opening the addon as updating prices. Quotes cannot guarantee stock, execution price or completed-sale value.

## Building the Forever catalog

Start with [ForeverTome recipes](https://forevertome.com/professions/enchanting) and [MetaForge enhancements](https://metaforge.app/wow-forever/database/enchants). Search other professions, vendors, quests and rewards independently. Verify redistribution rights. Do not copy another addon's dataset.

1. Enumerate candidates per slot including lower ranks. Record exclusions. Distinguish learning a recipe from receiving an application item.
2. Verify effects, restrictions, materials and sources against Forever tooltips, trainers, vendors, quests or corroborated observations. Track build, date, evidence and uncertainty per record.
3. Validate form interactions and procs with controlled comparisons. Record gear, talents, buffs, target and sample size. Avoid carrying Vanilla assumptions forward.
4. Keep uncertain effects provisional. Track coverage by slot, level range and profile. Recheck changed mechanics after patches.

Open experiments include gear effect IDs for kits and arcanums, delayed item loading, profession filtering and price rollover. Recruit a volunteer enchanter for live validation. No gameplay tests or publication have occurred.

## Follow-up | Enchant Advisor and consumables

[Enchant Advisor](https://www.curseforge.com/wow/addons/enchant-advisor) documents practical weights, talent detection with manual override, leveling and performance modes, character arrows, equipment tooltips, alternatives, inspection and shopping. It already includes temporary oils and stones. Its listing does not establish exact coefficients, cap handling or whether users can edit weights. No matching installation was found locally. This review covers published behavior. Build independent presets and validate them with representative gear.

Retain its quick equipped summary and click-through explanations as design references. Prioritize a full comparison table, visible score breakdown and separate consumables catalog. Defer inspection and character overlays until comparison works well.

[Warcraft Tavern](https://www.warcrafttavern.com/forever/news/cooked-food-provides-an-xp-buff-in-world-of-warcraft-forever/) reported a 5% kill XP benefit from Well Fed in preview coverage. [Wowhead coverage](https://www.wowhead.com/news/all-cooking-food-that-currently-gives-xp-buffs-in-wow-forever-382928) is a candidate item checklist. Verify current tooltips and aura behavior individually before publication. Do not infer quest XP, universal eligibility or stacking. Test same-level kills under controlled rested and group conditions. For oils and stones distinguish successful application from actual benefit in form.

Benchmark tasks: choose a cheap leveling food with Intellect, compare sustained healing alternatives, check a Bear item with a temporary effect, and price a 90-minute dungeon. Record time, missing explanations, price age and conflicts.
Pricing opportunity: the user did not see enchant prices in Enchant Advisor. Its listing describes shopping lists without advertising per-option market prices. Verify in game before claiming absence. Make price visible on every comparison row.
