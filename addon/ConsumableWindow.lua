local _,ns=...

function ns.createConsumableWindow(parent,ui,db,refresh)
  local place,label,button,icon,hover,move=ui.place,ui.label,ui.button,ui.icon,ui.hover,ui.move
  local frame=place(CreateFrame("Frame",nil,parent),parent,0,0,785,548)
  ui.panel(frame,785,548)
  frame:Hide()
  local view={frame=frame}
  local category,eligible,page,selected="All",true,1,nil
  local recommended=false
  local priceMode,sortKey,descending="buy","cost",false
  local full=db.foodFullDetails==true
  local categories={"For You","All","XP Food","All Potions","Health","Mana","Health + Mana","Healing Power","Risky heals",
    "Offense","Defense","Utility","Weapon Buffs","Melee","Casters","Healers","Poisons","Food","Scrolls","Food buffs","Food mana","Food health"}
  local categoryButtons={}
  local expanded=type(db.buffGroups)=="table" and db.buffGroups or {}
  db.buffGroups=expanded
  local stat,otherType,band
  local perUse=db.consumablePerUse==true
  local statMenu=place(CreateFrame("Frame",nil,frame,"BackdropTemplate"),frame,168,131,218,300)
  statMenu:SetFrameLevel(parent:GetFrameLevel()+27)
  statMenu:EnableMouse(true)
  statMenu:Hide()
  view.statMenu=statMenu
  local function changed()
    page,selected=1,nil
    statMenu:Hide()
    refresh()
  end
  local choices={}
  local menuIndex,menuKey
  local menuRows={}
  local prev,nextPage
  local function positionMenu(first)
    menuIndex=math.max(1,math.min(first,#choices-9))
    prev:SetEnabled(menuIndex>1)
    nextPage:SetEnabled(menuIndex+9<#choices)
    for i,control in ipairs(menuRows) do
      local v=choices[menuIndex+i-1]
      control.caption:SetText(v or "")
      control:SetShown(v~=nil)
    end
  end
  for i=1,10 do
    menuRows[i]=button(statMenu,7,6+(i-1)*27,204,"",function(self)
      local v=self.caption:GetText()
      if menuIndex==1 and i==1 then v=nil end
      if menuKey=="type" then otherType=v elseif menuKey=="stat" then stat=v else band=v end
      changed()
    end)
  end
  prev=button(statMenu,7,277,99,"Previous",function() positionMenu(menuIndex-10) end)
  nextPage=button(statMenu,112,277,99,"Next",function() positionMenu(menuIndex+10) end)
  statMenu:EnableMouseWheel(true)
  statMenu:SetScript("OnMouseWheel",function(_,d) positionMenu(menuIndex-d*3) end)
  local icons={"Spell_Holy_InnerFire","INV_Misc_Bag_10","INV_Misc_Food_15","INV_Potion_54","INV_Potion_51","INV_Potion_76",
    "INV_Potion_47","Spell_Holy_GreaterHeal","INV_Potion_19",
    "Ability_Warrior_BattleShout","INV_Shield_04","INV_Potion_95","INV_Stone_SharpeningStone_05",
    "Ability_MeleeDamage","Spell_Holy_MagicalSentry","Spell_Holy_Heal","INV_Potion_19","INV_Misc_Food_15","INV_Scroll_03"}
  local filters=place(CreateFrame("Frame",nil,frame,"BackdropTemplate"),frame,22,211,174,132)
  filters:SetFrameLevel(parent:GetFrameLevel()+24)
  filters:EnableMouse(true)
  filters:Hide()
  view.filters=filters
  local toggle=button(frame,23,426,134,"Filters",function() statMenu:Hide() filters:SetShown(not filters:IsShown()) end)
  local planRows={}
  local save=button(frame,23,426,134,"Add to list",function()
    local added,saved,skipped=ns.addRecommendedRecipes(db,planRows,priceMode)
    refresh()
    ui.feedback:SetText(("Added %d / Kept %d"):format(added,saved)..(skipped>0 and (" / Skip "..skipped) or ""))
  end)
  hover(save,function()
    GameTooltip:AddLine("Add matching picks across all pages using Buy or Craft. Existing quantities stay unchanged. Unavailable items are skipped.",1,1,1,true)
  end)
  local active=label(frame,28,454,128,54,"")
  ui.bottom(toggle,frame,23,426)
  ui.bottom(save,frame,23,426)
  ui.bottom(active,frame,28,454)
  ui.bottom(filters,frame,22,286)
  local help={
    ["For You"]="Leveling value picks below 60 and a raid checklist at 60. Uses your profile and price mode. Browser filters are paused.",
    Food="XP food, non-XP buffs, drinks and health food. Select again to collapse.",
    ["Food buffs"]="Food that gives a lasting bonus without kill XP.",
    ["Food mana"]="Drinks that restore mana while seated.",
    ["Food health"]="Food that restores health while seated.",
    ["All Potions"]="Potions and elixirs. Filter by type to separate them.",
    Poisons="Rogue poisons. Disable Usable at level to inspect other classes' items.",
    Utility="Use All stats to filter by Fishing Skill, Herbalism or a utility effect.",
    Health="Immediate health restoration without side effects.",
    Mana="Immediate mana restoration.",
    ["Health + Mana"]="Restores both resources. Check the effect for conditions such as sleep.",
    ["Healing Power"]="Potions and elixirs that improve healing spells. Choose Health to restore HP directly.",
    ["Risky heals"]="Discolored potions restore health, then deal 75% of the heal back as damage.",
  }
  local function dropdown(key,x,width,title,helpText)
    local b=button(frame,x,104,width,title,function()
      filters:Hide()
      if statMenu:IsShown() and menuKey==key then statMenu:Hide() return end
      menuKey=key
      local available={}
      if key=="duration" then
        for _,name in ipairs(ns.durationBands) do available[#available+1]=name end
      else
        local seen={}
        local function add(v)
          if not seen[v] then seen[v]=true available[#available+1]=v end
        end
        for _,e in ipairs(ns.consumables) do
          if ns.matchesPurpose(e,category) then
            if key=="type" then add(e.model.family)
            else for _,x in ipairs(e.model.effects) do add(x.stat) end end
          end
        end
        table.sort(available)
      end
      choices=available
      table.insert(choices,1,title)
      local pages=#choices>10
      prev:SetShown(pages)
      nextPage:SetShown(pages)
      statMenu:SetSize(218,pages and 310 or 12+#choices*27)
      move(statMenu,frame,math.min(x,541),131)
      positionMenu(1)
      statMenu:Show()
    end)
    b.caption:SetWordWrap(false)
    b.caption:SetSize(width-25,26)
    icon(b,width-21,4,17):SetTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
    hover(b,function(self)
      GameTooltip:AddLine(self.caption:GetText(),1,.85,.45)
      GameTooltip:AddLine(helpText,1,1,1,true)
    end)
    return b
  end
  local typeButton=dropdown("type",168,134,"All types","Select an item family. Choose All types to clear.")
  local statButton=dropdown("stat",307,175,"All stats","Matches any listed component, including conditional effects. Scroll for more.")
  local durationButton=dropdown("duration",487,130,"Any duration","Filter by effect duration. Unspecified means duration is unknown.")
  local basis=button(frame,622,104,137,"",function()
    perUse=not perUse
    db.consumablePerUse=perUse
    changed()
  end)
  hover(basis,function()
    GameTooltip:AddLine("Price units",1,.85,.45)
    GameTooltip:AddLine("Auto shows continuous upkeep for non-potion buffs lasting at least five minutes. Switch to per use to compare single applications.",1,1,1,true)
  end)
  local foodViews={Food=true,["XP Food"]=true,["Food buffs"]=true,["Food health"]=true,["Food mana"]=true}
  local gourmand=button(frame,487,104,130,"",function()
    local rank=db.gourmandRank
    if rank==nil then db.gourmandRank=0
    elseif rank<3 then db.gourmandRank=rank+1
    else db.gourmandRank=nil ns.resetGourmand() end
    changed()
  end)
  hover(gourmand,function()
    local n,mode=ns.gourmandRank()
    GameTooltip:AddLine("Gourmand  /  "..mode,1,.85,.45)
    GameTooltip:AddLine(mode=="unknown" and "Legacy rank unavailable. Using base duration." or ("Rank "..n.." of 3. Applies to food bonuses, not recovery time."),1,1,1,true)
    GameTooltip:AddLine("Click to cycle Auto, 0, 1, 2, 3. Saved for this character.",.8,.8,.8,true)
  end)
  local function updateControls(plan)
    local food=foodViews[category]
    for _,b in ipairs({typeButton,statButton,basis}) do b:SetShown(not plan) end
    durationButton:SetShown(not plan and not food)
    gourmand:SetShown(food==true)
    if food then
      local n,mode=ns.gourmandRank()
      gourmand.caption:SetText("Gourmand "..(mode=="manual" and n or mode=="auto" and ("("..n..")") or "?"))
    end
    typeButton.caption:SetText(otherType or "All types")
    statButton.caption:SetText(stat or "All stats")
    durationButton.caption:SetText(band or "Any duration")
    basis.caption:SetText(perUse and "Cost: Per use" or "Cost: Auto")
    if plan then statMenu:Hide() end
  end
  local parents={["For You"]=true,All=true,Food=true,["All Potions"]=true,["Weapon Buffs"]=true,Poisons=true,Scrolls=true,Utility=true}
  local groups={
    Food={"XP Food","Food buffs","Food mana","Food health"},
    ["All Potions"]={"Health","Mana","Health + Mana","Risky heals","Offense","Defense","Healing Power"},
    ["Weapon Buffs"]={"Melee","Casters","Healers"},
  }
  local captions={["Food buffs"]="Buffs (no XP)",["Food mana"]="Mana drinks",["Food health"]="Health food",
    ["Healing Power"]="Spell Healing",Healers="Healer oils"}
  local top={"Food","All Potions","Weapon Buffs","Poisons","Scrolls","Utility"}
  local offset,focus=1,nil
  local drawNav
  local slider,bounds=ui.scrollBar(frame,function(pos) offset=pos drawNav() end,148,158,260)
  local function wheel(_,delta) offset=offset-delta drawNav() end
  local rail=place(CreateFrame("Frame",nil,frame),frame,22,158,123,260)
  slider:EnableMouseWheel(true)
  slider:SetScript("OnMouseWheel",wheel)
  rail:EnableMouseWheel(true)
  rail:SetScript("OnMouseWheel",wheel)
  for i,name in ipairs(categories) do
    local child=not parents[name]
    local pinned=i<=2
    local b=ui.navigation(pinned and frame or rail,0,0,child and 115 or 124,24,captions[name] or name,not child and icons[i] or nil,function()
      filters:Hide()
      if groups[name] then
        expanded[name]=not expanded[name]
        focus=name
      end
      if category~=name and name~="For You" then stat,otherType,band=nil,nil,nil end
      category=name
      changed()
    end)
    categoryButtons[name]=b
    if groups[name] then
      b.caption:SetSize(85,24)
      b.caption:SetWordWrap(false)
      b.marker=label(b,112,0,12,24,"+","heading")
    end
    if not pinned then b:EnableMouseWheel(true) b:SetScript("OnMouseWheel",wheel) end
    hover(b,function()
      GameTooltip:AddLine(captions[name] or name,1,.86,.45)
      GameTooltip:AddLine(help[name] or groups[name] and "Select and expand or collapse this group. Scroll here to browse categories."
        or "Select this category. Changing categories clears type, stat and duration.",1,1,1,true)
    end)
  end
  drawNav=function()
    local capacity=10+(db.detailRows-2)*6
    rail:SetSize(123,capacity*26)
    local visible={}
    for _,name in ipairs(top) do
      visible[#visible+1]=name
      if groups[name] then
        categoryButtons[name].marker:SetText(expanded[name] and "-" or "+")
        if expanded[name] then for _,v in ipairs(groups[name]) do visible[#visible+1]=v end end
      end
    end
    if focus then
      for i,name in ipairs(visible) do
        if name==focus then offset=math.min(i,math.max(offset,i+(expanded[name] and #groups[name] or 0)-capacity+1)) end
      end
      focus=nil
    end
    local last=math.max(1,#visible-capacity+1)
    offset=math.max(1,math.min(offset,last))
    for name,b in pairs(categoryButtons) do
      b:select(name==category)
      b:Hide()
    end
    for i,name in ipairs({"For You","All"}) do
      local b=categoryButtons[name]
      move(b,frame,22,106+(i-1)*25)
      b:Show()
    end
    for i=offset,math.min(#visible,offset+capacity-1) do
      local name=visible[i]
      local b=categoryButtons[name]
      move(b,rail,parents[name] and 0 or 8,(i-offset)*26)
      b:Show()
    end
    bounds(offset,last,true)
  end
  local eligibility=button(filters,10,8,154,"Usable at level",function(self)
    eligible=not eligible
    self.caption:SetText(eligible and "Usable at level" or "Any eligibility")
    page,selected=1,nil
    refresh()
  end)
  hover(eligibility,function()
    GameTooltip:AddLine("Usable at level filters out locked and unverified requirements.",1,1,1,true)
    GameTooltip:AddLine("Select Any eligibility to browse all entries.",1,1,1,true)
  end)
  local guideButton=button(filters,10,38,154,"Guide buffs: All",function(self)
    recommended=not recommended
    self.caption:SetText(recommended and "Guide buffs: Only" or "Guide buffs: All")
    page,selected=1,nil
    refresh()
  end)
  hover(guideButton,function()
    GameTooltip:AddLine("Include the current For You picks and the specialization guide's alternatives.",1,1,1,true)
  end)
  local profileSort=button(filters,10,68,154,"Match spec",function()
    sortKey,descending,page=sortKey=="stat" and "cost" or "stat",false,1
    refresh()
  end)
  hover(profileSort,function()
    GameTooltip:AddLine("Sort by weighted stats while active. Duration, procs and situational damage are excluded.",1,1,1,true)
  end)
  button(filters,10,98,154,"Reset filters",function()
    stat,otherType,band=nil,nil,nil
    eligible,recommended,sortKey,descending,page,selected=false,false,"cost",false,1,nil
    eligibility.caption:SetText("Any eligibility")
    guideButton.caption:SetText("Guide buffs: All")
    filters:Hide()
    refresh()
  end)
  local price=button(frame,426,69,150,"Prices: Buy",function(self)
    statMenu:Hide()
    priceMode=priceMode=="buy" and "craft" or "buy"
    self.caption:SetText(priceMode=="buy" and "Prices: Buy" or "Prices: Craft")
    page=1
    refresh()
  end)
  ui.shift(price,frame,426,69)
  hover(price,function()
    GameTooltip:AddLine("Switch the cost column between finished items and ingredients per use.",1,1,1,true)
  end)
  local headers={}
  local function header(key,x,width,title)
    local b=ui.column(frame,x,width,title,function()
      statMenu:Hide()
      descending=sortKey==key and not descending
      sortKey,page=key,1
      refresh()
    end,132)
    if x>=380 and x<410 then ui.shift(b,frame,x,132) end
    headers[key]=b
  end
  header("name",215,164,"Consumable")
  header("level",380,53,"Level")
  header("bonus",435,84,"Bonus")
  header("duration",521,72,"Time")
  header("cost",594,121,"Cost per use")
  headers.cost.caption:SetJustifyH("RIGHT")
  hover(headers.duration,function()
    GameTooltip:AddLine("Sort by duration. Unknown durations stay last.",1,1,1,true)
  end)
  hover(headers.cost,function()
    GameTooltip:AddLine("Sort by displayed price. Auto compares mixed units. Select Per use for a single basis.",1,1,1,true)
  end)
  local listLabel=label(frame,722,132,38,26,"List","heading")
  local planTitle=label(frame,178,115,197,26,"","heading")
  local planLabels={planTitle}
  for _,col in ipairs({{380,53,"Bags"},{435,155,"Purpose"},{594,121,"Cost per use"}}) do
    local f=label(frame,col[1],115,col[2],26,col[3],"heading")
    if col[1]==594 then f:SetJustifyH("RIGHT") end
    ui.shift(f,frame,col[1],115)
    planLabels[#planLabels+1]=f
  end
  local shortNames={["Attack Power"]="AP",["Spell Damage"]="Spell dmg",["Critical Strike"]="Crit",["Healing Power"]="Healing",["Health + Mana"]="HP + MP"}
  local function bonusText(entry)
    if entry.restores and not entry.effectEdited then
      if entry.foodBonusStat then return "+10 "..entry.foodBonusStat end
      return entry.restores=="Health restored" and "Health" or "Mana"
    end
    if entry.xp then
      local x=stat or entry.stat
      local v=entry.value
      if stat then v=ns.effectStats(entry,{})[stat] end
      if v then return (v>0 and "+" or "")..v..(ns.effectPercent[x] and "% " or " ")..(shortNames[x] or x) end
    end
    local group=ns.consumableGroup(entry)
    return shortNames[group] or group
  end
  local rows={}
  for i=1,12 do
    local row=place(CreateFrame("Button",nil,frame),frame,168,0,594,49)
    ui.softHover(row)
    row.band=place(row:CreateTexture(nil,"BACKGROUND"),row,0,0,594,49)
    row.band:SetColorTexture(0,0,0,i%2==1 and .24 or .14)
    row.nameText=label(row,47,0,161,30,"","heading")
    row.level=label(row,212,0,53,30,"")
    row.bonus=label(row,267,0,84,30,"")
    row.bonus:SetWordWrap(false)
    row.duration=label(row,353,0,72,30,"")
    ui.shift(row.duration,row,353,0)
    row.cost=label(row,422,0,125,30,"")
    row.cost:SetWordWrap(false)
    row.cost:SetJustifyH("RIGHT")
    ui.shift(row.cost,row,422,0)
    row.list=ui.shoppingBox(row,"buff")
    ui.shift(row.level,row,212,0)
    ui.shift(row.bonus,row,267,0)
    row.nameText:SetWordWrap(false)
    ui.stretch(row.nameText,161,30)
    row.effect=label(row,47,25,536,22,"")
    ui.stretch(row.effect,536,22)
    row:RegisterForClicks("LeftButtonUp","RightButtonUp")
    row:SetScript("OnClick",function(self,mouseButton)
      if mouseButton=="RightButton" then
        self.list:GetScript("OnClick")(self.list)
        return
      end
      if full then return end
      selected=selected~=self.data.entry and self.data.entry or nil
      refresh()
    end)
    local function buffTooltip(self)
      local entry=self.data.entry
      ns.tooltipLink(entry.item and ("item:"..entry.item) or ("spell:"..entry.spell))
      GameTooltip:AddLine(entry.name,1,.9,.66,true)
      GameTooltip:AddLine(ns.consumableEffect(entry),1,.88,.66,true)
      if self.data.why then GameTooltip:AddLine(self.data.why,.65,1,.8,true) end
      local stacking=ns.stackHint(entry,self.data.profile)
      if stacking then GameTooltip:AddLine(stacking,1,.85,.55,true) end
      local proc=ns.procEstimate(entry)
      if proc then GameTooltip:AddLine(("%.1f average Nature damage per eligible hit before modifiers and resists."):format(proc),.65,.87,1,true) end
      if entry.model and entry.model.review then GameTooltip:AddLine("Unverified effects excluded from scoring.",1,.76,.35,true) end
      if self.data.score and (entry.effect or ""):find("maximum") and self.data.profile.level==60 then
        GameTooltip:AddLine("Estimated resource value from marginal Stamina or Intellect. Excludes class multipliers.",.75,.85,1,true)
      end
      if self.data.score then GameTooltip:AddLine(("%.2f stat points  /  %s"):format(self.data.score,self.data.weightSource),.6,.9,1,true) end
      if self.data.best then GameTooltip:AddLine("Best now for this level and selection",1,.8,.3,true) end
      if self.data.valueGain then
        GameTooltip:AddLine("Value  /  +"..self.data.valueGain.."% benefit per gold vs "..(self.data.comparedTo or "Best now"),.45,1,.65,true)
      end
      if self.data.reason then GameTooltip:AddLine(self.data.reason,1,.55,.55,true) end
      if entry.skill then GameTooltip:AddLine(ns.professionNames[entry.profession].." "..entry.skill,1,.9,.75,true) end
      if entry.level then GameTooltip:AddLine("Required level "..entry.level) end
      if entry.restrictions then GameTooltip:AddLine(entry.restrictions,1,.85,.65,true) end
      if entry.source then GameTooltip:AddLine(entry.source,1,.9,.75,true) end
      if self.data.guide then GameTooltip:AddLine("Recommended for the selected profile",.55,1,.67,true) end
      for _,material in ipairs(self.data.quote.materials or {}) do
        GameTooltip:AddLine(material.qty.." x "..material.name,1,1,1,true)
      end
      if self.data.unit=="/h" then
        GameTooltip:AddLine("Continuous upkeep  "..ns.money(self.data.displayCost).."/h",1,.9,.65,true)
      end
      GameTooltip:AddLine("Buy "..ns.money(self.data.quote.buy).."  /  "..ns.quoteAge(self.data.quote.buyAge),1,1,1,true)
      GameTooltip:AddLine("Craft "..ns.money(self.data.quote.craft).."  /  "..ns.quoteAge(self.data.quote.craftAge),1,1,1,true)
      if ns.shoppingMethod(entry,priceMode) then
        GameTooltip:AddLine(ns.shoppingSelected(db,"buff",entry) and "Right-click to remove from Shopping" or "Right-click to save to Shopping")
      end
    end
    hover(row,buffTooltip)
    row.picture,row.iconHit=ui.iconButton(row,8,1,30,function() buffTooltip(row) end,
      function(_,mouseButton) row:GetScript("OnClick")(row,mouseButton) end)
    rows[i]=row
  end
  local function makeDetail()
    local section=place(CreateFrame("Frame",nil,frame),frame,168,0,594,124)
    local effect=label(section,9,0,576,17,"")
    local source=label(section,9,17,576,30,"","heading")
    local costs=label(section,9,45,181,18,"")
    local craftLine=label(section,194,45,191,18,"")
    local upkeepLine=label(section,389,45,196,18,"")
    local shade=place(section:CreateTexture(nil,"BACKGROUND"),section,0,44,594,20)
    shade:SetColorTexture(0,0,0,.17)
    ui.stretch(shade,594,20)
    local materials=label(section,9,65,576,17,"")
    local restrictions=label(section,9,106,576,17,"")
    for _,line in ipairs({effect,costs,craftLine,upkeepLine,materials,restrictions}) do line:SetWordWrap(false) end
    ui.stretch(section,594,124)
    ui.stretch(restrictions,576,17)
    ui.stretch(materials,576,17)
    ui.stretch(source,576,30)
    ui.stretch(effect,576,17)
    ui.stretch(upkeepLine,196,18)
    local reagentIcons={}
    for i=1,6 do
      local texture,hit=ui.iconButton(section,9+(i-1)*96,80,26,function(self) ns.materialTooltip(self.material) end)
      reagentIcons[i]={texture=texture,hit=hit,count=label(hit,31,0,62,26,"")}
    end
    local function render(row)
      local entry,quote=row.entry,row.quote
      local recipe=entry.recipe
      local warning=row.reason and "    |cffff9999"..row.reason.."|r" or ""
      local badge=row.valueGain and "|cff79ea9bValue|r    " or row.best and "|cffffd15cBest now|r    " or ""
      effect:SetText(badge..ns.consumableEffect(entry)..warning)
      local ownership=entry.profession and recipe and ns.recipeOwnership(entry.profession,recipe[1])
      local craftRequirement=entry.skill and (ns.professionNames[entry.profession].." "..entry.skill.."   /   ") or ""
      local batch=entry.yield and entry.yield>1 and ("Makes "..entry.yield.."   /   ") or ""
      source:SetText(craftRequirement..batch..(entry.source or "Source under review"))
      local hourly=ns.hourlyCost(quote[priceMode],entry)
      local buy=entry.bound and "Bound" or "Buy/use  "..ns.coins(quote.buy)
      local craft=(recipe and recipe.quest and "Turn-in  " or "Craft/use  ")..ns.coins(quote.craft)
      if not quote.craft and quote.craftTotal then craft="Batch  "..ns.money(quote.craftTotal).." (yield unknown)" end
      costs:SetText(entry.spell and "Class spell" or buy)
      craftLine:SetText(recipe and craft or "")
      upkeepLine:SetText(hourly and ((priceMode=="buy" and "Buy" or "Craft").."/h  "..ns.coins(hourly)) or "")
      for i,reagent in ipairs(reagentIcons) do
        local material=quote.materials and quote.materials[i]
        reagent.hit.material=material
        reagent.hit:SetShown(material~=nil)
        if material then
          local color=not material.held and "aaaaaa" or material.held>=material.qty and "80df88" or "ff8888"
          reagent.count:SetText("|cff"..color..(material.held or "?").."/"..material.qty.."|r")
          reagent.texture:SetTexture(material.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        end
      end
      local extra=entry.restrictions or ""
      if extra=="" then
        extra=entry.model.family.."    /    "..(entry.model.review and "Effect under review" or "Quote age  "..ns.quoteAge(quote[priceMode.."Age"]))
      end

      materials:SetText((entry.item and "In bags: "..tostring(quote.held or "?") or "")
        ..(quote.materials and "     Bags / needed" or "")..(ownership and "     "..ownership or ""))
      restrictions:SetText("|cffbbb4a7"..extra.."|r")
    end
    return {frame=section,render=render}
  end
  local sections={makeDetail(),makeDetail(),makeDetail(),makeDetail()}
  local note=label(frame,178,479,570,18,"")
  note:SetWordWrap(false)
  ui.stretch(note,570,18)
  local upgrade=place(CreateFrame("Button",nil,frame),frame,174,477,580,22)
  ui.bottom(upgrade,frame,174,477)
  ui.softHover(upgrade)
  upgrade.caption=label(upgrade,4,0,573,22,"","heading")
  upgrade.caption:SetWordWrap(false)
  hover(upgrade,function(self)
    local g=self.pick
    GameTooltip:AddLine(g.slot.." / "..ns.displayName(g.row).." ("..g.tier..")",1,.85,.4)
    GameTooltip:AddLine(ns.effectText(g.row),1,1,1,true)
    GameTooltip:AddLine("Materials  "..ns.money(g.price))
    GameTooltip:AddLine(ns.shoppingSelected(db,"enchant",g.row) and "Click to remove from Shopping" or "Click to add this upgrade separately to Shopping",.6,1,.7,true)
  end)
  upgrade:SetScript("OnClick",function(self)
    local added=ns.toggleShopping(db,"enchant",self.pick.row)
    refresh()
    ui.feedback:SetText(added and "Added gear recipe" or "Removed gear recipe")
  end)
  local jump=place(CreateFrame("Button",nil,frame),frame,174,477,580,22)
  ui.bottom(jump,frame,174,477)
  ui.softHover(jump)
  jump:SetScript("OnClick",function(self)
    view.anchor=self.pick.entry
    refresh()
  end)
  hover(jump,function(self)
    local r=self.pick
    GameTooltip:AddLine(r.entry.name,1,.86,.45)
    GameTooltip:AddLine(ns.consumableEffect(r),1,1,1,true)
    GameTooltip:AddLine(r.entry.xp and (stat and "Highest selected bonus" or r.weightSource)
      or category=="Healing Power" and "Highest available 30-second bonus to healing spells."
      or "Highest average instant recovery. Excludes potions with drawbacks.",.65,.85,1,true)
    GameTooltip:AddLine("Ties favor the lower known cost per use. Click to locate.",1,1,1,true)
    GameTooltip:AddLine("Value means at least 25% more benefit per gold with at least 60% of the best benefit.",.55,1,.7,true)
  end)
  local status=label(frame,178,505,223,24,"")
  local detailButton=button(frame,625,498,128,full and "Full Details" or "Compact",function(self)
    statMenu:Hide()
    local anchor=selected or (rows[1].data and rows[1].data.entry)
    full=not full
    db.foodFullDetails=full
    self.caption:SetText(full and "Full Details" or "Compact")
    view.anchor=anchor
    refresh()
  end)
  ui.bottom(detailButton,frame,625,498,true)
  ui.bottom(note,frame,178,479)
  ui.bottom(status,frame,178,505)
  function view:changePage(delta)
    page=page+delta
    refresh()
  end
  function view:resetPage()
    statMenu:Hide()
    page,selected=1,nil
  end
  local _,scrollBounds=ui.scrollBar(frame,function(position) page=position refresh() end,767,160,313)
  function view:populate(query,level,spec,weapon,class,equipped)
    local results={}
    local weights,weightSource=ns.weightProfile(class,spec,level)
    local plan=category=="For You"
    local raid=level and level>=60
    toggle:SetShown(not plan)
    for _,h in pairs(headers) do h:SetShown(not plan) end
    for _,f in ipairs(planLabels) do f:SetShown(plan) end
    planLabels[4]:SetText(perUse and "Cost per use" or "Cost")
    planTitle:SetText(raid and "Raid essentials" or "Leveling picks")
    local foodOnly=category=="XP Food"
    updateControls(plan)
    drawNav()
    ui.move(listLabel,frame,722+db.browserWidth-790,plan and 115 or 132)
    headers.cost.caption:SetText(perUse and "Cost per use" or "Cost")
    local picks=(plan or recommended) and ns.recommendations(level,class,spec,weapon,priceMode,weights,weightSource) or {}
    if plan then
      for _,r in ipairs(picks) do
        if ns.matchesQuery(query,r.entry.name.." "..r.purpose.." "..r.description) then results[#results+1]=r end
      end
    else
      local included={}
      for _,r in ipairs(picks) do included[r.entry]=true end
      for _,entry in ipairs(ns.consumables) do
        local state,reason=ns.consumableEligibility(entry,level,weapon,class)
        local guide=included[entry] or ns.guideBuff(entry,class,spec)
        local family=entry.model and entry.model.family or entry.category
        if ns.matchesPurpose(entry,category) and ns.buffMatches(entry,otherType,stat,band) and (not eligible or state=="Usable") and (not recommended or guide)
          and ns.matchesQuery(query,entry.name.." "..family.." "..ns.consumableEffect(entry).." "..(entry.source or "")) then
          local description=entry.effectEdited and ns.consumableEffect(entry) or foodOnly and entry.xp and ("+"..entry.xp.."% kill XP for "..ns.durationInfo(entry)) or ns.consumableEffect(entry)
          local score=ns.consumableScore(entry,weights)
          results[#results+1]={score=score,weightSource=weightSource,description=description,entry=entry,quote=ns.consumableQuote(entry),reason=reason,state=state,guide=guide}
        end
      end
    end
    for _,r in ipairs(results) do
      r.profile=weights
      r.displayCost,r.unit=ns.buffPrice(r.entry,r.quote,priceMode,perUse)
    end
    planRows=plan and results or {}
    save:SetShown(plan and #results>0)
    local g=plan and equipped and query=="" and ns.nextGearUpgrade(equipped,class,spec,level)
    upgrade.pick=g
    upgrade:SetShown(not not g)
    note:SetShown(not g)
    if g then
      local saved=ns.shoppingSelected(db,"enchant",g.row)
      upgrade.caption:SetText((saved and "|cff80df88Saved|r" or "Gear upgrade").."   /   "..g.slot.."   "..(g.prior=="None" and "Missing" or g.prior).." > "..g.tier.."    "..ns.displayName(g.row).."    "..ns.coins(g.price))
    end
    -- Keep the short Mender burst comparison separate from long-duration elixirs.
    local pick
    if category~="Healing Power" or otherType=="Potions" then
      pick=ns.bestConsumable(results,category,priceMode,stat)
    end
    jump.pick=pick
    jump:SetShown(pick~=nil)
    local applied={}

    if eligible then applied[#applied+1]="Usable at level" end
    if recommended then applied[#applied+1]="Guide buffs only" end
    if sortKey=="stat" then applied[#applied+1]="Match spec" end
    active:SetText(plan and (raid and "Level 60 PvE" or "Value when priced") or table.concat(applied,"\n",1,math.min(3,#applied)))
    toggle.caption:SetText(#applied>0 and "Filters ("..#applied..")" or "Filters")
    profileSort.caption:SetText(sortKey=="stat" and "[ Match spec ]" or "Match spec")
    for key,control in pairs(headers) do control:mark(key==sortKey,descending) end
    if not plan then ns.sortConsumables(results,sortKey=="cost" and "display" or sortKey,spec,class,descending,weights) end
    local count=full and db.detailRows or db.detailRows*3
    local lastPosition=math.max(1,#results-count+1)
    if view.anchor then
      for i,result in ipairs(results) do
        if result.entry==view.anchor then page=i break end
      end
      view.anchor=nil
    end
    page=math.max(1,math.min(page,lastPosition))
    local first=page
    scrollBounds(page,lastPosition,true)

    local open=false
    for i,row in ipairs(rows) do
      row.data=i<=count and results[first+i-1] or nil
      if row.data and row.data.entry==selected then open=true end
    end
    if not open then selected=nil end
    for _,section in ipairs(sections) do section.frame:Hide() end
    local y,detailIndex=plan and 145 or 160,0
    for rowNumber,row in ipairs(rows) do
      local data=row.data
      row:SetShown(data~=nil)
      if data then
        local entry=data.entry
        local height=(open or full) and 31 or 51
        row.band:SetSize(db.browserWidth-196,height-1)
        row:SetSize(db.browserWidth-196,height)
        move(row,frame,168,y)
        local texture=entry.item and ns.itemIcon(entry.item)
        local spellTexture=C_Spell and C_Spell.GetSpellTexture or GetSpellTexture
        if entry.spell and spellTexture then texture=spellTexture(entry.spell) end
        row.picture:SetTexture(texture or "Interface\\Icons\\INV_Misc_Food_15")
        row.list:bind(ns.shoppingMethod(entry,priceMode) and entry or nil,priceMode)
        row.nameText:SetText(entry.name)
        if data.best then row.band:SetColorTexture(.54,.36,.08,.36)
        elseif data.valueGain then row.band:SetColorTexture(.08,.46,.25,.28)
        else row.band:SetColorTexture(0,0,0,rowNumber%2==1 and .24 or .14) end
        local info=C_Item and C_Item.GetItemInfo or GetItemInfo
        local quality
        if entry.item and info then quality=select(3,info(entry.item)) end
        local color=ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
        if color then row.nameText:SetTextColor(color.r,color.g,color.b)
        else row.nameText:SetTextColor(1,.86,.49) end
        row.effect:SetTextColor(.77,.76,.71)
        local required=tostring(entry.level or "?")
        row.level:SetText(plan and tostring(data.quote.held or "?") or data.state=="Usable" and required or "|cffff9999"..required.." !|r")
        row.bonus:SetSize(plan and 155 or 84,30)
        row.bonus:SetText(data.purpose or entry.stat and ns.foodBonus(entry) or ns.consumableGroup(entry))
        row.duration:SetShown(not plan)
        row.duration:SetText((ns.durationInfo(entry)))
        local suffix=not perUse and data.displayCost and (" |cffb8b4a8"..data.unit.."|r") or ""
        row.cost:SetText(entry.spell and "Trainer spell" or entry.bound and priceMode=="buy" and "Bound" or ns.coins(data.displayCost)..suffix)
        row.effect:SetShown(height>33)
        local badge=data.valueGain and "|cff79ea9bValue|r    " or data.best and "|cffffd15cBest now|r    " or ""
        row.effect:SetText(badge..data.description..(data.reason and "   |cffff9999"..data.reason.."|r" or ""))
        y=y+height
        if full or entry==selected then
          detailIndex=detailIndex+1
          local section=sections[detailIndex]
          move(section.frame,frame,168,y)
          section.frame:SetShown(true)
          section.render(data)
          y=y+124
        end
      end
    end
    local position=first.."-"..math.min(first+count-1,#results).." of "..#results.." items"
    status:SetText(#results==0 and "No matching consumables." or position)
    if pick then
      local bonus=foodOnly and bonusText(pick.entry) or pick.entry.effect
      local recommendationPrice=pick.displayCost
      local scope=(query~="" or recommended or (foodOnly and stat)) and "Best match" or "Best now"
      note:SetText("|cffffd15c"..scope.."  /  Lv "..level.."|r    "..pick.entry.name.."    "..bonus
        ..(recommendationPrice and ("    "..ns.coins(recommendationPrice)..pick.unit) or ""))
    elseif plan then
      note:SetText(raid and "General raid picks. Hover for stacking rules and potion alternatives."
        or "Green picks keep 60%+ benefit at 25%+ better value. Quotes up to 3 days old.")
    elseif foodOnly and stat then
      note:SetText("XP food    /    "..stat.."     Choose All stats to clear.")
    elseif category=="Poisons" and class~="Rogue" and eligible then
      note:SetText("Select Rogue or turn off Usable at level to browse poisons.")
    elseif category=="Healing Power" then
      note:SetText("Boosts healing spells. Choose Health for direct recovery.")
    elseif ns.marketAvailable() then
      note:SetText("Check List or right-click to save an item using Buy or Craft.")
    else
      note:SetText("Open the auction house and click Scan auctions to collect prices.")
    end
  end
  return view
end
