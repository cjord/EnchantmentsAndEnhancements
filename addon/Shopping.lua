local _,ns=...

local function keyFor(kind,entry)
  if kind=="enchant" then return "e:"..entry[3].."|"..entry[5] end
  if entry.recipe and entry.item then return "b:"..entry.item end
end

local function getList(db)
  if type(db.shopping)~="table" then db.shopping={} end
  return db.shopping
end

function ns.shoppingSelected(db,kind,entry)
  return getList(db)[keyFor(kind,entry)]~=nil
end

function ns.toggleShopping(db,kind,entry)
  local key=keyFor(kind,entry)
  if not key then return false end
  local list=getList(db)
  if list[key] then list[key]=nil return false end
  list[key]=1
  return true
end

-- Add one craft per distinct recipe. Never toggle off an existing selection.
function ns.addRecommendedRecipes(db,rows)
  local list=getList(db)
  local added,saved,skipped=0,0,0
  for _,row in ipairs(rows) do
    local key=keyFor("buff",row.entry)
    if not key then skipped=skipped+1
    elseif list[key] then saved=saved+1
    else list[key]=1 added=added+1 end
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
  local function readRecipe(key,name,materialList)
    if visited[key] then return end
    visited[key]=true
    local quantity=tonumber(list[key])
    if not quantity or quantity~=quantity or quantity<1 then return end
    quantity=math.min(99,math.floor(quantity))
    recipes[#recipes+1]={key=key,name=name,quantity=quantity,missing=not materialList}
    for _,material in ipairs(materialList or {}) do
      local total=byItem[material.id]
      if not total then
        total={id=material.id,name=material.name,qty=0,held=material.held,price=material.price,
          age=material.age,icon=material.icon,nonmarket=material.nonmarket}
        byItem[material.id]=total
        materials[#materials+1]=total
      end
      total.qty=total.qty+quantity*material.qty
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
    local key=keyFor("buff",entry)
    if key and list[key] and not visited[key] then
      local _,_,reagents=ns.quoteRecipe(entry.recipe)
      readRecipe(key,entry.name,reagents)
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
