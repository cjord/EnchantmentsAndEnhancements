# Enchants & Enhancements

WoW Forever PvE reference for Druid Cat, Bear, Restoration and Balance. Early research build. **All tiers are unverified.**

- [Tier matrix, evidence and open questions](docs/Tiers.md)
- [Design sheets](docs/Design.md) and [interactive mockups](docs/Mockups.html) (download and open locally)
- [Development plan](docs/Plan.md)

## Try the research build

Run from the checkout in PowerShell.

```powershell
.\scripts\test.ps1
.\scripts\deploy-local.ps1 -WhatIf
.\scripts\deploy-local.ps1
```

Default client is D:\World of Warcraft\_forever_. Override with -GameRoot pointing to another _forever_ installation. The installer copies manifest files only, checks hashes, and retains the previous addon folder outside AddOns. To roll back, close WoW, move the current EnchantsAndEnhancements folder aside and move the printed backup back to that exact folder name. SavedVariables are untouched.

Enable the addon and restart for initial discovery. Check /run print(GetBuildInfo()) against the provisional interface 16001. Use /ee restoration gloves, /ee bear or /enchantsande cat leveling. Use /reload after Lua edits. The current addon searches tier notes in chat. It does not yet render the proposed windows, determine eligibility or query live Auctionator prices. No CurseForge release yet.
Use /ee utility or /ee cat gloves. Shared profession entries appear once and also match profile searches. Ties are intentional.
