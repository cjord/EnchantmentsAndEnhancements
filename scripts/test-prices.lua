-- Controlled event stream. No game client or real auction requests.
local frame,clock,faction=nil,0,"Horde"
function CreateFrame()
  frame={RegisterEvent=function() end,SetScript=function(self,k,v) self[k]=v end}
  return frame
end
function GetRealmName() return "Test" end
function UnitFactionGroup() return faction end
function GetTime() return clock end
time=GetTime
local function boot()
  local ns={}
  for _,name in ipairs({"Tiers","Market","Consumables","Prices"}) do
    assert(loadfile("addon/"..name..".lua"))("EE",ns)
  end
  frame:OnEvent("PLAYER_LOGIN")
  return ns
end

local ns=boot()
local ready,requests=false,0
function CanSendAuctionQuery() return true,ready end
function QueryAuctionItems(_,_,_,_,_,_,all)
  assert(all)
  requests=requests+1
end
local count,total=201,201
function GetNumAuctionItems() return count,total end
function GetAuctionItemInfo(_,i)
  local id=i==201 and 6290 or 11083
  return "test",nil,3,nil,nil,nil,nil,nil,nil,i==1 and 0 or i==2 and 101 or 160,nil,nil,nil,nil,nil,nil,id
end
ns.scanAuctions()
frame:OnEvent("AUCTION_HOUSE_SHOW")
ns.scanAuctions()
assert(requests==0)
ready=true
ns.scanAuctions()
ns.scanAuctions()
assert(requests==1)
frame:OnEvent("AUCTION_ITEM_LIST_UPDATE")
frame:OnUpdate()
assert(not ns.itemQuote(11083))
frame:OnUpdate()
assert(ns.itemQuote(11083)==34 and ns.itemQuote(6290)==54)
assert(not frame.OnUpdate)
clock=86401
ns=boot()
local first,age=ns.itemQuote(11083)
assert(first==34 and age==1)
frame:OnEvent("AUCTION_HOUSE_SHOW")
ns.scanAuctions()
count=50
frame:OnEvent("AUCTION_ITEM_LIST_UPDATE")
assert(not frame.OnUpdate and ns.itemQuote(11083)==34)
ns.scanAuctions()
clock=clock+91
frame:OnUpdate()
assert(not frame.OnUpdate and ns.itemQuote(11083)==34)
ns.scanAuctions()
frame:OnEvent("AUCTION_HOUSE_CLOSED")
assert(not frame.OnUpdate and ns.itemQuote(11083)==34)
faction="Alliance"
assert(not boot().itemQuote(11083))
faction="Horde"
local notify,reads,price=nil,0,99
Auctionator={API={v1={
  RegisterForDBUpdate=function(_,fn) notify=fn end,
  GetAuctionPriceByItemID=function(_,id)
    reads=reads+1
    if id==11083 then return price end
  end,
  GetAuctionAgeByItemID=function() return 2 end
}}}
ns=boot()
local start=reads
assert(ns.itemQuote(11083)==99 and not ns.itemQuote(6290))
price=101
for i=1,5 do
  ns.beginMarketRead()
  assert(ns.itemQuote(11083)==99 and not ns.itemQuote(6290))
  ns.endMarketRead()
end
assert(reads==start)
notify()
assert(ns.itemQuote(11083)==101)
price=nil
notify()
assert(not ns.itemQuote(11083))
frame:OnEvent("AUCTION_HOUSE_SHOW")
local prior=requests
ns.scanAuctions()
assert(requests==prior)
print("Event-only Auctionator prices, fallback scan, scope, age and cancellation passed")
