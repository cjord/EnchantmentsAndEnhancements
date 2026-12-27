local _,ns=...
-- Permanent item-link enchant IDs, distinct from recipe spells.
-- Provisional Classic matches. Unknown Forever IDs stay visible for verification.
local effects={
  Gloves={[865]="Skinning",[906]="Mining",[909]="Herbalism",[846]="Fishing"},
  Back={[2621]="Subtlety"},
  Chest={[1891]="Greater Stats"},
  Feet={[911]="Minor Speed",[1887]="Greater Agility",[929]="Greater Stamina"},
  Wrists={[1885]="Superior Strength",[1886]="Superior Stamina",[2566]="Healing Power"},
  ["Two-hand"]={[1900]="Crusader",[803]="Fiery Weapon",[2646]="Agility"},
  ["Main hand"]={[2505]="Healing Power",[2504]="Spell Power"}
}
ns.gearSlots={{1,"Head"},{2,"Neck"},{3,"Shoulders"},{15,"Back"},{5,"Chest"},
  {9,"Wrists"},{10,"Gloves"},{6,"Waist"},{7,"Legs"},{8,"Feet"},{11,"Ring 1"},
  {12,"Ring 2"},{13,"Trinket 1"},{14,"Trinket 2"},{16,"Main hand"},{17,"Off hand"},{18,"Ranged"}}

function ns.equipped(slot,link,class,spec,level)
  if not link then return "Empty" end
  local raw=link:match("item:%d+:([^:|]*)")
  if not raw then return "Pending" end
  local id=tonumber(raw)
  if raw~="" and not id then return "Pending" end
  if not id or id==0 then return "None" end
  local name,recipeSlot=ns.effectName(slot,id)
  name=name or (effects[slot] and effects[slot][id])
  if not name then return "Unknown",id end
  if recipeSlot then
    -- Rate the generic weapon effect without borrowing a same-name two-hand BiS pick.
    local rank=ns.alternativeRank(recipeSlot,name,class,spec)
    return rank=="-" and "Unranked" or rank,id,name,recipeSlot
  end
  local fallback
  for _,row in ipairs(ns.rows) do
    if row[3]==slot and row[5]==name and ns.rowMatchesProfile(row,class,spec) then
      local tier=ns.profileRank(row,class,spec,level)
      if tier~="-" then
        if row[9] then return tier,id,name end
        if not fallback or row[1]~="All" then fallback=tier end
      end
    end
  end
  local rank=fallback or ns.alternativeRank(slot,name,class,spec)
  return rank=="-" and "Unranked" or rank,id,name
end

function ns.gearSnapshot(class,spec)
  local snapshot={}
  local level=UnitLevel and UnitLevel("player")
  local instant=C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
  local detailed=C_Item and C_Item.GetDetailedItemLevelInfo or GetDetailedItemLevelInfo
  for _,entry in ipairs(ns.gearSlots) do
    local id,slot=entry[1],entry[2]
    local link=GetInventoryItemLink and GetInventoryItemLink("player",id)
    local texture=GetInventoryItemTexture and GetInventoryItemTexture("player",id)
    local location,itemClass,subclass
    if link and instant then
      local _,_,_,equipLocation,_,classID,subclassID=instant(link)
      location,itemClass,subclass=equipLocation,classID,subclassID
    end
    if location=="INVTYPE_2HWEAPON" and id==16 then slot="Two-hand" end
    if id==17 and location=="INVTYPE_SHIELD" then slot="Shield" end
    if id==17 and (itemClass==2 or location=="INVTYPE_WEAPONOFFHAND" or location=="INVTYPE_WEAPON") then slot="Off-hand weapon" end
    local tier,effect,name,recipeSlot=ns.equipped(slot,link,class,spec,level)
    if texture and not link then tier="Pending" end
    snapshot[slot]={id=id,slot=slot,link=link,texture=texture,tier=tier,effect=effect,name=name,recipeSlot=recipeSlot,
      itemLevel=link and detailed and detailed(link) or nil,itemClass=itemClass,subclass=subclass}
  end
  return snapshot
end

function ns.weaponInfo(snapshot)
  local weapon=snapshot["Two-hand"] or snapshot["Main hand"]
  if weapon and weapon.itemClass==2 then
    return {level=weapon.itemLevel,subclass=weapon.subclass}
  end
end

function ns.gearCoverage(snapshot)
  local applied,total,unknown=0,0,0
  for slot,item in pairs(snapshot) do
    if ns.trackedSlot(slot,item) and item.link and item.tier~="Pending" and item.tier~="Empty" then
      total=total+1
      if item.tier~="None" then applied=applied+1 end
      if item.tier=="Unknown" then unknown=unknown+1 end
    end
  end
  return applied,total,unknown
end

-- Level 60 Cat base conversions. No talent, proc, weapon or raid multipliers.
function ns.catDelta(row,equipped,level)
  if level~=60 or not equipped or not equipped.link then return end
  local before=equipped.tier=="None" and {} or ns.enhancementStats(equipped.recipeSlot or row[3],equipped.name)
  local after=ns.enhancementStats(row[3],row[5])
  if not before or not after then return end
  local function change(stat) return (after[stat] or 0)-(before[stat] or 0) end
  local agility=change("Agility")
  local power=change("Attack Power")+2*change("Strength")+agility
  if power==0 and agility==0 then return end
  return string.format("Cat base change: %+d AP, %+.2f%% crit before talents and buffs",power,agility/20)
end

function ns.compareGear(row,equipped)
  if not equipped or equipped.tier=="Empty" then return "No equipped item in this slot." end
  if equipped.tier=="Pending" then return "Equipped item details are loading." end
  if equipped.tier=="None" then return "Equipped item has no permanent enhancement." end
  if equipped.name==row[5] and not equipped.recipeSlot then return "Equipped: "..ns.effectText(row),true end
  if not equipped.name then
    return "Replaces unknown permanent effect #"..tostring(equipped.effect)
  end
  local current={nil,nil,equipped.recipeSlot or row[3],nil,equipped.name}
  local difference=ns.statDifference(current,row)
  local text="Replaces "..ns.displayName(current).." ("..ns.effectText(current)..")"
  if difference then text=text.."  /  Change: "..difference end
  return text,false,ns.effectText(current)
end

function ns.gearDiagnostics()
  local snapshot=ns.gearSnapshot("Druid","Cat")
  for _,entry in ipairs(ns.gearSlots) do
    local gear=snapshot[entry[2]]
    if entry[1]==16 then gear=gear or snapshot["Two-hand"] end
    if entry[1]==17 then gear=gear or snapshot.Shield or snapshot["Off-hand weapon"] end
    if gear and gear.effect then
      print(gear.slot.."  #"..gear.effect.."  "..(gear.name or "Unmapped"))
    end
  end
end
