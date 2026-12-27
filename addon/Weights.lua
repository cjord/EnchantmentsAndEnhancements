local _,ns=...

-- Relative priorities for browsing without FLB. No cap, proc or rotation model.
local roles={
  tank={sta=1,defrtng=2,agi=.6,armor=.04,str=.35,atkpwr=.1,blockPct=5,hastePct=2},
  melee={str=1,agi=1,atkpwr=.45,critPct=8,hastePct=7,sta=.1},
  hunter={agi=1,atkpwr=.35,critPct=7,int=.22,sta=.1},
  caster={spldmg=1,splpwr=1,int=.6,spi=.2,critPct=7,hastePct=8,sta=.12},
  healer={splheal=1,splpwr=1,int=.9,spi=.6,manargn=2,critPct=5,hastePct=5,sta=.15},
}
local profiles={
  Druid={Cat={atkpwr=.5},Bear={agi=.85,blockPct=0},Balance={arcsplpwr=.8,natsplpwr=.7},Restoration={spi=.8}},
  Warrior={Arms={str=1.2},Fury={hastePct=9},Protection={defrtng=2.3}},
  Rogue={Combat={agi=1.3},Assassination={critPct=10},Subtlety={agi=1.2}},
  Hunter={["Beast Mastery"]={agi=1.1},Marksmanship={atkpwr=.42},Survival={agi=1.25}},
  Paladin={Holy={int=1.1},Protection={spldmg=.55,holsplpwr=.55,int=.35},Retribution={str=1.25,holsplpwr=.4}},
  Shaman={Enhancement={str=1.15},Elemental={natsplpwr=.95},Restoration={manargn=2.5}},
  Priest={Holy={spi=1},Discipline={int=1.1},Shadow={shasplpwr=.95}},
  Mage={Frost={frosplpwr=.95},Fire={firsplpwr=.95},Arcane={arcsplpwr=.95}},
  Warlock={Destruction={firsplpwr=.75,shasplpwr=.7},Demonology={sta=.35,shasplpwr=.7},Affliction={shasplpwr=.95}},
}
local keys={Strength="str",Agility="agi",Stamina="sta",Intellect="int",Spirit="spi",
  Armor="armor",Defense="defrtng",["Attack Power"]="atkpwr",["Spell Power"]="splpwr",
  ["Healing Power"]="splheal",Healing="splheal",["Spell Damage"]="spldmg",["Critical Strike"]="critPct",
  ["Nature Damage"]="natsplpwr",["Arcane Damage"]="arcsplpwr",["Holy Damage"]="holsplpwr",
  ["Frost Damage"]="frosplpwr",["Fire Damage"]="firsplpwr",["Shadow Damage"]="shasplpwr",Haste="hastePct",Block="blockPct",MP5="manargn"}

function ns.weightProfile(class,spec,level)
  local api=ForeverLevelingBiS_API
  if api and (tonumber(api.version) or 0)>=2 and type(api.GetWeights)=="function" then
    local key=spec=="Cat" and "feral" or spec:lower():gsub(" ","")
    local ok,weights=pcall(api.GetWeights,class:upper(),key,level)
    if ok and type(weights)=="table" and next(weights) then return weights,"Forever Leveling BiS" end
  end
  local result={}
  for k,v in pairs(roles[ns.profileRole(class,spec)] or {}) do result[k]=v end
  for k,v in pairs(profiles[class] and profiles[class][spec] or {}) do result[k]=v end
  return result,"Estimated weights"
end

function ns.statScore(stats,weights)
  local total
  for stat,value in pairs(stats or {}) do
    local key=keys[stat]
    if key then
      local weight=weights[key]
      if key=="armor" then weight=weights.armorbonus or weight end
      total=(total or 0)+value*(tonumber(weight) or 0)
    end
  end
  return total
end

local extras={["Critical Strike"]={["Critical Strike"]=1},["Lesser Block"]={Block=2},["Minor Haste"]={Haste=1}}
function ns.enchantScore(row,weights)
  return ns.statScore(ns.enhancementStats(row[3],row[5]) or extras[row[5]],weights)
end

-- A missing market quote is never a zero. Avoid ranking incomplete turn-ins as bargains.
function ns.comparableCost(cost,materials,fee)
  if not cost or not materials then return end
  for _,m in ipairs(materials) do
    if m.nonmarket and (not m.held or m.held<m.qty) then return end
  end
  return cost+(fee or 0)
end

function ns.cheapestTiers(rows)
  local picks,index={},{}
  for _,row in ipairs(rows) do
    if row.price and not row.blocked and row[4]~="-" then
      local key=row[3].."|"..row[4]
      local i=index[key] or #picks+1
      local prev=picks[i]
      local score,other=row.score or 0,prev and prev.score or 0
      if not prev or row.price<prev.price or (row.price==prev.price and
        (score>other or (score==other and row[5]<prev[5]))) then
        picks[i],index[key]=row,i
      end
    end
  end
  return picks
end

-- Compare only effects with a common purpose. Instant potions use mean recovery.
local restore={
  [118]=100.5,[858]=200,[929]=400,[1710]=650,[3928]=1000,[13446]=1750.5,
  [2455]=160,[3385]=320,[3827]=520,[6149]=800,[13443]=1200,[13444]=1800,
}
function ns.bestConsumable(rows,category,mode,stat)
  local food=category=="XP Food"
  if not food and category~="Healing" and category~="Mana" then return end
  local best
  for _,r in ipairs(rows) do
    r.valueGain,r.best,r.benefit=nil,nil,nil
    if r.state=="Usable" then
      if food and r.entry.xp then
        if stat and r.entry.stat==stat then r.benefit=r.entry.value
        elseif not stat then r.benefit=r.score end
      elseif not food and ns.consumableGroup(r.entry)==category then
        r.benefit=restore[r.entry.item]
      end
      if r.benefit and r.benefit>0 then
        local cost=r.quote[mode] or math.huge
        local prior=best and best.quote[mode] or math.huge
        if not best or r.benefit>best.benefit or (r.benefit==best.benefit and
          (cost<prior or (cost==prior and r.entry.name<best.entry.name))) then best=r end
      end
    end
  end
  if not best then return end
  best.best=true
  local baseline=best.quote[mode]
  if baseline and baseline>0 then
    for _,r in ipairs(rows) do
      local price=r.quote[mode]
      if r.benefit and price and price>0 and price<baseline and r.benefit>=best.benefit*.6 then
        local ratio=(r.benefit*baseline)/(best.benefit*price)
        if ratio>=1.25 then r.valueGain=math.floor(100*(ratio-1)+.5) end
      end
    end
  end
  return best
end
