# Enchantments and Enhancements | Development and release plan

**Current UI decision.** Classic is the default. Options offers Modern with the same controls and data. The Druid specialization dropdown selects Feral (Cat), Feral (Bear), Restoration or Balance. Save both choices per character. Manual selection avoids guessing Cat versus Bear from shared talents. This supersedes earlier skin deferrals.
4 December 2026  Design target  Target WoW Forever on CurseForge

## First release

Cover leveling through endgame PvE for Cat, Bear, Restoration and Balance independently. Include permanent enchants, armor kits, arcanums and other applicable enhancements regardless of profession. Compare equipped gear. Add a separate Consumables tab after the gloves prototype, starting with XP food. Later candidates include other classes, PvP and an optional dark skin.

## Primary interaction

Two tabs, Enchantments and Consumables. Open directly to a sortable list. The tier is the recommendation. Avoid duplicate recommendation panels, automatic spending advice and competing badges. Defer custom weights and visible scores. Weights may inform editorial review where useful.

BiS means best supported choice at the selected level and spec. A is a strong alternative, B a solid option, C a niche choice and D generally low priority. Allow ties. Explain each placement in one sentence on selection. Leave unreviewed options unranked. Never force a BiS when evidence is incomplete. Price changes cannot change tiers.

Default level follows the character. Selecting another level displays Preview with a one-click return to My level. Recalculate eligibility and applicable guide tiers. Keep current gear labeled as equipped and flag item restrictions separately. Test level boundaries, ties, price resorting, preview reset and stable tiers when filtering out BiS.

In Compact, show one selected detail at a time. Keep materials, ownership, provenance and full price breakdown there. Preserve keyboard access. Display quote age in the footer. Use existing recipe colors inside details so they do not compete with tier labels.

## Compact and Full Details views

Use a small Compact / Full Details toggle on both tabs. Compact opens by default. Remember the choice separately per tab and character. Full Details expands every matching entry into a readable block in the same scrolling list. This lets players compare several entries without repeatedly selecting rows. Keep the existing Classic frame and shared controls.

| Information | Compact | Full Details |
|---|---|---|
| Identity | Tier, name, effect, equipped marker and price | Same heading above every expanded entry |
| Guide | Select for a short reason | Reason, situational alternatives, relevant level range, form interactions and uncertainty |
| Gear | Equipped marker | Current and proposed effects together, numeric change where comparable, replacement conflicts |
| Eligibility | Lock indicator when relevant | Character level, target item restrictions, profession and skill to craft, unmet requirements |
| Materials | Select for breakdown | Each ingredient, held/required, green check, unit price, subtotal and quote age |
| Acquisition | Select for source | Trainer, vendor, reputation, quest, dungeon, boss or world drop, with location and recipe ownership when applicable |
| Pricing | Total and selected quote age in footer | Full market calculation, oldest quote, missing inputs, optional direct purchase price and separate fees |
| Consumables | Name, effect and price with unit | Duration, charges, cost per use, verified hourly cost where meaningful, cooldown, stacking and restrictions |

Compact shows one selected detail at a time. Full Details replaces that panel to avoid repetition. Group related facts under Effect, Materials and Source. Omit irrelevant sections. Explicitly mark missing relevant data. Reuse the same records and calculations in both modes. Avoid extra horizontal scrolling or hover-only facts. Distinguish live equipped gear from preview-level eligibility.

Switching views preserves profile, level preview, search, filters, sort and selection. Anchor the scroll position to the same entry rather than a pixel offset. Verify both tabs at small UI scales, long source names, missing quotes, non-enchanter state and after reload. Confirm totals and tier order match and that switching back restores the compact list.

## Classic interface

Use a movable Blizzard-style book, portrait, gold headings, inset lists, native tooltips and coin icons. Support Escape, scrolling, keyboard search, readable labels, small UI scales and remembered position. Separate styling from logic.

| Area | Behavior |
|---|---|
| Header | Manual profile and target level, equipped or planning mode, search and reset |
| Left | Slots with current enhancement, missing or unresolved status |
| Center | Tier, enchantment, effect and market price. Mark equipped inline. Keep level and profession sorting under More filters. |
| Detail | Old and new effects, ranking rationale, requirements, materials, recipe and sources |
| Footer | Auctionator status, oldest ingredient quote for selection and refresh action |

Search names, stats, materials, NPCs, zones and sources. Combine numeric price, character level and profession skill ranges with slot, tier, usability and ownership filters. Separate target item level from character level. Crafter skill must never hide services from non-enchanters by default. Show locked reasons. Unknown requirements stay uncertain.

## Rankings

Curate BiS, A, B, C and D per profile and level bracket. Default to guide order. Keep guide tiers stable under search, price filters and sorting. Keep rank independent of price. Break ties by name and ID. Explain situational tradeoffs and mark provisional entries. Only claim best verified when coverage supports it.

- Cat - physical throughput, hit saturation and form interactions.
- Bear - distinguish mitigation, survivability and threat.
- Restoration - distinguish throughput from sustained healing and mana efficiency.
- Balance - compare spell hit, damage and mana constraints.

Distinguish empty slot, unenhanced item, recognized effect, unknown ID and pending item data. Match by inventory slot and identity. Refresh on swaps. Warn about replacement conflicts. Show unlike stats side by side.



## Pricing and ownership contract

Use integer copper. Sum consumed quantities times Auctionator unit quotes. Always value owned materials in full. Show direct tradable item quotes separately. Label the route used for sorting. Separate mandatory fees, nonmarket requirements and tips. Exclude reusable tools and recipe purchase from per-use totals.

Example: 8 dust at 50s and 2 essences at 3g total 10g regardless of bag contents. Missing one quote makes the total N/A. Label any known subtotal. Sort incomplete totals last both ways and exclude from strict budgets. Keep browsing functional without Auctionator.

Show each quote age in scan days and summarize the oldest known input. Flag missing ages. Refresh rereads cache. Never manufacture a precise timestamp.

Show carried quantity versus required. Green check only for sufficient bags, excluding bank. Aggregate check requires every material. Update on bag changes without changing price. For enchanters offer yellow learned and gray unlearned with text labels. Unknown until complete scan. Hide ownership for non-enchanters. Mark nonrecipe rewards inapplicable. Cache per character. Filtered scans must never erase known recipes.

## Architecture and milestones

Standalone Lua project. Matching folder and TOC, optional Auctionator, versioned SavedVariables. Bundle reviewed data. Separate pure comparison and cost logic from client adapters and frames. Cache item reads per refresh and retry pending data on events.

| Record | Fields |
|---|---|
| Enhancement | Stable key, effect IDs, stats, compatible slots, restrictions, replacement group |
| Route | Application item, craft spell, recipe item, skill, materials, fees, trainer/vendor coordinates, dungeon/boss, world drop, reputation or quest |
| Ranking | Key, profile, level interval, tier, order, rationale, conditions |
| Evidence | Build, date, source, confidence and unresolved questions |

1. Verify client build, bag counts, equipment IDs and Auctionator parity.
2. Deliver gloves across four profiles with leveling and endgame examples. Demonstrate price sorting, source details, profile switching and equipped comparison.
3. Expand slot coverage. Validate IDs, quantities, overlapping ranks, eligibility boundaries and source completeness. Maintain coverage matrix.
4. Implement profession states using fixtures. Obtain volunteer verification or mark experimental.
5. Test clean installation and upgrades. Prepare beta package.
6. Pilot food immediately after milestone 2, then expand consumables as verified. Later consider combined Auctionator lists. Subtract bags only from shopping quantities.

## Build and local deployment runbook

1. Create separate source and tests. Load data, pure functions, adapters, frames and initialization in TOC order. Lua needs no compilation.
2. Run standalone Lua tests with simulated APIs. Stage runtime files, license and documentation. Plan a PowerShell copy script with dry run and previous-version backup.
3. Install at D:\World of Warcraft\_forever_\Interface\AddOns\EnchantmentsAndEnhancements\EnchantmentsAndEnhancements.toc without double nesting. Restart client for discovery or manifest changes. Enable at character selection.
4. Run /run print(GetBuildInfo()) to verify the interface number. Enable /console scriptErrors 1 and /reload. Open proposed /ee once implemented.
5. Copy changed Lua files and /reload during iteration. Record errors, versions and reproduction steps. Restore prior error settings afterward.
6. Roll back with client closed by restoring only the addon folder. Preserve saved settings and test version migrations.

## Acceptance matrix

| Test | Expected |
|---|---|
| Local non-enchanter | Full browsing and costs without false ownership labels |
| Volunteer enchanter | Verify known, unknown, filtered window, newly learned recipe and relog |
| Add, remove or bank final reagent | Checks change, market totals and sorting stay identical |
| Missing addon, empty cache, partial scan | No errors or false free options. Compare ages and prices to Auctionator |
| Level below and at requirement | Correct eligibility independent of crafter skill |
| Switch all profiles and reload | Correct independent order and remembered selection |
| Swap kit, unknown effect or uncached gear | Correct comparison or explicit pending/unknown |
| Reverse price with filters | Unknown last, reset restores ranking |
| Small resolution and other addons | Readable controls, no collisions or Lua errors |

Automate arithmetic, sorting, eligibility, ownership and catalog integrity. Record live tests separately. See README for current implementation status.

## CurseForge checklist

Recheck name, current submission rules and Forever version. Select license, verify redistribution rights and credit sources. Package one addon folder. Exclude private state and third-party code. Test exact ZIP clean and over prior build. Prepare screenshots, changelog, coverage, limitations, pricing explanation and bug template. Publish only after explicit approval. Review compatibility after patches.


## Consumables | Separate Classic tab

Share profile, target level, search, sources, bag checks and Auctionator age. Replace equipment slots with categories. Show effect, duration, requirements, price per use, owned count and conflicts. Keep temporary applications separate from permanent slot status.

| Category | Decision |
|---|---|
| Food and XP | Filter verified kill XP, secondary stat, level and duration. Offer cheapest XP coverage and best matching stat as separate sorts. |
| Potions | Group mana, health, protection and offensive uses. Show effect range, cooldown group and cost per use. Show price per dose. |
| Oils and stones | Include mana and wizard oils, sharpening and weightstones, plus other verified temporary buffs. Check compatible item, charges, duration, overwrite group and Druid form effectiveness separately. |
| Elixirs, flasks and scrolls | Record stacking, death persistence and restrictions. Flag unknown interactions. |

Store application item, effect and aura IDs independently. Record charges, craft yield, duration, shared cooldown, exclusivity, usable level, skill, source and evidence. Never assume stacking from category alone. Show unknown where unverified.

Show price per use and optional full-duration cost per hour for timed buffs with verified duration and charges. Bag holdings affect readiness only. Separate finished quotes from crafting cost per output. Session planning, duration inputs, aggregate shopping quantities and activity checklists are deferred.

Prototype a leveling food table alongside gloves. Then add oils/stones and potions. Flag known conflicts. Active aura tracking is optional pending client verification.





## Consumable eligibility

Default to Usable at my level. All includes future and unknown requirements with lock reasons. Evaluate use level independently of crafting skill, ownership, cooldown and price. Respect confirmed class and item restrictions, label conditional uses and keep unknown eligibility in All until verified. Refresh on level or equipment changes. Test below, at and above thresholds, missing requirements and noncrafter access.

## Decision | Character level and investment

Do not predict replacement timing, infer spending from item quality or require lifespan settings. Default to actual character level and refresh on level-up. Allow a clearly labeled planning level that leaves live equipment status intact. Respect target item restrictions separately.

Use exact eligibility cutoffs. Keep a shared specialization ranking across levels unless verified mechanics, available alternatives or changing stat priorities justify a documented exception. Give each exception a level range, reason, evidence and applicable forms. A fixed proc contributing a smaller fraction of total damage does not by itself prove that another enchant overtakes it. Compare incremental effects. Leave uncertain interactions unscored.

Level determines relevant options and guidance. Players control spending through optional price limits. Show actual effect differences when comparable. Keep cheaper alternatives visible. No automatic level-based spending caps, slot bonuses or forced upgrades. Test both sides of each override, manual preview and return to live level, and identical eligible effects on items of different rarity.


## Potential features and ideas

These are design notes for later evaluation. None expands the first-release commitments. Keep new information in Full Details or behind an explicit action unless it earns space in Compact.

| Idea | Benefit | Consideration |
|---|---|---|
| Pin two options | Compare price and effects side by side while scrolling | Reuse the detailed fields. Only calculate differences between comparable effects. |
| Link materials or recipe in chat | Make it easier to ask an enchanter for a craft | Prepare editable text and leave sending to the player. |
| Favorites and Auctionator export | Collect ingredients across slots and avoid duplicate searches | Aggregate quantities before checking bags. Preserve full market totals. Verify export syntax. |
| Character overview | Quickly find missing enhancements and open the relevant slot | Distinguish unknown effects from missing ones. Avoid automatic spending advice. |
| Source navigation | Show coordinates or an optional waypoint for trainers and vendors | Require verified locations and faction restrictions. |
| Alternate character recipe knowledge | Identify which character knows a recipe | Timestamp scans and preserve unknown states. Requires enchanter testing. |
| Active consumable indicators | Show active effects, remaining duration and conflicts | Verify aura visibility and stacking first. Keep the reference usable offline from aura state. |
| Guide evidence | Explain unusual leveling ranks and show last verified build | Especially helpful for procs, movement speed and Druid forms. |
| Additional classes and PvP | Expand coverage without changing the interface | Publish coverage by profile. Keep PvP rankings separate. |
| Optional dark skin | Offer a denser visual alternative | Retain Classic default and identical controls. |

### Parked concepts

- Personal stat weights and numeric scores could become an optional advanced comparison if demand warrants it. Keep curated tiers authoritative. Never invent scores for utility or unverified procs.
- Best-value thresholds, cross-slot optimization, inspect overlays and session planning remain deferred. Revisit only with a concrete use case and reliable inputs.
- Equipment lifespan prediction remains excluded. Let players decide how much an item is worth to them.
- First usability check: compare two gloves, identify missing materials and find the recipe source in each view. Then preview a higher level and return to live gear. Use feedback to decide which fields deserve compact placement.

## Shared tiers and Utility

Group comparable choices within a slot, profile and level range. Multiple entries can share any tier including BiS. Alphabetical order within a tier carries no performance meaning. For Cat, group Strength and Agility at comparable benefit. Check magnitude and availability before pairing ranks. Price, bag counts and filtering never change a tier.

Utility is a separate group for profession and convenience effects. Display it after combat tiers with a divider and teal text. Keep movement speed and other meaningful encounter effects in combat tiers with a situational explanation. Unranked and Unverified remain independent of Utility. Shared rows apply across profiles and stages, subject to actual item requirements.

## Beta status and open validation

The repository implements the enhancement browser, both price routes, gear comparisons, level preview and researched kit checks, profession recipe state, and the consumables pilot. The packaging script tests the exact ZIP in disposable clean and upgrade installs.

- Record the live Forever test pass on interface 16001. Check the minimap, both detail views, gear swaps, the profession scan, and Auctionator parity.
- Confirm the remaining provisional ranks, recipe routes and requirements in-game. Prioritize missing leveling enchants and gear effect IDs reported by players. Keep unsupported form interactions and item requirements flagged.
- Expand verified use and target restrictions beyond the kit and consumable pilot. Collect before-and-after gear fixtures for the four Druid profiles.
- Recruit a non-enchanter and a character with Enchanting, Leatherworking or Cooking for recipe-cache and partial-scan testing.
- Capture release screenshots, confirm title, license and game-version metadata, then publish with owner approval. See [the beta listing draft](Release.md).

All nine classes have provisional level-60 PvE rankings. The Shopping tab combines recipe ingredients and can export missing market reagents to Auctionator. See the [current gap audit](Gaps.md) for live checks, broader leveling and PvP rankings, multicharacter recipe knowledge, and active aura tracking.
