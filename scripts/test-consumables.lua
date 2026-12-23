local ns={}
for _,name in ipairs({"Market","Consumables"}) do
  assert(loadfile("addon/"..name..".lua"))("EnchantsAndEnhancements",ns)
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
assert(ns.consumableEffect(tea)=="+5% kill XP, +44 Healing Power for 15 min")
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
local oil=catalog["Brilliant Mana Oil"]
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
print("Consumable catalog, eligibility and quote checks passed")
