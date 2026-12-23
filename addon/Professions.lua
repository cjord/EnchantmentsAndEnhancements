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
    if ns.refreshOpenWindow then ns.refreshOpenWindow() end
  end)
end
