# Beta 21 proposal | Finished consumables and shopping

Planning only. The Auction House browser tab stays in Beta 22.

## Player workflow

1. Keep existing recipe selections and quantities intact. Add a Finished items view beside Saved recipes and Combined materials. A saved recipe means crafts. A finished target means physical items to keep in bags.
2. Offer Buy item and Craft from the consumable list with a visible selection and confirmation. Default to the current Buy or Craft mode when supported. Existing enchant selections remain recipe-based. Show the other mode if a recipe or finished item cannot be obtained.
3. Show Target, In bags, Missing, Method and Estimated cost. Use a quantity field and plus/minus buttons. Keep fulfilled rows at zero missing until explicitly removed. Refresh on bag updates. Show unknown counts separately.
4. Add a For You action with a preview of eligible finished items, quantities and unavailable entries. Repeating it keeps existing targets intact. Preserve Add recipes. Warn before counting both paths for one item.
5. With the Auction House open, offer Search missing items and Search missing reagents. Use player-triggered Auctionator v1 exact or advanced temporary searches. Never purchase, scan automatically or overwrite a named list. Provide copyable names and quantities if the integration is unavailable.

## Calculation rules

- Missing equals max(0, target minus owned). Use physical items. A five-charge oil counts as one bottle.
- For seven missing items with a yield of four, price two complete crafts and show one extra item. Do not assume a yield if unknown.
- Buy cost uses missing units times the quoted price per item. Craft cost uses full batches, aggregated reagents and any known fees. Show full market cost and remaining cash outlay separately. Deduct shared bag materials once across all recipes.
- Never equate missing quotes with zero. Surface price age and unavailable inputs. Skip bound outputs, class spells and nonmarket supplies in auction searches. Preserve valid ingredient paths for bound outputs.

## Acceptance checks

Preserve Beta 20.1 saved lists across reloads and character changes. Test bag increases and decreases, repeated recommendation imports, multi-output recipes, charges, partial quotes, duplicate reagents, untradeable items, closed Auction House and absent Auctionator. Confirm the search terms and resulting quantities in the live client before release.
