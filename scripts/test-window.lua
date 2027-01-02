-- Run from the repository root with Lua 5.1. Simulates state changes only.
UISpecialFrames,SlashCmdList,UIParent={},{},{}
local screenWidth=1000
function UIParent:GetWidth() return screenWidth end
function UIParent:GetHeight() return 560 end
local equipped="|Hitem:123:8206:0|h[Test gloves]|h"
function GetInventoryItemLink(_,id) if id==10 then return equipped end end
GameTooltip={SetInventoryItem=function(self,_,id) self.inventory=id end,SetHyperlink=function(self,link) self.link=link end, Hide=function() end, SetOwner=function() end, AddLine=function() end, Show=function() end}
local cursorX,cursorY=0,0
local minimapShape="ROUND"
Minimap={
  GetWidth=function() return 148 end,
  GetHeight=function() return 148 end,
  GetCenter=function() return 100,100 end,
  GetEffectiveScale=function() return 2 end,
  HookScript=function(self,name,handler) self[name]=handler end,
}
function GetCursorPosition() return cursorX,cursorY end
function GetMinimapShape() return minimapShape end
local characterLevel=60
function UnitLevel() return characterLevel end
function GetDetailedItemLevelInfo() return 25 end
local frames={}
local api={}
for name in ("SetAllPoints UnregisterEvent SetWidth SetOrientation SetThumbTexture SetValueStep SetObeyStepOnDrag SetMinMaxValues RegisterForClicks SetNumeric SetMaxLetters ClearFocus SetFocus HighlightText SetWordWrap ClearAllPoints EnableMouseWheel SetAutoFocus SetColorTexture RegisterEvent SetSize SetFrameStrata SetMovable SetClampedToScreen EnableMouse RegisterForDrag SetJustifyH SetHighlightTexture SetTexture SetTexCoord SetFrameLevel SetDesaturated SetBackdropColor SetBackdropBorderColor SetFontObject SetTextColor StartMoving StopMovingOrSizing"):gmatch("%S+") do
  api[name]=function() end
end
function CreateFrame(kind,name,parent)
  local f=setmetatable({parent=parent,shown=true},{__index=api})
  if name=="EELevelPreview" then levelInput=f
  elseif kind=="EditBox" and not search then search=f end
  frames[#frames+1]=f
  if name then _G[name]=f end
  return f
end
function api:SetSize(width,height) self.width,self.height=width,height end
function api:CreateFontString() return CreateFrame("text",nil,self) end
api.CreateTexture=api.CreateFontString
function api:SetValue(v) self.sliderValue=v if self.OnValueChanged then self:OnValueChanged(v) end end
function api:SetPoint(...) self.point={...} end
function api:GetPoint() return unpack(self.point) end
function api:SetScale(scale) self.scale=scale end
function api:SetClampRectInsets(left) self.clampLeft=left end
function api:GetScript(k) return self[k] end
function api:HasFocus() return false end
function api:GetText() return self.value end
function api:SetText(t) self.value=t end
function api:SetScript(k,v) self[k]=v end
function api:SetFrameStrata(layer) self.layer=layer end
function api:SetToplevel(flag) self.top=flag end
function api:Raise() self.raised=true end
function api:GetFrameLevel() return 1 end
function api:SetEnabled(v) self.enabled=v end
function api:SetBackdrop(v) self.style=v end
function api:IsShown() return self.shown end
function api:SetShown(v) self.shown=v if not v and self.OnHide then self:OnHide() end end
function api:Show() self:SetShown(true) end
function api:Hide() self:SetShown(false) end
function api:visible() return self.shown and (not self.parent or self.parent==UIParent or self.parent:visible()) end
local function find(text,partial)
  for _,f in ipairs(frames) do
    if (f.value==text or (partial and f.value and f.value:find(text,1,true))) and f:visible() then return f.parent end
  end
  error("Missing "..text)
end
local function click(text)
  for _,f in ipairs(frames) do
    if f.value==text and f.parent and f.parent.OnClick and f:visible() then
      assert(f.parent.enabled~=false)
      f.parent:OnClick()
      return
    end
  end
  error("Missing button "..text)
end
local marketEvents
local function loadAddon()
  search=nil
  local ns={}
  for _,file in ipairs({"Tiers","ClassGuides","Market","Gear","Professions","Consumables","Weights","Effects","Recommendations","Catalog","Updates","Prices","Shopping","ShoppingWindow","ConsumableWindow","Window","Core"}) do
    assert(loadfile("addon/"..file..".lua"))("EnchantmentsAndEnhancements",ns)
  end
  ns.initPrices()
  marketEvents=ns
  EEMinimapButton:OnEvent("PLAYER_LOGIN")
  EEMinimapButton:OnClick()
end
EESeenVersion="0.1.0-beta.17"
loadAddon()
assert(EEUpdatesPanel:IsShown() and EESeenVersion=="0.1.0-beta.21")
EEUpdatesPanel:Hide()
marketEvents.Toggle()
marketEvents.Toggle()
assert(not EEUpdatesPanel:IsShown())
SlashCmdList.ENCHANTMENTSANDENHANCEMENTS("changes")
assert(EEUpdatesPanel:IsShown())
EEUpdatesPanel.select(2)
EEUpdatesPanel:Hide()
EESeenVersion=nil
marketEvents.freshInstall=true
marketEvents.showUpdates(false)
assert(not EEUpdatesPanel:IsShown() and EESeenVersion=="0.1.0-beta.21")
assert(EEBrowser.top and EEBrowser.layer=="HIGH")
EEBrowser:OnMouseDown()
assert(EEBrowser.raised)
assert(EEBrowser.style.edgeSize==32)
assert(EEBrowser.clampLeft==-334 and EEBrowser.scale==1000/1144)
click("Hide My Gear")
assert(EEBrowser.clampLeft==0 and EEBrowser.scale>1000/1144)
click("Show My Gear")
EEBrowser:OnDragStart()
EEBrowser:SetPoint("TOPLEFT",UIParent,"TOPLEFT",345,-128)
EEBrowser:OnDragStop()
assert(EEPreferences.windowPosition.x==345)
screenWidth=950
EEBrowser:OnEvent("DISPLAY_SIZE_CHANGED")
assert(EEBrowser.scale==950/1144 and EEBrowser.point[5]==-128)
local launcher=EEMinimapButton
cursorX,cursorY=600,200
launcher:OnDragStart()
assert(math.abs(launcher.point[4]-80)<1e-8 and math.abs(launcher.point[5])<1e-8)
cursorX,cursorY=600,600
launcher:OnUpdate()
assert(math.abs(launcher.point[4]-80/math.sqrt(2))<1e-8)
launcher:OnDragStop()
assert(launcher.OnUpdate==nil and math.abs(EEPreferences.minimapAngle-math.pi/4)<1e-8)
minimapShape="SQUARE"
Minimap:OnSizeChanged()
assert(math.abs(launcher.point[4]-80)<1e-8 and math.abs(launcher.point[5]-80)<1e-8)
minimapShape="ROUND"
click("Missing only")
find("No missing enhancements")
click("Show all gear")
local current=find("Greater Agility")
assert(current.isEquipped and current.check:visible() and current.equippedBand:visible())
local first=find("Superior Strength")
assert(not first.check:visible())
first:OnEnter()
first.iconHit:OnEnter()
assert(GameTooltip.link=="item:273623")
assert(find("|cffd39affTest gloves|r").description:find("Greater Agility"))
first.iconHit:OnClick()
find("Missing materials",true)
assert(not pcall(find,"Replaces Greater Agility",true))
assert(not pcall(find,"reagent types short",true))
local function visibleEnchants()
  local n=0
  for _,f in ipairs(frames) do if f.row and f.list and f:visible() then n=n+1 end end
  return n
end
assert(visibleEnchants()==2)
first.list:OnClick()
find("Added to Shopping",true)
first:OnClick("RightButton")
find("Removed from Shopping",true)
click("Options")
click("Auto audit: Off")
assert(EEPreferences.autoAudit)
click("Auto audit: On")
assert(not EEPreferences.autoAudit)
local function resize(sign)
  for _,f in ipairs(frames) do
    if f.value==sign and f:visible() and f.parent.point[5]==-199 then f.parent:OnClick() return end
  end
  error("Height stepper not found")
end
resize("+")
assert(visibleEnchants()==3 and EEBrowser.height==714)
resize("+")
assert(visibleEnchants()==4 and EEBrowser.height==878)
resize("-")
resize("-")
click("Options")
local reagentHovered
for _,frame in ipairs(frames) do
  if frame.material and frame.material.id==20725 and frame:visible() then
    frame:OnEnter()
    assert(GameTooltip.link=="item:20725")
    reagentHovered=true
  end
end
assert(reagentHovered,"Expanded reagent icon was not visible")
click("Superior Strength")
equipped="|Hitem:123:999999:0|h[Test gloves]|h"
EEBrowser:OnEvent("PLAYER_EQUIPMENT_CHANGED")
find("|cffffa85cUnknown|r")
find("1 unknown",true)
equipped="|Hitem:123:0:0|h[Test gloves]|h"
EEBrowser:OnEvent("PLAYER_EQUIPMENT_CHANGED")
find("|cffffbd70Missing|r")
find("0/1 enhanced",true)
click("Missing only")
local missing=find("|cffffbd70Missing|r")
missing:OnEnter()
assert(GameTooltip.inventory==10)
click("Show all gear")
EEBrowser:OnMouseWheel(-1)
assert(not first.row or first.row[5]~="Superior Strength")
EEBrowser:OnMouseWheel(1)
click("Feral (Cat)")
click("Feral (Bear)")
find("Wild Leather Armor Kit")
click("Feral (Bear)")
click("Balance")
find("Arcane Power")
click("Balance")
click("Restoration")
find("Mystic Rugged Armor Kit")
click("Options")
click("+")
assert(EEPreferences.uiPercent==105)
click("Modern")
assert(EEBrowser.style.edgeSize==1 and EEPreferences.spec=="Restoration")
SlashCmdList.ENCHANTMENTSANDENHANCEMENTS("")
assert(not EEBrowser:IsShown())
loadAddon()
assert(math.abs(EEMinimapButton.point[4]-80/math.sqrt(2))<1e-8)
assert(EEBrowser.style.edgeSize==1 and EEPreferences.uiPercent==105)
assert(EEBrowser.point[4]==345 and EEBrowser.point[5]==-128)
find("Restoration")
click("Options")
for _,widget in ipairs(frames) do
  if widget.value=="+" and widget:visible() then
    local y=widget.parent.point[5]
    if y==-135 or y==-167 then widget.parent:OnClick() end
  end
end
assert(EEPreferences.browserWidth==810 and EEPreferences.panelWidth==340)
assert(EEBrowser.width==810 and EEBrowser.clampLeft==-344)
click("Classic")
assert(EEBrowser.style.edgeSize==32)
click("Druid")
click("Mage")
click("Arcane")
click("Frost")
click("All enchants")
search:SetText("superior agility")
search:OnTextChanged()
find("Superior Agility")
assert(find("Superior Agility").row[3]=="Wrists")
click("Mage")
click("Druid")
find("Restoration")
search:SetText("nonexistent")
search:OnTextChanged()
find("No matching entries.")
characterLevel=39
search:SetText("forceful thick")
search:OnTextChanged()
find("Requires level 40",true)
levelInput:SetText("40")
levelInput:OnEnterPressed()
find("Preview")
find("+8 Attack Power, +32 Armor")
click("Preview")
find("My level")
find("Requires level 40",true)
click("Compact")
find("Leatherworking 185",true)
click("Full Details")
click("Wrists")
search:SetText("stamina")
search:OnTextChanged()
Auctionator={API={v1={GetAuctionPriceByItemID=function(_,id)
  return id==247786 and 10 or id==11083 and 50 or nil
end}}}
marketEvents.initPrices()
local function visibleRowNames()
  local names={}
  for _,frame in ipairs(frames) do
    if frame.row and frame:visible() then names[#names+1]=frame.row[5] end
  end
  return names
end
click("Material cost")
local ascending=visibleRowNames()
assert(ascending[1]=="Inferior Stamina" and ascending[2]=="Lesser Stamina")
click("Material cost")
local descending=visibleRowNames()
assert(descending[1]=="Stamina" and descending[2]=="Lesser Stamina" and descending[3]=="Inferior Stamina")
click("Tier")
click("Filters")
click("Cheapest per tier")
find("Cheapest per tier",true)
local tiers={}
for _,f in ipairs(frames) do
  if f.row and f:visible() then
    assert(f.row.price and not tiers[f.row[4]])
    tiers[f.row[4]]=true
  end
end
assert(next(tiers))
click("Cheapest per tier")
click("Profession: All")
click("Profession: Enchanting")
find("No matching entries.")
find("Filters (1)")
find("Filters|r   Leatherworking",true)
click("Reset filters")
find("Inferior Stamina")
click("Consumables")
find("Barbecued Buzzard Wing")
click("For You")
levelInput:SetText("60")
levelInput:OnEnterPressed()
find("Raid essentials")
find("Well Fed")
find("Potion")
levelInput:SetText("39")
levelInput:OnEnterPressed()
find("Leveling picks")
find("XP food")
click("My level")
click("Food")
find("Buffs (no XP)")
find("Health food")
find("Mana drinks")
click("Gourmand ?")
click("Gourmand 0")
assert(EEPreferences.gourmandRank==1)
click("Gourmand 1")
click("Gourmand 2")
click("Gourmand 3")
assert(EEPreferences.gourmandRank==nil)
click("XP Food")
click("All")
click("All types")
click("Elixirs")
for _,f in ipairs(frames) do
  if f.data and f:visible() then assert(f.data.entry.name:find("Elixir")) end
end
click("Elixirs")
click("All types")
click("XP Food")
click("All stats")
click("Agility")
find("Best match",true)
local count=0
for _,f in ipairs(frames) do
  if f.data and f:visible() then assert(f.data.entry.stat=="Agility") count=count+1 end
end
assert(count>0)
click("Agility")
click("All stats")
click("Bonus")
assert(find("Bonus").sorted=="up")
find("+15 Agility")
click("Bonus")
assert(find("Bonus").sorted=="down")
click("Level")
assert(find("Level").sorted=="up")
click("Level")
assert(find("Level").sorted=="down")
click("Prices: Buy")
find("Prices: Craft")
click("Prices: Craft")
click("Cost: Auto")
click("Cost per use")
click("Cost: Per use")
click("Time")
assert(find("Time").sorted=="up")
click("Time")
assert(find("Time").sorted=="down")
assert(not pcall(find,"Any duration"))
click("Food")
click("All")
click("Any duration")
click("5 - 29m")
find("5 - 29m")
click("5 - 29m")
click("Any duration")
click("All")
search:SetText("Sage's Tea")
search:OnTextChanged()
find("No matching consumables.")
click("Filters (1)")
click("Usable at level")
click("Filters")
search:SetText("")
search:OnTextChanged()
click("All Potions")
for group,sample in pairs({Health="Healing Potion",Mana="Mana Potion",Offense="Major Frenzy Potion",Defense="Greater Stoneshield Potion"}) do
  click(group)
  search:SetText(sample)
  search:OnTextChanged()
  find(sample)
  search:SetText("")
  search:OnTextChanged()
  for _,frame in ipairs(frames) do
    if frame.data and frame:visible() then assert(marketEvents.matchesPurpose(frame.data.entry,group)) end
  end
end
click("Weapon Buffs")
assert(EEPreferences.buffGroups["Weapon Buffs"] and EEPreferences.buffGroups["All Potions"])
find("Weapon Buffs"):OnMouseWheel(-6)
find("For You")
find("All")
for group,sample in pairs({Melee="Dense Weightstone",Casters="Wizard Oil",["Healer oils"]="Minor Mana Oil",Poisons="Crippling Poison"}) do
  click(group)
  search:SetText(sample)
  search:OnTextChanged()
  find(sample)
  search:SetText("")
  search:OnTextChanged()
end
find("Weapon Buffs"):OnMouseWheel(6)
for name,total in pairs({Health=6,Mana=6,["Risky heals"]=6,["Health + Mana"]=4}) do
  click(name)
  find("of "..total.." items",true)
end
click("Spell Healing")
click("All types")
click("Potions")
find("of 6 items",true)
find("Mender's Potion",true)
click("All Potions")
find("130 items",true)
click("All")
search:SetText("Sage's Tea")
search:OnTextChanged()
find("|cffff999945 !|r")
levelInput:SetText("45")
levelInput:OnEnterPressed()
find("Sage's Tea")
click("Compact")
find("Cooking 250",true)
click("Enchantments")
assert(search:GetText()=="stamina")
find("Inferior Stamina")
click("Consumables")
search:SetText("")
search:OnTextChanged()
local function firstTwoFoods()
  local entries={}
  for _,frame in ipairs(frames) do
    if frame.data and frame:visible() then entries[#entries+1]=frame.data.entry.item end
  end
  assert(#entries==2)
  return entries[1],entries[2]
end
local function checkRows(n)
  local found=0
  for _,row in ipairs(frames) do
    if row.data and row:visible() then
      found=found+1
      local bottom=-row.point[5]+row.height+124
      assert(bottom<=EEBrowser.height-71,"Details overflow into footer")
    end
  end
  assert(found==n)
end
click("Options")
resize("+")
checkRows(3)
resize("+")
checkRows(4)
resize("-")
resize("-")
click("Options")
checkRows(2)
local firstFood,secondFood=firstTwoFoods()
EEBrowser:OnMouseWheel(-1)
assert(firstTwoFoods()==secondFood)
EEBrowser:OnMouseWheel(1)
assert(firstTwoFoods()==firstFood)
search:SetText("Sage's Tea")
search:OnTextChanged()
local buffHovered
for _,frame in ipairs(frames) do
  if frame.data and frame.data.entry.item==249870 and frame:visible() then
    frame.iconHit:OnEnter()
    assert(GameTooltip.link=="item:249870")
    buffHovered=true
  end
end
assert(buffHovered,"Consumable icon was not visible")
local teaReagentHovered
for _,frame in ipairs(frames) do
  if frame.material and frame.material.id==13465 and frame:visible() then
    frame:OnEnter()
    assert(GameTooltip.link=="item:13465")
    teaReagentHovered=true
  end
end
assert(teaReagentHovered,"Expanded consumable reagent icon was not visible")
for _,frame in ipairs(frames) do
  if frame.data and frame.data.entry.item==249870 and frame:visible() then frame.iconHit:OnClick("RightButton") end
end
find("Added to Shopping",true)
local selectedTea
for _,row in ipairs(frames) do
  if row.data and row:visible() and row.data.entry.item==249870 then selectedTea=row end
end
selectedTea.list:OnClick()
find("Removed from Shopping",true)
selectedTea.list:OnClick()
find("Added to Shopping",true)
C_Item=C_Item or {}
C_Item.GetItemCount=function() return 0 end
click("Shopping")
for _,row in ipairs(frames) do
  if row.qty and row:visible() then assert(row.key,"Unused Shopping row shown") end
end
click("Shopping list")
click("Bags / needed")
click("Bags / needed")
assert(find("Bags / needed").sorted=="down")
click("Items and ingredients")
assert(not search:IsShown() and not levelInput:IsShown())
assert(find("Items and ingredients").sorted=="up")
find("Sage's Tea")
click("+")
assert(EEPreferences.shopping["f:249870"]==2)
click("Buy")
assert(EEPreferences.shopping["c:249870"]==2)
click("Copy missing")
find("4 x Item #13465",true)
click("-")
click("-")
find("Check List or right-click an item to add it here.")
click("Consumables")
assert(search:GetText()=="Sage's Tea" and levelInput:IsShown())
search:SetText("")
search:OnTextChanged()
click("For You")
click("Add to list")
find("Added ",true)
click("Add to list")
find("Added 0 / Kept",true)
print("Window state, icon hover and Full Details scroll checks passed")


SlashCmdList.ENCHANTMENTSANDENHANCEMENTS("data")
assert(EECatalogPanel:IsShown() and EECatalogPanel.box:GetText()=="EE1")
EECatalogEdits="EE1;item:249870,level,34"
marketEvents.showCatalogImport()
assert(EECatalogPanel.box:GetText()==EECatalogEdits)
local function press(title)
  for _,frame in ipairs(frames) do
    if frame.parent==EECatalogPanel and frame:GetText()==title then frame:OnClick() return end
  end
  error(title)
end
EECatalogPanel.box:SetText("EE1;item:249870,level,35")
press("Save edits")
assert(EECharacterEdits=="EE1;item:249870,level,35")
EECatalogPanel.box:SetText("EE1;item:249870,level,61")
press("Save edits")
assert(EECharacterEdits=="EE1;item:249870,level,35")
press("Stage reset")
assert(EECharacterEdits~="EE1")
press("Save edits")
assert(EECharacterEdits=="EE1")
assert(EECatalogEdits=="EE1;item:249870,level,34")
marketEvents.showCatalogImport()
assert(EECatalogPanel.box:GetText()=="EE1")
press("Close")
assert(not EECatalogPanel:IsShown())
print("In-game data panel save, rejection and reset passed")
