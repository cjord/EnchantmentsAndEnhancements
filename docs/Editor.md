# Catalog editor

Open Editor.html in the installed EnchantsAndEnhancements directory using a recent Edge, Chrome or Firefox. No server, login, Lua installation or network connection is required. The page reads a bundled snapshot. Only the game has live gear, bags and auction information.

## Applying changes

1. To continue earlier edits from WoW, enter `/ee data`, copy the selected code and paste it into **Import / backup** in the editor. Click **Load text**. This step matters after moving the page, clearing browser storage or changing computers.
2. Filter by category or search for an ID, item, effect or source. **Needs review** flags explicit gaps in the shipped data. It does not certify the remaining entries.
3. Edit a source, level, skill, reagent ID, reagent quantity, food amount, yield, charges, numeric enchant stat or per-spec tier where available. Descriptions and flags show the bundled baseline. Indexed identifiers, proc text and nonmarket requirements remain read-only. Linked recipe edits apply to every listed slot. Tier changes apply only to the chosen slot and spec at all levels. Multiple BiS picks are allowed.
4. **Save .txt** backs up the current draft. Browser storage is a convenience, not a durable backup. To restore a file, paste its contents into **Import / backup** and choose **Load text**.
5. Choose **Copy for WoW**, enter `/ee data` in the client and paste the code. **Save edits** replaces the account's complete set. Run `/reload` to apply it. A first installation or manifest change requires a client restart. No executable Lua is imported. Invalid edits are rejected as a set.
6. **Reset record** restores its defaults including linked fields and all its tiers. **Reset draft** clears the browser draft. To remove all in-game overrides select **Stage reset**, **Save edits** and `/reload`.

Keep a text backup before upgrading. Saved overrides use item IDs, spell IDs and slot/name keys. An incompatible update may reject a saved set. Recheck reagent positions after a recipe change. An import replaces edits rather than merging them. The code length limit is 60,000 characters.

## Beta 17 audit

- 645 browser entries. 292 enchant slot entries share 199 recipe tables. 353 consumables include separate ranks and class abilities. The 28 profile selectors show default tiers at level 60.
- Eight rows have explicitly uncertain sources. Core Armor Kit occurs in four slots. The others are Biznicks 247x128 Accurascope, Restorative Potion, Soaring Pamplona and Spinefin Halibut. A populated field can still be provisional, generic or incorrect.
- Both [Alliance](https://www.wowhead.com/forever/quest=2203) and [Horde](https://www.wowhead.com/forever/quest=2501) Badlands Reagent Run II reward panels list Greater Mender's Potion. Older comments cannot establish the current Restorative Potion source.
- New Blasted Lands quest rewards are bound. Use level 45 as the quest gate. Turn-in quantities come from [Snickerfang Jowls](https://www.wowhead.com/forever/quest=2581), [A Boar's Vitality](https://www.wowhead.com/forever/quest=2583), [The Decisive Striker](https://www.wowhead.com/forever/quest=2585), [The Basilisk's Bite](https://www.wowhead.com/forever/quest=2601) and [Vulture's Vigor](https://www.wowhead.com/forever/quest=2603). They are mutually exclusive.

## Maintaining the snapshot

With Python 3 and lupa installed, run `python scripts/build-editor.py` at the repository root after any catalog change. Commit both the template and generated page. Use `python scripts/build-editor.py --check` to compare the snapshot. Run `python scripts/test-editor.py` for the Edge-to-Lua smoke test or pass another Chromium executable path. Run `lua scripts/test-catalog.lua` for validation and atomic import tests.
