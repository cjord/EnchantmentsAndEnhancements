-- Run from the repository root with Lua 5.1.
local ns={}
for _,file in ipairs({"Tiers","ClassGuides","Market","Gear","Consumables"}) do
  assert(loadfile("addon/"..file..".lua"))("EnchantsAndEnhancements",ns)
end

local classes,profiles,rows={},{},0
for _,row in ipairs(ns.rows) do
  local class,spec,slot,name=row[9],row[1],row[3],row[5]
  if class then
    local key=class..":"..spec
    classes[class]=true
    profiles[key]=profiles[key] or {}
    local label=key.." "..slot.." "..name
    profiles[key][slot]=name
    rows=rows+1
    assert(ns.isGuideProfile(class,spec),label)
    assert(ns.profileRank(row,class,spec,60)=="BiS",label)
    assert(ns.profileRank(row,class,spec,59)=="-",label)
    assert(ns.enhancementLink(row),label)
    assert(ns.effectText(row)~="Effect not recorded",label)
    assert(ns.recipeSource(row)~="Recipe source not recorded",label)
    local _,_,ingredients=ns.quote(row)
    assert(ingredients and #ingredients>0,label)
    local profession,_,skill=ns.recipeProfession(row)
    assert(not profession or (ns.professionNames[profession] and skill and skill>=1),label)
  end
end
local classCount,profileCount=0,0
for _ in pairs(classes) do classCount=classCount+1 end
for _ in pairs(profiles) do profileCount=profileCount+1 end
assert(classCount==9 and profileCount==28)
assert(profiles["Paladin:Protection"].Shield=="Greater Stamina")
assert(profiles["Warrior:Protection"].Shield=="Excellent Stamina")
assert(profiles["Hunter:Marksmanship"].Ranged=="SAF-T Ultra Precision Scope")
assert(not ns.rowMatchesProfile({"Protection",nil,"Shield",nil,"Greater Stamina",nil,nil,nil,"Paladin"},"Warrior","Protection"))

function UnitLevel() return 60 end
local worn={[17]="|Hitem:123:7663:0|h[Shield]|h",[18]="|Hitem:124:8720:0|h[Bow]|h"}
function GetInventoryItemLink(_,slot) return worn[slot] end
function GetItemInfoInstant(link)
  if link==worn[17] then return 123,nil,nil,"INVTYPE_SHIELD",nil,4,6 end
  return 124,nil,nil,"INVTYPE_RANGED",nil,2,2
end
local gear=ns.gearSnapshot("Warrior","Protection")
assert(gear.Shield.tier=="BiS" and gear.Shield.name=="Excellent Stamina" and not gear["Off hand"])
assert(ns.gearSnapshot("Hunter","Marksmanship").Ranged.tier=="BiS")
assert(ns.guideBuff({name="Mighty Rage Potion"},"Warrior","Arms"))
assert(not ns.guideBuff({name="Mighty Rage Potion"},"Rogue","Combat"))
print(rows.." guide rows checked across "..profileCount.." profiles")
