-- Run from the repository root with Lua 5.1.
local ns={}
for _,file in ipairs({"Tiers","ClassGuides","Market","Gear","Consumables"}) do
  assert(loadfile("addon/"..file..".lua"))("EnchantmentsAndEnhancements",ns)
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

local known={}
for _,row in ipairs(ns.rows) do known[row[3].." / "..row[5]]=row end
for _,key in ipairs({"Shield / Thorium Shield Spike","Main hand / Recovery","Legs / Voracity (Intellect)",
  "Off-hand weapon / Minor Striking","Two-hand / Lesser Impact","Shield / Lesser Stamina"}) do
  local row=assert(known[key],key)
  local _,_,materials=ns.quote(row)
  assert(materials and #materials>0,key)
end
local scope=known["Ranged / SAF-T Ultra Precision Scope"]
local _,blocked=ns.applicationRequirements(scope,60,60,{itemClass=2,subclass=2})
assert(not blocked)
_,blocked=ns.applicationRequirements(scope,60,60,{itemClass=2,subclass=19})
assert(blocked=="Equipped ranged weapon cannot take a scope")
_,blocked=ns.applicationRequirements(scope,59,nil,nil)
assert(blocked=="Requires level 60")
assert(ns.alternativeRank("Head","Constitution","Paladin","Protection")=="A")
assert(ns.alternativeRank("Ranged","Sniper Scope","Mage","Frost")=="D")
assert(ns.alternativeRank("Ranged","Sniper Scope","Hunter","Survival")=="A")
local vendors,hyjal,seenSpells=0,0,{}
for _,entry in pairs(known) do
  local source=ns.recipeSource(entry)
  if source:find("Beneris") then
    local _,spell=ns.recipeProfession(entry)
    if not seenSpells[spell] then vendors=vendors+1 end
    seenSpells[spell]=true
    assert(source:find("Merchant's Favor") and source:find("Alynsia"))
  elseif source:find("Dust to Dust") then
    hyjal=hyjal+1
    assert(source:find("Aisarra Nightmeadow") and source:find("Choose one"))
  end
end
assert(vendors==22 and hyjal==4,vendors.." vendor entries, "..hyjal.." Hyjal entries")
assert(ns.effectName("Chest",8220)=="Absorption")
assert(ns.recipeSource(known["Feet / Speed"]):find("180 Merchant's Favor"))
assert(ns.recipeSearchText(known["Wrists / Greater Spellpower"]):find("240 Merchant's Favor, Honored"))
for _,key in ipairs({"Gloves / Superior Agility","Gloves / Healing Power","Back / Dodge","Back / Subtlety"}) do
  assert(not known[key],key)
end
local _,_,medium=ns.quote(known["Chest / Medium"])
assert(medium[2].id==2320 and medium[2].qty==1)
local _,_,sniper=ns.quote(known["Ranged / Sniper Scope"])
assert(sniper[1].id==10559)
local applied,total,unknown=ns.gearCoverage({
  Head={link="helm",tier="None"}, Gloves={link="gloves",tier="A"},
  Shield={link="shield",tier="Unknown"}, Ranged={link="idol",itemClass=4,subclass=8,tier="None"},
  Waist={link="belt",tier="None"},Wrists={tier="Pending"},Feet={tier="Empty"},
})
assert(applied==2 and total==3 and unknown==1)
ns.order={BiS=1,A=2,B=3,C=4,D=5,Utility=6}
local candidate={link="gloves",slot="Gloves",tier="None",itemLevel=55}
local advice,grade=ns.gearAdvice(candidate,"Druid","Cat",60)
assert(advice and grade=="BiS" and advice[5]=="Superior Strength")
for _,tier in ipairs({"BiS","Utility","Unknown","Empty","Pending"}) do
  candidate.tier=tier
  assert(not ns.gearAdvice(candidate,"Druid","Cat",60))
end
local upgrade=ns.nextGearUpgrade({
  {slot="Gloves",link="gloves",tier="None",itemLevel=55},
  {slot="Chest",link="chest",tier="C",itemLevel=60},
},"Druid","Cat",60)
assert(upgrade.slot=="Gloves" and upgrade.prior=="None" and upgrade.tier=="BiS")
assert(not ns.nextGearUpgrade({{slot="Gloves",link="gloves",tier="Unknown"}},"Druid","Cat",60))
local reviewed=0
for _,guide in ipairs(ns.classGuides) do
  local key=guide.class..":"..guide.spec
  local options=assert(ns.reviewedOptions[key],key)
  for entry in pairs(options) do
    local slot,name=entry:match("^([^/]+)/(.+)$")
    assert(known[slot.." / "..name],entry)
    local rank,source=ns.alternativeRank(slot,name,guide.class,guide.spec)
    assert(rank=="A" and source=="Method PvE option",key.." "..entry)
    reviewed=reviewed+1
  end
end
print(reviewed.." reviewed profile options checked")
assert(ns.equipped("Shield","item:123:863:0","Paladin","Protection",57)=="A")
assert(ns.equipped("Shield","item:123:7664:0","Paladin","Holy",57)=="A")
assert(ns.equipped("Shield","item:123:7664:0","Paladin","Protection",57)=="B")
assert(ns.equipped("Off-hand weapon","item:123:2564:0","Rogue","Combat",57)=="A")
local crude=assert(known["Ranged / Crude Scope"])
local _,crudeSpell,crudeSkill=ns.recipeProfession(crude)
assert(crudeSpell==3977 and crudeSkill==60 and ns.enhancementLink(crude)=="item:4405")
_,blocked=ns.applicationRequirements(crude,4,nil,nil)
assert(blocked=="Requires level 5")
_,blocked=ns.applicationRequirements(crude,5,nil,nil)
assert(not blocked)
assert(ns.effectName("Ranged",30)=="Crude Scope" and ns.effectName("Ranged",32)=="Standard Scope")
-- Same permanent effect and item ID as the level-57 Paladin sample.
function UnitLevel() return 57 end
worn[17]="|Hitem:279831:463:::::::57:1486::11:::::::|h[Fatebound Buckler]|h"
local shield=ns.gearSnapshot("Paladin","Protection").Shield
assert(shield.name=="Mithril Shield Spike" and shield.tier=="C")
assert(ns.equipped("Off hand",worn[17],"Paladin","Protection",57)=="Unknown")
for id,name in pairs({[43]="Iron Shield Spike",[463]="Mithril Shield Spike",[66]="Minor Stamina",
  [848]="Lesser Protection",[255]="Lesser Spirit",[851]="Spirit",[863]="Lesser Block",
  [907]="Greater Spirit",[1890]="Superior Spirit"}) do
  assert(ns.effectName("Shield",id)==name,name)
  local row=assert(known["Shield / "..name])
  local _,_,materials=ns.quote(row)
  assert(#materials>0 and ns.enhancementLink(row))
end
local mithril=known["Shield / Mithril Shield Spike"]
local _,_,mats=ns.quote(mithril)
assert(mats[1].id==3860 and mats[1].qty==4 and mats[2].id==6037 and mats[2].qty==2 and mats[3].id==7966 and mats[3].qty==4)
assert(ns.enhancementLink(mithril)=="item:7967")
assert(ns.applicationRequirements(mithril,57)=="Apply: Blacksmithing 215")
assert(ns.applicationRequirements(known["Shield / Iron Shield Spike"],57)=="Apply: Blacksmithing 150")
local spike=assert(known["Shield / Thorium Shield Spike"])
assert(ns.effectName("Shield",1704)==spike[5] and ns.effectText(spike)=="Deals 20-30 damage on block")

local tier,id,name,recipeSlot=ns.equipped("Two-hand","|Hitem:126:2564:0|h[Staff]|h","Druid","Bear",60)
assert(tier=="B" and recipeSlot=="Main hand")
local comparison,isEquipped=ns.compareGear(known["Two-hand / Agility"],{tier=tier,effect=id,name=name,recipeSlot=recipeSlot})
assert(not isEquipped and comparison:find("+15 Agility",1,true) and not comparison:find("Change"),comparison)
for _,guide in ipairs(ns.classGuides) do
  for _,entry in pairs(known) do
    local rank=ns.alternativeRank(entry[3],entry[5],guide.class,guide.spec)
    assert(rank:match("^[ABCD]$") or rank=="Utility",entry[5])
  end
end
assert(ns.equipped("Wrists","item:123:1886:0","Paladin","Protection",57)=="A")
assert(ns.equipped("Chest","item:123:8488:0","Paladin","Protection",57)=="C")
assert(ns.equipped("Shield","item:123:99999:0","Paladin","Protection",57)=="Unknown")
print(rows.." guide rows checked across "..profileCount.." profiles")

assert(ns.effectName("Wrists",8208)=="Minor Healing Power")
assert(ns.effectName("Ranged",663)=="Deadly Scope")
assert(ns.effectName("Main hand",2563)=="Strength")
assert(ns.effectName("Two-hand",2563)=="Lesser Strength")
assert(ns.effectName("Two-hand",8215)=="Strength")
assert(ns.effectName("Gloves",2503)=="Core")
assert(ns.displayName({nil,nil,"Feet",nil,"Core"})=="Core Armor Kit")
assert(ns.effectName("Gloves",8695)=="Lotus Claw")
