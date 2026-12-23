local _,ns=...

function ns.createConsumableWindow(parent,ui,db,refresh)
  local place,label,button,icon,hover,move=ui.place,ui.label,ui.button,ui.icon,ui.hover,ui.move
  local frame=place(CreateFrame("Frame",nil,parent),parent,0,0,785,548)
  frame:Hide()
  local view={frame=frame}
  local category,eligible,page,selected="All",true,1,nil
  local recommended=false
  local modes={
    {key="buy",label="Buy: Low to high"},
    {key="craft",label="Craft: Low to high"},
    {key="stat",label="Sort: Matching stat"},
  }
  local mode=1
  local full=db.foodFullDetails==true
  local categories={"All","XP Food","Potions","Weapon Buffs","Other Buffs"}
  local categoryButtons={}
  for i,name in ipairs(categories) do
    categoryButtons[name]=button(frame,24,112+(i-1)*30,131,name,function()
      category,page,selected=name,1,nil
      refresh()
    end)
  end
  local eligibility=button(frame,24,270,131,"Usable at level",function(self)
    eligible=not eligible
    self.caption:SetText(eligible and "Usable at level" or "Any eligibility")
    page,selected=1,nil
    refresh()
  end)
  hover(eligibility,function()
    GameTooltip:AddLine("Usable at level filters out locked and unverified requirements.",1,1,1,true)
    GameTooltip:AddLine("Select Any eligibility to browse all entries.",1,1,1,true)
  end)
  button(frame,24,300,131,"Guide buffs: All",function(self)
    recommended=not recommended
    self.caption:SetText(recommended and "Guide buffs: Only" or "Guide buffs: All")
    page,selected=1,nil
    refresh()
  end)
  local sort=button(frame,426,69,150,modes[1].label,function(self)
    mode=mode%#modes+1
    self.caption:SetText(modes[mode].label)
    page=1
    refresh()
  end)
  hover(sort,function()
    GameTooltip:AddLine("Buy uses the finished item quote. Craft uses priced ingredients and verified output.",1,1,1,true)
    GameTooltip:AddLine("Matching stat uses the selected specialization's preferences.",1,1,1,true)
  end)
  label(frame,224,119,352,22,"Consumable","heading")
  label(frame,578,119,175,22,"Cost per use","heading")
  local rows={}
  for i=1,6 do
    local row=place(CreateFrame("Button",nil,frame),frame,168,0,594,49)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    row.nameText=label(row,56,0,341,26,"","heading")
    row.cost=label(row,410,0,175,26,"")
    row.effect=label(row,56,25,531,22,"")
    row:RegisterForClicks("LeftButtonUp","RightButtonUp")
    row:SetScript("OnClick",function(self,mouseButton)
      if mouseButton=="RightButton" then
        ns.toggleShopping(db,"buff",self.data.entry)
        GameTooltip:Hide()
        refresh()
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
      if self.data.reason then GameTooltip:AddLine(self.data.reason,1,.55,.55,true) end
      if entry.skill then GameTooltip:AddLine(ns.professionNames[entry.profession].." "..entry.skill,1,.9,.75,true) end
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
    row.picture,row.iconHit=ui.iconButton(row,9,3,25,function() buffTooltip(row) end,
      function(_,mouseButton) row:GetScript("OnClick")(row,mouseButton) end)
    rows[i]=row
  end
  local function makeDetail()
    local section=place(CreateFrame("Frame",nil,frame),frame,168,0,594,114)
    local effect=label(section,9,0,576,20,"")
    local source=label(section,9,20,576,28,"")
    local costs=label(section,9,47,576,26,"")
    local materials=label(section,9,74,576,18,"")
    local restrictions=label(section,174,92,405,19,"")
    local reagentIcons={}
    for i=1,6 do
      local texture,hit=ui.iconButton(section,9+(i-1)*26,92,19,function(self) ns.materialTooltip(self.material) end)
      reagentIcons[i]={texture=texture,hit=hit}
    end
    local function render(row)
      local entry,quote=row.entry,row.quote
      local recipe=entry.recipe
      local use=row.reason or ("Use level "..tostring(entry.level))
      local trigger=entry.xp and "  |  10 sec seated for Well Fed" or ""
      effect:SetText(ns.consumableEffect(entry).."  |  "..use..trigger)
      local ownership=entry.profession and recipe and ns.recipeOwnership(entry.profession,recipe[1])
      local craftRequirement=entry.skill and (ns.professionNames[entry.profession].." "..entry.skill.."  |  ") or ""
      source:SetText(craftRequirement..(entry.source or "Source under review")..(ownership and "\n"..ownership or ""))
      local hourly=ns.hourlyCost(quote.buy,entry)
      local buy="Buy "..ns.money(quote.buy).." ("..ns.quoteAge(quote.buyAge)..")"
      if hourly then buy=buy.."  /  "..ns.money(hourly).." per buff hour" end
      local craft="Craft "..ns.money(quote.craft)
      if quote.craft then craft=craft.." ("..ns.quoteAge(quote.craftAge)..")"
      elseif quote.craftTotal then craft="Craft total "..ns.money(quote.craftTotal).." (yield unverified)" end
      costs:SetText(buy.."  |  "..craft)
      for i,reagent in ipairs(reagentIcons) do
        local material=quote.materials and quote.materials[i]
        reagent.hit.material=material
        reagent.hit:SetShown(material~=nil)
        if material then
          reagent.texture:SetTexture(material.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        end
      end
      local extra=entry.restrictions or ""
      if entry.xp then extra="Well Fed replaces other food buffs." end
      local readiness=ns.materialReadiness(quote.materials)
      materials:SetText((entry.item and "In bags: "..tostring(quote.held or "?") or "")
        ..(readiness and "  |  "..readiness or ""))
      restrictions:SetText(extra)
    end
    return {frame=section,render=render}
  end
  local sections={makeDetail(),makeDetail()}
  local note=label(frame,178,479,570,18,"")
  local status=label(frame,178,505,223,24,"")
  button(frame,407,498,125,full and "Full Details" or "Compact",function(self)
    local anchor=selected or (rows[1].data and rows[1].data.entry)
    full=not full
    db.foodFullDetails=full
    self.caption:SetText(full and "Full Details" or "Compact")
    view.anchor=anchor
    refresh()
  end)
  function view:changePage(delta)
    page=page+delta
    refresh()
  end
  function view:resetPage()
    page,selected=1,nil
  end
  local prev=button(frame,540,498,100,"Previous",function() view:changePage(full and -2 or -1) end)
  local nextPage=button(frame,649,498,104,"Next",function() view:changePage(full and 2 or 1) end)
  local _,scrollBounds=ui.scrollBar(frame,function(position) page=position refresh() end)
  function view:populate(query,level,spec,weapon,class)
    local results={}
    for _,entry in ipairs(ns.consumables) do
      local state,reason=ns.consumableEligibility(entry,level,weapon,class)
      local guide=ns.guideBuff(entry,class,spec)
      if (category=="All" or entry.category==category) and (not eligible or state=="Usable") and (not recommended or guide)
        and ns.matchesQuery(query,entry.name.." "..entry.category.." "..ns.consumableEffect(entry).." "..(entry.source or "")) then
        results[#results+1]={entry=entry,quote=ns.consumableQuote(entry),reason=reason,state=state,guide=guide}
      end
    end
    ns.sortConsumables(results,modes[mode].key,spec,class)
    local count=full and 2 or #rows
    local lastPosition=math.max(1,full and (#results-count+1) or math.ceil(#results/count))
    if view.anchor then
      for i,result in ipairs(results) do
        if result.entry==view.anchor then page=full and i or math.ceil(i/count) break end
      end
      view.anchor=nil
    end
    page=math.max(1,math.min(page,lastPosition))
    local first=full and page or ((page-1)*count+1)
    scrollBounds(page,lastPosition,full)
    for name,control in pairs(categoryButtons) do
      control.caption:SetText(name==category and ("[ "..name.." ]") or name)
    end
    local open=false
    for i,row in ipairs(rows) do
      row.data=i<=count and results[first+i-1] or nil
      if row.data and row.data.entry==selected then open=true end
    end
    if not open then selected=nil end
    for _,section in ipairs(sections) do section.frame:Hide() end
    local y,detailIndex=145,0
    for _,row in ipairs(rows) do
      local data=row.data
      row:SetShown(data~=nil)
      if data then
        local entry=data.entry
        local height=open and not full and 29 or 49
        row:SetSize(594,height)
        move(row,frame,168,y)
        local texture=entry.item and ns.itemIcon(entry.item)
        local spellTexture=C_Spell and C_Spell.GetSpellTexture or GetSpellTexture
        if entry.spell and spellTexture then texture=spellTexture(entry.spell) end
        row.picture:SetTexture(texture or "Interface\\Icons\\INV_Misc_Food_15")
        row.nameText:SetText(entry.name..(data.state~="Usable" and ("  |cffff9999"..data.state.."|r") or ""))
        local usePrice=data.quote[modes[mode].key=="craft" and "craft" or "buy"]
        row.cost:SetText(entry.spell and "Trainer spell" or ns.money(usePrice))
        row.effect:SetShown(height>29)
        row.effect:SetText(ns.consumableEffect(entry))
        y=y+height
        if full or entry==selected then
          detailIndex=detailIndex+1
          local section=sections[detailIndex]
          move(section.frame,frame,168,y)
          section.frame:SetShown(true)
          section.render(data)
          y=y+114
        end
      end
    end
    local position=full and (first.."-"..math.min(first+count-1,#results).." of "..#results)
      or (#results.." items   "..page.." / "..lastPosition)
    status:SetText(#results==0 and "No matching consumables." or position)
    if ns.marketAvailable() then
      note:SetText("Hourly estimates assume continuous buff uptime. Prices come from the Auctionator cache.")
    else
      note:SetText("Auctionator unavailable. Sources and effects are still available.")
    end
    prev:SetEnabled(page>1)
    nextPage:SetEnabled(page<lastPosition)
  end
  return view
end
