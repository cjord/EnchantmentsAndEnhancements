local ns={}
for _,name in ipairs({"Market","Consumables","Weights","Effects"}) do
  assert(loadfile("addon/"..name..".lua"))("EnchantmentsAndEnhancements",ns)
end
local catalog={}
for _,entry in ipairs(ns.consumables) do
  assert(not catalog[entry.name])
  catalog[entry.name]=entry
end
local tea=catalog["Sage's Tea"]
assert(ns.consumableEligibility(tea,44)=="Locked")
assert(ns.consumableEligibility(tea,45)=="Usable")
assert(ns.consumableEligibility(tea,nil)=="Unknown")
assert(ns.consumableEffect(tea)=="+5% kill XP, +44 Healing Power for 15m")
assert(ns.hourlyCost(100,tea)==400)
assert(ns.consumableQuote(tea).buy==nil)
Auctionator={API={v1={
  GetAuctionPriceByItemID=function(_,id)
    if id==tea.item then return 100 end
    if id==8766 then return 20 end
    if id==13465 then return 30 end
  end,
  GetAuctionAgeByItemID=function(_,id) return id==tea.item and 1 or 2 end,
}}}
C_Item={GetItemCount=function(id,bank) assert(not bank) return id==tea.item and 3 or 0 end}
local teaQuote=ns.consumableQuote(tea)
assert(teaQuote.buy==100 and teaQuote.craft==80 and teaQuote.held==3 and teaQuote.buyAge==1)
local rows={{entry=catalog["Crab Cake"],quote={}},{entry=tea,quote=teaQuote}}
ns.sortConsumables(rows,"buy","Restoration")
assert(rows[1].entry==tea)
ns.sortConsumables(rows,"stat","Restoration")
assert(rows[1].entry==tea)
assert(not catalog["Brilliant Mana Oil"] and not catalog["Brilliant Wizard Oil"])
assert(catalog["Mystery Stew"].recipe[3][1]==2596)
assert(catalog["Minor Mana Oil"].level==20 and catalog["Minor Mana Oil"].skill==150)
assert(catalog["Minor Wizard Oil"].level==5 and catalog["Minor Wizard Oil"].skill==5)
assert(catalog["Lesser Wizard Oil"].level==30 and catalog["Lesser Wizard Oil"].skill==200)
local oil=catalog["Wizard Oil"]
local stone=catalog["Dense Weightstone"]
assert(ns.consumableEligibility(oil,45)=="Unknown")
assert(ns.consumableEligibility(oil,45,{level=50,subclass=10})=="Usable")
assert(ns.consumableEligibility(stone,35,{level=50,subclass=10})=="Usable")
assert(ns.consumableEligibility(stone,35,{level=50,subclass=15})=="Locked")
assert(ns.consumableEligibility(stone,34,{level=50,subclass=10})=="Locked")
assert(catalog["Healing Potion"].profession==129 and catalog["Major Mana Potion"].profession==171)
assert(catalog["Greater Arcane Elixir"].recipe[2][2]==2)
Auctionator.API.v1.GetAuctionPriceByItemID=function() return 100 end
local oilQuote=ns.consumableQuote(oil)
assert(oilQuote.buy==20 and oilQuote.craft==120 and ns.hourlyCost(oilQuote.buy,oil)==40)
assert(not ns.hourlyCost(100,catalog["Healing Potion"]))
assert(ns.consumableQuote(catalog["Swiftstrike Steak"]).craft==500)
assert(ns.consumableQuote(catalog["Savory Turtle Stew"]).craft==600)
for name,expected in pairs({
  ["Minor Healing Potion"]={1,1,300},["Lesser Healing Potion"]={3,55,400},["Superior Healing Potion"]={35,215,300},
  ["Minor Mana Potion"]={5,25,300},["Lesser Mana Potion"]={14,120,300},["Superior Mana Potion"]={41,260,300},
}) do
  local entry=assert(catalog[name],name)
  assert(ns.consumableEligibility(entry,expected[1]-1)=="Locked")
  assert(ns.consumableEligibility(entry,expected[1])=="Usable")
  assert(entry.skill==expected[2] and ns.consumableQuote(entry).craft==expected[3])
end
local melee={level=60,subclass=7}
local poison=catalog["Instant Poison VI"]
assert(ns.consumableEligibility(poison,60,melee,"Warrior")=="Locked")
assert(ns.consumableEligibility(poison,60,melee,"Rogue")=="Usable")
assert(ns.guideBuff(poison,"Rogue","Combat"))
assert(ns.consumableQuote(poison).materials[1].id==8924)
local windfury=catalog["Windfury Weapon (Rank 4)"]
assert(ns.consumableEligibility(windfury,60,melee,"Shaman")=="Usable")
assert(ns.guideBuff(windfury,"Shaman","Enhancement"))
assert(not ns.consumableQuote(windfury).buy)
local firestone=catalog["Major Firestone"]
assert(ns.consumableQuote(firestone).materials[1].id==6265)
assert(ns.consumableEligibility(firestone,56,melee,"Warlock")=="Usable")
local foodRows={}
local potions=0
for _,entry in ipairs(ns.consumables) do
  assert(type(entry.level)=="number" and entry.level>0,entry.name)
  if entry.category=="Potions" then
    assert(ns.consumableGroup(entry)~="Potions",entry.name)
    potions=potions+1
  end
  if entry.xp then foodRows[#foodRows+1]={entry=entry,quote={}} end
end
assert(potions==74 and #foodRows==108)
assert(catalog["Goldthorn Tea"].yield==4)
assert(catalog["Seasoned Wolf Kabob"].yield==3)
assert(ns.foodBonus(catalog["Grilled Squid"])=="+1% Critical Strike")
assert(ns.consumableEligibility(catalog["Rage Potion"],60,nil,"Mage")=="Locked")
assert(ns.consumableGroup(catalog["Frenzy Potion"])=="Offense")
assert(ns.consumableGroup(catalog["Swiftness Potion"])=="Utility")
local counts,choices={},{}
for _,entry in ipairs(ns.consumables) do
  local group=ns.consumableGroup(entry)
  counts[group]=(counts[group] or 0)+1
  if group=="Healing Power" then
    assert(entry.effect=="+"..entry.stats.Healing.." Spell Healing for 30 sec")
  end
  choices[#choices+1]={entry=entry,quote={}}
end
assert(counts.Health==6 and counts.Mana==6 and counts["Health + Mana"]==4 and counts["Risky heals"]==6 and counts["Healing Power"]==6)
for _,level in ipairs({4,5,14,15,24,25,34,35,44,45,54,55,60}) do
  for _,row in ipairs(choices) do row.state=ns.consumableEligibility(row.entry,level,nil,"Priest") end
  local best=ns.bestConsumable(choices,"Healing Power","buy")
  if level<5 then assert(not best)
  else assert(best.entry.level==math.min(55,5+10*math.floor((level-5)/10))) end
end
assert(ns.bestConsumable(choices,"Health","buy").entry.name=="Major Healing Potion")
assert(ns.bestConsumable(choices,"Mana","buy").entry.name=="Major Mana Potion")
assert(not ns.bestConsumable(choices,"Health + Mana","buy"))
assert(not ns.bestConsumable(choices,"Risky heals","buy"))
for _,reverse in ipairs({false,true}) do
  for _,key in ipairs({"name","bonus","level"}) do
    ns.sortConsumables(foodRows,key,"Protection","Paladin",reverse)
    for i=2,#foodRows do
      local a,b=foodRows[i-1].entry,foodRows[i].entry
      if reverse then a,b=b,a end
      if key=="bonus" then
        assert(a.stat<b.stat or (a.stat==b.stat and a.value>=b.value))
      else assert(a[key]<=b[key]) end
    end
  end
  local prices={{entry=foodRows[1].entry,quote={}},{entry=foodRows[2].entry,quote={buy=1}},{entry=foodRows[3].entry,quote={buy=2}}}
  ns.sortConsumables(prices,"buy","Protection","Paladin",reverse)
  assert(prices[1].quote.buy==(reverse and 2 or 1) and prices[3].quote.buy==nil)
end
local weaponCount=0
local ids={}
for _,entry in ipairs(ns.consumables) do
  if entry.needsWeapon then
    local id=entry.item or entry.spell
    assert(not ids[id],entry.name)
    ids[id]=true
    weaponCount=weaponCount+1
  end
end
assert(weaponCount==66,weaponCount)
assert(ns.consumableGroup(catalog["Flask of Natural Accuracy"])=="Flasks")
assert(catalog["Flask of Natural Accuracy"].recipe[3][2]==12)
assert(ns.consumableGroup(catalog["Elixir of the Owl"])=="Elixirs")
assert(not catalog["Major Troll's Blood Elixir"])
assert(catalog["Shadow Oil"].yield==2)
assert(ns.consumableEligibility(catalog["Coarse Weightstone"],10,melee,"Rogue")=="Locked")
assert(ns.consumableEligibility(catalog["Coarse Sharpening Stone"],10,melee,"Rogue")=="Usable")
assert(ns.consumableEligibility(catalog["Rockbiter Weapon (Rank 7)"],54,melee,"Shaman")=="Usable")
assert(ns.consumableEligibility(catalog["Rockbiter Weapon (Rank 7)"],54,melee,"Druid")=="Locked")
assert(ns.effectName("Feet",464)=="Mithril Spurs")
assert(ns.effectName("Two-hand",34)=="Iron Counterweight")
assert(ns.displayName({nil,nil,"Main hand",nil,"Steel Weapon Chain"})=="Steel Weapon Chain")
assert(select(2,ns.applicationRequirements({nil,nil,"Two-hand",nil,"Iron Counterweight"},60,60,{subclass=10})))
print("Consumable catalog, eligibility and quote checks passed")

assert(ns.procEstimate(poison)==21.2 and ns.procEstimate(catalog["Instant Poison"])==3.6)
assert(not ns.procEstimate(catalog["Deadly Poison IV"]))
local groups={}
for _,entry in ipairs(ns.consumables) do
  local g=ns.consumableGroup(entry)
  groups[g]=(groups[g] or 0)+1
end
assert(groups.Scrolls==24 and groups.Juju==7 and groups.Alcohol==2 and groups.Extras==1)
assert(#ns.consumables==367 and groups["Blasted Lands"]==5)
local reward=catalog["Ground Scorpok Assay"]
assert(reward.recipe.quest and reward.recipe[1]==2585 and reward.recipe[2][1]==8393)
assert(not ns.consumableQuote(reward).buy and ns.consumableQuote(reward).craft==600)
assert(not ns.consumableQuote(catalog["Juju Power"]).buy)
assert(catalog["Dragonbreath Chili"].recipe[1]==15906)
assert(catalog["Scroll of Agility IV"].level==55)

for _,case in ipairs({{299,"Under 5m"},{300,"5 - 29m"},{1799,"5 - 29m"},{1800,"30 - 59m"},{3600,"1h or more"}}) do
  local item={duration=case[1]}
  assert(select(2,ns.durationInfo(item))==case[2])
end
local healing=catalog["Healing Potion"]
assert(ns.buffDuration(healing)==0 and ns.buffDuration({})==nil)
assert(ns.buffMatches(tea,"XP Food",tea.stat,"5 - 29m"))
assert(not ns.buffMatches(tea,"XP Food",tea.stat,"Instant"))
local cost,unit=ns.buffPrice(tea,{buy=100},"buy",false)
assert(cost==400 and unit=="/h")
assert(ns.buffPrice(tea,{craft=50},"craft",true)==50)
assert(ns.buffPrice(healing,{buy=100},"buy",false)==100)
local compare={{entry=tea,displayCost=400},{entry=healing,displayCost=150},{entry={name="Unknown"}}}
for _,sort in ipairs({"display","duration"}) do
  ns.sortConsumables(compare,sort)
  assert(compare[1].entry==healing and compare[3].entry.name=="Unknown")
  ns.sortConsumables(compare,sort,nil,nil,true)
  assert(compare[1].entry==tea and compare[3].entry.name=="Unknown")
end
print("Duration bands, combined filters, mixed price units and unknown-last sorting passed")

local function section(name)
  local count=0
  for _,e in ipairs(ns.consumables) do
    if ns.matchesPurpose(e,name) then count=count+1 end
  end
  return count
end
assert(section("Food")==123 and section("XP Food")==108 and section("Food buffs")==3)
assert(section("Food mana")==7 and section("Food health")==7)
assert(section("All Potions")==130 and section("Healing Power")==10)
assert(section("Poisons")==19 and section("All")==338)
assert(not ns.matchesPurpose(windfury,"All") and not ns.matchesPurpose(firestone,"Casters"))
assert(not ns.matchesPurpose(poison,"Weapon Buffs") and ns.matchesPurpose(poison,"Poisons"))
for _,e in ipairs(ns.consumables) do
  if e.needsWeapon then assert(not ns.matchesPurpose(e,"Offense")) end
  if ns.matchesPurpose(e,"Food buffs") then assert(not e.xp) end
end
assert(ns.matchesPurpose(catalog["Elixir of Minor Defense"],"Defense"))
assert(ns.matchesPurpose(catalog["Minor Arcane Elixir"],"Offense"))
local rank=0
C_Traits={
  GetConfigIDByTreeID=function(tree) if tree==1188 then return 17 end end,
  GetTreeNodes=function() return {42} end,
  GetNodeInfo=function() return {activeRank=rank,entryIDs={111}} end,
  GetEntryInfo=function() return {definitionID=222} end,
  GetDefinitionInfo=function() return {spellID=1225499} end,
}
for i,seconds in ipairs({900,1197,1503,1800}) do
  rank=i-1
  ns.resetGourmand()
  assert(ns.buffDuration(tea)==seconds)
  assert(ns.hourlyCost(100,tea)==360000/seconds)
  assert(ns.buffDuration(catalog["Tough Jerky"])==18 and ns.buffDuration(catalog["Morning Glory Dew"])==30)
  assert(ns.hourlyCost(100,oil)==200)
end
C_Traits.GetNodeInfo=function() error("unavailable") end
ns.resetGourmand()
assert(ns.buffDuration(tea)==900)
EEPreferences={gourmandRank=3}
assert(ns.hourlyCost(100,tea)==200)
print("Food, poison, potion and hidden skill sections plus Gourmand ranks and fallback passed")
