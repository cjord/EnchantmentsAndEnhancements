local _,ns=...

-- Forever rules and role sources are indexed in docs/Recommendations.md.
local function components(entry,w)
  return ns.consumableStats(entry,w) or {}
end

function ns.stackHint(entry,w)
  local group=ns.consumableGroup(entry)
  if entry.item==12217 then return "Stacks with Well Fed. A 5% melee trigger has a 10-second cooldown." end
  if group=="Blasted Lands" then return "One Blasted Lands buff. Craft prices cover quest turn-in materials." end
  if group=="Alcohol" then return "Use one alcohol buff alongside food." end
  if entry.item==12451 then return "Shares the Strength bonus with Strength elixirs. Keep the larger bonus." end
  if entry.item==12460 or entry.item==12820 then return "Juju Might and Winterfall Firewater share the melee attack power bonus." end
  if entry.item==12458 then return "Check Arcane Intellect before spending E'ko on this buff." end
  if entry.xp then return "One Well Fed food. Compatible with flasks and elixirs." end
  if entry.category=="Potions" then return "Combat choice. Using this delays other potions, including emergency recovery." end
  if group=="Flasks" then return "One flask. Compatible with food and elixirs." end
  if group=="Elixirs" then
    local names={}
    local stats=components(entry,w)
    for stat in pairs(stats) do names[#names+1]=stat end
    table.sort(names)
    if #names>0 then
      return "Only the highest elixir bonus per stat counts ("..table.concat(names,", ")..")."..
        (stats.Intellect and " Check Arcane Intellect." or "")..
        (stats.Spirit and " Check Divine Spirit." or "")
    end
  end
  if entry.needsWeapon then
    if entry.allowedClasses then return "One class imbue per weapon. Can coexist with an oil or stone." end
    return "One oil or stone per weapon. Can coexist with a class imbue."
  end
end

-- Value picks require comparable fresh prices in the selected mode.
local function fresh(row,mode)
  if mode=="craft" and row.quote.incompleteAge then return end
  local age=row.quote[mode.."Age"]
  if age and age>=0 and age<=3 then return row.quote[mode] end
end

local function choose(pool,mode,raid)
  local top
  for _,r in ipairs(pool) do
    local price=r.quote[mode] or math.huge
    local prior=top and top.quote[mode] or math.huge
    if not top or r.benefit>top.benefit or (r.benefit==top.benefit and
      (price<prior or (price==prior and r.entry.name<top.entry.name))) then top=r end
  end
  if not top or raid then return top end
  local value
  for _,r in ipairs(pool) do
    local gain=ns.valueGain(r.benefit,fresh(r,mode),fresh(top,mode),top.benefit)
    if gain and (not value or gain>value.valueGain or
        (gain==value.valueGain and r.benefit>value.benefit)) then
      r.valueGain=gain
      r.comparedTo=top.entry.name
      value=r
    end
  end
  return value or top
end

-- Raid profile overrides are indexed by the same class and specialization as the browser.
-- Tuple fields: flask, primary potion, preferred weapon coating, optional weapon rationale.
local mage={13512,250937,20750}
local healer={13511,13444,20747}
local hunter={13511,250943,20747}
local rogue={13510,250943,18262}
local raids={
  Druid={Cat={13510,13442},Bear={13510,13455},Restoration=healer,Balance=mage},
  Warrior={Arms={13510,13442},Fury={13510,13442,18262},Protection={13510,13455,18262}},
  Rogue={Combat=rogue,Assassination=rogue,Subtlety=rogue},
  Hunter={["Beast Mastery"]=hunter,Marksmanship=hunter,Survival={13511,250943,20747,
    "Ranged Survival. Consider Elemental Sharpening Stone for melee weaving."}},
  Paladin={Holy=healer,Retribution={13512,250937,3824,"Single-target Shadow Oil. Wizard Oil is a fixed spell bonus."},
    Protection={13510,13455,3829,"Threat option. Shadow Oil or Wizard Oil are alternatives."}},
  Shaman={Restoration=healer,Elemental=mage,Enhancement={13512,13444,18262,
    "Can coexist with Windfury Weapon. Consider an oil for a spell-heavy build."}},
  Mage={Fire=mage,Frost=mage,Arcane=mage},
  Priest={Holy=healer,Discipline=healer,Shadow=mage},
  Warlock={Affliction=mage,Destruction=mage,Demonology=mage},
}
local potionNotes={
  [13444]="Mana sustain. Save the potion for a healing or damage window if mana is covered.",
  [13442]="Rage and Strength. Frenzy is an attack power alternative.",
  [13455]="Physical mitigation. Switch to protection for magic-heavy encounters.",
  [250937]="Spell burst. Reserve for mana or protection when needed.",
  [250943]="Attack power burst. Save for emergency recovery if needed.",
}
local schools={Fire="Fire Damage",Frost="Frost Damage",Shadow="Shadow Damage",Elemental="Nature Damage",Balance="Nature Damage"}
local function elixirSlot(role,stats,spec,class)
  if role=="healer" then
    if stats["Healing Power"] then return "Elixir" end
    if stats.MP5 then return "Second" end
  elseif role=="caster" then
    if stats["Spell Damage"] then return "Elixir" end
    local school=schools[spec] or (class=="Warlock" and "Shadow Damage")
    if school and stats[school] then return "Second" end
  elseif role=="tank" then
    if stats.Armor then return "Elixir" end
    if stats.Agility then return "Second" end
  else
    if stats.Agility or (role=="melee" and stats.Strength) then return "Elixir" end
  end
end

local function coating(entry,role,class)
  if entry.allowedClasses then return end
  if (role=="healer" or role=="hunter") and (entry.item==20745 or entry.item==20747) then return components(entry,{}).MP5 end
  if (role=="caster" or (class=="Paladin" and role~="healer")) and ns.consumableGroup(entry)=="Casters" then return components(entry,{})["Spell Power"] end
  if class~="Paladin" and (role=="melee" or role=="tank") then
    local stats=components(entry,{role=role})
    return stats["sharp weapon damage"] or stats["blunt weapon damage"]
  end
end

-- Only compare compatible effects. A flask is a role pick, never synthetic HP/MP stat points.
function ns.recommendations(level,class,spec,weapon,mode,w,source)
  if not level then return {} end
  local raid=level>=60
  local role=w.role
  local profile=raid and raids[class] and raids[class][spec]
  local targetFlask=profile and profile[1]
  local hybrid=raid and (spec=="Retribution" or spec=="Enhancement")
  if raid and not hybrid and (role=="melee" or role=="hunter") and ns.inHyjal() then
    local hit=w.hit and ns.statScore({Hit=2},w) or 0
    targetFlask=hit>ns.statScore({["Critical Strike"]=2},w) and 274273 or 274274
  end
  local result,pools={},{}
  local function offer(key,e,benefit,score)
    if not benefit or benefit<=0 then return end
    local pool=pools[key] or {}
    pools[key]=pool
    pool[#pool+1]={entry=e,state="Usable",benefit=benefit,score=score,weightSource=source,
      description=e.xp and (ns.foodBonus(e)..(raid and "" or "  /  +5% kill XP")) or e.effect,
      quote=ns.consumableQuote(e)}
  end
  local function pick(key,label,why)
    local r=choose(pools[key] or {},mode,raid)
    if r then
      r.purpose,r.why=label,why
      result[#result+1]=r
    end
    return r
  end
  for _,e in ipairs(ns.consumables) do
    if not ns.hiddenBuff(e) and ns.consumableEligibility(e,level,weapon,class)=="Usable" and not (e.source or ""):find("unconfirmed") then
      local group=ns.consumableGroup(e)
      local stats=components(e,w)
      local score=ns.statScore(stats,w)
      if raid and e.item==12451 and role=="melee" and not hybrid and (ns.itemCount(e.item) or 0)>0 then
        -- Use an owned Juju only as an alternative to Strength, never as another stacking bonus.
        offer(spec=="Cat" and "Strength" or "Elixir",e,score,score)
      elseif e.xp then
        offer("Food",e,score,score)
      elseif group=="Elixirs" and e.duration==3600 then
        local slot=elixirSlot(role,stats,spec,class)
        if hybrid then
          slot=stats["Spell Damage"] and "Elixir" or
            ((spec=="Retribution" and stats["Holy Damage"] or spec=="Enhancement" and stats["Nature Damage"]) and "Second" or nil)
        end
        if slot and not (raid and stats.Intellect) then
          local amount=score
          if hybrid then amount=stats["Spell Damage"] or stats["Holy Damage"] or stats["Nature Damage"] end
          if role=="tank" and stats.Armor then amount=stats.Armor end
          if raid and class=="Druid" and spec=="Cat" and stats.Strength and not stats.Agility then slot="Strength" end
          if role=="healer" then amount=stats["Healing Power"] or stats.MP5 end
          if role=="caster" then amount=stats["Spell Damage"] or score end
          offer(slot,e,amount,score)
        end
      elseif e.category=="Potions" then
        if profile and e.item==profile[2] then offer("Potion",e,1)
        elseif not raid then offer(group,e,ns.recoveryAmount(e)) end
      elseif raid and e.item==targetFlask then offer("Flask",e,1)
      elseif e.needsWeapon then
        if profile and e.item==profile[3] then offer("Preferred",e,1,score)
        else offer("Weapon",e,coating(e,role,class),score) end
      end
    end
  end
  pick("Food",raid and "Well Fed" or "XP food","Weighted food bonus for this specialization.")
  if raid then
    local why="General raid choice. Adjust for encounter mechanics."
    if targetFlask==274273 then why="Hyjal bonus. Uncapped hit has higher weighted benefit than crit."
    elseif targetFlask==274274 then why="Hyjal bonus. Crit preferred when hit is capped, less valuable or unknown."
    elseif role=="melee" and not hybrid then why="Optional defensive flask outside Hyjal." end
    pick("Flask","Flask",why)
  end
  local first=pick("Elixir","Elixir","Primary one-hour stat buff for this role.")
  if raid then
    if role=="melee" and not hybrid and first then
      -- Avoid double crit and other redundant bonuses even if a secondary stat would survive.
      local used=components(first.entry,w)
      local alternatives=pools.Strength or pools.Elixir
      pools.Second={}
      for _,r in ipairs(alternatives) do
        local overlap=false
        for key in pairs(components(r.entry,w)) do if used[key] then overlap=true end end
        if not overlap then table.insert(pools.Second,r) end
      end
    end
    pick("Second","Extra elixir","A separate stat group from the first elixir.")
    for _,r in ipairs(result) do
      if r.entry.item==12451 then
        r.purpose="Juju"
        r.why="Already in bags. Use in place of a Strength elixir."
      end
    end
  end
  local coatingNote="Compatible main-hand oil or stone. Class imbues are separate."
  if not (profile and pick("Preferred","Weapon",profile[4] or coatingNote)) then
    pick("Weapon","Weapon",coatingNote)
  end
  if profile then
    pick("Potion","Potion",role=="healer" and "Mana for sustained healing. Mender's is an alternative for burst healing." or potionNotes[profile[2]])
  else
    pick("Health","Health","Direct health recovery. Choose health or mana as needed.")
    if class~="Rogue" and class~="Warrior" then pick("Mana","Mana","Direct mana recovery. Shares a cooldown with health potions.") end
  end
  return result
end
