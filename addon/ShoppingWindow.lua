local _,ns=...

function ns.createShoppingWindow(parent,ui,db,refresh)
  local place,label,button=ui.place,ui.label,ui.button
  local frame=place(CreateFrame("Frame",nil,parent),parent,0,103,785,444)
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
  local instruction=label(frame,32,367,710,25,"Right-click an enchantment or craftable buff to save it.")
  local recipes,materials={},{}
  local function visibleRow(y)
    return place(CreateFrame("Frame",nil,frame),frame,0,y,760,26)
  end
  for i=1,recipeSize do
    local row=visibleRow(36+(i-1)*28)
    row.name=label(row,32,0,165,26,"")
    row.name:SetWordWrap(false)
    row.qty=label(row,227,0,30,26,"")
    button(row,196,0,26,"-",function() ns.changeShoppingQuantity(db,row.key,-1) refresh() end)
    button(row,258,0,26,"+",function() ns.changeShoppingQuantity(db,row.key,1) refresh() end)
    recipes[i]=row
  end
  for i=1,materialSize do
    local row=visibleRow(34+(i-1)*25)
    local texture,hit=ui.iconButton(row,329,3,20,function(self) ns.materialTooltip(self.material) end)
    row.icon,row.hit=texture,hit
    row.name=label(row,357,0,255,25,"")
    row.count=label(row,640,0,105,25,"")
    materials[i]=row
  end
  local recipePrev=button(frame,32,268,98,"Previous",function() recipePage=recipePage-1 refresh() end)
  local recipeNext=button(frame,182,268,102,"Next",function() recipePage=recipePage+1 refresh() end)
  local materialPrev=button(frame,329,338,96,"Previous",function() materialPage=materialPage-1 refresh() end)
  local materialNext=button(frame,642,338,103,"Next",function() materialPage=materialPage+1 refresh() end)
  local recipeCount=label(frame,138,268,42,26,"")
  local materialCount=label(frame,452,338,164,26,"")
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
  ui.hover(auctionatorCopy,function()
    GameTooltip:AddLine("Copy the text, then paste it into Auctionator Shopping's import.",1,1,1,true)
    GameTooltip:AddLine("Import updates the EE Missing Reagents list. Only missing tradable ingredients with a known bag count are included.",1,1,1,true)
    if skipped>0 then GameTooltip:AddLine(skipped.." market reagent types skipped",1,.7,.4,true) end
  end)
  return {frame=frame,render=function()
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
    local lastRecipe=math.max(1,math.ceil(#saved/recipeSize))
    local lastMaterial=math.max(1,math.ceil(#combined/materialSize))
    recipePage=math.min(lastRecipe,math.max(1,recipePage))
    materialPage=math.min(lastMaterial,math.max(1,materialPage))
    for i,row in ipairs(recipes) do
      local entry=saved[(recipePage-1)*recipeSize+i]
      row:SetShown(entry~=nil)
      if entry then
        row.key=entry.key
        row.name:SetText(entry.missing and (entry.name.." (unavailable)") or entry.name)
        row.qty:SetText(tostring(entry.quantity))
      end
    end
    for i,row in ipairs(materials) do
      local material=combined[(materialPage-1)*materialSize+i]
      row:SetShown(material~=nil)
      if material then
        row.hit.material=material
        row.icon:SetTexture(material.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        row.name:SetText(material.name)
        local color=material.short==0 and "80df88" or material.short and "ff8888" or "bbbbbb"
        row.count:SetText("|cff"..color..(material.held or "?").."/"..material.qty.."|r")
      end
    end
    recipePrev:SetEnabled(recipePage>1)
    recipeNext:SetEnabled(recipePage<lastRecipe)
    materialPrev:SetEnabled(materialPage>1)
    materialNext:SetEnabled(materialPage<lastMaterial)
    recipeCount:SetText(recipePage.."/"..lastRecipe)
    materialCount:SetText(materialPage.."/"..lastMaterial)
    exportText=ns.shoppingText(combined)
    copy:SetEnabled(exportText~="")
    auctionatorText,skipped=ns.auctionatorShoppingExport(combined)
    skipped=skipped or 0
    auctionatorCopy:SetEnabled(auctionatorText~=nil)
    if exportText=="" then export:Hide() end
    local fullCost,missingCost,marketCount=ns.shoppingCosts(combined)
    costs:SetText(marketCount and ("All market reagents: "..ns.money(fullCost).."\nMissing market reagents: "..ns.money(missingCost)) or "")
    instruction:SetText(#saved==0 and "Right-click an enchantment or craftable buff to save it."
      or "Quantities count crafts or turn-ins. Press Ctrl+C after selecting Copy missing.")
  end}
end
