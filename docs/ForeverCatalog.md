# Forever catalog review, beta 10

The runtime catalog contains 179 permanent slot entries and 52 consumables. The 157 unique crafting spells below were checked against the Forever branch of Wowhead. The quantity column is the sorted list of ingredient counts for each spell, independent of display order. It catches quantity discrepancies, but cannot detect two ingredients swapped at the same quantity. Multiple slots may use one spell. Quests, standalone items and trainer abilities without crafting recipes are outside this check.

The initial comparison with the installed ForeverArtisan profession indexes found 22 discrepancies. Current Forever spell pages supported the addon over that index in 19 cases. Corrected the other three using [Medium Armor Kit](https://www.wowhead.com/forever/spell=2165), [Sniper Scope](https://www.wowhead.com/forever/spell=12620) and [Mystery Stew](https://www.wowhead.com/forever/spell=15865). The class recipes for the two poisons and two conjured stones were checked directly against their spell records.

## Availability policy

- The old raid-only glove choices Superior Agility and Healing Power, plus cloak Dodge and Subtlety, have no confirmed Forever route. Removed their recipes, guide entries and equipment aliases. This does not affect wrist recipes with similar names. Older saved shopping rows remain removable and supply no inputs.
- Excluded Brilliant Wizard Oil and Brilliant Mana Oil. A recipe record or old reputation listing does not establish an attainable reputation path. Added [Minor Wizard Oil](https://www.wowhead.com/forever/item=20758), [Minor Mana Oil](https://www.wowhead.com/forever/item=20752) and [Lesser Wizard Oil](https://www.wowhead.com/forever/item=20753) using Forever vendor records.
- Boots Spirit retains a source warning. The Constitution item tooltip says 150 HP and the spell's internal label says 100. Retain the [Forever item tooltip](https://www.wowhead.com/forever/item=11642) pending an equipped test. Quest prerequisites, vendor stock, live proc behavior, item restrictions and all individual tier recommendations still need client verification. Earlier audit notes describe historical builds.

## Gear advisor

Hover supported equipment to see at most one higher-tier guide option for your selected profile at the actual character level. The advisor prefers the better tier, then the lowest known full material price. Eligibility checks rely on recorded requirements. The advisor ignores current Utility, unknown and BiS effects and never changes gear, buys materials or modifies the shopping list.

## Craft reference

| Forever spell | Catalog name | Ingredient quantities |
| --- | --- | --- |
| [2152](https://www.wowhead.com/forever/spell=2152) | Light | 1 |
| [2165](https://www.wowhead.com/forever/spell=2165) | Medium | 1, 4 |
| [2331](https://www.wowhead.com/forever/spell=2331) | Minor Mana Potion | 1, 1, 1 |
| [2539](https://www.wowhead.com/forever/spell=2539) | Spiced Wolf Meat | 1, 1 |
| [2544](https://www.wowhead.com/forever/spell=2544) | Crab Cake | 1, 1 |
| [3173](https://www.wowhead.com/forever/spell=3173) | Lesser Mana Potion | 1, 1, 1 |
| [3452](https://www.wowhead.com/forever/spell=3452) | Mana Potion | 1, 1, 1 |
| [3780](https://www.wowhead.com/forever/spell=3780) | Heavy | 1, 5 |
| [3977](https://www.wowhead.com/forever/spell=3977) | Crude Scope | 1, 1, 1 |
| [3978](https://www.wowhead.com/forever/spell=3978) | Standard Scope | 1, 1 |
| [7221](https://www.wowhead.com/forever/spell=7221) | Iron Shield Spike | 4, 6 |
| [7418](https://www.wowhead.com/forever/spell=7418) | Inferior Stamina | 1 |
| [7420](https://www.wowhead.com/forever/spell=7420) | Inferior Stamina | 1 |
| [7454](https://www.wowhead.com/forever/spell=7454) | Minor Resistance | 1, 1 |
| [7457](https://www.wowhead.com/forever/spell=7457) | Minor Stamina | 2 |
| [7751](https://www.wowhead.com/forever/spell=7751) | Brilliant Smallfish | 1 |
| [7771](https://www.wowhead.com/forever/spell=7771) | Minor Protection | 2 |
| [7779](https://www.wowhead.com/forever/spell=7779) | Minor Agility | 1, 2 |
| [7782](https://www.wowhead.com/forever/spell=7782) | Minor Strength | 3 |
| [7788](https://www.wowhead.com/forever/spell=7788) | Minor Striking | 1, 1, 1 |
| [7863](https://www.wowhead.com/forever/spell=7863) | Minor Stamina | 4 |
| [8604](https://www.wowhead.com/forever/spell=8604) | Herb Baked Egg | 1, 1 |
| [9918](https://www.wowhead.com/forever/spell=9918) | Solid Sharpening Stone | 1 |
| [9939](https://www.wowhead.com/forever/spell=9939) | Mithril Shield Spike | 2, 4, 4 |
| [10487](https://www.wowhead.com/forever/spell=10487) | Thick | 1, 5 |
| [11343](https://www.wowhead.com/forever/spell=11343) | Instant Poison VI | 1, 4 |
| [11358](https://www.wowhead.com/forever/spell=11358) | Deadly Poison IV | 1, 5 |
| [11448](https://www.wowhead.com/forever/spell=11448) | Greater Mana Potion | 1, 1, 1 |
| [11461](https://www.wowhead.com/forever/spell=11461) | Arcane Elixir | 1, 1, 1 |
| [12620](https://www.wowhead.com/forever/spell=12620) | Sniper Scope | 1, 1, 2 |
| [13378](https://www.wowhead.com/forever/spell=13378) | Minor Stamina | 1, 1 |
| [13464](https://www.wowhead.com/forever/spell=13464) | Lesser Protection | 1, 1 |
| [13485](https://www.wowhead.com/forever/spell=13485) | Lesser Spirit | 1, 2 |
| [13501](https://www.wowhead.com/forever/spell=13501) | Lesser Stamina | 1 |
| [13529](https://www.wowhead.com/forever/spell=13529) | Lesser Impact | 1, 1 |
| [13612](https://www.wowhead.com/forever/spell=13612) | Mining | 1, 1 |
| [13617](https://www.wowhead.com/forever/spell=13617) | Herbalism | 1, 1 |
| [13620](https://www.wowhead.com/forever/spell=13620) | Fishing | 1, 1 |
| [13626](https://www.wowhead.com/forever/spell=13626) | Minor Stats | 1, 1, 1 |
| [13631](https://www.wowhead.com/forever/spell=13631) | Lesser Stamina | 1 |
| [13637](https://www.wowhead.com/forever/spell=13637) | Lesser Agility | 1 |
| [13659](https://www.wowhead.com/forever/spell=13659) | Spirit | 1, 1 |
| [13689](https://www.wowhead.com/forever/spell=13689) | Lesser Block | 1, 1, 1 |
| [13693](https://www.wowhead.com/forever/spell=13693) | Striking | 1, 1 |
| [13698](https://www.wowhead.com/forever/spell=13698) | Skinning | 1, 1 |
| [13815](https://www.wowhead.com/forever/spell=13815) | Agility | 1 |
| [13817](https://www.wowhead.com/forever/spell=13817) | Stamina | 2 |
| [13841](https://www.wowhead.com/forever/spell=13841) | Advanced Mining | 1, 2 |
| [13868](https://www.wowhead.com/forever/spell=13868) | Advanced Herbalism | 1, 2 |
| [13882](https://www.wowhead.com/forever/spell=13882) | Lesser Agility | 1 |
| [13887](https://www.wowhead.com/forever/spell=13887) | Strength | 1, 2 |
| [13890](https://www.wowhead.com/forever/spell=13890) | Minor Speed | 1, 1, 1 |
| [13898](https://www.wowhead.com/forever/spell=13898) | Fiery Weapon | 1, 2 |
| [13905](https://www.wowhead.com/forever/spell=13905) | Greater Spirit | 1, 2 |
| [13943](https://www.wowhead.com/forever/spell=13943) | Greater Striking | 1, 1 |
| [13948](https://www.wowhead.com/forever/spell=13948) | Minor Haste | 1, 1 |
| [15855](https://www.wowhead.com/forever/spell=15855) | Roast Raptor | 1, 1 |
| [15865](https://www.wowhead.com/forever/spell=15865) | Mystery Stew | 1, 1 |
| [15935](https://www.wowhead.com/forever/spell=15935) | Crispy Bat Wing | 1, 1 |
| [16640](https://www.wowhead.com/forever/spell=16640) | Dense Weightstone | 1 |
| [16641](https://www.wowhead.com/forever/spell=16641) | Dense Sharpening Stone | 1 |
| [16651](https://www.wowhead.com/forever/spell=16651) | Thorium Shield Spike | 2, 4, 4 |
| [17552](https://www.wowhead.com/forever/spell=17552) | Mighty Rage Potion | 1, 2 |
| [17553](https://www.wowhead.com/forever/spell=17553) | Superior Mana Potion | 1, 1, 1 |
| [17570](https://www.wowhead.com/forever/spell=17570) | Greater Stoneshield Potion | 1, 1, 3 |
| [17571](https://www.wowhead.com/forever/spell=17571) | Elixir of the Mongoose | 1, 2, 2 |
| [17573](https://www.wowhead.com/forever/spell=17573) | Greater Arcane Elixir | 1, 1, 2 |
| [17580](https://www.wowhead.com/forever/spell=17580) | Major Mana Potion | 1, 1, 2 |
| [17635](https://www.wowhead.com/forever/spell=17635) | Flask of the Titans | 1, 1, 6, 20 |
| [17636](https://www.wowhead.com/forever/spell=17636) | Flask of Distilled Wisdom | 1, 1, 6, 20 |
| [17637](https://www.wowhead.com/forever/spell=17637) | Flask of Supreme Power | 1, 1, 6, 20 |
| [17728](https://www.wowhead.com/forever/spell=17728) | Major Spellstone | 1 |
| [17953](https://www.wowhead.com/forever/spell=17953) | Major Firestone | 1 |
| [18243](https://www.wowhead.com/forever/spell=18243) | Nightfin Soup | 1, 1 |
| [18245](https://www.wowhead.com/forever/spell=18245) | Lobster Stew | 1, 1 |
| [18247](https://www.wowhead.com/forever/spell=18247) | Baked Salmon | 1, 1 |
| [19058](https://www.wowhead.com/forever/spell=19058) | Rugged | 5 |
| [20010](https://www.wowhead.com/forever/spell=20010) | Superior Strength | 6, 6 |
| [20011](https://www.wowhead.com/forever/spell=20011) | Superior Stamina | 15 |
| [20012](https://www.wowhead.com/forever/spell=20012) | Greater Agility | 2, 2 |
| [20013](https://www.wowhead.com/forever/spell=20013) | Greater Strength | 4, 4 |
| [20014](https://www.wowhead.com/forever/spell=20014) | Greater Resistance | 1, 1, 1, 1, 1, 1 |
| [20015](https://www.wowhead.com/forever/spell=20015) | Superior Defense | 8 |
| [20016](https://www.wowhead.com/forever/spell=20016) | Superior Spirit | 2, 4 |
| [20017](https://www.wowhead.com/forever/spell=20017) | Greater Stamina | 6 |
| [20020](https://www.wowhead.com/forever/spell=20020) | Greater Stamina | 6 |
| [20023](https://www.wowhead.com/forever/spell=20023) | Greater Agility | 8 |
| [20024](https://www.wowhead.com/forever/spell=20024) | Spirit | 1, 2 |
| [20025](https://www.wowhead.com/forever/spell=20025) | Greater Stats | 4, 10, 15 |
| [20026](https://www.wowhead.com/forever/spell=20026) | Major Stamina | 1, 6 |
| [20028](https://www.wowhead.com/forever/spell=20028) | Major Intellect | 1, 3 |
| [20030](https://www.wowhead.com/forever/spell=20030) | Superior Impact | 4, 10 |
| [20034](https://www.wowhead.com/forever/spell=20034) | Crusader | 2, 4 |
| [22749](https://www.wowhead.com/forever/spell=22749) | Spell Power | 2, 4, 4, 4, 4, 12 |
| [22750](https://www.wowhead.com/forever/spell=22750) | Healing Power | 1, 4, 6, 6, 8 |
| [22761](https://www.wowhead.com/forever/spell=22761) | Runn Tum Tuber Surprise | 1, 1 |
| [23800](https://www.wowhead.com/forever/spell=23800) | Agility | 2, 4, 6, 6 |
| [23802](https://www.wowhead.com/forever/spell=23802) | Healing Power | 2, 4, 6, 20 |
| [24801](https://www.wowhead.com/forever/spell=24801) | Smoked Desert Dumplings | 1, 1 |
| [25124](https://www.wowhead.com/forever/spell=25124) | Minor Wizard Oil | 1, 1, 1 |
| [25125](https://www.wowhead.com/forever/spell=25125) | Minor Mana Oil | 1, 1, 2 |
| [25126](https://www.wowhead.com/forever/spell=25126) | Lesser Wizard Oil | 1, 1, 2 |
| [25127](https://www.wowhead.com/forever/spell=25127) | Lesser Mana Oil | 1, 1, 1 |
| [25128](https://www.wowhead.com/forever/spell=25128) | Wizard Oil | 1, 2, 3 |
| [27837](https://www.wowhead.com/forever/spell=27837) | Agility | 4, 6, 10, 14 |
| [1213622](https://www.wowhead.com/forever/spell=1213622) | Holy Power | 1, 2, 2, 5 |
| [1213626](https://www.wowhead.com/forever/spell=1213626) | Arcane Power | 1, 2, 5 |
| [1219577](https://www.wowhead.com/forever/spell=1219577) | Superior Intellect | 2, 2, 18 |
| [1219578](https://www.wowhead.com/forever/spell=1219578) | Excellent Spirit | 2, 2, 18 |
| [1219579](https://www.wowhead.com/forever/spell=1219579) | Wisdom | 1, 1, 6, 18 |
| [1219580](https://www.wowhead.com/forever/spell=1219580) | Spellblasting | 1, 3, 6, 24 |
| [1219581](https://www.wowhead.com/forever/spell=1219581) | Excellent Stamina | 2, 6, 18 |
| [1219587](https://www.wowhead.com/forever/spell=1219587) | Agility | 1, 3, 9 |
| [1220623](https://www.wowhead.com/forever/spell=1220623) | Critical Strike | 1, 5, 15 |
| [1220624](https://www.wowhead.com/forever/spell=1220624) | Greater Spellpower | 2, 3, 9, 12 |
| [1244431](https://www.wowhead.com/forever/spell=1244431) | Minor Healing Potion | 1, 1, 1 |
| [1244432](https://www.wowhead.com/forever/spell=1244432) | Lesser Healing Potion | 1, 1, 2 |
| [1244433](https://www.wowhead.com/forever/spell=1244433) | Healing Potion | 1, 1, 1 |
| [1244434](https://www.wowhead.com/forever/spell=1244434) | Greater Healing Potion | 1, 1, 3 |
| [1244435](https://www.wowhead.com/forever/spell=1244435) | Superior Healing Potion | 1, 1, 1 |
| [1244436](https://www.wowhead.com/forever/spell=1244436) | Major Healing Potion | 1, 1, 3 |
| [1248498](https://www.wowhead.com/forever/spell=1248498) | Lesser Healing Power | 2 |
| [1248500](https://www.wowhead.com/forever/spell=1248500) | Greater Agility | 1, 3 |
| [1248528](https://www.wowhead.com/forever/spell=1248528) | Advanced Skinning | 1, 2 |
| [1248599](https://www.wowhead.com/forever/spell=1248599) | Superior Agility | 1, 3, 3 |
| [1248607](https://www.wowhead.com/forever/spell=1248607) | Mighty Spell Power | 2, 2, 2, 4, 4, 6 |
| [1248636](https://www.wowhead.com/forever/spell=1248636) | Mighty Healing Power | 4, 4, 4, 4, 4, 6 |
| [1248640](https://www.wowhead.com/forever/spell=1248640) | Superior Strength | 2, 4, 8 |
| [1248645](https://www.wowhead.com/forever/spell=1248645) | Natural Power | 2, 4, 5 |
| [1248661](https://www.wowhead.com/forever/spell=1248661) | Superior Intellect | 10 |
| [1248665](https://www.wowhead.com/forever/spell=1248665) | Superior Deflection | 3 |
| [1248757](https://www.wowhead.com/forever/spell=1248757) | Insight | 4, 4, 4, 4, 10 |
| [1248760](https://www.wowhead.com/forever/spell=1248760) | Recovery | 4, 4, 4, 6, 6 |
| [1248805](https://www.wowhead.com/forever/spell=1248805) | Revelation | 2, 2, 4, 6, 8 |
| [1249019](https://www.wowhead.com/forever/spell=1249019) | Strength | 2, 4, 4, 4, 10 |
| [1249057](https://www.wowhead.com/forever/spell=1249057) | Spell Power | 2, 2, 2, 5, 8 |
| [1249058](https://www.wowhead.com/forever/spell=1249058) | Healing Power | 2, 3, 4, 4, 4 |
| [1249059](https://www.wowhead.com/forever/spell=1249059) | Agility | 2, 2, 2, 4, 6 |
| [1249060](https://www.wowhead.com/forever/spell=1249060) | Deflection | 2, 2, 2, 2, 8 |
| [1249071](https://www.wowhead.com/forever/spell=1249071) | Absorption | 2, 4, 10 |
| [1249958](https://www.wowhead.com/forever/spell=1249958) | Royal Tea | 1, 2 |
| [1249962](https://www.wowhead.com/forever/spell=1249962) | Sage's Tea | 1, 2 |
| [1250145](https://www.wowhead.com/forever/spell=1250145) | Savory Turtle Stew | 3, 3 |
| [1250149](https://www.wowhead.com/forever/spell=1250149) | Swiftstrike Steak | 2, 3 |
| [1251734](https://www.wowhead.com/forever/spell=1251734) | Major Spellblasting Potion | 1, 1, 2 |
| [1251740](https://www.wowhead.com/forever/spell=1251740) | Major Frenzy Potion | 1, 2, 2 |
| [1254965](https://www.wowhead.com/forever/spell=1254965) | Forceful Rugged | 1, 1, 1, 2, 2 |
| [1254966](https://www.wowhead.com/forever/spell=1254966) | Mystic Rugged | 1, 1, 1, 2, 2 |
| [1255073](https://www.wowhead.com/forever/spell=1255073) | Forceful Thick | 1, 2, 2 |
| [1255074](https://www.wowhead.com/forever/spell=1255074) | Mystic Thick | 1, 2, 2 |
| [1255095](https://www.wowhead.com/forever/spell=1255095) | Forceful Heavy | 1, 2, 2 |
| [1255096](https://www.wowhead.com/forever/spell=1255096) | Mystic Heavy | 1, 2, 2 |
| [1255123](https://www.wowhead.com/forever/spell=1255123) | Forceful Medium | 1, 2, 2 |
| [1255124](https://www.wowhead.com/forever/spell=1255124) | Mystic Medium | 1, 2, 2 |
| [1306532](https://www.wowhead.com/forever/spell=1306532) | Wild Leather | 3, 22 |
| [1306546](https://www.wowhead.com/forever/spell=1306546) | SAF-T Ultra Precision Scope | 1, 12 |
| [1328948](https://www.wowhead.com/forever/spell=1328948) | Speed | 1, 2, 2, 8 |
