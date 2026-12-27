local _,ns=...
local professions={[333]="Enchanting",[165]="Leatherworking",[185]="Cooking",[171]="Alchemy",[164]="Blacksmithing",[129]="First Aid",[202]="Engineering"}
local cacheSchema=1

local function call(fn,...)
  if type(fn)~="function" then return end
  local ok,result=pcall(fn,...)
  if ok then return result end
end

local function build()
  if GetBuildInfo then return select(2,GetBuildInfo()) end
  return "unknown"
end

local function recipeCache(create)
  if type(EEPreferences)~="table" then
    if not create then return end
    EEPreferences={}
  end
  local cache=EEPreferences.recipeKnowledge
  local clientBuild=build()
  if type(cache)~="table" or cache.schema~=cacheSchema or cache.build~=clientBuild
    or type(cache.professions)~="table" then
    if not create then return end
    cache={schema=cacheSchema,build=clientBuild,professions={}}
    EEPreferences.recipeKnowledge=cache
  end
  return cache.professions
end

function ns.scanRecipes(api)
  if not api or call(api.IsTradeSkillReady)~=true then return end
  -- Treat an indeterminate link/guild state as unsafe for a personal cache.
  if call(api.IsTradeSkillLinked)~=false or call(api.IsTradeSkillGuild)~=false then return end
  local info=call(api.GetBaseProfessionInfo)
  local profession=info and info.professionID
  if not professions[profession] or type(info.skillLevel)~="number" or info.skillLevel<1 then return end
  local ids=call(api.GetAllRecipeIDs)
  if type(ids)~="table" or not next(ids) then return end
  local cache=recipeCache(true)
  local record=cache[profession]
  if type(record)~="table" or type(record.learned)~="table" then
    record={learned={}}
    cache[profession]=record
  end
  local changed=false
  for _,id in ipairs(ids) do
    local recipe=call(api.GetRecipeInfo,id)
    if type(id)=="number" and recipe and recipe.recipeID==id and type(recipe.learned)=="boolean" then
      local seen=record.learned[id]
      -- A previously learned recipe changes only after confirmed profession loss.
      if seen~=recipe.learned and (seen~=true or recipe.learned) then
        record.learned[id]=recipe.learned
        changed=true
      end
    end
  end
  return changed
end

local function currentSkill(api,profession)
  local info=api and call(api.GetProfessionInfoBySkillLineID,profession)
  if info and info.professionID==profession and type(info.skillLevel)=="number" then
    return info.skillLevel
  end
end

function ns.recipeOwnership(profession,id)
  if not profession or not id then return end
  local skill=currentSkill(C_TradeSkillUI,profession)
  local cache=recipeCache(false)
  if skill==0 then
    if cache then cache[profession]=nil end
    return
  end
  local record=cache and cache[profession]
  local learned=record and record.learned and record.learned[id]
  if learned==true then return "Learned" end
  if learned==false then return "Unlearned" end
  if skill and skill>0 or record then return "Recipe knowledge unknown" end
end

function ns.watchProfessionRecipes()
  local frame=CreateFrame("Frame")
  local events={"TRADE_SKILL_SHOW","TRADE_SKILL_LIST_UPDATE","NEW_RECIPE_LEARNED","SKILL_LINES_CHANGED"}
  for _,event in ipairs(events) do pcall(frame.RegisterEvent,frame,event) end
  local pending=false
  frame:SetScript("OnEvent",function(_,event)
    if event=="SKILL_LINES_CHANGED" then
      local cache=recipeCache(false)
      if cache then
        for profession in pairs(professions) do
          if currentSkill(C_TradeSkillUI,profession)==0 then cache[profession]=nil end
        end
      end
    end
    ns.scanRecipes(C_TradeSkillUI)
    if EEPreferences and EEPreferences.autoAudit and C_Timer and C_Timer.After
      and not pending and event~="SKILL_LINES_CHANGED" then
      pending=true
      C_Timer.After(1,function()
        pending=false
        if EEPreferences.autoAudit then ns.auditRecipes(C_TradeSkillUI) end
      end)
    end
    if ns.refreshOpenWindow then ns.refreshOpenWindow() end
  end)
end

-- Keep observations separate from the catalog and auction quotes.
local function ingredientKey(items)
  local keys={}
  for _,pair in ipairs(items) do keys[#keys+1]=pair[1].."x"..pair[2] end
  table.sort(keys)
  return table.concat(keys,",")
end

function ns.auditRecipes(api)
  if not api or call(api.IsTradeSkillReady)~=true or call(api.IsTradeSkillLinked)~=false
    or call(api.IsTradeSkillGuild)~=false then return end
  local info=call(api.GetBaseProfessionInfo)
  local profession=info and info.professionID
  if not professions[profession] then return end
  local ids=call(api.GetAllRecipeIDs)
  if type(ids)~="table" or not next(ids) or type(api.GetRecipeSchematic)~="function" then return end
  local known=ns.gearRecipes and ns.gearRecipes(profession) or {}
  for _,entry in ipairs(ns.consumables) do
    if entry.profession==profession and entry.recipe then known[entry.recipe[1]]=entry end
  end
  local result={checked=0,unlisted=0,changed=0,incomplete=0,recipes={}}
  for _,id in ipairs(ids) do
    local sch=call(api.GetRecipeSchematic,id,false)
    local slots=sch and sch.reagentSlotSchematics
    -- Direct enchants have a spell and inputs but may have no output item.
    local output=sch and type(sch.outputItemID)=="number" and sch.outputItemID>0 and sch.outputItemID
    local valid=sch and (output or profession==333)
      and type(slots)=="table" and #slots>0
    local inputs={}
    if valid then
      for _,slot in ipairs(slots) do
        local options=slot.reagents
        if not options or #options~=1 or type(options[1].itemID)~="number" or options[1].itemID<=0
          or type(slot.quantityRequired)~="number" or slot.quantityRequired<1 then
          valid=false
          break
        end
        inputs[#inputs+1]={options[1].itemID,slot.quantityRequired}
      end
    end
    if not valid then
      result.incomplete=result.incomplete+1
    else
      local entry=known[id]
      local observed=ingredientKey(inputs)
      local status="matched"
      if not entry then
        status="unlisted"
      elseif (entry.item and output and entry.item~=output) or ingredientKey({unpack(entry.recipe,2)})~=observed
        or (sch.quantityMin and entry.yield and sch.quantityMin~=entry.yield) then
        status="changed"
      end
      result.checked=result.checked+1
      if status~="matched" then
        local recipe=call(api.GetRecipeInfo,id)
        result[status]=result[status]+1
        result.recipes[id]={name=recipe and recipe.name,item=sch.outputItemID,
          inputs=inputs,min=sch.quantityMin,max=sch.quantityMax,status=status}
      end
    end
  end
  if result.checked>0 then
    local cache=recipeCache(true)
    cache[profession]=cache[profession] or {learned={}}
    cache[profession].audit=result
  end
  return result
end
