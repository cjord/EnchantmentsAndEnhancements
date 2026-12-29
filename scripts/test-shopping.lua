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
