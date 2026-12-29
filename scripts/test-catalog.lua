local ns={}
for _,f in ipairs({"Tiers","ClassGuides","Market","Gear","Consumables","Weights","Catalog"}) do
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
