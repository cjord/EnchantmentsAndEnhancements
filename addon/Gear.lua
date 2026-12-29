local _,ns=...
-- Permanent item-link enchant IDs, distinct from recipe spells.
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
  if not name then return "Unknown",id end
  local custom=ns.customRank(slot,name,class,spec)
  if custom then return custom,id,name,recipeSlot end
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

-- Compare researched choices using the current price snapshot.
function ns.gearAdvice(gear,class,spec,level)
  if not gear or not gear.link or not level or not ns.trackedSlot(gear.slot,gear) then return end
  local order=ns.order
  local current=gear.tier=="None" and 6 or order[gear.tier]
  if not current or current<=1 or gear.tier=="Utility" then return end
  local best,bestTier,bestPrice
  for _,r in ipairs(ns.rows) do
    if r[3]==gear.slot and r[5]~=gear.name then
      local tier=ns.profileRank(r,class,spec,level)
      if tier=="-" and ns.reviewedOptions[class..":"..spec]
          and ns.reviewedOptions[class..":"..spec][gear.slot.."/"..r[5]] then tier="A" end
      local rank=order[tier]
      if rank and rank<=2 and rank<current and (not bestTier or rank<=order[bestTier]) then
        local req,blocked=ns.applicationRequirements(r,level,gear.itemLevel,gear)
        if not blocked and not (req and req:find("Target item level") and not gear.itemLevel) then
          local price=ns.quote(r)
          if not best or rank<order[bestTier] or (price and (not bestPrice or price<bestPrice))
              or (price==bestPrice and r[5]<best[5]) then
            best,bestTier,bestPrice=r,tier,price
          end
        end
      end
    end
  end
  return best,bestTier,bestPrice
end

-- Prefer filling a missing slot, then higher tiers, then lower known price.
function ns.nextGearUpgrade(snapshot,class,spec,level)
  local best
  for _,gear in pairs(snapshot) do
    local row,tier,price=ns.gearAdvice(gear,class,spec,level)
    if row then
      local priority=(gear.tier=="None" and 0 or 10)+ns.order[tier]
      local cost=price or math.huge
      if not best or priority<best.priority or (priority==best.priority and
          (cost<best.cost or (cost==best.cost and gear.slot<best.slot))) then
        best={row=row,slot=gear.slot,tier=tier,prior=gear.tier,price=price,cost=cost,priority=priority}
      end
    end
  end
  return best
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
  local text="Replaces "..ns.displayName(current).." ("..ns.effectText(current)..")"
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
