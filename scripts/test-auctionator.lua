
-- Optional interoperability check against an installed Auctionator Source directory.
-- Loads the real price, age and validation functions with a synthetic database.
local source=arg and arg[1]
assert(source,"Pass the installed Auctionator Source directory")
local ns={}
assert(loadfile("addon/Market.lua"))("EnchantmentsAndEnhancements",ns)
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

-- Use the installed shopping codec and importer with an in-memory list manager.
strjoin=function(separator,...) return table.concat({...},separator) end
strsplit=function(separator,input,limit)
  local fields={}
  local from=1
  while not limit or #fields<limit-1 do
    local first,last=input:find(separator,from,true)
    if not first then break end
    fields[#fields+1]=input:sub(from,first-1)
    from=last+1
  end
  fields[#fields+1]=input:sub(from)
  return unpack(fields)
end
gsub=string.gsub
Auctionator.Constants.AdvancedSearchDivider=";"
Auctionator.Search={}
Auctionator.Debug={Message=function() end}
local bus={}
for _,method in ipairs({"RegisterSource","Fire","UnregisterSource"}) do bus[method]=function(self) return self end end
Auctionator.EventBus=bus
local records={}
local manager={}
function manager:GetIndexForName(name) return records[name] and 1 end
function manager:GetByName(name) return records[name] end
function manager:Create(name)
  records[name]={ClearItems=function(self) self.items={} end,AppendItems=function(self,items) self.items=items end}
end
Auctionator.Shopping={Lists={},Events={ListImportFinished="fixture import"},ListManager=manager}
AUCTIONATOR_L_IMPORTED="Imported"
AUCTIONATOR_L_TEMPORARY_LOWER_CASE="temporary"
assert(loadfile(source.."/Search/Advanced.lua"))()
assert(loadfile(source.."/Shopping/ImportExport.lua"))()
assert(loadfile("addon/Shopping.lua"))("EnchantmentsAndEnhancements",ns)
local export,skipped=ns.auctionatorShoppingExport({{name="Greater Eternal Essence",short=3},
  {name="Stratholme Holy Water",short=2,nonmarket="Gather"},{name="Item #99",short=1},{name="Vision Dust",short=0}})
assert(skipped==1 and export)
Auctionator.Shopping.Lists.BatchImportFromString(export)
local imported=assert(records["EE Missing Reagents"]).items
assert(#imported==1 and not records["Stratholme Holy Water"])
local term=Auctionator.Search.SplitAdvancedSearch(imported[1])
assert(term.searchString=="Greater Eternal Essence" and term.quantity==3 and term.isExact)
print("Installed Auctionator importer accepted the exact item and missing quantity")
