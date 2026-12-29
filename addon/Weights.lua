local _,ns=...

-- Relative priorities for browsing without FLB. No proc or rotation model.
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
  ["Frost Damage"]="frosplpwr",["Fire Damage"]="firsplpwr",["Shadow Damage"]="shasplpwr",Haste="hastePct",Block="blockPct",MP5="manargn",HP5="healthrgn",Dodge="dodgePct",Expertise="expPct",Hit="hitPct",["Ranged Hit"]="hitPct"}

ns.weightLabels={}
for label,key in pairs(keys) do
  if label~="Ranged Hit" and label~="Healing" then ns.weightLabels[key]=label end
end

local function liveHit(api,class,key,kind)
  if not api or not api.GetSpec or not api.GetHit then return end
  local ok,spec,_,file=pcall(api.GetSpec)
  if not ok or spec~=key or file~=class:upper() then return end
  local success,caps=pcall(api.GetHit)
  if success and type(caps)=="table" then
    for _,cap in ipairs(caps) do
      if cap.kind==kind and type(cap.hit)=="number" and cap.hit>=0 then return cap.hit end
    end
  end
end

function ns.weightProfile(class,spec,level)
  local api=ForeverLevelingBiS_API
  local key=spec=="Cat" and "feral" or spec:lower():gsub(" ","")
  -- FLB reserves survivalmelee for the separate melee build.
  local role=ns.profileRole(class,spec)
  local result,source={},"Estimated weights"
  if api and (tonumber(api.version) or 0)>=2 and type(api.GetWeights)=="function" then
    local ok,weights=pcall(api.GetWeights,class:upper(),key,level)
    if ok and type(weights)=="table" and next(weights) then
      for k,v in pairs(weights) do result[k]=v end
      source="Forever Leveling BiS"
    end
  end
  if not next(result) then
    for k,v in pairs(roles[role] or {}) do result[k]=v end
    for k,v in pairs(profiles[class] and profiles[class][spec] or {}) do result[k]=v end
    result.hitPct=role=="tank" and 5 or 10
    result.healthrgn=role=="tank" and .5 or 0
    result.expPct=(role=="melee" or role=="tank") and 5 or 0
  end
  local custom=ns.weightOverrides and ns.weightOverrides[class.." / "..spec]
  if custom then
    for k,v in pairs(custom) do result[k]=v end
    source="Custom + "..source
  end
  result.level=level
  result.role=role
  if role=="healer" then result.hitPct=0
  elseif level==60 then
    local kind=role=="caster" and "spell" or role=="hunter" and "ranged" or "melee"
    result.cap=kind=="spell" and 17 or 8
    local manual=EEPreferences and EEPreferences.hitOverrides
    local value=manual and manual[class..":"..spec]
    result.hit=value or liveHit(api,class,key,kind)
    source=source.." / "..kind.." hit "..(result.hit or "?").."/"..result.cap.."%"..
      (value and " (manual)" or not result.hit and " (uncapped estimate, /ee hit N)" or "")
  end
  return result,source
end

function ns.statScore(stats,weights,removedHit)
  local total
  for stat,value in pairs(stats or {}) do
    local key=keys[stat]
    -- Approximate only marginal resource value at 60. Mana grants no spell crit.
    if weights.level==60 and stat=="maximum health" then
      total=(total or 0)+value*(weights.sta or 0)/10
    elseif weights.level==60 and stat=="maximum Mana" then
      local mana=math.max(0,(weights.int or 0)-(weights.critPct or 0)/60)
      total=(total or 0)+value*mana/15
    elseif key then
      local weight=weights[key]
      if key=="armor" then weight=weights.armorbonus or weight end
      if key=="hitPct" then
        if stat=="Ranged Hit" and weights.role~="hunter" then weight=0 end
        if weights.hit then
          local base=math.max(0,weights.hit-(tonumber(removedHit) or 0))
          value=math.min(value,math.max(0,weights.cap-base))
        end
      end
      total=(total or 0)+value*(tonumber(weight) or 0)
    end
  end
  return total
end

local extras={
  ["Biznicks 247x128 Accurascope"]={["Ranged Hit"]=3},
  ["Iron Counterweight"]={Haste=3},
  ["Critical Strike"]={["Critical Strike"]=1},["Lesser Block"]={Block=2},["Minor Haste"]={Haste=1}}
function ns.enchantScore(row,weights,gear)
  if row[5]=="SAF-T Ultra Precision Scope" then
    return weights.role=="hunter" and ns.statScore({["Critical Strike"]=2},weights) or 0
  end
  local removed=gear and gear.effect==2523 and weights.role=="hunter" and 3 or 0
  return ns.statScore(ns.enhancementStats(row[3],row[5]) or extras[row[5]],weights,removed)
end

-- Only match complete, fixed stat bonuses in our catalog. Avoid procs and target-specific damage.
local fixed={
  [18284]={Spirit=25,Intellect=-5},[12459]={Dodge=5},
  [250329]={["maximum health"]=400,Armor=500},
  [20744]={["Spell Power"]=8},[20746]={["Spell Power"]=16},[20750]={["Spell Power"]=24},
  [20745]={MP5=5,Healing=10},[20747]={MP5=10,Healing=20},
  [13453]={Strength=18,Stamina=18},[250328]={Agility=25,Intellect=25},
  [250350]={Strength=18,Agility=18},[13447]={Intellect=18,Spirit=18},
  [250336]={HP5=9,MP5=10},[13442]={Strength=60},[6662]={Strength=8},
  [250338]={Spirit=25,["Critical Strike"]=2},[250348]={Spirit=25,["Critical Strike"]=2},
  [250351]={Strength=25,["Critical Strike"]=2},[250337]={Intellect=25,["Critical Strike"]=2},
  [13701]={["Critical Strike"]=2,["Fire Damage"]=21},[13603]={Haste=2,["Shadow Damage"]=21},
}
local zoneStats={[274273]="Hit",[274274]="Critical Strike",[274275]="Expertise",[274276]="Haste"}
local aliases={["spell damage"]="Spell Damage",["Spell Healing"]="Healing",["mana per 5 sec"]="MP5",
  ["health per 5 sec"]="HP5",["Fire damage"]="Fire Damage",["Frost damage"]="Frost Damage",
  ["Shadow damage"]="Shadow Damage",["Holy damage"]="Holy Damage",["Nature damage"]="Nature Damage"}
function ns.inHyjal()
  local zone=GetRealZoneText and GetRealZoneText()
  return zone=="Mount Hyjal" or zone=="Hyjal Summit" or zone=="Barrow Deeps" or zone=="The Barrow Deeps"
end

function ns.consumableStats(entry,w)
  if entry.stat then return {[entry.stat]=entry.value} end
  local id=entry.item
  local stats=entry.stats or fixed[id]
  if id==12820 or id==12460 then
    return {["Attack Power"]=(w.role=="melee" or w.role=="tank") and (id==12820 and 35 or 40) or 0}
  end
  if zoneStats[id] then
    stats={Stamina=30}
    if ns.inHyjal() then
      stats[zoneStats[id]]=2
    end
  elseif id==13452 or id==18262 then
    stats={Agility=id==13452 and 25 or 0}
    if w.role=="melee" or w.role=="tank" or (id==13452 and w.role=="hunter") then stats["Critical Strike"]=2 end
  elseif not stats then
    local value,stat=(entry.effect or ""):gsub(",",""):match("^%+(%d+) (.-) for ")
    if value then stats={[aliases[stat] or stat]=tonumber(value)} end
  end
  return stats
end

function ns.consumableScore(entry,w)
  return ns.statScore(ns.consumableStats(entry,w),w)
end

-- Expected raw damage per eligible strike. Do not add damage units to stat points.
function ns.procEstimate(entry)
  local chance,low,high=(entry.effect or ""):match("^(%d+)%% chance.-(%d+)%-(%d+) Nature damage")
  if chance and entry.name:find("^Instant Poison") then
    return tonumber(chance)*(tonumber(low)+tonumber(high))/200
  end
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
function ns.recoveryAmount(entry)
  return restore[entry.item]
end

function ns.valueGain(benefit,price,baseline,top)
  if not (benefit and price and baseline and top and top>0 and price>0 and price<baseline and benefit>=top*.6) then return end
  local ratio=(benefit*baseline)/(top*price)
  if ratio>=1.25 then return math.floor(100*(ratio-1)+.5) end
end

function ns.bestConsumable(rows,category,mode,stat)
  local food=category=="XP Food"
  local mender=category=="Healing Power"
  if not food and not mender and category~="Health" and category~="Mana" then return end
  local best
  for _,r in ipairs(rows) do
    r.valueGain,r.best,r.benefit=nil,nil,nil
    if r.state=="Usable" then
      if food and r.entry.xp then
        if stat and r.entry.stat==stat then r.benefit=r.entry.value
        elseif not stat then r.benefit=r.score end
      elseif not food and ns.consumableGroup(r.entry)==category then
        if mender then r.benefit=r.entry.stats and r.entry.stats.Healing
        else r.benefit=restore[r.entry.item] end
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
      r.valueGain=ns.valueGain(r.benefit,price,baseline,best.benefit)
    end
  end
  return best
end
