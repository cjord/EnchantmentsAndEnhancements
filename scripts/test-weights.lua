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

local original={hitPct=10,hitPctOver=9,sta=1,agi=2,critPct=5}
local current,kind,hit="feral","melee",7
local class="DRUID"
ForeverLevelingBiS_API={version=9,GetWeights=function() return original end,
  GetSpec=function() return current,nil,class end,
  GetHit=function() return {{kind="white",hit=1},{kind=kind,hit=hit}} end}
local w=ns.weightProfile("Druid","Cat",60)
assert(ns.statScore({Hit=3},w)==10 and not original.cap)
assert(ns.statScore({Hit=3},ns.weightProfile("Druid","Cat",59))==30)
assert(ns.statScore({Hit=3},ns.weightProfile("Warrior","Arms",60))==30)
assert(ns.statScore({Hit=3},ns.weightProfile("Druid","Restoration",60))==0)
assert(ns.consumableScore({item=274273},w)==30)
GetRealZoneText=function() return "Mount Hyjal" end
assert(ns.consumableScore({item=274273},w)==40)
assert(ns.consumableScore({item=13452},w)==60)
class,current,kind,hit="MAGE","frost","spell",16.5
w=ns.weightProfile("Mage","Frost",60)
assert(ns.statScore({Hit=2},w)==5)
hit=17
assert(ns.statScore({Hit=2},ns.weightProfile("Mage","Frost",60))==0)
class,current,kind,hit="HUNTER","marksmanship","ranged",8
w=ns.weightProfile("Hunter","Marksmanship",60)
local scope={[3]="Ranged",[5]="Biznicks 247x128 Accurascope"}
assert(ns.enchantScore(scope,w)==0 and ns.enchantScore(scope,w,{effect=2523})==30)
ForeverLevelingBiS_API=nil
EEPreferences={hitOverrides={["Warrior:Fury"]=7.5}}
assert(ns.statScore({Hit=2},ns.weightProfile("Warrior","Fury",60))==5)
local caster=ns.weightProfile("Mage","Frost",60)
assert(ns.consumableScore({effect="+47 spell damage for 30 sec"},caster)==47)
assert(not ns.consumableScore({effect="+105 Spell Damage against elementals for 5 min"},caster))
print("Physical, spell, scope replacement, zone and direct buff scores passed")
