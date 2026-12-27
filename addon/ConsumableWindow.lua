local _,ns=...

function ns.createConsumableWindow(parent,ui,db,refresh)
  local place,label,button,icon,hover,move=ui.place,ui.label,ui.button,ui.icon,ui.hover,ui.move
  local frame=place(CreateFrame("Frame",nil,parent),parent,0,0,785,548)
  frame:Hide()
  local view={frame=frame}
  local category,eligible,page,selected="All",true,1,nil
  local recommended=false
  local priceMode,sortKey,descending="buy","cost",false
  local full=db.foodFullDetails==true
  local categories={"All","XP Food","All Potions","Healing","Mana","Offense","Defense","Weapon Buffs","Other Buffs"}
  local categoryButtons={}
  for i,name in ipairs(categories) do
    local child=i>=4 and i<=7
    categoryButtons[name]=button(frame,child and 36 or 24,112+(i-1)*30,child and 119 or 131,name,function()
      category,page,selected=name,1,nil
      refresh()
    end)
  end
  local eligibility=button(frame,24,390,131,"Usable at level",function(self)
    eligible=not eligible
    self.caption:SetText(eligible and "Usable at level" or "Any eligibility")
    page,selected=1,nil
    refresh()
  end)
  hover(eligibility,function()
    GameTooltip:AddLine("Usable at level filters out locked and unverified requirements.",1,1,1,true)
    GameTooltip:AddLine("Select Any eligibility to browse all entries.",1,1,1,true)
  end)
  button(frame,24,420,131,"Guide buffs: All",function(self)
    recommended=not recommended
    self.caption:SetText(recommended and "Guide buffs: Only" or "Guide buffs: All")
    page,selected=1,nil
    refresh()
  end)
  local profileSort=button(frame,24,450,131,"Match spec",function()
    sortKey,descending,page="stat",false,1
    refresh()
  end)
  hover(profileSort,function()
    GameTooltip:AddLine("Show the selected specialization's preferred food stats first.",1,1,1,true)
  end)
  local price=button(frame,426,69,150,"Prices: Buy",function(self)
    priceMode=priceMode=="buy" and "craft" or "buy"
    self.caption:SetText(priceMode=="buy" and "Prices: Buy" or "Prices: Craft")
    page=1
    refresh()
  end)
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
  header("bonus",470,147,"Bonus / type")
  header("cost",618,135,"Cost per use")
  headers.cost.caption:SetJustifyH("RIGHT")
  hover(headers.bonus,function()
    GameTooltip:AddLine("Group by stat or potion type. The strongest food in each group appears first. Click again to reverse.",1,1,1,true)
  end)
  local rows={}
  for i=1,6 do
    local row=place(CreateFrame("Button",nil,frame),frame,168,0,594,49)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    row.band=place(row:CreateTexture(nil,"BACKGROUND"),row,0,0,594,49)
    row.band:SetColorTexture(0,0,0,i%2==1 and .24 or .14)
    row.nameText=label(row,47,0,192,30,"","heading")
    row.level=label(row,243,0,56,30,"")
    row.bonus=label(row,302,0,145,30,"")
    row.bonus:SetWordWrap(false)
    row.cost=label(row,450,0,135,30,"")
    row.cost:SetJustifyH("RIGHT")
    row.effect=label(row,47,25,536,22,"")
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
    local reagentIcons={}
    for i=1,6 do
      local texture,hit=ui.iconButton(section,9+(i-1)*96,83,26,function(self) ns.materialTooltip(self.material) end)
      reagentIcons[i]={texture=texture,hit=hit,count=label(hit,31,0,62,26,"")}
    end
    local function render(row)
      local entry,quote=row.entry,row.quote
      local recipe=entry.recipe
      local warning=row.reason and "    |cffff9999"..row.reason.."|r" or ""
      effect:SetText(row.description..warning)
      local ownership=entry.profession and recipe and ns.recipeOwnership(entry.profession,recipe[1])
      local craftRequirement=entry.skill and (ns.professionNames[entry.profession].." "..entry.skill.."   /   ") or ""
      source:SetText(craftRequirement..(entry.source or "Source under review"))
      local hourly=ns.hourlyCost(quote.buy,entry)
      local buy="Buy  "..ns.money(quote.buy)
      local craft="Craft  "..ns.money(quote.craft)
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
      if entry.xp then extra="Sit for 10 sec. Well Fed replaces other food buffs." end
      local readiness=ns.materialReadiness(quote.materials)
      materials:SetText((entry.item and "In bags: "..tostring(quote.held or "?") or "")
        ..(readiness and "     Bags / needed     "..readiness or "")..(ownership and "     "..ownership or ""))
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
      if (category=="All" or entry.category==category or ns.consumableGroup(entry)==category
        or (category=="All Potions" and entry.category=="Potions")) and (not eligible or state=="Usable") and (not recommended or guide)
        and ns.matchesQuery(query,entry.name.." "..entry.category.." "..ns.consumableEffect(entry).." "..(entry.source or "")) then
        local description=entry.xp and ("+"..entry.xp.."% kill XP for "..(entry.duration/60).." min") or entry.effect
        results[#results+1]={description=description,entry=entry,quote=ns.consumableQuote(entry),reason=reason,state=state,guide=guide}
      end
    end
    profileSort.caption:SetText(sortKey=="stat" and "[ Match spec ]" or "Match spec")
    for key,control in pairs(headers) do control:mark(key==sortKey,descending) end
    ns.sortConsumables(results,sortKey=="cost" and priceMode or sortKey,spec,class,descending)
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
      control:SetBackdropBorderColor(name==category and 1 or .48,name==category and .81 or .4,name==category and .24 or .31)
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
        local height=(open or full) and 33 or 53
        row.band:SetSize(594,height-1)
        row:SetSize(594,height)
        move(row,frame,168,y)
        local texture=entry.item and ns.itemIcon(entry.item)
        local spellTexture=C_Spell and C_Spell.GetSpellTexture or GetSpellTexture
        if entry.spell and spellTexture then texture=spellTexture(entry.spell) end
        row.picture:SetTexture(texture or "Interface\\Icons\\INV_Misc_Food_15")
        row.nameText:SetText(entry.name)
        local required=tostring(entry.level or "?")
        row.level:SetText(data.state=="Usable" and required or "|cffff9999"..required.." !|r")
        row.bonus:SetText(entry.stat and ("+"..entry.value.." "..entry.stat) or ns.consumableGroup(entry))
        row.cost:SetText(entry.spell and "Trainer spell" or ns.money(data.quote[priceMode]))
        row.effect:SetShown(height>33)
        row.effect:SetText(data.description..(data.reason and "   |cffff9999"..data.reason.."|r" or ""))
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
    local position=full and (first.."-"..math.min(first+count-1,#results).." of "..#results)
      or (#results.." items   "..page.." / "..lastPosition)
    status:SetText(#results==0 and "No matching consumables." or position)
    if ns.marketAvailable() then
      note:SetText("Hover for quote age and materials. Right-click a recipe to add it to Shopping.")
    else
      note:SetText("Auctionator unavailable. Sources and effects are still available.")
    end
    prev:SetEnabled(page>1)
    nextPage:SetEnabled(page<lastPosition)
  end
  return view
end
