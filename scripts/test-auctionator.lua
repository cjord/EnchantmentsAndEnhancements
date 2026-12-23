
-- Optional interoperability check against an installed Auctionator Source directory.
-- Loads the real price, age and validation functions with a synthetic database.
local source=arg and arg[1]
assert(source,"Pass the installed Auctionator Source directory")
local ns={}
assert(loadfile("addon/Market.lua"))("EnchantsAndEnhancements",ns)
assert(ns.itemQuote(16202)==nil)

local daySeconds=86400
local today=100
time=function() return today*daySeconds end
LibStub=function() return {} end
Auctionator={API={v1={}},Utilities={},Constants={SCAN_DAY_0=0}}
for _,file in ipairs({"API/Internal.lua","API/v1/GetAuctionPrice.lua","API/v1/GetAuctionAge.lua",
  "Utilities/TableKeys.lua","Database/Mixin.lua"}) do
  assert(loadfile(source.."/"..file))()
end
assert(ns.itemQuote(16202)==nil)
local data={
  ["16202"]={m=1200,h={["97"]=1300,["98"]=1200}},
  ["16204"]={m=800,h={["99"]=800}},
  ["273549"]={m=7000,h={["98"]=7000,["100"]=7000}},
}
Auctionator.Database=setmetatable({db=data},{__index=Auctionator.DatabaseMixin})
local row={"Cat","Endgame","Gloves","A","Greater Agility"}
local total,_,materials,oldest=ns.quote(row)
assert(total==4000 and oldest==2)
assert(materials[1].price==1200 and materials[1].age=="2 days ago")
assert(materials[2].price==800 and materials[2].age=="yesterday")
local finished,age,id=ns.outputQuote(row)
assert(finished==7000 and age==0 and id==273549)
data["16204"]=nil
assert(ns.quote(row)==nil)
assert(ns.outputQuote(row)==7000)
print("Installed Auctionator price and age APIs passed against a controlled cache")
