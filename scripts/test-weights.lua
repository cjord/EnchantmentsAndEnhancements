local ns={}
for _,file in ipairs({"Market","Consumables","Weights"}) do assert(loadfile("addon/"..file..".lua"))("EE",ns) end
local cat=ns.weightProfile("Druid","Cat",57)
assert(cat.str==cat.agi)
assert(ns.statScore({Strength=5,Agility=3},cat)==8)
assert(ns.statScore({Mining=5},cat)==nil)
local tank=ns.weightProfile("Paladin","Protection",57)
assert(tank.defrtng>0 and tank.spldmg>0)
ForeverLevelingBiS_API={version=8,GetWeights=function(class,spec,level)
  if class=="DRUID" and spec=="feral" and level==57 then return {agi=2} end
  error("unavailable")
end}
local weights,source=ns.weightProfile("Druid","Cat",57)
assert(source=="Forever Leveling BiS" and ns.statScore({Agility=3,Strength=9},weights)==6)
assert(ns.weightProfile("Mage","Frost",40).frosplpwr>0)
assert(ns.comparableCost(20,{},5)==25)
assert(not ns.comparableCost(20,{{nonmarket=true,qty=2,held=1}}))
local function row(name,slot,tier,price,score,blocked)
  return {[3]=slot,[4]=tier,[5]=name,price=price,score=score,blocked=blocked}
end
local rows={row("A","Head","A",5,2),row("B","Head","A",5,4),row("C","Head","A",nil,99),
  row("D","Head","B",4,3),row("E","Head","A",1,1,true),row("F","Legs","A",2,2)}
local picks=ns.cheapestTiers(rows)
assert(#picks==3 and picks[1][5]=="B" and picks[2][5]=="D" and picks[3][5]=="F")
print("Weight profiles, API fallback, price and tier checks passed")

local function food(name,score,price,state)
  return {state=state or "Usable",score=score,quote={buy=price},entry={name=name,xp=5,value=score,stat="Agility"}}
end
local foods={food("Best",100,100),food("Tie",100,90),food("Budget",60,42),food("Too weak",59,1),
  food("Locked",120,10,"Locked"),food("Unknown",70,nil),food("Too close",90,80)}
assert(ns.bestConsumable(foods,"XP Food","buy")==foods[2])
assert(foods[3].valueGain==29)
for i,r in ipairs(foods) do if i~=3 then assert(not r.valueGain) end end
ns.bestConsumable(foods,"XP Food","craft")
assert(not foods[3].valueGain)
assert(not ns.bestConsumable(foods,"XP Food","buy","Strength"))
assert(not ns.bestConsumable(foods,"Defense","buy"))

ForeverLevelingBiS_API=nil
local profiles={
  Druid={"Cat","Bear","Balance","Restoration"},Paladin={"Holy","Protection","Retribution"},
  Warrior={"Arms","Fury","Protection"},Rogue={"Subtlety","Assassination","Combat"},
  Hunter={"Beast Mastery","Marksmanship","Survival"},Mage={"Fire","Frost","Arcane"},
  Warlock={"Affliction","Demonology","Destruction"},Priest={"Holy","Discipline","Shadow"},
  Shaman={"Restoration","Enhancement","Elemental"},
}
for class,specs in pairs(profiles) do
  for _,spec in ipairs(specs) do
    for _,level in ipairs({1,14,34,57,60}) do
      local profile=ns.weightProfile(class,spec,level)
      local foods={}
      for _,entry in ipairs(ns.consumables) do
        if entry.xp then
          foods[#foods+1]={state=ns.consumableEligibility(entry,level),entry=entry,quote={},
            score=ns.statScore({[entry.stat]=entry.value},profile)}
        end
      end
      local best=assert(ns.bestConsumable(foods,"XP Food","buy"))
      assert(best.entry.level<=level and best.score>0)
      for _,r in ipairs(foods) do
        if r.entry.level<=level then assert(best.score>=(r.score or 0)) end
      end
    end
  end
end
print("Level-aware recommendations passed across 28 specs and five levels")
