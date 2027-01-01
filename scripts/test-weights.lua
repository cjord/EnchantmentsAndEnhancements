local ns={}
for _,file in ipairs({"Market","Consumables","Weights","Effects","Recommendations"}) do assert(loadfile("addon/"..file..".lua"))("EE",ns) end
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
assert(ns.consumableScore({item=250937},caster)==47)
assert(not ns.consumableScore({effect="+47 spell damage for 30 sec"},caster))
assert(not ns.consumableScore({effect="+105 Spell Damage against elementals for 5 min"},caster))
print("Physical, spell, scope replacement, zone and direct buff scores passed")

ForeverLevelingBiS_API,GetRealZoneText,EEPreferences=nil,nil,nil
local function plan(class,spec,level,weapon,mode)
  local weights,source=ns.weightProfile(class,spec,level)
  local picks=ns.recommendations(level,class,spec,weapon,mode or "buy",weights,source)
  local names,used={},{}
  assert(#picks<=6)
  for _,r in ipairs(picks) do
    local e=r.entry
    assert(not names[r.purpose] and ns.consumableEligibility(e,level,weapon,class)=="Usable")
    names[r.purpose]=e.name
    assert(ns.stackHint(e,weights),e.name)
    if ns.consumableGroup(e)=="Elixirs" then
      for k in pairs(ns.consumableStats(e,weights)) do
        assert(not used[k],class..spec..k)
        used[k]=true
      end
    end
  end
  return names,picks
end
local weapon={subclass=5,level=65}
for class,specs in pairs(profiles) do
  for _,spec in ipairs(specs) do
    for _,level in ipairs({1,14,25,39,45,55,59,60}) do
      local list=plan(class,spec,level,weapon)
      if level==60 then assert(list.Flask and list.Potion and list["Well Fed"] and list.Elixir,class..spec)
      else assert(not list.Flask and list.Health and list["XP food"],class..spec) end
    end
  end
end
local healer=plan("Druid","Restoration",60,weapon)
assert(healer.Elixir=="Greater Cleric's Elixir" and healer["Extra elixir"]=="Greater Mageblood Elixir")
assert(healer.Weapon=="Lesser Mana Oil" and healer.Potion=="Major Mana Potion")
assert(not plan("Druid","Restoration",60).Weapon)
assert(plan("Druid","Cat",60,weapon).Weapon=="Dense Weightstone")
assert(plan("Druid","Cat",60,{subclass=7}).Weapon=="Dense Sharpening Stone")
assert(plan("Mage","Frost",25).Elixir=="Lesser Arcane Elixir")
assert(plan("Hunter","Survival",60,weapon).Weapon=="Lesser Mana Oil")
GetRealZoneText=function() return "Hyjal Summit" end
EEPreferences={hitOverrides={["Druid:Cat"]=6}}
assert(plan("Druid","Cat",60).Flask=="Flask of Natural Accuracy")
EEPreferences.hitOverrides["Druid:Cat"]=8
assert(plan("Druid","Cat",60).Flask=="Flask of Natural Aggression")
local age,partial=1,false
local real=ns.consumableQuote
ns.consumableQuote=function(e)
  if e.item==250331 then return {buy=100,buyAge=1,craft=100,craftAge=1} end
  if e.item==250332 then return {buy=300,buyAge=age,craft=300,craftAge=age,incompleteAge=partial} end
  return {}
end
local function leveling(mode) return plan("Druid","Restoration",45,nil,mode).Elixir end
assert(leveling("buy")=="Lesser Cleric's Elixir")
age=4
assert(leveling("buy")=="Cleric's Elixir")
age=nil
assert(leveling("buy")=="Cleric's Elixir")
age,partial=2,true
assert(leveling("craft")=="Cleric's Elixir")
partial=false
assert(leveling("craft")=="Lesser Cleric's Elixir")
ns.consumableQuote=real
print("Raid and leveling recommendations passed across 28 profiles, with stacking, weapon, price and hit checks")

ForeverLevelingBiS_API={version=9,GetWeights=function(c,s,l)
  assert(c=="DRUID" and s=="restoration" and l==60)
  return {int=3}
end}
local custom,rows=plan("Druid","Restoration",60,weapon)
assert(rows[1].entry.stat=="Intellect" and rows[1].weightSource=="Forever Leveling BiS")
assert(custom.Potion=="Major Mana Potion")

ForeverLevelingBiS_API,GetRealZoneText=nil,nil
assert(plan("Paladin","Retribution",60,weapon).Weapon=="Shadow Oil")
assert(plan("Paladin","Retribution",60,weapon).Potion=="Major Spellblasting Potion")
assert(plan("Paladin","Protection",60,weapon).Weapon=="Frost Oil")
assert(plan("Warrior","Fury",60,weapon).Weapon=="Elemental Sharpening Stone")
assert(plan("Shaman","Enhancement",60,weapon).Potion=="Major Mana Potion")
assert(plan("Rogue","Combat",60,weapon).Weapon=="Elemental Sharpening Stone")
local count=ns.itemCount
ns.itemCount=function(id) return id==12451 and 3 or 0 end
assert(plan("Druid","Cat",60,weapon).Juju=="Juju Power")
ns.itemCount=count
assert(ns.statScore({["maximum health"]=400,Armor=500},{level=60,sta=1,armor=.04})==60)
assert(ns.statScore({["maximum Mana"]=150},{level=60,int=1,critPct=6})==9)
assert(not ns.statScore({["maximum Mana"]=150},{level=25,int=1}))
