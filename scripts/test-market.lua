local ns={}
assert(loadfile("addon/Market.lua"))("EnchantsAndEnhancements",ns)
local row={"Cat","Any","Gloves","Utility","Advanced Skinning"}
assert(ns.quote(row)==nil)
local held=0
C_Item={GetItemCount=function(_,bank) assert(not bank) return held end}
local api={}
Auctionator={API={v1=api}}
api.GetAuctionPriceByItemID=function(_,id) return id==11176 and 100 or 500 end
api.GetAuctionAgeByItemID=function(_,id) return id==11176 and 0 or 3 end
assert(ns.quote(row)==700)
held=12
local total,lines=ns.quote(row)
assert(total==700 and lines[2]:find("12/2") and lines[#lines]:find("3 days ago"))
assert(ns.money(12345)=="|cffffd34e1g|r |cffc7d3e023s|r |cffec955c45c|r")
api.GetAuctionPriceByItemID=function(_,id) if id==11176 then return 100 end end
assert(ns.quote(row)==nil)
api.GetAuctionPriceByItemID=function() error("not ready") end
assert(ns.quote(row)==nil and ns.quote({"Cat","Any","Feet","A","Healing Power"})==nil)
api.GetAuctionPriceByItemID=function() return 100 end
local cost,_,m=ns.quote({"Cat","Any","Back","A","Agility"})
assert(cost==1300 and #m==3 and m[3].id==7078 and m[2].qty==9)
assert(ns.quote({"Cat","Any","Feet","A","Greater Agility"})==800)
assert(ns.quote({"Cat","Any","Gloves","A","Greater Agility"})==400)
assert(ns.quote({"Cat","Any","Gloves","A","Superior Strength"})==1400)
assert(ns.effectName("Gloves",8206)=="Greater Agility")
assert(ns.effectName("Gloves",1887)=="Agility")
assert(ns.effectName("Feet",1887)=="Greater Agility")
local price,age,output=ns.outputQuote({"Cat","Any","Gloves","A","Greater Agility"})
assert(price==100 and age==3 and output==273549)
assert(ns.statDifference({"All","Any","Gloves","-","Agility"},{"Cat","Any","Gloves","A","Greater Agility"})=="+3 Agility")
assert(ns.statDifference({"All","Any","Gloves","-","Strength"},{"Cat","Any","Gloves","A","Greater Agility"})=="+10 Agility, -7 Strength")
local _,_,kit=ns.quote({"Cat","Any","Chest","A","Forceful Thick"})
assert(#kit==3 and kit[1].id==8173 and kit[3].qty==2)
assert(ns.effectName("Chest",8488)=="Forceful Thick")
assert(ns.effectName("Legs",8488)=="Forceful Thick")
assert(not ns.effectName("Wrists",8488))
assert(ns.effectName("Wrists",254)=="Lesser Stamina")
assert(loadfile("addon/Tiers.lua"))("EnchantsAndEnhancements",ns)
assert(loadfile("addon/ClassGuides.lua"))("EnchantsAndEnhancements",ns)
assert(loadfile("addon/Gear.lua"))("EnchantsAndEnhancements",ns)
assert(ns.equipped("Chest","|Hitem:123:8488:0|h[Grizzled Pelt]|h","Druid","Cat")=="A")
local thick={"Cat","Any","Chest","A","Forceful Thick"}
local requirement,blocked=ns.applicationRequirements(thick,39,25)
assert(requirement:find("Target item level 25+",1,true) and blocked=="Requires level 40")
_,blocked=ns.applicationRequirements(thick,40,24)
assert(blocked=="Equipped item below ilvl 25")
_,blocked=ns.applicationRequirements(thick,40,25)
assert(blocked==nil)
local range={"Balance","30-59","Gloves","B","Mystic Heavy"}
assert(ns.guideRank(range,29)=="-" and ns.guideRank(range,30)=="B")
assert(ns.guideRank(range,59)=="B" and ns.guideRank(range,60)=="-")
local voracity={"Cat","Endgame","Head","BiS","Voracity (Agility)"}
assert(ns.guideRank(voracity,59)=="-" and ns.guideRank(voracity,60)=="BiS")
local vCost,vLines,vMaterials=ns.quote(voracity)
assert(vCost==200 and vMaterials[3].nonmarket=="Gather in Felwood" and vLines[6]:find("Turn%-in fee"))
assert(ns.effectName("Head",1508)=="Voracity (Agility)")
assert(ns.effectName("Legs",2544)=="Arcanum of Focus")
assert(ns.effectName("Gloves",8719)=="Wild Leather")
assert(ns.effectName("Gloves",8492)=="Mystic Rugged")
assert(ns.effectName("Two-hand",2505)=="Healing Power")
local reads=0
api.GetAuctionPriceByItemID=function() reads=reads+1 return 110 end
ns.beginMarketRead()
assert(ns.itemQuote(1)==110 and ns.itemQuote(1)==110 and reads==1)
assert(ns.itemQuote(2)==110 and reads==2)
ns.endMarketRead()
assert(ns.itemQuote(1)==110 and reads==3)
assert(ns.money(99.7)=="|cffc7d3e01s|r |cffec955c00c|r")
assert(ns.money(78)=="|cffec955c78c|r" and ns.money(0)=="|cffec955c0c|r")
print("Market, equipped enchant and eligibility checks passed")
