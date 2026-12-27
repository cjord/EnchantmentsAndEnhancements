local _, ns = ...
ns.order = {BiS=1,A=2,B=3,C=4,D=5,Utility=6}
local colors = {Missing="ffbd70",Unknown="ffa85c",BiS="ffab42",A="d39aff",B="70baff",C="85df88",D="cccccc",Utility="53d6cb"}
local classes={"Druid","Hunter","Mage","Paladin","Priest","Rogue","Shaman","Warlock","Warrior"}
local profiles={
 Druid={"Cat","Bear","Restoration","Balance"}, Hunter={"Beast Mastery","Marksmanship","Survival"},
 Mage={"Arcane","Fire","Frost"}, Paladin={"Holy","Protection","Retribution"},
 Priest={"Discipline","Holy","Shadow"}, Rogue={"Assassination","Combat","Subtlety"},
 Shaman={"Elemental","Enhancement","Restoration"}, Warlock={"Affliction","Demonology","Destruction"},
 Warrior={"Arms","Fury","Protection"}
}
local names = {Cat="Feral (Cat)",Bear="Feral (Bear)",Restoration="Restoration",Balance="Balance"}
local slots = {"Head","Neck","Shoulders","Back","Chest","Wrists","Gloves","Legs","Feet","Main hand","Off-hand weapon","Off hand","Shield","Two-hand","Ranged"}
local window
local function build()
  if type(EEPreferences) ~= "table" then EEPreferences = {} end
  local db = EEPreferences
  if not profiles[db.class] then
    local _,token
    if UnitClass then _,token=UnitClass("player") end
    db.class="Druid"
    for _,c in ipairs(classes) do if c:upper()==token then db.class=c end end
  end
  local remembered=type(db.savedSpecs)=="table" and db.savedSpecs or {}
  db.savedSpecs=remembered
  local function selectClass(c)
    db.class=c
    local wanted=remembered[c]
    db.spec=profiles[c][1]
    for _,s in ipairs(profiles[c]) do if s==wanted then db.spec=s end end
  end
  if not remembered[db.class] then remembered[db.class]=db.spec end
  selectClass(db.class)
  local w=CreateFrame("Frame","EEBrowser",UIParent,"BackdropTemplate")
  w:SetSize(790,550)
  local anchors={TOPLEFT=true,TOP=true,TOPRIGHT=true,LEFT=true,CENTER=true,RIGHT=true,
    BOTTOMLEFT=true,BOTTOM=true,BOTTOMRIGHT=true}
  local function validPosition(position)
    return type(position)=="table" and anchors[position.point] and anchors[position.relativePoint]
      and type(position.x)=="number" and math.abs(position.x)<50000
      and type(position.y)=="number" and math.abs(position.y)<50000
  end
  local function layout()
    local screenWidth=UIParent.GetWidth and UIParent:GetWidth()
    local screenHeight=UIParent.GetHeight and UIParent:GetHeight()
    if screenWidth and screenHeight and screenWidth>0 and screenHeight>0 then
      w:SetScale(math.min(1,screenWidth/(db.hideGear and 810 or 1100),screenHeight/570))
    end
    if w.SetClampRectInsets then w:SetClampRectInsets(db.hideGear and 0 or -290,0,0,0) end
  end
  local function restorePosition()
    local saved=db.windowPosition
    w:ClearAllPoints()
    if validPosition(saved) then w:SetPoint(saved.point,UIParent,saved.relativePoint,saved.x,saved.y)
    else w:SetPoint("CENTER",UIParent,"CENTER",db.hideGear and 0 or 145,0) end
  end
  local dragging=false
  local function finishDrag()
    if not dragging then return end
    dragging=false
    w:StopMovingOrSizing()
    local point,relative,relativePoint,x,y=w:GetPoint(1)
    local position={point=point,relativePoint=relativePoint,x=x,y=y}
    if (not relative or relative==UIParent) and validPosition(position) then db.windowPosition=position end
  end
  w:SetFrameStrata("DIALOG")
  w:SetMovable(true)
  w:SetClampedToScreen(true)
  layout()
  restorePosition()
  w:EnableMouse(true)
  w:RegisterForDrag("LeftButton")
  w:SetScript("OnDragStart",function() dragging=true w:StartMoving() end)
  w:SetScript("OnDragStop",finishDrag)
  table.insert(UISpecialFrames,"EEBrowser")
  local buttons,labels={},{}
  local function place(f,parent,x,y,width,height)
    f:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y)
    f:SetSize(width,height)
    return f
  end
  local function label(parent,x,y,width,height,value,style)
    local f=place(parent:CreateFontString(nil,"OVERLAY","GameFontNormal"),parent,x,y,width,height)
    f:SetJustifyH("LEFT")
    f:SetText(value)
    labels[f]=style or "body"
    return f
  end
  local function button(parent,x,y,width,value,action)
    local b=place(CreateFrame("Button",nil,parent,"BackdropTemplate"),parent,x,y,width,26)
    b.caption=label(b,5,0,width-10,26,value,"button")
    b.caption:SetJustifyH("CENTER")
    b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    b:SetScript("OnClick",action)
    buttons[#buttons+1]=b
    return b
  end
  local function fill(parent,x,y,width,height)
    return place(parent:CreateTexture(nil,"BACKGROUND",nil,2),parent,x,y,width,height)
  end
  local paper=fill(w,10,10,770,530)
  local header=fill(w,12,12,766,43)
  local rule=fill(w,20,55,750,1)
  local tab="enchants"
  local tabQueries={enchants="",consumables="",shopping=""}
  local changingTab=false
  local foodView,switchTab
  local enchantsTab=button(w,322,20,104,"Enchantments",function() switchTab("enchants") end)
  local foodTab=button(w,431,20,103,"Consumables",function() switchTab("consumables") end)
  local shoppingTab=button(w,539,20,90,"Shopping",function() switchTab("shopping") end)
  local search=place(CreateFrame("EditBox",nil,w,"InputBoxTemplate"),w,150,20,159,24)
  search:SetAutoFocus(false)
  local hint=label(w,153,20,155,24,"Search enchantments...")
  search:SetScript("OnEscapePressed",function(self) self:SetText("") self:ClearFocus() end)
  search:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
  local close=CreateFrame("Button",nil,w,"UIPanelCloseButton")
  close:SetPoint("TOPRIGHT",-7,-7)
  local refresh,skin
  local previewLevel
  local slot,page="Gloves",1
  local menu=place(CreateFrame("Frame",nil,w,"BackdropTemplate"),w,24,99,176,275)
  local settings=place(CreateFrame("Frame",nil,w,"BackdropTemplate"),w,490,49,250,108)
  local enchantFilters=place(CreateFrame("Frame",nil,w,"BackdropTemplate"),w,326,98,250,245)
  for _,panel in ipairs({menu,settings,enchantFilters}) do
    panel:SetFrameLevel(w:GetFrameLevel()+30)
    panel:EnableMouse(true)
    panel:Hide()
  end
  w:SetScript("OnHide",function() finishDrag() menu:Hide() settings:Hide() enchantFilters:Hide() end)
  button(w,634,20,100,"Options",function() menu:Hide() enchantFilters:Hide() settings:SetShown(not settings:IsShown()) end)
  label(settings,14,10,200,22,"Appearance","title")
  local themes={}
  for i,theme in ipairs({"Classic","Modern"}) do
    themes[theme]=button(settings,12,37+(i-1)*30,216,theme,function()
      db.theme=theme
      settings:Hide() enchantFilters:Hide()
      skin()
      refresh()
    end)
  end
  label(enchantFilters,14,10,200,20,"Enchant filters","title")
  local filters={}
  local filterButtons={}
  local function cycleFilter(field,y,values)
    local control=button(enchantFilters,12,y-96,226,values[1],function(self)
      filters[field]=(filters[field] or 1)%#values+1
      self.caption:SetText(values[filters[field]])
      page=1
      refresh()
    end)
    filterButtons[#filterButtons+1]={control=control,default=values[1],field=field,values=values}
  end
  cycleFilter("eligible",130,{"Eligibility: All","Eligibility: No known blocker"})
  cycleFilter("tier",158,{"Tier: All","Tier: BiS","Tier: A","Tier: B","Tier: C","Tier: D","Tier: Utility"})
  cycleFilter("profession",186,{"Profession: All","Profession: Enchanting","Profession: Leatherworking","Profession: Engineering","Profession: Blacksmithing"})
  cycleFilter("ownership",214,{"Recipes: All","Recipes: Learned","Recipes: Unlearned","Recipes: Unknown"})
  local function numericFilter(field,y,title,digits)
    label(enchantFilters,15,y-96,153,24,title)
    local entry=place(CreateFrame("EditBox",nil,enchantFilters,"InputBoxTemplate"),enchantFilters,170,y-96,62,24)
    entry:SetAutoFocus(false)
    entry:SetNumeric(true)
    entry:SetMaxLetters(digits)
    entry:SetScript("OnTextChanged",function(self)
      filters[field]=tonumber(self:GetText())
      page=1
      refresh()
    end)
    entry:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
    entry:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    return entry
  end
  local goldLimit=numericFilter("gold",243,"Max material cost (g)",7)
  local skillLimit=numericFilter("skill",269,"Max crafting skill",4)
  button(enchantFilters,12,207,226,"Reset filters",function()
    enchantFilters:Hide()
    filters={}
    for _,entry in ipairs(filterButtons) do entry.control.caption:SetText(entry.default) end
    goldLimit:SetText("")
    skillLimit:SetText("")
    page=1
    refresh()
  end)
  local choices={}
  local function dropdown(kind)
    settings:Hide() enchantFilters:Hide()
    if menu:IsShown() and menu.kind==kind then menu:Hide() return end
    menu.kind=kind
    local list=kind=="class" and classes or profiles[db.class]
    menu:ClearAllPoints()
    menu:SetPoint("TOPLEFT",w,"TOPLEFT",kind=="class" and 24 or 208,-99)
    menu:SetSize(176,12+#list*29)
    for i,b in ipairs(choices) do
      b:SetShown(list[i]~=nil)
      local choice=list[i]
      b.caption:SetText(names[choice] or choice or "")
      local current=kind=="class" and db.class or db.spec
      b.check:SetText(choice==current and "*" or "")
    end
    menu:SetShown(true)
  end
  local portraits={
    Warrior={0,0},Mage={1,0},Rogue={2,0},Druid={3,0},
    Hunter={0,1},Shaman={1,1},Priest={2,1},Warlock={3,1},Paladin={0,2}
  }
  local portrait=place(w:CreateTexture(nil,"ARTWORK"),w,26,66,32,32)
  portrait:SetTexture("Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES")
  local classButton=button(w,62,69,138,"",function() dropdown("class") end)
  local selector=button(w,208,69,176,"",function() dropdown("spec") end)
  for _,b in ipairs({classButton,selector}) do
    b.caption:SetJustifyH("LEFT")
    local arrow=place(b:CreateTexture(nil,"OVERLAY"),b,0,0,18,18)
    arrow:ClearAllPoints()
    arrow:SetPoint("RIGHT",b,"RIGHT",-5,0)
    arrow:SetTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
  end
  for i=1,#classes do
    choices[i]=button(menu,8,6+(i-1)*29,160,"",function()
      remembered[db.class]=db.spec
      if menu.kind=="class" then selectClass(classes[i])
      else db.spec=profiles[db.class][i] remembered[db.class]=db.spec end
      menu:Hide()
      page=1
      refresh()
    end)
    choices[i].check=label(choices[i],8,0,14,26,"","heading")
  end
  local enchantOnly={}
  local rail={}
  for i,s in ipairs({"BiS by slot","All enchants",unpack(slots)}) do
    rail[s]=button(w,24,110+(i-1)*23,131,s,function()
      slot=s
      page=1
      menu:Hide()
      settings:Hide() enchantFilters:Hide()
      refresh()
    end)
    rail[s]:SetSize(131,22)
    rail[s].caption:SetSize(121,22)
    enchantOnly[#enchantOnly+1]=rail[s]
  end
  local function column(parent,x,width,title,action,y)
    local b=place(CreateFrame("Button",nil,parent),parent,x,y or 115,width,26)
    b.caption=label(b,0,0,width,26,title,"heading")
    b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    b:SetScript("OnClick",action)
    function b:mark(active,descending)
      self.caption:SetText(title..(active and (descending and " v" or " ^") or ""))
    end
    return b
  end
  local sortKey,descending="tier",false
  local headers={}
  local function headerButton(key,x,width,title)
    local control=column(w,x,width,title,function()
      descending=sortKey==key and not descending
      sortKey,page=key,1
      refresh()
    end)
    headers[key]=control
    enchantOnly[#enchantOnly+1]=control
    return control
  end
  headerButton("tier",178,80,"Tier")
  headerButton("name",262,220,"Enhancement")
  local slotTitle=headerButton("slot",486,115,"Slot")
  headerButton("cost",610,140,"Material cost").caption:SetJustifyH("RIGHT")
  local filterToggle=button(w,426,69,150,"Filters",function()
    menu:Hide()
    settings:Hide()
    enchantFilters:SetShown(not enchantFilters:IsShown())
  end)
  enchantOnly[#enchantOnly+1]=filterToggle
  button(w,590,69,163,"Refresh prices",function() refresh() end)
  local function move(f,parent,x,y)
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y)
  end
  local function scrollBar(parent,onScroll)
    local slider=place(CreateFrame("Slider",nil,parent,"BackdropTemplate"),parent,767,146,13,326)
    slider:SetOrientation("VERTICAL")
    slider:SetThumbTexture("Interface\\Buttons\\UI-ScrollBar-Knob")
    slider:SetValueStep(1)
    slider:SetObeyStepOnDrag(true)
    slider:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"})
    slider:SetBackdropColor(.10,.10,.11,.88)
    local syncing=false
    slider:SetScript("OnValueChanged",function(_,value)
      if not syncing then onScroll(math.floor(value+.5)) end
    end)
    local function setBounds(current,last,active)
      syncing=true
      slider:SetMinMaxValues(1,math.max(2,last))
      slider:SetValue(current)
      slider:SetShown(active and last>1)
      syncing=false
    end
    return slider,setBounds
  end
  local function icon(parent,x,y,size)
    return place(parent:CreateTexture(nil,"ARTWORK"),parent,x,y,size,size)
  end
  local function leave() GameTooltip:Hide() end
  local function hover(b,fn)
    b:SetScript("OnEnter",function(self)
      GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
      fn(self)
      GameTooltip:Show()
    end)
    b:SetScript("OnLeave",leave)
  end
  local function iconButton(parent,x,y,size,tooltip,onClick)
    local hit=place(CreateFrame("Button",nil,parent),parent,x,y,size,size)
    local texture=icon(hit,0,0,size)
    hover(hit,tooltip)
    if onClick then
      hit:RegisterForClicks("LeftButtonUp","RightButtonUp")
      hit:SetScript("OnClick",onClick)
    end
    return texture,hit
  end
  local function tierText(t)
    return "|cff"..(colors[t] or "aaaaaa")..t.."|r"
  end
  local gear=place(CreateFrame("Frame",nil,w,"BackdropTemplate"),w,-290,0,286,550)
  gear:EnableMouse(true)
  local gearPaper=fill(gear,10,10,266,530)
  label(gear,16,13,180,23,"My Gear","title")
  local profile=label(gear,16,37,255,19,"")
  local gearRows={}
  for i,pair in ipairs(ns.gearSlots) do
    local b=place(CreateFrame("Button",nil,gear),gear,12,61+(i-1)*27,262,26)
    b.bar=fill(b,0,0,3,25)
    b.icon=icon(b,62,1,24)
    b.slotLabel=label(b,6,0,56,26,"","heading")
    b.item=label(b,91,0,105,26,"")
    b.item:SetWordWrap(false)
    b.rank=label(b,198,0,64,26,"")
    b.rank:SetJustifyH("RIGHT")
    b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    b:SetScript("OnClick",function(self)
      if rail[self.slot] then
        if tab~="enchants" then switchTab("enchants") end
        slot=self.slot
        page=1
        search:SetText("")
        refresh()
      end
    end)
    hover(b,function(self)
      if self.link then GameTooltip:SetInventoryItem("player",pair[1]) end
      GameTooltip:AddLine(self.description,1,.83,.4,true)
    end)
    gearRows[i]=b
  end
  local coverage=place(CreateFrame("Button",nil,gear),gear,16,521,255,17)
  coverage.caption=label(coverage,0,0,255,17,"")
  hover(coverage,function(self)
    GameTooltip:AddLine("Permanent enhancements on equipped gear")
    GameTooltip:AddLine("Counts supported slots only. Empty slots, pending items and relics are excluded.",1,1,1,true)
    GameTooltip:AddLine(self.unknown.." applied effects have unknown IDs. Tiers are provisional.",1,.83,.4,true)
  end)
  local gearToggle=button(w,24,20,110,db.hideGear and "Show My Gear" or "Hide My Gear",function(self)
    db.hideGear=gear:IsShown()
    self.caption:SetText(db.hideGear and "Show My Gear" or "Hide My Gear")
    gear:SetShown(not db.hideGear)
    layout()
    restorePosition()
  end)
  gear:SetShown(not db.hideGear)
  hover(gearToggle,function() GameTooltip:AddLine("Toggle the equipped gear panel on the left.") end)
  local function updateGear(snapshot)
    local applied,total,unknown=ns.gearCoverage(snapshot)
    coverage.unknown=unknown
    coverage.caption:SetText(applied.."/"..total.." enhanced     |cffffbd70"..(total-applied).." missing|r"
      ..(unknown>0 and "    "..unknown.." unknown" or ""))
    profile:SetText(db.class.."  /  "..(names[db.spec] or db.spec))
    for i,pair in ipairs(ns.gearSlots) do
      local b=gearRows[i]
      local gear=snapshot[pair[2]]
      if pair[1]==16 then gear=gear or snapshot["Two-hand"] end
      if pair[1]==17 then gear=gear or snapshot.Shield or snapshot["Off-hand weapon"] end
      local tier,effect,name=gear.tier,gear.effect,gear.name
      local link,texture=gear.link,gear.texture
      b.slot,b.link=gear.slot,link
      if tier=="None" then
        tier=ns.trackedSlot(b.slot,gear) and "Missing" or "-"
      end
      local hex=colors[tier] or "646464"
      b.bar:SetColorTexture(tonumber(hex:sub(1,2),16)/255,tonumber(hex:sub(3,4),16)/255,tonumber(hex:sub(5,6),16)/255,1)
      b.icon:SetTexture(texture or "Interface\\PaperDoll\\UI-Backpack-EmptySlot")
      b.slotLabel:SetText(({Shoulders="Shoulder",["Main hand"]="Main",["Off-hand weapon"]="Off wpn",["Two-hand"]="2-Hand",["Off hand"]="Off"})[b.slot] or b.slot)
      local item=link and link:match("%[(.-)%]") or (texture and "Loading" or "-")
      b.item:SetText("|cff"..(colors[tier] or "bbbbbb")..item.."|r")
      b.rank:SetText(tierText(tier))
      b.description=(name or "Permanent enchant").."  "..tier..(effect and ("  #"..effect) or "")
    end
  end
  local selected,viewAnchor
  local lines,bands={},{}
  local size=6
  local full=db.fullDetails==true
  local function createDetail()
    local detail=place(CreateFrame("Frame",nil,w),w,168,0,594,131)
    local sourceLine=label(detail,9,0,575,15,"","heading")
    local effectLine=label(detail,9,15,575,15,"")
    local summary=label(detail,9,30,575,15,"")
    local breakdown=label(detail,9,114,575,16,"")
    for _,line in ipairs({sourceLine,effectLine,summary,breakdown}) do line:SetWordWrap(false) end
    local reagents={}
    for i=1,6 do
      local b=place(CreateFrame("Button",nil,detail),detail,9+((i-1)%2)*291,45+math.floor((i-1)/2)*23,287,23)
      b.icon=icon(b,0,0,22)
      b.text=label(b,27,0,170,23,"")
      b.text:SetWordWrap(false)
      b.price=label(b,198,0,86,23,"")
      b.price:SetJustifyH("RIGHT")
      b.price:SetWordWrap(false)
      hover(b,function(self) ns.materialTooltip(self.material) end)
      reagents[i]=b
    end
    local function expand(r,materials,tip,requirement,comparison,finishedPrice,finishedAge,hasOutput,ownership)
      local readiness=ns.materialReadiness(materials)
      local materialLabel=readiness and ("Bags / needed. "..readiness) or "Materials not recorded."
      local source=ns.recipeSource(r)
      if ownership=="Learned" then source=source.."  |cffffd85cLearned|r"
      elseif ownership then source=source.."  |cffaaaaaa"..ownership.."|r" end
      sourceLine:SetText(source)
      effectLine:SetText(ns.effectText(r)..(requirement and ("    "..requirement) or ""))
      summary:SetText(materialLabel.."    "..comparison)
      local priceText=materials and tip[#materials+2] or "Material cost N/A"
      if hasOutput then priceText=priceText.."    |    Finished item "..ns.money(finishedPrice) end
      if finishedPrice then priceText=priceText.." ("..ns.quoteAge(finishedAge)..")" end
      breakdown:SetText(priceText)
      for i,b in ipairs(reagents) do
        local m=materials and materials[i]
        b:SetShown(m~=nil)
        if m then
          b.material=m
          b.icon:SetTexture(m.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
          local count=(m.held or "?").."/"..m.qty
          local color=not m.held and "aaaaaa" or m.held>=m.qty and "80df88" or "ff8888"
          b.text:SetText("|cff"..color..count.."|r  "..m.name)
          b.price:SetText(m.nonmarket and "Nonmarket" or ns.money(m.price and m.price*m.qty))
        end
      end
    end
    return {frame=detail, render=expand}
  end
  local details={createDetail(),createDetail()}
  for i=1,size do
    local b=place(CreateFrame("Button",nil,w),w,168,0,594,51)
    bands[i]=fill(b,0,0,594,51)
    b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    b.rank=label(b,10,0,47,28,"")
    b.nameText=label(b,94,0,223,28,"","heading")
    b.slotText=label(b,318,0,115,28,"")
    b.cost=label(b,442,0,140,28,"")
    b.cost:SetJustifyH("RIGHT")
    b.reason=label(b,94,24,492,26,"")
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b:SetScript("OnClick",function(self,mouseButton)
      GameTooltip:Hide()
      if mouseButton=="RightButton" then
        if self.tip and self.row and ns.enhancementLink(self.row) then ns.toggleShopping(db,"enchant",self.row) end
        refresh()
        return
      end
      if full then return end
      if selected==self.key then selected=nil else selected=self.key end
      refresh()
    end)
    local function enhancementTooltip(self,link)
      local r=self.row
      if link then ns.tooltipLink(ns.enhancementLink(r)) end
      GameTooltip:AddLine(ns.displayName(r).."  /  "..r[3])
      GameTooltip:AddLine(ns.effectText(r),1,1,1,true)
      if ns.unconfirmedRaidSource(r) then
        GameTooltip:AddLine("Classic raid source only. Availability in Forever is unconfirmed.",1,.6,.25,true)
      end
      GameTooltip:AddLine(ns.recipeSource(r),1,.83,.4,true)
      GameTooltip:AddLine(self.comparison,1,.9,.66,true)
      if self.catDelta then GameTooltip:AddLine(self.catDelta,.65,.88,1,true) end
      if self.ownership then GameTooltip:AddLine(self.ownership,1,.9,.66,true) end
      if self.outputID then
        GameTooltip:AddLine("Finished item: "..ns.money(self.finishedPrice).."  /  "..ns.quoteAge(self.finishedAge),1,.9,.66,true)
      end
      if r[1]~="All" then GameTooltip:AddLine(r[6],.8,.8,.8,true) end
      if self.requirement then GameTooltip:AddLine(self.requirement,1,.9,.66,true) end
      if self.blocked then GameTooltip:AddLine(self.blocked,1,.5,.5,true) end
      GameTooltip:AddLine(r[2].."  /  "..r[7].."  /  "..r[8],.75,.75,.75,true)
      for _,t in ipairs(self.tip) do GameTooltip:AddLine(t,1,.87,.56,true) end
      if not full then GameTooltip:AddLine("Click to toggle materials") end
      GameTooltip:AddLine(ns.shoppingSelected(db,"enchant",r) and "Right-click to remove from Shopping" or "Right-click to save to Shopping")
    end
    hover(b,enhancementTooltip)
    b.icon,b.iconHit=iconButton(b,55,1,30,function() enhancementTooltip(b,true) end,
      function(_,mouseButton) b:GetScript("OnClick")(b,mouseButton) end)
    lines[i]=b
  end
  local levelInput=place(CreateFrame("EditBox","EELevelPreview",w,"InputBoxTemplate"),w,30,510,35,24)
  levelInput:SetAutoFocus(false)
  levelInput:SetNumeric(true)
  levelInput:SetMaxLetters(2)
  local function liveLevel()
    return UnitLevel and UnitLevel("player")
  end
  local function resetLevel()
    previewLevel=nil
    page=1
    foodView:resetPage()
    levelInput:ClearFocus()
    refresh()
  end
  levelInput:SetScript("OnEnterPressed",function(self)
    local level=tonumber(self:GetText())
    if level and level>=1 and level<=60 then
      previewLevel=level
      if level==liveLevel() then previewLevel=nil end
      page=1
      foodView:resetPage()
    end
    self:ClearFocus()
    refresh()
  end)
  levelInput:SetScript("OnEscapePressed",function(self)
    self:ClearFocus()
    refresh()
  end)
  local levelButton=button(w,70,509,85,"My level",resetLevel)
  hover(levelButton,function()
    GameTooltip:AddLine("Enter a level from 1 to 60 and press Enter to preview.")
    GameTooltip:AddLine("Click here to return to your character's level.",1,1,1)
  end)
  local note=label(w,178,481,570,18,"Hover or click a price for ingredients, bag counts and Auctionator age.")
  local status=label(w,178,505,223,24,"")
  local detailToggle=button(w,407,498,125,full and "Full Details" or "Compact",function(self)
    viewAnchor=selected or lines[1].key
    full=not full
    db.fullDetails=full
    self.caption:SetText(full and "Full Details" or "Compact")
    refresh()
  end)
  local prev=button(w,540,498,100,"Previous",function() page=page-(full and 2 or 1) refresh() end)
  local nextPage=button(w,649,498,104,"Next",function() page=page+(full and 2 or 1) refresh() end)
  local scroll,scrollBounds=scrollBar(w,function(position) page=position refresh() end)
  for _,control in ipairs({note,status,detailToggle,prev,nextPage}) do
    enchantOnly[#enchantOnly+1]=control
  end
  foodView=ns.createConsumableWindow(w,{
    column=column,place=place,label=label,button=button,icon=icon,iconButton=iconButton,hover=hover,move=move,scrollBar=scrollBar,
  },db,function() refresh() end)
  local shoppingView=ns.createShoppingWindow(w,{column=column,place=place,label=label,button=button,iconButton=iconButton,hover=hover},db,function() refresh() end)
  switchTab=function(target)
    if target==tab then return end
    tabQueries[tab]=search:GetText() or ""
    tab=target
    local isFood=tab=="consumables"
    local isShopping=tab=="shopping"
    local isEnchant=tab=="enchants"
    settings:Hide() enchantFilters:Hide()
    menu:Hide()
    for _,control in ipairs(enchantOnly) do control:SetShown(isEnchant) end
    foodView.frame:SetShown(isFood)
    shoppingView.frame:SetShown(isShopping)
    search:SetShown(not isShopping)
    if isShopping then search:ClearFocus() end
    levelInput:SetShown(not isShopping)
    levelButton:SetShown(not isShopping)
    changingTab=true
    search:SetText(tabQueries[tab])
    changingTab=false
    refresh()
  end
  local function render()
    local cell=portraits[db.class]
    local u,v=cell[1]/4,cell[2]/4
    portrait:SetTexCoord(u+.01,u+.24,v+.01,v+.24)
    classButton.caption:SetText(db.class)
    selector.caption:SetText((names[db.spec] or db.spec))
    local currentLevel=liveLevel()
    local level=previewLevel or currentLevel
    levelButton.caption:SetText(previewLevel and "Preview" or "My level")
    if not levelInput:HasFocus() then levelInput:SetText(level and tostring(level) or "") end
    local query=(search:GetText() or ""):lower()
    hint:SetShown(tab~="shopping" and query=="")
    local equipped=ns.gearSnapshot(db.class,db.spec)
    updateGear(equipped)
    local isFood=tab=="consumables"
    enchantsTab:SetBackdropBorderColor(tab=="enchants" and 1 or .5,.73,.34)
    foodTab:SetBackdropBorderColor(isFood and 1 or .5,.73,.34)
    shoppingTab:SetBackdropBorderColor(tab=="shopping" and 1 or .5,.73,.34)
    hint:SetText(isFood and "Search consumables..." or "Search enchantments...")
    if tab~="enchants" then
      slotTitle:SetShown(false)
      scroll:SetShown(false)
      for _,row in ipairs(lines) do row:Hide() end
      for _,detail in ipairs(details) do detail.frame:Hide() end
      if isFood then foodView:populate(query,level,db.spec,ns.weaponInfo(equipped),db.class)
      else shoppingView.render() end
      return
    end
    local bisOnly=slot=="BiS by slot"
    local catalog=slot=="All enchants" or bisOnly
    local guideLevel=bisOnly and 60 or level
    note:SetText(bisOnly and "Level 60 PvE picks. Eligibility still checks your selected level and equipped gear."
      or "Click an enhancement for materials. Hover its icon for effect and recipe details.")
    for s,b in pairs(rail) do
      b:SetBackdropBorderColor(s==slot and 1 or .48,s==slot and .81 or .4,s==slot and .24 or .31)
      b.caption:SetText(s==slot and ("[ "..s.." ]") or s)
    end
    local rows,seen,priority={},{},{}
    for _,r in ipairs(ns.rows) do
      local applies=ns.rowMatchesProfile(r,db.class,db.spec)
      if (catalog or r[3]==slot)
        and (query=="" or ns.matchesQuery(query,r[3].." "..ns.displayName(r).." "..ns.effectText(r).." "..ns.recipeSearchText(r))) then
        local key=r[3].."|"..r[5]
        local index=seen[key]
        local guideTier=ns.profileRank(r,db.class,db.spec,guideLevel)
        local rank=ns.order[guideTier] and (r[9] and 4 or r[1]==db.spec and 3 or 2) or applies and 1 or 0
        if not index or rank>priority[key] then
          priority[key]=rank
          index=index or #rows+1
          seen[key]=index
          local reason=applies and r[6] or "No tier for this specialization."
          if applies and guideTier=="-" and r[4]~="-" then reason="Outside the guide's "..r[2]:lower().." range." end
          rows[index]={r[1],r[2],r[3],guideTier,r[5],reason,r[7],r[8],r[9]}
        end
      end
    end
    for _,row in ipairs(rows) do
      if row[4]=="-" then
        local rank,evidence=ns.alternativeRank(row[3],row[5],db.class,db.spec)
        row[4]=rank
        row[1],row[2],row[9]=db.spec,"Any",db.class
        row[6]=evidence and "Level 60 PvE guide option. A is an estimated tier. Check eligibility."
          or "Provisional alternative based on role, effect and rank."
        row[7],row[8]=evidence or "Role estimate",evidence and "docs/Alternatives.md" or "docs/ClassGuides.md"
      end
    end
    local costs,tips,reagentLists,ages={},{},{},{}
    local included={}
    local tierFilters={nil,"BiS","A","B","C","D","Utility","Unranked"}
    local wantedTier=bisOnly and "BiS" or tierFilters[filters.tier or 1]
    local wantedProfession=({nil,333,165,202,164})[filters.profession or 1]
    for _,row in ipairs(rows) do
      local profession,id,skill=ns.recipeProfession(row)
      local ownership=ns.recipeOwnership(profession,id)
      local gear=equipped[row[3]]
      local _,blocked=ns.applicationRequirements(row,level,gear and gear.itemLevel,gear)
      local tier=ns.order[row[4]] and row[4] or "Unranked"
      local wantedOwnership=filters.ownership
      local matchesOwnership=not wantedOwnership or wantedOwnership==1
        or (wantedOwnership==2 and ownership=="Learned")
        or (wantedOwnership==3 and ownership=="Unlearned")
        or (wantedOwnership==4 and id and (not ownership or ownership=="Recipe knowledge unknown"))
      if (not wantedTier or wantedTier==tier) and (not wantedProfession or wantedProfession==profession)
        and (not filters.skill or (skill and skill<=filters.skill)) and matchesOwnership
        and (filters.eligible~=2 or not blocked) then
        local cost,tip,materials,age=ns.quote(row)
        if not filters.gold or (cost and cost<=filters.gold*10000) then
          included[#included+1]=row
          costs[row],tips[row],reagentLists[row],ages[row]=cost,tip,materials,age
        end
      end
    end
    rows=included
    if not catalog and sortKey=="slot" then sortKey,descending="tier",false end
    for key,control in pairs(headers) do control:mark(key==sortKey,descending) end
    local function sortValue(row)
      if sortKey=="cost" then return costs[row] end
      if sortKey=="name" then return ns.displayName(row) end
      if sortKey=="slot" then return row[3] end
      return ns.order[row[4]] or 7
    end
    table.sort(rows,function(a,b)
      local x,y=sortValue(a),sortValue(b)
      if x~=y then
        if x==nil then return false end
        if y==nil then return true end
        if descending then return x>y end
        return x<y
      end
      if a[5]==b[5] then return a[3]<b[3] end
      return a[5]<b[5]
    end)
    local pageSize=full and 2 or size
    if viewAnchor then
      for i,row in ipairs(rows) do
        if row[3].."|"..row[5]==viewAnchor then
          page=full and i or math.ceil(i/pageSize)
          break
        end
      end
      viewAnchor=nil
    end
    local lastPosition=math.max(1,full and (#rows-pageSize+1) or math.ceil(#rows/pageSize))
    page=math.max(1,math.min(page,lastPosition))
    local first=full and page or ((page-1)*pageSize+1)
    scrollBounds(page,lastPosition,full)
    slotTitle:SetShown(catalog)
    local open=false
    for i,b in ipairs(lines) do
      local r=i<=pageSize and rows[first+i-1] or nil
      b.row=r
      b.key=r and r[3].."|"..r[5]
      if r and b.key==selected then open=true end
    end
    if not open then selected=nil end
    for _,detail in ipairs(details) do detail.frame:Hide() end
    local detailIndex=0
    local y=146
    local height=(full or open) and 33 or 53
    for i,b in ipairs(lines) do
      local r=b.row
      b:SetShown(r~=nil)
      if r then
        move(b,w,168,y)
        b:SetSize(594,height-1)
        bands[i]:SetSize(594,height-1)
        b.tip=tips[r]
        local gear=equipped[r[3]]
        b.requirement,b.blocked=ns.applicationRequirements(r,level,gear and gear.itemLevel,gear)
        b.comparison,b.isEquipped=ns.compareGear(r,gear)
        b.catDelta=db.class=="Druid" and db.spec=="Cat" and ns.catDelta(r,gear,level)
        b.ownership=ns.recipeOwnership(ns.recipeProfession(r))
        b.finishedPrice,b.finishedAge,b.outputID=ns.outputQuote(r)
        local uncertain=ns.unconfirmedRaidSource(r) and b.ownership~="Learned"
        b.rank:SetText(tierText(r[4])..(uncertain and " |cffffac54?|r" or "")..(b.blocked and " |cffff8888!|r" or ""))
        b.icon:SetTexture(ns.icon(r))
        b.nameText:SetText(ns.displayName(r))
        b.slotText:SetShown(catalog)
        b.slotText:SetText(catalog and r[3] or "")
        b.cost:SetText((full and "" or selected==b.key and "-   " or "+   ")..ns.money(costs[r]))
        b.reason:SetShown(not open and not full)
        local description=(b.isEquipped and "|cff80df88Equipped|r  " or "")..ns.effectText(r)
        if uncertain then description=description.."   |cffffac54Source unconfirmed|r" end
        if b.blocked then description=description.."  |cffff8888"..b.blocked.."|r" end
        b.reason:SetText(open and "" or description)
        y=y+height
        if full or selected==b.key then
          detailIndex=detailIndex+1
          local detail=details[detailIndex]
          move(detail.frame,w,168,y)
          detail.frame:SetShown(true)
          detail.render(r,reagentLists[r],tips[r],b.blocked or b.requirement,b.comparison,
            b.finishedPrice,b.finishedAge,b.outputID,b.ownership)
          y=y+131
        end
      end
    end
    if not ns.marketAvailable() then
      note:SetText("Auctionator unavailable. Recipe and gear details are still available.")
    elseif selected then
      for _,row in ipairs(lines) do
        if row.key==selected then note:SetText("Oldest known material quote: "..ns.quoteAge(ages[row.row])) end
      end
    end
    local active={}
    for _,item in ipairs(filterButtons) do
      local index=filters[item.field] or 1
      local fixed=bisOnly and item.field=="tier"
      item.control:SetEnabled(not fixed)
      item.control.caption:SetText(fixed and "Tier: BiS (fixed)" or item.values[index])
      if not fixed and index>1 then
        active[#active+1]=item.field=="eligible" and "Eligible" or item.values[index]:gsub("^Profession: ",""):gsub("^Recipes: ","")
      end
    end
    if filters.gold then active[#active+1]="Max "..filters.gold.."g" end
    if filters.skill then active[#active+1]="Skill <= "..filters.skill end
    filterToggle.caption:SetText(#active>0 and "Filters ("..#active..")" or "Filters")
    if #active>0 then note:SetText("|cffffd85cFilters|r   "..table.concat(active,"  /  ")) end
    local position=full and (first.."-"..math.min(first+pageSize-1,#rows).." of "..#rows)
      or (#rows.." entries   "..page.." / "..lastPosition)
    status:SetText(#rows==0 and "No matching entries." or position)
    prev:SetEnabled(page>1)
    nextPage:SetEnabled(page<lastPosition)
  end
  refresh=function()
    ns.beginMarketRead()
    local ok,message=pcall(render)
    ns.endMarketRead()
    if not ok then error(message,0) end
  end
  local flat={bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1}
  local stone={bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",edgeSize=32,tile=true,tileSize=32,
    insets={left=8,right=8,top=8,bottom=8}}
  local brass={bgFile=flat.bgFile,edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=12,
    insets={left=3,right=3,top=3,bottom=3}}
  skin=function()
    local modern=db.theme=="Modern"
    themes.Classic.caption:SetText(modern and "Classic" or "Classic (selected)")
    themes.Modern.caption:SetText(modern and "Modern (selected)" or "Modern")
    if modern then
      gearPaper:SetColorTexture(.055,.07,.10,1)
      paper:SetColorTexture(.055,.07,.10,1)
      header:SetColorTexture(.08,.11,.16,1)
      rule:SetColorTexture(.28,.37,.47,1)
    else
      gearPaper:SetColorTexture(.065,.05,.035,1)
      paper:SetColorTexture(.18,.14,.09,1)
      header:SetColorTexture(.065,.05,.035,1)
      rule:SetColorTexture(.52,.39,.16,1)
    end
    for i,t in ipairs(bands) do
      local shade=i%2*.025
      if modern then t:SetColorTexture(.09,.12,.17,1)
      else t:SetColorTexture(.105+shade,.083+shade,.055+shade,1) end
    end
    for _,panel in ipairs({w,gear,menu,settings,enchantFilters}) do
      panel:SetBackdrop(modern and flat or ((panel==w or panel==gear) and stone or brass))
      if modern then
        panel:SetBackdropColor(.055,.07,.10,1)
        panel:SetBackdropBorderColor(.30,.38,.46)
      else
        panel:SetBackdropColor(.13,.09,.06,1)
        panel:SetBackdropBorderColor(1,.93,.79)
      end
    end
    for _,b in ipairs(buttons) do
      b:SetBackdrop(modern and flat or brass)
      if modern then
        b:SetBackdropColor(.10,.14,.19,1)
        b:SetBackdropBorderColor(.28,.37,.47)
      else
        b:SetBackdropColor(.14,.125,.105,1)
        b:SetBackdropBorderColor(.95,.73,.42)
      end
    end
    for f,style in pairs(labels) do
      f:SetFontObject(style=="title" and GameFontNormalLarge or GameFontNormal)
      if style=="body" then f:SetTextColor(.88,.88,.86)
      elseif modern then f:SetTextColor(.66,.88,1)
      else f:SetTextColor(1,.82,.34) end
    end
  end
  search:SetScript("OnTextChanged",function()
    if changingTab then return end
    if tab=="consumables" then foodView:resetPage() else page=1 end
    refresh()
  end)
  w:EnableMouseWheel(true)
  w:SetScript("OnMouseWheel",function(_,delta)
    if tab=="consumables" then foodView:changePage(-delta)
    elseif tab=="enchants" then page=page-delta refresh() end
  end)
  w:SetScript("OnShow",refresh)
  w:RegisterEvent("PLAYER_LEVEL_UP")
  w:RegisterEvent("GET_ITEM_INFO_RECEIVED")
  w:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
  w:RegisterEvent("PLAYER_ENTERING_WORLD")
  w:RegisterEvent("BAG_UPDATE_DELAYED")
  pcall(w.RegisterEvent,w,"DISPLAY_SIZE_CHANGED")
  pcall(w.RegisterEvent,w,"UI_SCALE_CHANGED")
  local refreshPending=false
  w:SetScript("OnEvent",function(_,event)
    if event=="DISPLAY_SIZE_CHANGED" or event=="UI_SCALE_CHANGED" then
      if not dragging then layout() restorePosition() end
      return
    end
    if not w:IsShown() then return end
    if event=="GET_ITEM_INFO_RECEIVED" and C_Timer and C_Timer.After then
      if refreshPending then return end
      refreshPending=true
      C_Timer.After(.1,function()
        refreshPending=false
        if w:IsShown() then refresh() end
      end)
    else
      refresh()
    end
  end)
  skin()
  refresh()
  w:Hide()
  return w
end
function ns.refreshOpenWindow()
  if window and window:IsShown() then window:GetScript("OnShow")(window) end
end

function ns.Toggle()
  if not window then window=build() end
  window:SetShown(not window:IsShown())
end
