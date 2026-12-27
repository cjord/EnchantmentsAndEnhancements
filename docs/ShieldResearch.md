# Shield effects on Forever 1.60.1

An equipped Fatebound Buckler had effect 463 in the second item-link field. The [Mithril application spell](https://www.wowhead.com/forever/spell=9781) gives exactly that effect. The same effect should resolve on other shields, independently of item ID. The link identifies the spike, not the character's profession.

| Spike | Permanent ID | Plans skill | Craft skill | Apply skill | Damage per block |
| --- | ---: | ---: | ---: | ---: | ---: |
| [Iron](https://www.wowhead.com/forever/spell=7216) | 43 | [125](https://www.wowhead.com/forever/item=6044) | [125](https://www.wowhead.com/forever/spell=7221) | [150](https://www.wowhead.com/forever/item=6042) | 8-12 |
| Mithril | 463 | [190](https://www.wowhead.com/forever/item=7976) | [215](https://www.wowhead.com/forever/spell=9939) | [215](https://www.wowhead.com/forever/item=7967) | 16-20 |
| Thorium | 1704 | [250](https://www.wowhead.com/forever/item=12692) | [275](https://www.wowhead.com/forever/spell=16651) | [250](https://www.wowhead.com/forever/item=12645) | 20-30 |

The catalog uses spell requirements for the crafting filter. The item tooltip supplies the application requirement. It is informational because another blacksmith may apply a spike. Confirm the differing plan and craft thresholds in the client. The installed ForeverArtisan Blacksmithing index agrees on materials, but its difficulty endpoint is not the minimum skill.

## Enchanting additions

The linked Forever spell pages provide skill, effect and source. Ingredient IDs and quantities were cross-checked against ForeverArtisan Enchanting.

| Spell | Skill | Permanent ID | Source |
| --- | ---: | ---: | --- |
| [Minor Stamina](https://www.wowhead.com/forever/spell=13378) | 105 | 66 | Trainer |
| [Lesser Protection](https://www.wowhead.com/forever/spell=13464) | 115 | 848 | Drop |
| [Lesser Spirit](https://www.wowhead.com/forever/spell=13485) | 130 | 255 | Trainer |
| [Spirit](https://www.wowhead.com/forever/spell=13659) | 180 | 851 | Trainer |
| [Lesser Block](https://www.wowhead.com/forever/spell=13689) | 195 | 863 | Drop |
| [Greater Spirit](https://www.wowhead.com/forever/spell=13905) | 230 | 907 | Trainer |
| [Superior Spirit](https://www.wowhead.com/forever/spell=20016) | 280 | 1890 | Scarlet Warder |

Frost Resistance (13933) is in the local index. Confirm its permanent ID against a Forever link before enabling automatic matching.
