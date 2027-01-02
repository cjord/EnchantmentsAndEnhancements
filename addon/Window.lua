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
  db.detailRows=math.floor(math.max(2,math.min(4,tonumber(db.detailRows) or 2)))
  local function extraHeight() return (db.detailRows-2)*164 end
  w:SetSize(790,550+extraHeight())
  db.panelWidth=math.max(300,math.min(400,tonumber(db.panelWidth) or 330))
  db.uiPercent=math.max(75,math.min(125,tonumber(db.uiPercent) or 100))
  local resizeGear
  db.browserWidth=math.max(790,math.min(990,tonumber(db.browserWidth) or 790))
  local responsive={}
  local function respond(action)
    responsive[#responsive+1]=action
    action(db.browserWidth-790)
  end
  local function shift(widget,parent,x,y)
    respond(function(extra)
      widget:ClearAllPoints()
      widget:SetPoint("TOPLEFT",parent,"TOPLEFT",x+extra,-y)
    end)
  end
  local function stretch(widget,width,height)
    respond(function(extra) widget:SetSize(width+extra,height) end)
  end
  local anchors={TOPLEFT=true,TOP=true,TOPRIGHT=true,LEFT=true,CENTER=true,RIGHT=true,
    BOTTOMLEFT=true,BOTTOM=true,BOTTOMRIGHT=true}
  local function validPosition(position)
    return type(position)=="table" and anchors[position.point] and anchors[position.relativePoint]
      and type(position.x)=="number" and math.abs(position.x)<50000
      and type(position.y)=="number" and math.abs(position.y)<50000
  end
  local function layout()
    w:SetSize(db.browserWidth,550+extraHeight())
    for _,apply in ipairs(responsive) do apply(db.browserWidth-790) end
    local screenWidth=UIParent.GetWidth and UIParent:GetWidth()
    local screenHeight=UIParent.GetHeight and UIParent:GetHeight()
    if screenWidth and screenHeight and screenWidth>0 and screenHeight>0 then
      w:SetScale(math.min(db.uiPercent/100,screenWidth/(db.browserWidth+20+(db.hideGear and 0 or db.panelWidth+4)),screenHeight/(570+extraHeight())))
    end
    if w.SetClampRectInsets then w:SetClampRectInsets(db.hideGear and 0 or -db.panelWidth-4,0,0,0) end
  end
  local function restorePosition()
    local saved=db.windowPosition
    w:ClearAllPoints()
    if validPosition(saved) then w:SetPoint(saved.point,UIParent,saved.relativePoint,saved.x,saved.y)
    else w:SetPoint("CENTER",UIParent,"CENTER",db.hideGear and 0 or (db.panelWidth+4)/2,0) end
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
  -- Keep the browser and all its row buttons below journal dialogs.
  -- Raising within HIGH never puts individual children above a DIALOG frame.
  w:SetFrameStrata("HIGH")
  if w.SetToplevel then w:SetToplevel(true) end
  local function raiseBrowser()
    if w.Raise then w:Raise() end
  end
  w:SetScript("OnMouseDown",raiseBrowser)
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
  local function leave() GameTooltip:Hide() end
  local function hover(b,fn)
    b:SetScript("OnEnter",function(self)
      GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
      fn(self)
      GameTooltip:Show()
    end)
    b:SetScript("OnLeave",leave)
  end
  local help={
    ["Enchantments"]="Browse permanent enhancements by slot and specialization.",
    ["Consumables"]="Compare food, potions, weapon buffs and other consumables.",
    ["Shopping"]="Adjust quantities and search for missing items and ingredients.",
    ["Options"]="Adjust appearance, scale, panel widths and rows per page.",
    ["Filters"]="Narrow the list or reset the current filters.",
    ["Reset filters"]="Restore this tab's filter defaults.",
    ["Missing only"]="Show only worn items missing an enhancement. Click again to show all gear.",
    ["Compact"]="Switch between compact rows and expanded recipe details.",
    ["Full Details"]="Switch between compact rows and expanded recipe details.",
    ["Guide buffs: All"]="Show only consumables recommended by the selected specialization guide.",
    ["Copy missing"]="Copy a readable list of missing materials.",
    ["Classic"]="Use the warm journal theme.",
    ["Modern"]="Use the cool dark theme.",
  }
  local function hintButton(control,message)
    hover(control,function(self)
      GameTooltip:AddLine(self.caption:GetText(),1,.85,.45)
      GameTooltip:AddLine(message,1,1,1,true)
    end)
  end
  local function softHover(b)
    local texture=b:CreateTexture(nil,"HIGHLIGHT")
    texture:SetAllPoints(b)
    texture:SetColorTexture(.95,.66,.22,.14)
  end
  local function button(parent,x,y,width,value,action)
    local b=place(CreateFrame("Button",nil,parent,"BackdropTemplate"),parent,x,y,width,26)
    b.caption=label(b,5,0,width-10,26,value,"button")
    b.caption:SetJustifyH("CENTER")
    softHover(b)
    b:SetScript("OnClick",action)
    if help[value] then hintButton(b,help[value]) end
    buttons[#buttons+1]=b
    return b
  end
  local function fill(parent,x,y,width,height)
    return place(parent:CreateTexture(nil,"BACKGROUND",nil,2),parent,x,y,width,height)
  end
  local function navigation(parent,x,y,width,height,text,texture,action)
    local b=place(CreateFrame("Button",nil,parent),parent,x,y,width,height)
    local inset=texture and 27 or 9
    b.bg=fill(b,0,0,width,height)
    b.edge=fill(b,0,0,3,height)
    if texture then
      local t=place(b:CreateTexture(nil,"ARTWORK"),b,6,(height-16)/2,16,16)
      t:SetTexture("Interface\\Icons\\"..texture)
    end
    b.caption=label(b,inset,0,width-inset-1,height,text)
    softHover(b)
    b:SetScript("OnClick",action)
    function b:select(active)
      self.edge:SetColorTexture(1,.75,.25,active and 1 or 0)
      self.bg:SetColorTexture(.95,.66,.17,active and .23 or 0)
      if active then self.caption:SetTextColor(1,.86,.44) else self.caption:SetTextColor(.85,.83,.77) end
    end
    return b
  end
  local function tabButton(x,width,title,onClick)
    local b=button(w,x,18,width,title,onClick)
    b.line=fill(b,4,25,width-8,2)
    function b:select(active)
      self:SetSize(width,active and 35 or 28)
      self:ClearAllPoints()
      self:SetPoint("TOPLEFT",w,"TOPLEFT",x+db.browserWidth-790,active and -18 or -21)
      self.caption:SetSize(width-10,active and 35 or 28)
      self.line:ClearAllPoints()
      self.line:SetPoint("BOTTOMLEFT",self,"BOTTOMLEFT",4,2)
      self.line:SetColorTexture(1,.79,.28,active and 1 or 0)
      self:SetBackdropBorderColor(active and 1 or .42,active and .79 or .36,active and .28 or .26)
      if db.theme=="Modern" then self:SetBackdropColor(.1,.16,active and .28 or .18,1)
      else self:SetBackdropColor(active and .25 or .12,active and .18 or .09,.06,1) end
    end
    return b
  end
  local paper=fill(w,10,10,770,530)
  local header=fill(w,12,12,766,43)
  local rule=fill(w,20,55,750,1)
  respond(function(extra) paper:SetSize(770+extra,530+extraHeight()) end)
  stretch(header,766,43)
  stretch(rule,750,1)
  local tab="enchants"
  local tabQueries={enchants="",consumables="",shopping=""}
  local changingTab=false
  local foodView,switchTab
  local enchantsTab=tabButton(322,104,"Enchantments",function() switchTab("enchants") end)
  local foodTab=tabButton(431,103,"Consumables",function() switchTab("consumables") end)
  local shoppingTab=tabButton(539,90,"Shopping",function() switchTab("shopping") end)
  local refresh,skin
  local search=place(CreateFrame("EditBox",nil,w,"InputBoxTemplate"),w,166,20,122,24)
  local glass=place(w:CreateTexture(nil,"ARTWORK"),w,143,25,15,15)
  glass:SetTexture("Interface\\Common\\UI-Searchbox-Icon")
  local clear=place(CreateFrame("Button",nil,w,"UIPanelCloseButton"),w,290,21,23,23)
  clear:SetScript("OnClick",function() search:SetText("") search:ClearFocus() refresh() end)
  stretch(search,122,24)
  shift(clear,w,290,21)
  shift(enchantsTab,w,322,18)
  shift(foodTab,w,431,18)
  shift(shoppingTab,w,539,18)
  search:SetAutoFocus(false)
  local hint=label(w,168,20,118,24,"Search...")
  search:SetScript("OnEscapePressed",function(self) self:SetText("") self:ClearFocus() end)
  search:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
  local close=CreateFrame("Button",nil,w,"UIPanelCloseButton")
  close:SetPoint("TOPRIGHT",-7,-7)
  local previewLevel
  local slot,page="Gloves",1
  local menu=place(CreateFrame("Frame",nil,w,"BackdropTemplate"),w,24,99,176,275)
  local settings=place(CreateFrame("Frame",nil,w,"BackdropTemplate"),w,490,49,250,305)
  local enchantFilters=place(CreateFrame("Frame",nil,w,"BackdropTemplate"),w,326,98,250,275)
  for _,panel in ipairs({menu,settings,enchantFilters}) do
    panel:SetFrameLevel(w:GetFrameLevel()+30)
    panel:EnableMouse(true)
    panel:Hide()
  end
  w:SetScript("OnHide",function() finishDrag() menu:Hide() settings:Hide() enchantFilters:Hide() if foodView then foodView.statMenu:Hide() foodView.filters:Hide() end end)
  local options=button(w,634,20,100,"Options",function() menu:Hide() foodView.statMenu:Hide() foodView.filters:Hide() enchantFilters:Hide() settings:SetShown(not settings:IsShown()) end)
  shift(options,w,634,20)
  shift(settings,w,490,49)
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
  local function stepper(field,title,y,step,low,high)
    local value=label(settings,50,y,150,26,"","heading")
    value:SetJustifyH("CENTER")
    local function update(delta)
      db[field]=math.min(high,math.max(low,db[field]+delta))
      if field=="detailRows" then
        value:SetText("Height  "..db[field].." / "..(db[field]*3).." rows")
      else
        value:SetText(title..db[field]..(field=="uiPercent" and "%" or ""))
      end
      if resizeGear then resizeGear() layout() restorePosition() refresh() end
    end
    hintButton(button(settings,14,y,32,"-",function() update(-step) end),"Decrease "..title:lower())
    hintButton(button(settings,204,y,32,"+",function() update(step) end),"Increase "..title:lower())
    update(0)
  end
  stepper("uiPercent","Scale ",103,5,75,125)
  stepper("panelWidth","Gear width ",135,10,300,400)
  stepper("browserWidth","Width ",167,20,790,990)
  stepper("detailRows","Detail rows  ",199,1,2,4)
  local function auditLabel() return db.autoAudit and "Auto audit: On" or "Auto audit: Off" end
  local auditToggle=button(settings,12,232,226,auditLabel(),function(self)
    db.autoAudit=not db.autoAudit
    self.caption:SetText(auditLabel())
    if db.autoAudit then ns.auditRecipes(C_TradeSkillUI) end
  end)
  button(settings,12,263,110,"Changes",function() settings:Hide() ns.showUpdates(true) end)
  button(settings,128,263,110,"Data",function() settings:Hide() ns.showCatalogImport() end)
  hintButton(auditToggle,"Compare personal profession recipes after opening a trade window. Differences stay in your character's saved data.")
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
    hintButton(control,"Click to cycle through "..field.." filters.")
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
  local cheapest=place(CreateFrame("Button",nil,enchantFilters),enchantFilters,12,201,226,28)
  cheapest.caption=label(cheapest,30,0,193,28,"Cheapest per tier","heading")
  place(cheapest:CreateTexture(nil,"ARTWORK"),cheapest,0,0,28,28):SetTexture("Interface\\Buttons\\UI-CheckBox-Up")
  local tick=place(cheapest:CreateTexture(nil,"OVERLAY"),cheapest,0,0,28,28)
  tick:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
  cheapest:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
  cheapest:SetScript("OnClick",function()
    filters.cheapest=not filters.cheapest
    page=1
    refresh()
  end)
  hintButton(cheapest,"Lowest complete material quote plus fees per slot and tier. Skips known blockers and missing nonmarket inputs. Spec scores break price ties.")
  button(enchantFilters,12,237,226,"Reset filters",function()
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
    foodView.statMenu:Hide() foodView.filters:Hide()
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
  hintButton(classButton,"Preview another class without changing your equipped gear.")
  hintButton(selector,"Change the guide and stat weights for the selected class.")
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
  local slotIcons={"INV_Misc_Star_01","Trade_Engraving","INV_Helmet_03","INV_Jewelry_Necklace_01",
    "INV_Shoulder_05","INV_Misc_Cape_01","INV_Chest_Chain","INV_Bracer_03","INV_Gauntlets_04",
    "INV_Pants_04","INV_Boots_03","INV_Sword_04","INV_Weapon_ShortBlade_05","INV_Misc_Book_09",
    "INV_Shield_04","INV_Axe_09","INV_Weapon_Bow_07"}
  local railBackground=fill(w,21,108,137,396)
  railBackground:SetColorTexture(0,0,0,.18)
  for i,s in ipairs({"BiS by slot","All enchants",unpack(slots)}) do
    rail[s]=navigation(w,22,110+(i-1)*23,136,23,s,slotIcons[i],function()
      slot=s
      page=1
      menu:Hide()
      settings:Hide() enchantFilters:Hide()
      refresh()
    end)
    hintButton(rail[s],s=="BiS by slot" and "Level 60 guide picks for this specialization."
      or s=="All enchants" and "Browse all gear slots. Click a heading to sort."
      or "Show enhancements for this slot.")
    enchantOnly[#enchantOnly+1]=rail[s]
  end
  local function column(parent,x,width,title,action,y)
    local b=place(CreateFrame("Button",nil,parent),parent,x,y or 115,width,26)
    if x>=410 then shift(b,parent,x,y or 115) end
    b.caption=label(b,0,0,width,26,title,"heading")
    softHover(b)
    b:SetScript("OnClick",action)
    hintButton(b,"Sort by this column. Click again to reverse the order.")
    local arrow=place(b:CreateTexture(nil,"ARTWORK"),b,width-15,6,14,14)
    b.arrow=arrow
    if title=="Material cost" or title=="Cost per use" then
      arrow:ClearAllPoints()
      arrow:SetPoint("LEFT",b,"LEFT",0,0)
    end
    function b:mark(active,descending)
      self.sorted=active and (descending and "down" or "up") or nil
      arrow:SetShown(active)
      arrow:SetTexture(descending and "Interface\\Buttons\\Arrow-Down-Up" or "Interface\\Buttons\\Arrow-Up-Up")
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
  local slotTitle=headerButton("slot",486,94,"Slot")
  headerButton("cost",580,134,"Material cost").caption:SetJustifyH("RIGHT")
  local filterToggle=button(w,426,69,150,"Filters",function()
    menu:Hide()
    settings:Hide()
    enchantFilters:SetShown(not enchantFilters:IsShown())
  end)
  enchantOnly[#enchantOnly+1]=filterToggle
  local priceRefresh=button(w,590,69,163,ns.priceLabel(),ns.scanAuctions)
  local priceSource=place(CreateFrame("Frame",nil,w),w,590,69,163,26)
  shift(priceSource,w,590,69)
  priceSource:EnableMouse(true)
  local status=label(priceSource,0,0,163,26,"")
  status:SetJustifyH("CENTER")
  function ns.updateScanLabel()
    priceRefresh:SetShown(not ns.usesAuctionator())
    priceSource:SetShown(ns.usesAuctionator())
    if ns.usesAuctionator() then status:SetText(ns.priceLabel())
    else priceRefresh.caption:SetText(ns.priceLabel()) end
  end
  local function priceTip() GameTooltip:AddLine(ns.priceHint(),1,1,1,true) end
  hover(priceRefresh,priceTip)
  hover(priceSource,priceTip)
  shift(priceRefresh,w,590,69)
  shift(filterToggle,w,426,69)
  shift(enchantFilters,w,326,98)
  local function move(f,parent,x,y)
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y)
  end
  local function panel(widget,width,height)
    respond(function(extra) widget:SetSize(width+extra,height+extraHeight()) end)
  end
  local function bottom(widget,parent,x,y,right)
    respond(function(extra) move(widget,parent,x+(right and extra or 0),y+extraHeight()) end)
  end
  local function scrollBar(parent,onScroll,x,y,h)
    local slider=place(CreateFrame("Slider",nil,parent,"BackdropTemplate"),parent,x or 767,y or 146,13,h or 326)
    if not x or x>400 then shift(slider,parent,x or 767,y or 146) end
    respond(function() slider:SetSize(13,(h or 326)+extraHeight()) end)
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
  local missingOnly=false
  local missingButton=button(gear,180,16,118,"Missing only",function(self)
    missingOnly=not missingOnly
    self.caption:SetText(missingOnly and "Show all gear" or "Missing only")
    refresh()
  end)
  local complete=label(gear,16,98,260,28,"No missing enhancements","heading")
  local segments={}
  for i=1,#ns.gearSlots do segments[i]=fill(gear,16,58,1,5) end
  local gearRows={}
  for i,pair in ipairs(ns.gearSlots) do
    local b=place(CreateFrame("Button",nil,gear),gear,12,61+(i-1)*27,262,26)
    b.bar=fill(b,0,0,3,25)
    b.icon=icon(b,61,1,22)
    b.slotLabel=label(b,6,0,54,24,"","heading")
    b.item=label(b,91,0,105,26,"")
    b.item:SetWordWrap(false)
    b.rank=label(b,198,0,64,26,"")
    b.rank:SetJustifyH("RIGHT")
    softHover(b)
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
      if self.link then GameTooltip:SetInventoryItem("player",self.gear.id) end
      GameTooltip:AddLine(self.description,1,.83,.4,true)
      local option,tier,price=ns.gearAdvice(self.gear,db.class,db.spec,UnitLevel and UnitLevel("player"))
      if option then
        GameTooltip:AddLine("Consider  "..ns.displayName(option).."  ("..tier..")",.55,1,.66,true)
        GameTooltip:AddLine(ns.effectText(option).."    Materials  "..ns.money(price),1,.9,.7,true)
        GameTooltip:AddLine("Click to browse this slot.",.8,.8,.8)
      end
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
  resizeGear=function()
    local width=db.panelWidth
    move(gear,w,-width-4,0)
    gear:SetSize(width,550)
    gearPaper:SetSize(width-20,530)
    move(missingButton,gear,width-134,15)
    coverage:SetSize(width-32,19)
    coverage.caption:SetSize(width-32,19)
    for _,b in ipairs(gearRows) do
      b:SetSize(width-24,24)
      move(b.item,b,88,0)
      b.item:SetSize(width-176,24)
      move(b.rank,b,width-86,0)
      b.rank:SetSize(62,24)
    end
  end
  resizeGear()
  local gearToggle=button(w,24,20,110,db.hideGear and "Show My Gear" or "Hide My Gear",function(self)
    db.hideGear=gear:IsShown()
    self.caption:SetText(db.hideGear and "Show My Gear" or "Hide My Gear")
    gear:SetShown(not db.hideGear)
    layout()
    restorePosition()
  end)
  gear:SetShown(not db.hideGear)
  hover(gearToggle,function() GameTooltip:AddLine("Toggle the equipped gear panel on the left.") end)
  local gearPanel=gear
  local function updateGear(snapshot)
    local applied,total,unknown=ns.gearCoverage(snapshot)
    local span=(db.panelWidth-32)/math.max(1,total)
    for i,t in ipairs(segments) do
      t:SetShown(i<=total)
      move(t,gear,16+(i-1)*span,58)
      t:SetSize(math.max(1,span-2),5)
      if i<=applied-unknown then t:SetColorTexture(.3,.79,.53,1)
      elseif i<=applied then t:SetColorTexture(.95,.62,.19,1)
      else t:SetColorTexture(.32,.27,.22,1) end
    end
    local visible=0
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
      b.slot,b.link,b.gear=gear.slot,link,gear
      local show=not missingOnly or (tier=="None" and link and ns.trackedSlot(b.slot,gear))
      b:SetShown(not not show)
      if show then
        move(b,gearPanel,12,69+visible*26)
        visible=visible+1
      end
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
    complete:SetShown(missingOnly and visible==0)
  end
  local viewAnchor
  local lines,bands={},{}
  local feedback=label(w,415,500,205,24,"")
  bottom(feedback,w,415,500,true)
  local function shoppingBox(row,kind)
    local box=place(CreateFrame("Button",nil,row),row,557,1,28,28)
    shift(box,row,557,1)
    icon(box,0,0,28):SetTexture("Interface\\Buttons\\UI-CheckBox-Up")
    local mark=icon(box,0,0,28)
    mark:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    box:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight")
    box:RegisterForClicks("LeftButtonUp","RightButtonUp")
    function box:bind(entry,mode)
      self.entry,self.mode=entry,mode
      self:SetShown(entry~=nil)
      mark:SetShown(entry and ns.shoppingSelected(db,kind,entry) or false)
    end
    box:SetScript("OnClick",function(self)
      if not self.entry then return end
      local added=ns.toggleShopping(db,kind,self.entry,self.mode)
      GameTooltip:Hide()
      refresh()
      feedback:SetText(added and "|cff80df88Added to Shopping|r" or "Removed from Shopping")
    end)
    hover(box,function(self)
      GameTooltip:AddLine(mark:IsShown() and "Remove from Shopping" or "Add to Shopping")
      if kind=="buff" and self.entry and not mark:IsShown() then
        local _,method=ns.shoppingMethod(self.entry,self.mode)
        GameTooltip:AddLine(method=="Buy" and "Keep one finished item in bags." or method=="Craft" and "Craft enough to keep one in bags." or "Add one craft or turn-in.")
      end
    end)
    return box
  end
  local listTitle=label(w,722,115,38,26,"List","heading")
  shift(listTitle,w,722,115)
  enchantOnly[#enchantOnly+1]=listTitle
  local size=12
  local full=db.fullDetails==true
  local function createDetail()
    local detail=place(CreateFrame("Frame",nil,w),w,168,179,594,131)
    stretch(detail,594,131)
    local sheet=fill(detail,0,0,594,131)
    stretch(sheet,594,131)
    sheet:SetColorTexture(0,0,0,.15)
    local effect=label(detail,10,0,575,18,"","heading")
    local source=label(detail,10,18,575,30,"")
    local footer=label(detail,10,112,575,18,"")
    stretch(effect,575,18)
    stretch(source,575,30)
    stretch(footer,575,18)
    effect:SetWordWrap(false)
    footer:SetWordWrap(false)
    local reagents={}
    for i=1,6 do
      local b=place(CreateFrame("Button",nil,detail),detail,0,0,286,21)
      softHover(b)
      b.icon=icon(b,0,0,20)
      b.count=label(b,24,0,60,21,"")
      b.text=label(b,84,0,200,21,"")
      b.text:SetWordWrap(false)
      b.price=label(b,0,0,110,21,"")
      b.price:SetJustifyH("RIGHT")
      b.unit=label(b,0,0,140,21,"")
      b.unit:SetJustifyH("RIGHT")
      hover(b,function(self) ns.materialTooltip(self.material) end)
      reagents[i]=b
    end
    local function expand(r,materials,requirement,finishedPrice,finishedAge,hasOutput,ownership,fee)
      effect:SetText(ns.effectText(r)..(requirement and ("   /   "..requirement) or ""))
      source:SetText(ns.recipeSource(r))
      local grid=materials and #materials>3
      local width=(db.browserWidth-214)/(grid and 2 or 1)
      local short,totalKnown,bound=0,true,false
      for i,b in ipairs(reagents) do
        local m=materials and materials[i]
        b:SetShown(m~=nil)
        if m then
          b.material=m
          b.icon:SetTexture(m.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
          b.text:SetText(m.name)
          local need=m.held and math.max(0,m.qty-m.held)
          move(b,detail,9+math.floor((i-1)/3)*width,48+(i-1)%3*21)
          b:SetSize(width,21)
          b.text:SetSize(width-(grid and 88 or 340),21)
          local color=not need and "aaaaaa" or need==0 and "80df88" or "ff9999"
          b.count:SetText("|cff"..color..(m.held or "?").."/"..m.qty.."|r")
          b.unit:SetShown(not grid)
          b.price:SetShown(not grid)
          move(b.unit,b,width-252,0)
          move(b.price,b,width-110,0)
          b.unit:SetText(m.nonmarket and "Gather" or ns.coins(m.price).." each")
          b.price:SetText(m.nonmarket and "-" or ns.coins(m.price and m.price*m.qty))
          if m.nonmarket then bound=true
          elseif not need or (need>0 and not m.price) then totalKnown=false
          elseif need>0 then short=short+need*m.price end
        end
      end
      local cost=materials and ns.coins(totalKnown and short or nil) or "N/A"
      local text=(bound and "Missing market items  " or "Missing materials  ")..cost
      if fee then text=text.."     Turn-in fee  "..ns.coins(fee) end
      if hasOutput and finishedPrice then text=text.."     Finished  "..ns.coins(finishedPrice).." ("..ns.quoteAge(finishedAge)..")" end
      footer:SetText(text..(ownership and ("     "..ownership) or ""))
    end
    return {frame=detail,render=expand}
  end
  local details={createDetail(),createDetail(),createDetail(),createDetail()}
  for i=1,size do
    local b=place(CreateFrame("Button",nil,w),w,168,0,594,51)
    bands[i]=fill(b,0,0,594,51)
    softHover(b)
    b.equippedBand=place(b:CreateTexture(nil,"BACKGROUND",nil,3),b,0,0,594,32)
    b.equippedBand:SetColorTexture(.14,.68,.35,.24)
    b.check=place(b:CreateTexture(nil,"OVERLAY"),b,32,7,19,19)
    b.check:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
    b.rank=label(b,8,0,47,28,"")
    b.nameText=label(b,94,0,223,28,"","heading")
    b.slotText=label(b,318,0,94,28,"")
    b.cost=label(b,412,0,134,28,"")
    shift(b.cost,b,412,0)
    b.list=shoppingBox(b,"enchant")
    shift(b.slotText,b,318,0)
    b.cost:SetJustifyH("RIGHT")
    b.reason=label(b,94,24,492,26,"")
    stretch(b.reason,492,26)
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b:SetScript("OnClick",function(self,mouseButton)
      GameTooltip:Hide()
      if mouseButton=="RightButton" then
        self.list:GetScript("OnClick")(self.list)
        return
      end
      viewAnchor=self.key
      full=not full
      refresh()
    end)
    local function enhancementTooltip(self,link)
      local r=self.row
      if link then ns.tooltipLink(ns.enhancementLink(r)) end
      GameTooltip:AddLine(ns.displayName(r).."  /  "..r[3])
      GameTooltip:AddLine(ns.effectText(r),1,1,1,true)
      if r.score then GameTooltip:AddLine(("%.2f stat points  /  %s"):format(r.score,r.weightSource),.6,.9,1,true) end
      GameTooltip:AddLine(ns.recipeSource(r),1,.83,.4,true)
      if self.ownership then GameTooltip:AddLine(self.ownership,1,.9,.66,true) end
      if self.outputID then
        GameTooltip:AddLine("Finished item: "..ns.money(self.finishedPrice).."  /  "..ns.quoteAge(self.finishedAge),1,.9,.66,true)
      end
      if r[1]~="All" then GameTooltip:AddLine(r[6],.8,.8,.8,true) end
      if self.requirement then GameTooltip:AddLine(self.requirement,1,.9,.66,true) end
      if self.blocked then GameTooltip:AddLine(self.blocked,1,.5,.5,true) end
      GameTooltip:AddLine(r[2].."  /  "..r[7].."  /  "..r[8],.75,.75,.75,true)
      for _,t in ipairs(self.tip) do GameTooltip:AddLine(t,1,.87,.56,true) end
      GameTooltip:AddLine(full and "Click to return to the list" or "Click to show materials")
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
  bottom(levelInput,w,30,510)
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
  bottom(levelButton,w,70,509)
  respond(function() railBackground:SetSize(137,396+extraHeight()) end)
  local note=label(w,178,481,570,18,"Hover or click a price for ingredients, bag counts and quote age.")
  local status=label(w,178,501,265,24,"")
  local detailToggle=button(w,625,498,128,full and "Full Details" or "Compact",function(self)
    viewAnchor=lines[1].key
    full=not full
    db.fullDetails=full
    self.caption:SetText(full and "Full Details" or "Compact")
    refresh()
  end)
  bottom(detailToggle,w,625,498,true)
  bottom(note,w,178,481)
  bottom(status,w,178,501)
  local scroll,scrollBounds=scrollBar(w,function(position) page=position refresh() end)
  for _,control in ipairs({note,status,detailToggle}) do
    enchantOnly[#enchantOnly+1]=control
  end
  foodView=ns.createConsumableWindow(w,{
    softHover=softHover,shoppingBox=shoppingBox,feedback=feedback,panel=panel,bottom=bottom,shift=shift,stretch=stretch,navigation=navigation,column=column,place=place,label=label,button=button,icon=icon,iconButton=iconButton,hover=hover,move=move,scrollBar=scrollBar,
  },db,function() refresh() end)
  local shoppingView=ns.createShoppingWindow(w,{panel=panel,bottom=bottom,shift=shift,stretch=stretch,scrollBar=scrollBar,column=column,place=place,label=label,button=button,iconButton=iconButton,hover=hover},db,function() refresh() end)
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
    railBackground:SetShown(not isShopping)
    foodView.statMenu:Hide() foodView.filters:Hide()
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
    ns.updateScanLabel()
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
    enchantsTab:select(tab=="enchants")
    foodTab:select(isFood)
    shoppingTab:select(tab=="shopping")
    glass:SetShown(tab~="shopping")
    clear:SetShown(tab~="shopping" and query~="")
    hint:SetText(isFood and "Find buffs..." or "Find enchants...")
    if tab~="enchants" then
      slotTitle:SetShown(false)
      scroll:SetShown(false)
      for _,row in ipairs(lines) do row:Hide() end
      for _,panel in ipairs(details) do panel.frame:Hide() end
      if isFood then
        local _,playerClass
        if UnitClass then _,playerClass=UnitClass("player") end
        local personal=playerClass==db.class:upper() and level==currentLevel
        foodView:populate(query,level,db.spec,ns.weaponInfo(equipped),db.class,personal and equipped or nil)
      else shoppingView.render() end
      return
    end
    local bisOnly=slot=="BiS by slot"
    local catalog=slot=="All enchants" or bisOnly
    local guideLevel=bisOnly and 60 or level
    note:SetText(bisOnly and "Level 60 PvE picks. Eligibility still checks your selected level and equipped gear."
      or "Click for details. Check List or right-click to save a recipe to Shopping.")
    for s,b in pairs(rail) do
      b:select(s==slot)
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
          if ns.customRank(r[3],r[5],db.class,db.spec) then
            rows[index][6],rows[index][7]="Personal tier override","Custom"
          end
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
    local weights,weightSource=ns.weightProfile(db.class,db.spec,level)
    tick:SetShown(filters.cheapest==true)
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
        row.score=ns.enchantScore(row,weights,gear)
        row.weightSource=weightSource
        row.price=ns.comparableCost(cost,materials,ns.turnInFee(row))
        row.blocked=blocked
        if filters.cheapest then cost=row.price end
        if not filters.gold or (cost and cost<=filters.gold*10000) then
          included[#included+1]=row
          costs[row],tips[row],reagentLists[row],ages[row]=cost,tip,materials,age
        end
      end
    end
    rows=filters.cheapest and ns.cheapestTiers(included) or included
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
      if sortKey=="tier" and (a.score or 0)~=(b.score or 0) then return (a.score or 0)>(b.score or 0) end
      if a[5]==b[5] then return a[3]<b[3] end
      return a[5]<b[5]
    end)
    detailToggle.caption:SetText(full and "Full Details" or "Compact")
    local pageSize=full and db.detailRows or db.detailRows*3
    if viewAnchor then
      for i,row in ipairs(rows) do
        if row[3].."|"..row[5]==viewAnchor then
          page=i
          break
        end
      end
      viewAnchor=nil
    end
    local lastPosition=math.max(1,#rows-pageSize+1)
    page=math.max(1,math.min(page,lastPosition))
    local first=page
    scrollBounds(page,lastPosition,true)
    slotTitle:SetShown(catalog)
    for i,b in ipairs(lines) do
      local r=i<=pageSize and rows[first+i-1] or nil
      b.row=r
      b.key=r and r[3].."|"..r[5]
    end
    for _,panel in ipairs(details) do panel.frame:Hide() end
    local y=146
    local height=full and 33 or 53
    for i,b in ipairs(lines) do
      local r=b.row
      b:SetShown(r~=nil)
      if r then
        move(b,w,168,y)
        b:SetSize(db.browserWidth-196,height-1)
        bands[i]:SetSize(db.browserWidth-196,height-1)
        b.tip=tips[r]
        b.list:bind(b.tip and ns.enhancementLink(r) and r or nil)
        local gear=equipped[r[3]]
        b.requirement,b.blocked=ns.applicationRequirements(r,level,gear and gear.itemLevel,gear)
        b.comparison,b.isEquipped=ns.compareGear(r,gear)
        b.equippedBand:SetSize(db.browserWidth-196,height-1)
        b.equippedBand:SetShown(b.isEquipped==true)
        b.check:SetShown(b.isEquipped==true)
        b.ownership=ns.recipeOwnership(ns.recipeProfession(r))
        b.finishedPrice,b.finishedAge,b.outputID=ns.outputQuote(r)
        b.rank:SetText(tierText(r[4])..(b.blocked and " |cffff8888!|r" or ""))
        b.icon:SetTexture(ns.icon(r))
        b.nameText:SetSize((catalog and 223 or 340)+db.browserWidth-790,28)
        b.nameText:SetText(ns.displayName(r))
        b.slotText:SetShown(catalog)
        b.slotText:SetText(catalog and r[3] or "")
        b.cost:SetText(ns.coins(costs[r]))
        b.reason:SetShown(not full)
        local description=(b.isEquipped and "|cff80df88Equipped|r  " or "")..ns.effectText(r)
        if b.blocked then description=description.."  |cffff8888"..b.blocked.."|r" end
        b.reason:SetTextColor(.77,.76,.71)
        b.reason:SetText(description)
        y=y+height
        if full then
          local detail=details[i]
          move(detail.frame,w,168,y)
          detail.frame:SetShown(true)
          detail.render(r,reagentLists[r],b.blocked or b.requirement,
            b.finishedPrice,b.finishedAge,b.outputID,b.ownership,ns.turnInFee(r))
          y=y+131
        end
      end
    end
    if not ns.marketAvailable() then
      note:SetText("Open the auction house and click Scan auctions to collect prices.")
    elseif full and rows[first] then
      note:SetText("Oldest quote  "..ns.quoteAge(ages[rows[first]]).."     Scroll to compare. Click the title to collapse.")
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
    if filters.cheapest then active[#active+1]="Cheapest per tier" end
    if filters.gold then active[#active+1]="Max "..filters.gold.."g" end
    if filters.skill then active[#active+1]="Skill <= "..filters.skill end
    filterToggle.caption:SetText(#active>0 and "Filters ("..#active..")" or "Filters")
    if #active>0 then note:SetText("|cffffd85cFilters|r   "..table.concat(active,"  /  ")) end
    local position=first.."-"..math.min(first+pageSize-1,#rows).." of "..#rows.." enchants"
    if filters.cheapest and #rows==0 then
      note:SetText(ns.marketAvailable() and "No eligible complete quotes. Check filters, materials or auction scans." or "Cheapest per tier needs market prices. Clear the filter to see all entries.")
    end
    status:SetText(#rows==0 and "No matching entries." or position)
  end
  refresh=function()
    feedback:SetText("")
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
    for _,panel in ipairs({w,gear,menu,settings,enchantFilters,foodView.filters,foodView.statMenu}) do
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
    if tab=="shopping" then shoppingView.scroll(-delta)
    elseif tab=="consumables" then foodView:changePage(-delta)
    elseif tab=="enchants" then page=page-delta refresh() end
  end)
  w:SetScript("OnShow",function() ns.resetGourmand() raiseBrowser() refresh() end)
  w.refreshData=refresh
  local api=ForeverLevelingBiS_API
  if api and type(api.OnChanged)=="function" and C_Timer and C_Timer.After then
    local queued=false
    pcall(api.OnChanged,function()
      if queued or not w:IsShown() then return end
      queued=true
      C_Timer.After(.15,function()
        queued=false
        if w:IsShown() then refresh() end
      end)
    end)
  end
  pcall(w.RegisterEvent,w,"TRAIT_CONFIG_UPDATED")
  w:RegisterEvent("ZONE_CHANGED_NEW_AREA")
  w:RegisterEvent("PLAYER_LEVEL_UP")
  w:RegisterEvent("GET_ITEM_INFO_RECEIVED")
  w:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
  w:RegisterEvent("PLAYER_ENTERING_WORLD")
  w:RegisterEvent("BAG_UPDATE_DELAYED")
  pcall(w.RegisterEvent,w,"DISPLAY_SIZE_CHANGED")
  pcall(w.RegisterEvent,w,"UI_SCALE_CHANGED")
  local refreshPending=false
  w:SetScript("OnEvent",function(_,event)
    if event=="TRAIT_CONFIG_UPDATED" or event=="PLAYER_ENTERING_WORLD" then ns.resetGourmand() end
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
  if window and window:IsShown() then window.refreshData() end
end

function ns.Toggle()
  if not window then window=build() end
  window:SetShown(not window:IsShown())
  if window:IsShown() then ns.showUpdates(false) end
end
