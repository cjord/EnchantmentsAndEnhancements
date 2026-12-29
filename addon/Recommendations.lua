local _,ns=...

-- Forever rules and role sources are indexed in docs/Recommendations.md.
local function components(entry,w)
  return ns.consumableStats(entry,w) or {}
end

function ns.stackHint(entry,w)
  local group=ns.consumableGroup(entry)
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

local flask={tank=13510,healer=13511,caster=13512,melee=13510,hunter=13511}
local schools={Fire="Fire Damage",Frost="Frost Damage",Shadow="Shadow Damage",Elemental="Nature Damage"}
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
    return tonumber((entry.effect or ""):match("^%+(%d+) %a+ weapon damage"))
  end
end

-- Only compare compatible effects. A flask is a role pick, never synthetic HP/MP stat points.
function ns.recommendations(level,class,spec,weapon,mode,w,source)
  if not level then return {} end
  local raid=level>=60
  local role=w.role
  local targetFlask=flask[role]
  if raid and (role=="melee" or role=="hunter") and ns.inHyjal() then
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
    if ns.consumableEligibility(e,level,weapon,class)=="Usable" and not (e.source or ""):find("unconfirmed") then
      local group=ns.consumableGroup(e)
      local stats=components(e,w)
      local score=ns.statScore(stats,w)
      if e.xp then
        offer("Food",e,score,score)
      elseif group=="Elixirs" and e.duration==3600 then
        local slot=elixirSlot(role,stats,spec,class)
        if slot and not (raid and stats.Intellect) then
          local amount=score
          if role=="tank" and stats.Armor then amount=stats.Armor end
          if raid and class=="Druid" and spec=="Cat" and stats.Strength and not stats.Agility then slot="Strength" end
          if role=="healer" then amount=stats["Healing Power"] or stats.MP5 end
          if role=="caster" then amount=stats["Spell Damage"] or score end
          offer(slot,e,amount,score)
        end
      elseif e.category=="Potions" then
        local recovery=ns.recoveryAmount(e)
        if recovery then offer(group,e,recovery)
        elseif role=="tank" and stats.Armor then offer("Combat",e,stats.Armor)
        elseif role=="caster" and e.duration==30 then offer("Combat",e,stats["Spell Damage"])
        elseif role=="melee" or role=="hunter" then
          if e.duration==30 then offer("Combat",e,stats["Attack Power"]) end
          if e.item==13442 and (class=="Warrior" or spec=="Cat") then offer("Rage",e,1) end
        end
      elseif raid and e.item==targetFlask then offer("Flask",e,1)
      elseif e.needsWeapon then offer("Weapon",e,coating(e,role,class),score) end
    end
  end
  pick("Food",raid and "Well Fed" or "XP food","Weighted food bonus for this specialization.")
  if raid then
    local why="General raid choice. Adjust for encounter mechanics."
    if targetFlask==274273 then why="Hyjal bonus. Uncapped hit has higher weighted benefit than crit."
    elseif targetFlask==274274 then why="Hyjal bonus. Crit preferred when hit is capped, less valuable or unknown."
    elseif role=="melee" then why="Optional defensive flask outside Hyjal." end
    pick("Flask","Flask",why)
  end
  local first=pick("Elixir","Elixir","Primary one-hour stat buff for this role.")
  if raid then
    if role=="melee" and first then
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
  end
  pick("Weapon","Weapon","Compatible main-hand oil or stone. Class imbues are separate.")
  if raid then
    if role=="healer" then pick("Mana","Potion","Mana for sustained healing. Mender's is an alternative for burst healing.")
    elseif not pick("Rage","Potion","Rage and Strength. Consider Frenzy for attack power instead.") then
      pick("Combat","Potion","Combat option. Reserve this choice for recovery or protection if needed.")
    end
  else
    pick("Health","Health","Direct health recovery. Choose health or mana as needed.")
    if class~="Rogue" and class~="Warrior" then pick("Mana","Mana","Direct mana recovery. Shares a cooldown with health potions.") end
  end
  return result
end
