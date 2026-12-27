local _,ns=...

function ns.createShoppingWindow(parent,ui,db,refresh)
  local place,label,button=ui.place,ui.label,ui.button
  local frame=place(CreateFrame("Frame",nil,parent),parent,0,103,785,444)
  ui.panel(frame,785,444)
  frame:Hide()
  local recipePage,materialPage=1,1
  local recipeSize,materialSize=8,12
  local recipesReverse,materialKey,materialsReverse=false,"name",false
  local recipeHeader=ui.column(frame,32,262,"Saved recipes",function()
    recipesReverse,recipePage=not recipesReverse,1
    refresh()
  end,6)
  local function sortMaterials(key)
    materialsReverse=materialKey==key and not materialsReverse
    materialKey,materialPage=key,1
    refresh()
  end
  local materialHeader=ui.column(frame,329,290,"Combined materials",function() sortMaterials("name") end,6)
  local countHeader=ui.column(frame,630,125,"Bags / needed",function() sortMaterials("short") end,6)
  ui.hover(countHeader,function() GameTooltip:AddLine("Sort by quantity missing from your bags.") end)
  local instruction=label(frame,32,367,710,25,"Use the List checkbox or right-click a recipe to save it here.")
  local recipes,materials={},{}
  local function visibleRow(y)
    return place(CreateFrame("Frame",nil,frame),frame,0,y,760,26)
  end
  for i=1,19 do
    local row=visibleRow(36+(i-1)*28)
    row.name=label(row,32,0,165,26,"")
    row.name:SetWordWrap(false)
    row.qty=label(row,227,0,30,26,"")
    button(row,196,0,26,"-",function() ns.changeShoppingQuantity(db,row.key,-1) refresh() end)
    button(row,258,0,26,"+",function() ns.changeShoppingQuantity(db,row.key,1) refresh() end)
    recipes[i]=row
  end
  for i=1,25 do
    local row=visibleRow(34+(i-1)*25)
    local texture,hit=ui.iconButton(row,329,3,20,function(self) ns.materialTooltip(self.material) end)
    row.icon,row.hit=texture,hit
    row.name=label(row,357,0,255,25,"")
    row.count=label(row,640,0,105,25,"")
    ui.shift(row.count,row,640,0)
    ui.stretch(row.name,255,25)
    ui.stretch(row,760,26)
    materials[i]=row
  end
  local _,recipeBounds=ui.scrollBar(frame,function(index) recipePage=index refresh() end,293,37,219)
  local _,materialBounds=ui.scrollBar(frame,function(index) materialPage=index refresh() end,758,36,296)
  local recipeCount=label(frame,32,268,234,26,"")
  local materialCount=label(frame,329,338,320,26,"")
  local function wheel(delta)
    local focus=GetMouseFocus and GetMouseFocus()
    local left=recipeHeader.IsMouseOver and recipeHeader:IsMouseOver()
    for _,row in ipairs(recipes) do
      if row:IsShown() and (row==focus or (row.IsMouseOver and row:IsMouseOver())) then left=true break end
    end
    if left then recipePage=recipePage+delta else materialPage=materialPage+delta end
    refresh()
  end
  local costs=label(frame,32,306,280,46,"")
  local export=place(CreateFrame("EditBox",nil,frame,"InputBoxTemplate"),frame,336,397,410,25)
  export:SetAutoFocus(false)
  export:Hide()
  export:SetScript("OnEscapePressed",function(self) self:ClearFocus() self:Hide() end)
  local exportText,auctionatorText,skipped="",nil,0
  local function edit(text)
    export:SetText(text)
    export:SetShown(true)
    export:SetFocus()
    export:HighlightText()
  end
  local copy=button(frame,32,397,122,"Copy missing",function() edit(exportText:gsub("\n",", ")) end)
  local auctionatorCopy=button(frame,163,397,160,"Auctionator export",function() edit(auctionatorText) end)
  ui.bottom(recipeCount,frame,32,268)
  ui.bottom(materialCount,frame,329,338)
  ui.bottom(costs,frame,32,306)
  ui.bottom(instruction,frame,32,367)
  ui.bottom(export,frame,336,397)
  ui.bottom(copy,frame,32,397)
  ui.bottom(auctionatorCopy,frame,163,397)
  ui.hover(auctionatorCopy,function()
    GameTooltip:AddLine("Copy the text, then paste it into Auctionator Shopping's import.",1,1,1,true)
    GameTooltip:AddLine("Import updates the EE Missing Reagents list. Only missing tradable ingredients with a known bag count are included.",1,1,1,true)
    if skipped>0 then GameTooltip:AddLine(skipped.." market reagent types skipped",1,.7,.4,true) end
  end)
  return {frame=frame,scroll=wheel,render=function()
    local saved,combined=ns.shoppingDetails(db)
    recipeHeader:mark(true,recipesReverse)
    materialHeader:mark(materialKey=="name",materialsReverse)
    countHeader:mark(materialKey=="short",materialsReverse)
    if recipesReverse then
      table.sort(saved,function(a,b)
        if a.name==b.name then return a.key>b.key end
        return a.name>b.name
      end)
    end
    table.sort(combined,function(a,b)
      local x,y=a[materialKey],b[materialKey]
      if x~=y then
        if x==nil then return false end
        if y==nil then return true end
        if materialsReverse then return x>y end
        return x<y
      end
      if a.name==b.name then return a.id<b.id end
      return a.name<b.name
    end)
    local extra=(db.detailRows-2)*164
    recipeSize=8+math.floor(extra/28)
    materialSize=12+math.floor(extra/25)
    local lastRecipe=math.max(1,#saved-recipeSize+1)
    local lastMaterial=math.max(1,#combined-materialSize+1)
    recipePage=math.min(lastRecipe,math.max(1,recipePage))
    materialPage=math.min(lastMaterial,math.max(1,materialPage))
    for i,row in ipairs(recipes) do
      local entry=i<=recipeSize and saved[recipePage-1+i] or nil
      row:SetShown(entry~=nil)
      if entry then
        row.key=entry.key
        row.name:SetText(entry.missing and (entry.name.." (unavailable)") or entry.name)
        row.qty:SetText(tostring(entry.quantity))
      end
    end
    for i,row in ipairs(materials) do
      local material=i<=materialSize and combined[materialPage-1+i] or nil
      row:SetShown(material~=nil)
      if material then
        row.hit.material=material
        row.icon:SetTexture(material.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        row.name:SetText(material.name)
        local color=material.short==0 and "80df88" or material.short and "ff8888" or "bbbbbb"
        row.count:SetText("|cff"..color..(material.held or "?").."/"..material.qty.."|r")
      end
    end
    recipeBounds(recipePage,lastRecipe,true)
    materialBounds(materialPage,lastMaterial,true)
    local function count(first,size,total)
      if total==0 then return "" end
      return first.."-"..math.min(total,first+size-1).." of "..total
    end
    recipeCount:SetText(count(recipePage,recipeSize,#saved))
    materialCount:SetText(count(materialPage,materialSize,#combined))
    exportText=ns.shoppingText(combined)
    copy:SetEnabled(exportText~="")
    auctionatorText,skipped=ns.auctionatorShoppingExport(combined)
    skipped=skipped or 0
    auctionatorCopy:SetEnabled(auctionatorText~=nil)
    if exportText=="" then export:Hide() end
    local fullCost,missingCost,marketCount=ns.shoppingCosts(combined)
    costs:SetText(marketCount and ("All market reagents: "..ns.money(fullCost).."\nMissing market reagents: "..ns.money(missingCost)) or "")
    instruction:SetText(#saved==0 and "Use the List checkbox or right-click a recipe to save it here."
      or "Quantities count crafts or turn-ins. Press Ctrl+C after selecting Copy missing.")
  end}
end
