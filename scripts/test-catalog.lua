local ns={}
for _,f in ipairs({"Tiers","ClassGuides","Market","Gear","Consumables","Weights","Effects","Catalog"}) do
  assert(loadfile("addon/"..f..".lua"))("EE",ns)
end
local index,profiles=ns.catalogIndex()
local count=0
for key,obj in pairs(index) do
  count=count+1
  assert(index[obj.shared].data==obj.data,key)
end
assert(count==645 and profiles["Druid / Cat"])
local tea=index["item:249870"].data
local payload="EE1;item%3A249870,value,48;item%3A249870,source,Local%20A%2CB%3BC;item%3A249870,mat%3A2%3A2,4"
assert(ns.catalogPatch(payload,false)==3 and tea.value==44)
for _,bad in ipairs({"", "EE1;","EE1;item:249870,level,61","EE1;item:249870,level,-1","EE1;item:249870,source,%7Cfoo",
  "EE1;item:249870,name,foo","EE1;item:249870,mat:0:2,5","EE1;item:249870,level,1;item:249870,level,2",
  "EE1;item:249870,tier:Druid%20%2F%20Cat,A","EE1;Chest%7CForceful%20Thick,tier:Druid%20%2F%20Cat,Z",
  payload..";item:0,skill,0"}) do
  assert(not ns.catalogPatch(bad,true),bad)
  assert(tea.value==44)
end
assert(ns.catalogPatch(payload..";Gloves%7CSuperior%20Strength,tier:Druid%20%2F%20Cat,C",true)==4)
assert(tea.value==48 and tea.source=="Local A,B;C" and tea.recipe[2][2]==4)
local r=index["Gloves|Superior Strength"].row
assert(ns.profileRank(r,"Druid","Cat",60)=="C")
assert(ns.equipped("Gloves","|Hitem:123:2563:0|h[Gloves]|h","Druid","Cat",60)=="C")
assert(ns.customRank("Gloves","Superior Strength","Warrior","Arms")==nil)
assert(ns.catalogPatch("EE1",true)==0 and not ns.customRank("Gloves","Superior Strength","Druid","Cat"))
print("Catalog validation, atomic import and profile tiers passed")

local enchant=";new:998877,entry,Gloves~Local test~22~Nice gloves~Trainer~~123x2~Agility~5~Druid / Cat~A"
local potion=";new:998878,entry,Potions~Local potion~25~Test effect~Source~989898~112x1~~~~"
local weights=";weights,Druid / Cat:agi,0;weights,Druid / Cat:str,1.5"
local before=#ns.rows
for _,bad in ipairs({enchant,enchant:gsub("998877","998879"),";weights,Druid / Cat:str,-1",
  (potion:gsub("998878","249870")),(potion:gsub("112x1","112x0"))}) do
  assert(not ns.catalogPatch("EE1"..enchant..bad,true))
  assert(#ns.rows==before)
end
assert(ns.catalogPatch("EE1"..enchant..potion..weights,true)==4)
local row=ns.rows[#ns.rows]
assert(ns.effectText(row)=="Nice gloves" and ns.catalogRecipe(row)[2][2]==2)
assert(ns.profileRank(row,"Druid","Cat",60)=="A")
local w=ns.weightProfile("Druid","Cat",60)
assert(w.agi==0 and w.str==1.5 and w.cap==8 and ns.weightProfile("Druid","Bear",60).agi~=0)
assert(ns.consumables[#ns.consumables].item==998878)
assert(ns.catalogPatch("EE1"..enchant..potion..weights,false)==4)
print("Local entries, duplicate rejection, per-spec weights and revalidation passed")

local effects=";item:3013,model,Offense%2CDefense~1800~Scrolls~Agility:5::Always/Strength:50::Review~Unverified strength"
local rec=index["item:3013"].data
local original=rec.model
for _,bad in ipairs({"Agility:1:0:Always","Agility:::Always","Unknown:3::Always","Armor:3::Invalid","Armor:3::Always/Armor:4::Always","Armor:2::Always/"}) do
  assert(not ns.catalogPatch("EE1"..effects..";item:118,model,Health~0~Potions~"..bad,true),bad)
  assert(rec.model==original)
end
assert(ns.catalogPatch("EE1"..effects,true)==1)
assert(rec.model.review and rec.effect=="Unverified strength")
assert(ns.matchesPurpose(rec,"Defense") and ns.matchesPurpose(rec,"Offense"))
assert(ns.consumableScore(rec,{agi=1,str=9})==5)
assert(ns.recoveryAmount(index["item:118"].data)==100.5)
assert(ns.effectStats(index["item:13457"].data,{})["Fire absorb"]==2600)
assert(not ns.consumableScore(index["item:250955"].data,{atkpwr=1}))
local seen={}
for _,e in ipairs(ns.consumables) do
  assert(e.model and ns.decodeEffects(e.model.definition),e.name)
  local key=e.item or -e.spell
  assert(not seen[key],e.name)
  seen[key]=true
end
print("Multi-category, range, review, uniqueness and rollback checks passed")
