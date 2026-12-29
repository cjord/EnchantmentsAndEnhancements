-- Exercise Complete, partial, linked and post-unlearn profession data.
local ns={}
assert(loadfile("addon/Professions.lua"))("EnchantmentsAndEnhancements",ns)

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
id=185
recipes={[1]=true,[2]=true,[3]=false,[4]=true}
ns.consumables={{profession=185,item=101,recipe={1,{30,2},{20,1}},yield=1},
  {profession=185,item=102,recipe={2,{20,1}},yield=1}}
api.GetRecipeSchematic=function(spell)
  if spell==4 then error("uncached") end
  return {outputItemID=100+spell,quantityMin=1,reagentSlotSchematics={
    {reagents={{itemID=20}},quantityRequired=1},{reagents={{itemID=30}},quantityRequired=2}}}
end
local report=assert(ns.auditRecipes(api))
assert(report.checked==3 and report.changed==1 and report.unlisted==1 and report.incomplete==1)
assert(report.recipes[2].status=="changed" and report.recipes[3].item==103)
assert(EEPreferences.recipeKnowledge.professions[185].audit==report)
assert(#ns.consumables[2].recipe==2)
linked=true
assert(not ns.auditRecipes(api))
linked=false
id=333
recipes={[1]=true}
ns.gearRecipes=function(prof)
  assert(prof==333)
  return {[1]={recipe={1,{20,1},{30,2}}}}
end
local old=api.GetRecipeSchematic
api.GetRecipeSchematic=function(id)
  local result=old(id)
  result.outputItemID=nil
  return result
end
report=assert(ns.auditRecipes(api))
assert(report.checked==1 and report.changed==0 and report.unlisted==0)
print("Profession knowledge checks passed")
