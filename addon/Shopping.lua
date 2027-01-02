local _,ns=...

local function keyFor(kind,entry)
  if kind=="enchant" then return "e:"..entry[3].."|"..entry[5] end
  if entry.recipe and entry.item then return "b:"..entry.item end
end

local function getList(db)
  if type(db.shopping)~="table" then db.shopping={} end
  return db.shopping
end

-- Existing b: records count crafts. New targets count physical items, never charges.
local function savedKey(list,e)
  if not e.item then return end
  for _,prefix in ipairs({"f:","c:","b:"}) do
    local key=prefix..e.item
    if list[key] then return key end
  end
end

function ns.shoppingMethod(e,mode)
  if not e.item or e.spell or (ns.hiddenBuff and ns.hiddenBuff(e)) then return end
  if (mode=="craft" or e.bound) and e.recipe then
    if e.yield and e.yield>0 and not e.recipe.quest then return "c:","Craft" end
    return "b:",e.recipe.quest and "Turn-in" or "Recipe"
  end
  if not e.bound then return "f:","Buy" end
end

function ns.shoppingSelected(db,kind,entry)
  local list=getList(db)
  if kind=="buff" then return savedKey(list,entry)~=nil end
  return list[keyFor(kind,entry)]~=nil
end

function ns.toggleShopping(db,kind,entry,mode)
  local list=getList(db)
  local key
  if kind=="buff" then
    key=savedKey(list,entry)
    if not key then
      local prefix=ns.shoppingMethod(entry,mode)
      if not prefix then return false end
      key=prefix..entry.item
    end
  else key=keyFor(kind,entry) end
  if not key then return false end
  if list[key] then list[key]=nil return false end
  list[key]=1
  return true
end

function ns.switchShoppingMethod(db,row)
  local e=row.entry
  if not e or not row.switchable then return end
  local list=getList(db)
  local key=(row.method=="Buy" and "c:" or "f:")..e.item
  if list[row.key] and not list[key] then list[key],list[row.key]=list[row.key],nil end
end

function ns.addRecommendedRecipes(db,rows,mode)
  local list=getList(db)
  local added,saved,skipped=0,0,0
  for _,row in ipairs(rows) do
    local e=row.entry
    local prefix=mode and ns.shoppingMethod(e,mode)
    local key
    if prefix then key=prefix..e.item elseif not mode then key=keyFor("buff",e) end
    if savedKey(list,e) then saved=saved+1
    elseif key then list[key]=1 added=added+1
    else skipped=skipped+1 end
  end
  return added,saved,skipped
end

function ns.changeShoppingQuantity(db,key,delta)
  local list=getList(db)
  local quantity=tonumber(list[key])
  if not quantity then return end
  quantity=math.min(99,math.floor(quantity)+delta)
  list[key]=quantity>0 and quantity or nil
end

function ns.shoppingDetails(db)
  local list=getList(db)
  local recipes,materials,byItem,visited={},{},{},{}
  local reserved={}
  local function readRecipe(key,name,materialList,units,detail)
    if visited[key] then return end
    visited[key]=true
    local quantity=tonumber(list[key])
    if not quantity or quantity~=quantity or quantity<1 then return end
    quantity=math.min(99,math.floor(quantity))
    local row=detail or {method="Recipe"}
    row.key,row.name,row.quantity,row.missing=key,name,quantity,not materialList
    recipes[#recipes+1]=row
    if units==0 then return end
    for _,material in ipairs(materialList or {}) do
      local total=byItem[material.id]
      if not total then
        total={id=material.id,name=material.name,qty=0,held=material.held,price=material.price,
          age=material.age,icon=material.icon,nonmarket=material.nonmarket}
        byItem[material.id]=total
        materials[#materials+1]=total
      end
      total.qty=total.qty+(units or quantity)*material.qty
      total.nonmarket=total.nonmarket or material.nonmarket
    end
  end
  for _,row in ipairs(ns.rows) do
    local key=keyFor("enchant",row)
    if list[key] and not visited[key] then
      local _,_,reagents=ns.quote(row)
      readRecipe(key,ns.displayName(row).." ("..row[3]..")",reagents)
    end
  end
  for _,entry in ipairs(ns.consumables) do
    local key=savedKey(list,entry)
    local qty=key and tonumber(list[key])
    if qty and qty>=1 and not visited[key] then
      qty=math.min(99,math.floor(qty))
      local prefix=key:sub(1,2)
      if prefix=="b:" and entry.recipe then
        local _,_,reagents=ns.quoteRecipe(entry.recipe)
        readRecipe(key,entry.name,reagents,nil,{method=entry.recipe.quest and "Turn-in" or "Recipe"})
      elseif (prefix=="f:" and not entry.bound) or (prefix=="c:" and ns.shoppingMethod(entry,"craft")=="c:") then
        local buy=prefix=="f:"
        local held=ns.itemCount(entry.item)
        local short=held and math.max(0,qty-held)
        local canCraft=ns.shoppingMethod(entry,"craft")=="c:"
        local batches=canCraft and short and math.ceil(short/entry.yield)
        local price,age=ns.itemQuote(entry.item)
        local craft,_,inputs,craftAge,partial=ns.quoteRecipe(entry.recipe)
        local detail={method=buy and "Buy" or "Craft",entry=entry,switchable=canCraft and not entry.bound,
          held=held,short=short,batches=batches,buyCost=price and short and price*short,
          craftCost=craft and batches and (craft+(entry.recipe.fee or 0))*batches,
          buyAge=age,craftAge=not partial and craftAge or nil}
        if buy then
          readRecipe(key,entry.name,{{id=entry.item,name=entry.name,held=held,qty=1,
            price=price,age=ns.quoteAge(age),icon=ns.itemIcon(entry.item)}},qty,detail)
        else
          if held then reserved[entry.item]=math.min(held,qty) end
          readRecipe(key,entry.name,batches and inputs or nil,batches,detail)
        end
      end
    end
  end
  for key,quantity in pairs(list) do
    if type(key)=="string" and type(quantity)=="number" and quantity>=1 and not visited[key] then
      recipes[#recipes+1]={key=key,name=key,quantity=math.min(99,math.floor(quantity)),missing=true}
    end
  end
  table.sort(recipes,function(a,b)
    if a.name==b.name then return a.key<b.key end
    return a.name<b.name
  end)
  table.sort(materials,function(a,b)
    if a.name==b.name then return a.id<b.id end
    return a.name<b.name
  end)
  for _,material in ipairs(materials) do
    if material.held then material.held=math.max(0,material.held-(reserved[material.id] or 0)) end
    if material.held then material.short=math.max(0,material.qty-material.held) end
  end
  return recipes,materials
end

function ns.shoppingText(materials)
  local lines={}
  for _,material in ipairs(materials) do
    if material.short~=0 then
      local amount=material.short or material.qty
      local detail=material.nonmarket or (material.short==nil and "bag count unavailable" or nil)
      lines[#lines+1]=amount.." x "..material.name..(detail and (" ("..detail..")") or "")
    end
  end
  return table.concat(lines,"\n")
end

function ns.shoppingCosts(materials)
  local full,short,fullKnown,shortKnown,marketCount=0,0,true,true,0
  for _,material in ipairs(materials) do
    if not material.nonmarket then
      marketCount=marketCount+1
      if material.price then full=full+material.price*material.qty else fullKnown=false end
      if material.short~=nil then
        if material.short>0 then
          if material.price then short=short+material.price*material.short else shortKnown=false end
        end
      else
        shortKnown=false
      end
    end
  end
  if marketCount==0 then return end
  return fullKnown and full or nil,shortKnown and short or nil,marketCount
end

function ns.auctionatorShoppingExport(materials)
  local encode=Auctionator and Auctionator.Search and Auctionator.Search.ReconstituteAdvancedSearch
  if type(encode)~="function" then return end
  local terms,skipped={},0
  for _,material in ipairs(materials) do
    if not material.nonmarket and material.short~=0 then
      local name=material.name
      if material.short and not name:match("^Item #") and not name:find('[%^;\r\n"]') then
        local ok,term=pcall(encode,{searchString=name,isExact=true,quantity=material.short})
        if ok and type(term)=="string" and term~="" and not term:find("[%^\r\n]") then
          terms[#terms+1]=term
        else
          skipped=skipped+1
        end
      else
        skipped=skipped+1
      end
    end
  end
  if #terms>0 then return "EE Missing Reagents^"..table.concat(terms,"^"),skipped end
end

-- Use Auctionator's temporary result list. No purchases or persistent list writes.
function ns.searchMissing(materials)
  local api=Auctionator and Auctionator.API and Auctionator.API.v1
  if not api or not (api.MultiSearchAdvanced or api.MultiSearchExact) then
    return false,"Auctionator unavailable. Use Copy missing."
  end
  if not ((AuctionHouseFrame and AuctionHouseFrame:IsShown()) or (AuctionFrame and AuctionFrame:IsShown())) then
    return false,"Open the Auction House first."
  end
  local terms,skipped={},0
  for _,m in ipairs(materials) do
    if not m.nonmarket and m.short~=0 then
      if m.short and m.short>0 and m.name and m.name~="" and not m.name:match("^Item #") and not m.name:find('[%^;%c"]') then
        terms[#terms+1]=api.MultiSearchAdvanced and {searchString=m.name,isExact=true,quantity=m.short} or m.name
      else skipped=skipped+1 end
    end
  end
  if #terms==0 then return false,skipped>0 and "Waiting for item names or bag counts." or "No tradable items missing." end
  local ok,result=pcall(api.MultiSearchAdvanced or api.MultiSearchExact,"EnchantmentsAndEnhancements",terms)
  if not ok or result==false then return false,"Search unavailable. Try Copy missing." end
  return true,skipped>0 and ("Skipped "..skipped.." unresolved items.") or nil
end
