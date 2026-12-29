# Enchantments and Enhancements | Interface sheets

**Current UI decision.** Classic is the default. Options offers Modern with the same controls and data. The Druid specialization dropdown selects Feral (Cat), Feral (Bear), Restoration or Balance. Save both choices per character. Manual selection avoids guessing Cat versus Bear from shared talents. This supersedes earlier skin deferrals.

Open Mockups.html locally. Switch tabs and toggle Full Details to inspect four layouts. All fixture prices, levels, effects and ownership states are illustrative. The tier matrix governs research. The prototype demonstrates layout only.

## Sheet 1 · Enchantments

Use a movable native portrait frame, two tabs, inset equipment rail and aligned currency. Target 810 × 520 UI units with a 144-unit rail, 32-unit rows and 8-unit gutters. Scale to fit smaller screens. Compact shows tier, name, effect and price. A selected row reveals one detail panel. Full Details repeats the panel beneath every result in one scrolling list. Preserve the top visible record when switching. Show equipped independently of tier.

## Sheet 2 · Consumables

Reuse the same shell. Replace slots with food, potions, elixirs, flasks, oils and stones. Replace tier with use level. Default to usable at my level. All shows locked entries and reasons. Preview changes the target level while retaining actual bag counts. Show unit, charges and duration explicitly. Do not infer stacking or XP from category.

## Sheet 3 · Components and states

| Element | Treatment |
|---|---|
| Title and selected frame | Native gold text, thin amber outline |
| Background | Dark leather, charcoal inset, restrained metallic edges |
| Tier | BiS orange, A purple, B blue, C green, D silver. Always print the label |
| Evidence | Separate Unverified text, even for proposed BiS. Unknown rank uses a dash |
| Recipe | Yellow learned, gray unlearned, unknown until scanned |
| Materials | Green check only with adequate carried quantity. Print held and needed |
| Price | Right aligned coin units. Unknown N/A sorts last. Show oldest quote age in scan days |
| Focus | Distinct outline. Enter selects, Escape closes. No hover-only information |

Use native assets at runtime. Concept artwork is illustrative and must not supply game data. Test long names, missing prices, level preview, keyboard navigation and small UI scale.
Use a separate teal Utility group after combat tiers. Equal tiers share the same treatment, including multiple BiS entries.
