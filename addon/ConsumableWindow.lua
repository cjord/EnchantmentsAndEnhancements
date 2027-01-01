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
  local categories={"For You","All","XP Food","All Potions","Health","Mana","Health + Mana","Healing Power","Risky heals","Offense","Defense","Utility","Weapon Buffs","Melee","Casters","Healers","Other","Healing","Scrolls","By type"}
  local categoryButtons={}
  local stat,statButton,otherType
  local statMenu=place(CreateFrame("Frame",nil,frame,"BackdropTemplate"),frame,450,142,188,400)
  statMenu:SetFrameLevel(parent:GetFrameLevel()+27)
  statMenu:EnableMouse(true)
  statMenu:Hide()
  view.statMenu=statMenu
  local stats,seen={},{}
  for _,entry in ipairs(ns.consumables) do
    if entry.xp then
      for _,x in ipairs(entry.model.effects) do
        if x.mode=="Always" and not seen[x.stat] then
          seen[x.stat]=true
          stats[#stats+1]=x.stat
        end
      end
    end
  end
  table.sort(stats)
  table.insert(stats,1,"All stats")
  statMenu:SetSize(188,12+#stats*25)
  ui.shift(statMenu,frame,429,142)
  local statOptions={}
  for i,value in ipairs(stats) do
    statOptions[i]=button(statMenu,7,6+(i-1)*25,174,value,function()
      if category=="XP Food" then stat=i~=1 and value or nil
      else otherType=i~=1 and statOptions[i].caption:GetText() or nil end
      page,selected=1,nil
      statMenu:Hide()
      refresh()
    end)
  end
  local icons={"Spell_Holy_InnerFire","INV_Misc_Bag_10","INV_Misc_Food_15","INV_Potion_54","INV_Potion_51","INV_Potion_76",
    "INV_Potion_47","Spell_Holy_GreaterHeal","INV_Potion_19",
    "Ability_Warrior_BattleShout","INV_Shield_04","INV_Potion_95","INV_Stone_SharpeningStone_05",
    "Ability_MeleeDamage","Spell_Holy_MagicalSentry","Spell_Holy_Heal","INV_Misc_Gear_01","Spell_Holy_Heal","INV_Scroll_03","INV_Misc_Bag_10"}
  local filters=place(CreateFrame("Frame",nil,frame,"BackdropTemplate"),frame,22,211,174,132)
  filters:SetFrameLevel(parent:GetFrameLevel()+24)
  filters:EnableMouse(true)
  filters:Hide()
  view.filters=filters
  local toggle=button(frame,23,426,134,"Filters",function() statMenu:Hide() filters:SetShown(not filters:IsShown()) end)
  local planRows={}
  local save=button(frame,23,426,134,"Add recipes",function()
    local added,saved,skipped=ns.addRecommendedRecipes(db,planRows)
    refresh()
    ui.feedback:SetText(("Added %d / Kept %d"):format(added,saved)..(skipped>0 and (" / Skip "..skipped) or ""))
  end)
  hover(save,function()
    GameTooltip:AddLine("Add one craft of each matching For You recipe to Shopping across all pages. Existing quantities stay unchanged. Items without recipes are skipped.",1,1,1,true)
  end)
  local active=label(frame,28,454,128,54,"")
  local help={
    ["For You"]="Leveling value picks below 60 and a raid checklist at 60. Uses your profile and price mode. Browser filters are paused.",
    Health="Immediate health restoration without side effects.",
    Mana="Immediate mana restoration.",
    ["Health + Mana"]="Restores both resources. Check the effect for conditions such as sleep.",
    ["Healing Power"]="Mender's potions boost your healing spells for 30 seconds. They do not restore health directly.",
    ["Risky heals"]="Discolored potions restore health, then deal 75% of the heal back as damage.",
  }
  local parents={["For You"]=true,All=true,["XP Food"]=true,["All Potions"]=true,["Weapon Buffs"]=true,Healing=true,Scrolls=true,["By type"]=true,Offense=true,Defense=true,Utility=true}
  local step=math.floor((426-112)/#categories)
  for i,name in ipairs(categories) do
    local child=not parents[name]
    categoryButtons[name]=ui.navigation(frame,child and 29 or 22,112+(i-1)*step,child and 129 or 136,step,name,icons[i],function()
      filters:Hide()
      statMenu:Hide()
      category,page,selected=name,1,nil
      refresh()
    end)
    hover(categoryButtons[name],function()
      GameTooltip:AddLine(name,1,.86,.45)
      GameTooltip:AddLine(help[name] or name=="XP Food" and "Use the arrow beside Bonus to choose a stat. Click Best now to find the recommendation."
        or "Browse this category with the current level and filter settings.",1,1,1,true)
    end)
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
    stat,otherType=nil,nil
    eligible,recommended,sortKey,descending,page,selected=false,false,"cost",false,1,nil
    eligibility.caption:SetText("Any eligibility")
    guideButton.caption:SetText("Guide buffs: All")
    filters:Hide()
    refresh()
  end)
  local price=button(frame,426,69,150,"Prices: Buy",function(self)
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
    headers[key]=ui.column(frame,x,width,title,function()
      descending=sortKey==key and not descending
      sortKey,page=key,1
      refresh()
    end)
  end
  header("name",215,195,"Consumable")
  header("level",411,58,"Level")
  header("bonus",470,123,"Bonus / type")
  statButton=place(CreateFrame("Button",nil,frame),frame,570,115,23,26)
  ui.shift(statButton,frame,570,115)
  statButton:SetFrameLevel(frame:GetFrameLevel()+3)
  icon(statButton,1,3,20):SetTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
  statButton:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight")
  statButton:SetScript("OnClick",function()
    filters:Hide()
    statMenu:SetShown(not statMenu:IsShown())
  end)
  hover(statButton,function()
    GameTooltip:AddLine(category=="XP Food" and "Filter XP food by bonus stat. Choose All stats to clear." or "Choose a type of buff.")
  end)
  header("cost",594,121,"Cost per use")
  headers.cost.caption:SetJustifyH("RIGHT")
  hover(headers.bonus,function()
    GameTooltip:AddLine("Group by stat or potion type. The strongest food in each group appears first. Click again to reverse.",1,1,1,true)
  end)
  ui.shift(label(frame,722,115,38,26,"List","heading"),frame,722,115)
  local planTitle=label(frame,178,115,225,26,"","heading")
  local planLabels={planTitle}
  for _,col in ipairs({{411,58,"Bags"},{470,123,"Purpose"},{594,121,"Cost per use"}}) do
    local f=label(frame,col[1],115,col[2],26,col[3],"heading")
    if col[1]==594 then f:SetJustifyH("RIGHT") end
    ui.shift(f,frame,col[1],115)
    planLabels[#planLabels+1]=f
  end
  local rows={}
  for i=1,12 do
    local row=place(CreateFrame("Button",nil,frame),frame,168,0,594,49)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    row.band=place(row:CreateTexture(nil,"BACKGROUND"),row,0,0,594,49)
    row.band:SetColorTexture(0,0,0,i%2==1 and .24 or .14)
    row.nameText=label(row,47,0,192,30,"","heading")
    row.level=label(row,243,0,56,30,"")
    row.bonus=label(row,302,0,123,30,"")
    row.bonus:SetWordWrap(false)
    row.cost=label(row,426,0,121,30,"")
    row.cost:SetJustifyH("RIGHT")
    ui.shift(row.cost,row,426,0)
    row.list=ui.shoppingBox(row,"buff")
    ui.shift(row.level,row,243,0)
    ui.shift(row.bonus,row,302,0)
    ui.stretch(row.nameText,192,30)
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
      GameTooltip:AddLine("Buy "..ns.money(self.data.quote.buy).."  /  "..ns.quoteAge(self.data.quote.buyAge),1,1,1,true)
      GameTooltip:AddLine("Craft "..ns.money(self.data.quote.craft).."  /  "..ns.quoteAge(self.data.quote.craftAge),1,1,1,true)
      if entry.recipe then
        GameTooltip:AddLine(ns.shoppingSelected(db,"buff",entry) and "Right-click to remove from Shopping" or "Right-click to save to Shopping")
      end
    end
    hover(row,buffTooltip)
    row.picture,row.iconHit=ui.iconButton(row,8,1,30,function() buffTooltip(row) end,
      function(_,mouseButton) row:GetScript("OnClick")(row,mouseButton) end)
    rows[i]=row
  end
  local function makeDetail()
    local section=place(CreateFrame("Frame",nil,frame),frame,168,0,594,131)
    local effect=label(section,9,0,576,17,"")
    local source=label(section,9,17,576,30,"","heading")
    local costs=label(section,9,47,576,17,"")
    local materials=label(section,9,65,576,17,"")
    local restrictions=label(section,9,111,576,18,"")
    for _,line in ipairs({effect,costs,materials,restrictions}) do line:SetWordWrap(false) end
    ui.stretch(section,594,131)
    ui.stretch(source,576,30)
    ui.stretch(effect,576,17)
    ui.stretch(costs,576,17)
    local reagentIcons={}
    for i=1,6 do
      local texture,hit=ui.iconButton(section,9+(i-1)*96,83,26,function(self) ns.materialTooltip(self.material) end)
      reagentIcons[i]={texture=texture,hit=hit,count=label(hit,31,0,62,26,"")}
    end
    local function render(row)
      local entry,quote=row.entry,row.quote
      local recipe=entry.recipe
      local warning=row.reason and "    |cffff9999"..row.reason.."|r" or ""
      local badge=row.valueGain and "|cff79ea9bValue|r    " or row.best and "|cffffd15cBest now|r    " or ""
      effect:SetText(badge..row.description..warning)
      local ownership=entry.profession and recipe and ns.recipeOwnership(entry.profession,recipe[1])
      local craftRequirement=entry.skill and (ns.professionNames[entry.profession].." "..entry.skill.."   /   ") or ""
      local batch=entry.yield and entry.yield>1 and ("Makes "..entry.yield.."   /   ") or ""
      source:SetText(craftRequirement..batch..(entry.source or "Source under review"))
      local hourly=ns.hourlyCost(quote.buy,entry)
      local buy="Buy  "..ns.coins(quote.buy)
      local craft=(recipe and recipe.quest and "Turn-in  " or "Craft  ")..ns.coins(quote.craft)
      if not quote.craft and quote.craftTotal then craft="Batch  "..ns.money(quote.craftTotal).." (yield unknown)" end
      local upkeep=hourly and "      Buy per hour  "..ns.money(hourly) or ""
      costs:SetText(entry.spell and "Class spell" or (buy.."      "..craft..upkeep))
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

      materials:SetText((entry.item and "In bags: "..tostring(quote.held or "?") or "")
        ..(quote.materials and "     Bags / needed" or "")..(ownership and "     "..ownership or ""))
      restrictions:SetText(extra)
    end
    return {frame=section,render=render}
  end
  local sections={makeDetail(),makeDetail(),makeDetail(),makeDetail()}
  local note=label(frame,178,479,570,18,"")
  note:SetWordWrap(false)
  ui.stretch(note,570,18)
  local upgrade=place(CreateFrame("Button",nil,frame),frame,174,477,580,22)
  ui.bottom(upgrade,frame,174,477)
  upgrade:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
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
  jump:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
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
    page,selected=1,nil
  end
  local _,scrollBounds=ui.scrollBar(frame,function(position) page=position refresh() end)
  function view:populate(query,level,spec,weapon,class,equipped)
    local results={}
    local weights,weightSource=ns.weightProfile(class,spec,level)
    local plan=category=="For You"
    local raid=level and level>=60
    toggle:SetShown(not plan)
    for _,h in pairs(headers) do h:SetShown(not plan) end
    for _,f in ipairs(planLabels) do f:SetShown(plan) end
    planTitle:SetText(raid and "Raid essentials" or "Leveling picks")
    local foodOnly=category=="XP Food"
    local other=category=="By type"
    local dropdown=foodOnly or other
    local options=other and {"All types",unpack(ns.effectTypes)} or stats
    statButton:SetShown(dropdown)
    if dropdown then
      statMenu:SetSize(188,12+#options*25)
      for i,control in ipairs(statOptions) do
        control:SetShown(options[i]~=nil)
        control.caption:SetText(options[i] or "")
      end
    end
    headers.bonus.arrow:ClearAllPoints()
    headers.bonus.arrow:SetPoint("TOPLEFT",headers.bonus,"TOPLEFT",dropdown and 84 or 108,-6)
    headers.bonus:SetSize(dropdown and 99 or 123,26)
    headers.bonus.caption:SetSize(dropdown and 85 or 123,26)
    headers.bonus.caption:SetText(other and (otherType or "Type") or foodOnly and stat and "Stat *" or "Bonus / type")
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
        if ((other and (not otherType or family==otherType)) or ns.matchesPurpose(entry,category))
          and (not foodOnly or not stat or ns.effectStats(entry,weights)[stat]) and (not eligible or state=="Usable") and (not recommended or guide)
          and ns.matchesQuery(query,entry.name.." "..family.." "..ns.consumableEffect(entry).." "..(entry.source or "")) then
          local description=entry.effectEdited and ns.consumableEffect(entry) or foodOnly and entry.xp and ("+"..entry.xp.."% kill XP for "..(entry.duration/60).." min") or ns.consumableEffect(entry)
          local score=ns.consumableScore(entry,weights)
          results[#results+1]={score=score,weightSource=weightSource,description=description,entry=entry,quote=ns.consumableQuote(entry),reason=reason,state=state,guide=guide}
        end
      end
    end
    for _,r in ipairs(results) do r.profile=weights end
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
    local pick=ns.bestConsumable(results,category,priceMode,stat)
    jump.pick=pick
    jump:SetShown(pick~=nil)
    local applied={}
    if other and otherType then applied[#applied+1]=otherType end
    if foodOnly and stat then applied[#applied+1]=stat end
    if eligible then applied[#applied+1]="Usable at level" end
    if recommended then applied[#applied+1]="Guide buffs only" end
    if sortKey=="stat" then applied[#applied+1]="Match spec" end
    active:SetText(plan and (raid and "Level 60 PvE" or "Value when priced") or table.concat(applied,"\n",1,math.min(3,#applied)))
    toggle.caption:SetText(#applied>0 and "Filters ("..#applied..")" or "Filters")
    profileSort.caption:SetText(sortKey=="stat" and "[ Match spec ]" or "Match spec")
    for key,control in pairs(headers) do control:mark(key==sortKey,descending) end
    if not plan then ns.sortConsumables(results,sortKey=="cost" and priceMode or sortKey,spec,class,descending,weights) end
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
    for name,control in pairs(categoryButtons) do control:select(name==category) end
    local open=false
    for i,row in ipairs(rows) do
      row.data=i<=count and results[first+i-1] or nil
      if row.data and row.data.entry==selected then open=true end
    end
    if not open then selected=nil end
    for _,section in ipairs(sections) do section.frame:Hide() end
    local y,detailIndex=145,0
    for rowNumber,row in ipairs(rows) do
      local data=row.data
      row:SetShown(data~=nil)
      if data then
        local entry=data.entry
        local height=(open or full) and 33 or 53
        row.band:SetSize(db.browserWidth-196,height-1)
        row:SetSize(db.browserWidth-196,height)
        move(row,frame,168,y)
        local texture=entry.item and ns.itemIcon(entry.item)
        local spellTexture=C_Spell and C_Spell.GetSpellTexture or GetSpellTexture
        if entry.spell and spellTexture then texture=spellTexture(entry.spell) end
        row.picture:SetTexture(texture or "Interface\\Icons\\INV_Misc_Food_15")
        row.list:bind(entry.item and entry.recipe and entry or nil)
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
        row.bonus:SetText(data.purpose or (other and entry.model and entry.model.family) or entry.stat and ns.foodBonus(entry) or ns.consumableGroup(entry))
        row.cost:SetText(entry.spell and "Trainer spell" or entry.bound and priceMode=="buy" and "Bound" or ns.coins(data.quote[priceMode]))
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
          y=y+131
        end
      end
    end
    local position=first.."-"..math.min(first+count-1,#results).." of "..#results.." items"
    status:SetText(#results==0 and "No matching consumables." or position)
    if pick then
      local bonus=foodOnly and ns.foodBonus(pick.entry) or pick.entry.effect
      local price=pick.quote[priceMode]
      local scope=(query~="" or recommended or (foodOnly and stat)) and "Best match" or "Best now"
      note:SetText("|cffffd15c"..scope.."  /  Lv "..level.."|r    "..pick.entry.name.."    "..bonus
        ..(price and ("    "..ns.coins(price)) or ""))
    elseif plan then
      note:SetText(raid and "General raid picks. Hover for stacking rules and potion alternatives."
        or "Green picks keep 60%+ benefit at 25%+ better value. Quotes up to 3 days old.")
    elseif foodOnly and stat then
      note:SetText("XP food    /    "..stat.."     Choose All stats from the bonus dropdown to clear.")
    elseif ns.marketAvailable() then
      note:SetText("Check List or right-click a recipe to save its materials to Shopping.")
    else
      note:SetText("Open the auction house and click Scan auctions to collect prices.")
    end
  end
  return view
end
