-- Exercise Complete, partial, linked and post-unlearn profession data.
local ns={}
assert(loadfile("addon/Professions.lua"))("EnchantsAndEnhancements",ns)

local id,rank,ready,linked,guild=333,250,true,false,false
local recipes={[20012]=true,[20013]=false}
local function ids()
  local list={}
  for recipe in pairs(recipes) do list[#list+1]=recipe end
  return list
end
local api={
  IsTradeSkillReady=function() return ready end,
  IsTradeSkillLinked=function() return linked end,
  IsTradeSkillGuild=function() return guild end,
  GetBaseProfessionInfo=function() return {professionID=id,skillLevel=rank} end,
  GetAllRecipeIDs=ids,
  GetRecipeInfo=function(recipe) return {recipeID=recipe,learned=recipes[recipe]} end,
  GetProfessionInfoBySkillLineID=function(profession)
    if profession==id then return {professionID=id,skillLevel=rank} end
  end,
}
C_TradeSkillUI=api
assert(ns.recipeOwnership(333,20012)=="Recipe knowledge unknown")
assert(not ns.recipeOwnership(165,2152))
assert(ns.scanRecipes(api))
assert(ns.recipeOwnership(333,20012)=="Learned")
assert(ns.recipeOwnership(333,20013)=="Unlearned")
recipes={[20013]=true}
linked=true
assert(not ns.scanRecipes(api))
assert(ns.recipeOwnership(333,20013)=="Unlearned")
linked=false
guild=true
assert(not ns.scanRecipes(api))
guild=false
ready=false
assert(not ns.scanRecipes(api))
ready=true
assert(ns.scanRecipes(api))
assert(ns.recipeOwnership(333,20012)=="Learned")
assert(ns.recipeOwnership(333,20013)=="Learned")
recipes={[20012]=false}
assert(not ns.scanRecipes(api) and ns.recipeOwnership(333,20012)=="Learned")
rank=0
assert(not ns.recipeOwnership(333,20012))
rank=80
assert(ns.recipeOwnership(333,20012)=="Recipe knowledge unknown")
EEPreferences={}
assert(ns.recipeOwnership(333,20013)=="Recipe knowledge unknown")
print("Profession knowledge checks passed")
