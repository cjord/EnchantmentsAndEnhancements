local ns={}
for _,file in ipairs({"Tiers","ClassGuides","Market","Consumables","Shopping"}) do
  assert(loadfile("addon/"..file..".lua"))("EnchantmentsAndEnhancements",ns)
end

local db={}
local stamina={"All","Any","Shield","-","Lesser Stamina"}
local striking={"All","Any","Off-hand weapon","-","Minor Striking"}
local back={"All","Any","Back","-","Minor Resistance"}
local windfury={spell=16362}
assert(ns.toggleShopping(db,"enchant",stamina))
assert(ns.toggleShopping(db,"enchant",striking))
assert(ns.toggleShopping(db,"enchant",back))
assert(not ns.toggleShopping(db,"buff",windfury))
assert(ns.shoppingSelected(db,"enchant",back))
ns.changeShoppingQuantity(db,"e:Back|Minor Resistance",1)

function GetItemInfo(id) return "Test reagent "..id end
C_Item={GetItemCount=function(id,includeBank)
  assert(not includeBank)
  if id==10940 then return 1 end
  if id==10938 then return 4 end
  if id==11134 then return 0 end
end}
Auctionator={API={v1={GetAuctionPriceByItemID=function(_,id)
  if id==10940 or id==11134 or id==10978 then return 100 end
end}}}

local recipes,materials=ns.shoppingDetails(db)
assert(#recipes==3 and #materials==4)
local byID={}
for _,material in ipairs(materials) do byID[material.id]=material end
assert(byID[10940].qty==3 and byID[10940].short==2)
assert(byID[10938].qty==3 and byID[10938].short==0)
assert(byID[11134].qty==1 and byID[11134].short==1)
assert(byID[10978].qty==1 and not byID[10978].short)
local text=ns.shoppingText(materials)
assert(text:find("2 x Test reagent 10940",1,true))
assert(text:find("bag count unavailable",1,true))
assert(not text:find("10938",1,true))
local full,short=ns.shoppingCosts(materials)
assert(full==nil and short==nil)
byID[10978].short=0
full,short=ns.shoppingCosts(materials)
assert(full==nil and short==300)
byID[10938].price=50
full,short=ns.shoppingCosts(materials)
assert(full==650 and short==300)
assert(not ns.toggleShopping(db,"enchant",back))
ns.changeShoppingQuantity(db,"e:Shield|Lesser Stamina",-1)
local saved=ns.shoppingDetails(db)
assert(#saved==1 and saved[1].name:find("Off-hand weapon",1,true))
print("Shopping totals, shared bag counts, export and saved quantity checks passed")

local bundle={shopping={["b:1"]=4}}
local items={{entry={recipe={},item=1}},{entry={recipe={},item=2}},{entry={item=3}}}
local added,kept,skipped=ns.addRecommendedRecipes(bundle,items)
assert(added==1 and kept==1 and skipped==1 and bundle.shopping["b:1"]==4)
assert(ns.addRecommendedRecipes(bundle,items)==0 and bundle.shopping["b:2"]==1)

local target={item=999901,name="Bundle",recipe={100,{10940,2}},yield=4,charges=5}
table.insert(ns.consumables,target)
local owned=2
C_Item.GetItemCount=function(id) return id==999901 and owned or 1 end
ns.itemQuote=function(id) return id==999901 and 500 or 100,1 end
local plan={}
assert(ns.toggleShopping(plan,"buff",target,"buy"))
ns.changeShoppingQuantity(plan,"f:999901",8)
local rows,needs=ns.shoppingDetails(plan)
assert(rows[1].short==7 and rows[1].batches==2 and rows[1].buyCost==3500 and rows[1].craftCost==400)
assert(needs[1].short==7 and #needs==1)
ns.switchShoppingMethod(plan,rows[1])
rows,needs=ns.shoppingDetails(plan)
assert(plan.shopping["c:999901"]==9 and needs[1].qty==4 and needs[1].short==3)
assert(not ns.searchMissing(needs))
local api=Auctionator.API.v1
local sent
api.MultiSearchAdvanced=function(_,terms) sent=terms end
assert(not ns.searchMissing(needs) and not sent)
AuctionHouseFrame={IsShown=function() return true end}
local excluded={{short=1,name="Item #123"},{short=0,name="Owned"},{short=3,name="Bound",nonmarket=true},{name="Unknown count"}}
assert(not ns.searchMissing(excluded) and not sent)
table.insert(excluded,needs[1])
assert(ns.searchMissing(excluded))
assert(#sent==1 and sent[1].isExact and sent[1].quantity==3 and sent[1].searchString==needs[1].name)
api.MultiSearchExact,api.MultiSearchAdvanced=api.MultiSearchAdvanced,nil
assert(ns.searchMissing(needs) and sent[1]==needs[1].name)
owned=9
rows,needs=ns.shoppingDetails(plan)
assert(rows[1].short==0 and #needs==0)
print("Finished targets, batch sizes, bag changes and Auctionator search checks passed")
