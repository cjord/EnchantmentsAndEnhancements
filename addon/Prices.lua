local addon,ns=...
local events=CreateFrame("Frame")
local ids,prices,provider,registered,stamp
local opened,scan,pending,ready
local function now() return time and time() or 0 end

local function scope()
  return (GetRealmName and GetRealmName() or "?").."|"..(UnitFactionGroup and UnitFactionGroup("player") or "?")
end

function ns.priceStatus()
  return provider or stamp~=nil
end

function ns.snapshotQuote(id)
  local q=prices and prices[id]
  if not q then return end
  local days=math.max(0,math.floor((now()-stamp)/86400))
  if provider then return q[1],q[2] and q[2]+days end
  return q,days
end

local function redraw()
  if ns.refreshOpenWindow then ns.refreshOpenWindow() end
end

local function sync()
  pending=false
  local nextPrices={}
  for id in pairs(ids) do
    local price,age=ns.auctionatorQuote(id)
    if price then nextPrices[id]={price,age} end
  end
  prices,stamp=nextPrices,now()
  redraw()
end

local function changed()
  if pending then return end
  pending=true
  if C_Timer and C_Timer.After then C_Timer.After(.25,sync) else sync() end
end

function ns.initPrices()
  if provider then return end
  ready=true
  ids=ids or ns.marketItemIDs()
  local api=Auctionator and Auctionator.API and Auctionator.API.v1
  if api and type(api.GetAuctionPriceByItemID)=="function" then
    provider=true
    scan=nil
    events:SetScript("OnUpdate",nil)
    registered=pcall(api.RegisterForDBUpdate,addon,changed)
    sync()
  else
    local saved=type(EEPreferences)=="table" and EEPreferences.marketScan
    if type(saved)=="table" and saved.scope==scope() and type(saved.prices)=="table" and type(saved.stamp)=="number" then
      prices,stamp=saved.prices,saved.stamp
    end
  end
end

function ns.usesAuctionator() return provider==true end

function ns.priceLabel()
  if provider then return registered and "Auctionator" or "Auctionator (login)" end
  if not scan then return "Scan auctions" end
  if not scan.count then return "Waiting for AH..." end
  return ("Scanning %d%%"):format(100*scan.index/scan.count)
end

function ns.priceHint()
  if provider then
    return registered and "Prices follow Auctionator searches and full scans. Update prices in Auctionator."
      or "Loaded Auctionator prices at login. This API lacks update notifications. Reload UI after scanning."
  end
  local last=stamp and (" Last successful scan: "..ns.quoteAge(math.max(0,math.floor((now()-stamp)/86400)))..".") or ""
  return "Open the auction house and click to scan all listings. Wait for completion before searching. Uses the lowest buyout per unit."..last
end

local function finish(message)
  scan=nil
  events:SetScript("OnUpdate",nil)
  print("EE - "..message)
  redraw()
end

local function batch()
  if GetTime()-scan.start>90 then return finish("Scan timed out. Previous prices kept.") end
  if not scan.count then return end
  if GetNumAuctionItems("list")~=scan.count then return finish("Auction list changed. Previous prices kept.") end
  local last=math.min(scan.count,scan.index+200)
  for i=scan.index+1,last do
    local _,_,qty,_,_,_,_,_,_,buy,_,_,_,_,_,_,id=GetAuctionItemInfo("list",i)
    if (not id or id==0) and GetAuctionItemLink then
      local link=GetAuctionItemLink("list",i)
      id=link and tonumber(link:match("item:(%d+)"))
    end
    if not id or id==0 then return finish("Incomplete auction data. Previous prices kept.") end
    if ids[id] and buy and buy>0 and qty and qty>0 then
      local unit=math.max(1,math.ceil(buy/qty))
      if not scan.prices[id] then scan.found=scan.found+1 end
      scan.prices[id]=math.min(unit,scan.prices[id] or unit)
    end
  end
  scan.index=last
  if last==scan.count then
    if scan.found==0 then return finish("No matching buyouts. Previous prices kept.") end
    prices,stamp=scan.prices,now()
    if type(EEPreferences)~="table" then EEPreferences={} end
    EEPreferences.marketScan={scope=scope(),stamp=stamp,prices=prices}
    return finish(("Updated %d item prices from %d listings."):format(scan.found,last))
  end
  if ns.updateScanLabel then ns.updateScanLabel() end
end

function ns.scanAuctions()
  if provider or scan then return end
  if not opened then print("EE - Open the auction house first.") return end
  if not CanSendAuctionQuery or not QueryAuctionItems or not GetNumAuctionItems or not GetAuctionItemInfo then
    print("EE - This client does not support a full auction query.") return
  end
  local allowed,all=CanSendAuctionQuery()
  if not allowed or not all then print("EE - Auction house busy or full scan on cooldown.") return end
  scan={start=GetTime(),index=0,prices={},found=0}
  events:SetScript("OnUpdate",batch)
  local ok,result=pcall(QueryAuctionItems,"",nil,nil,0,nil,nil,true,false,nil)
  if not ok or result==false then return finish("Auction query failed. Previous prices kept.") end
  redraw()
end

for _,name in ipairs({"PLAYER_LOGIN","ADDON_LOADED","AUCTION_HOUSE_SHOW","AUCTION_HOUSE_CLOSED","AUCTION_ITEM_LIST_UPDATE"}) do
  pcall(events.RegisterEvent,events,name)
end
events:SetScript("OnEvent",function(_,event,name)
  if event=="PLAYER_LOGIN" or (ready and event=="ADDON_LOADED" and name=="Auctionator") then
    ns.initPrices()
  elseif event=="AUCTION_HOUSE_SHOW" then opened=true
  elseif event=="AUCTION_HOUSE_CLOSED" then
    opened=false
    if scan then finish("Scan cancelled. Previous prices kept.") end
  elseif event=="AUCTION_ITEM_LIST_UPDATE" and scan then
    local count,total=GetNumAuctionItems("list")
    if scan.count or not count or count<=0 or (total and count<total) then
      return finish("Incomplete auction list. Previous prices kept.")
    end
    scan.count=count
  end
end)
