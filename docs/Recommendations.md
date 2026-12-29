# Recommendations page proposal

## Goal

Answer two questions in one screen. What can I use now? Which equipped slot deserves attention first?

Add **For You** before Enchantments. Keep the user's current landing tab on upgrade and remember the last tab. Keep class, spec, level and Buy/Craft controls visible. Replace the search box with a compact profile summary on this page so the header fits at minimum width. Label previews clearly. In a different class preview, suppress personal gear advice.

## First screen

Show at most five consumable rows and one gear suggestion without scrolling at default height. Use the existing icon, gold name, one-line effect, bag count, price per use and List checkbox. Hover shows rationale, requirements, source, price age and materials. Click to open the matching category with that item in view. Back returns to the same recommendation state. Preserve the user's existing browser filters and search separately.

| Row | How to choose |
| --- | --- |
| XP food | Highest usable weighted bonus. Keep the common XP bonus in the tooltip. |
| Combat potion | Healing Power for healers, spell damage for casters, attack power for physical damage, armor for tanks. Compare within a single effect and duration family. |
| Recovery | Show direct health and mana as separate choices in one row for mana users. Omit mana for non-mana classes. Exclude risky and combined recovery from automatic picks. |
| Long buff | One eligible role-appropriate elixir or flask. Offer alternatives through Browse. Avoid claiming two buffs stack without Forever evidence. |
| Weapon buff | Check equipped weapon, class, form and application rules. Hide when compatibility is unknown. Keep proc-only alternatives available in Browse. |
| Gear | Show one missing eligible enhancement first, otherwise one verified higher-tier upgrade. State the slot, effect and tier. Never treat unknown equipped effects as missing. |

Example healer row at level 45 with no market quote

**Healing Power** · Superior Mender's Potion · +62 healing for 30 sec · Price unavailable

## Implementation order

1. Extract a pure recommendation selector shared by the browser and For You. Pass a complete catalog snapshot, profile, level, equipment, hit context and prices. Browser-only filters must never silently change For You. Replace max-rank name matching with effect families and explicit rank metadata. Resolve Survival Hunter's melee guide versus ranged weight profile before including it.
2. Filter for known usability first. Compare like effects only. Use raw amounts for recovery and Mender potions, weighted stats for comparable multi-stat effects. Break ties by known lower price, then name. Missing prices must never remove the strongest pick. Leave unsupported effects unranked.
3. Render the rows using existing Shopping keys, bag counts and quote cache. Do not issue auction queries. Keep value alternatives in the browser. Require at least 60% of the best benefit and 25% better benefit per gold with comparable, recent quotes. Define an age limit before surfacing any value label here.
4. Add the gear suggestion after the consumable rows pass tests. Refresh on gear, level, profile, zone, bag and price changes. Defer active buff tracking and shopping bundles until stacking and per-use quantities are validated.

## Audit and acceptance

Beta 14 includes 108 foods, 74 potions, 66 weapon buffs, 55 elixirs, nine flasks and one scroll. All have a use level in the catalog. This does not establish full Forever coverage.

- Confirm sources for Soaring Pamplona, Spinefin Halibut and Restorative Potion. Check scroll ranks and healer coatings against Forever records. Avoid importing Classic-only items.
- Six elixirs and four flasks lack direct scores, including Phalanx, Titans and Distilled Wisdom. Model health, mana and compound bonuses before suggesting those automatically. Keep immunities, procs and resistance effects contextual.
- Test 28 profiles at low, intermediate and maximum levels. Test Mender boundaries at 5, 15, 25, 35, 45 and 55. Verify no locked picks, invalid weapons, duplicate shopping rows or stale profile data.
- Verify both themes with My Gear open, minimum width, large fonts and Dungeon Journal in front. Test quote changes, missing prices, no Auctionator, empty bags, unavailable equipment, hit caps and switching back to a filtered list.
