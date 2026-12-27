local _,ns=...

-- The food item carries application requirements. The recipe has a separate skill and spell.
local function food(name,item,level,stat,value,recipe,skill,source,outputCount)
  return {
    name=name,item=item,level=level,stat=stat,value=value,
    category="XP Food",duration=900,charges=1,xp=5,profession=185,
    recipe=recipe,skill=skill,source=source,yield=outputCount,
  }
end

-- Enum.ItemWeaponSubclass values, verified on the stone application spells.
local sharp={[0]=true,[1]=true,[6]=true,[7]=true,[8]=true,[15]=true}
local blunt={[4]=true,[5]=true,[10]=true,[13]=true}
local function buff(name,item,level,category,effect,charges,duration,profession,skill,source,recipe,restrictions,targetClass)
  return {
    name=name,item=item,level=level,category=category,effect=effect,
    charges=charges,duration=duration,profession=profession,skill=skill,source=source,
    recipe=recipe,restrictions=restrictions,targetClass=targetClass,
    needsWeapon=category=="Weapon Buffs",yield=recipe and 1 or nil,
  }
end

ns.consumables={
  food("Baked Salmon",13935,45,"Spell Damage",28,{18247,{13889,1},{3713,1}},275,"Recipe sold by Vivianna or Sheendra Tallgrass in Feralas",1),
  food("Lobster Stew",13933,45,"Spell Damage",28,{18245,{13888,1},{159,1}},275,"Recipe sold by Vivianna or Sheendra Tallgrass in Feralas",1),
  food("Smoked Desert Dumplings",20452,45,"Strength",20,{24801,{20424,1},{3713,1}},285,"Desert Recipe quest chain in Silithus",1),
  food("Savory Turtle Stew",250068,45,"Stamina",20,{1250145,{3712,3},{3713,3}},275,"Recipe drops from Children of Tortolla in Mount Hyjal",1),
  food("Brilliant Smallfish",6290,1,"Attack Power",2,{7751,{6291,1}},1,"Recipe from fishing suppliers",1),
  food("Herb Baked Egg",6888,1,"Stamina",1,{8604,{6889,1},{2678,1}},1,"Learned with Apprentice Cooking",1),
  food("Spiced Wolf Meat",2680,1,"Agility",1,{2539,{2672,1},{2678,1}},10,"Cooking trainer",1),
  food("Crispy Bat Wing",12224,1,"Intellect",1,{15935,{12223,1},{2678,1}},1,"Recipe from Abigail Shiel in Brill",1),
  food("Crab Cake",2683,5,"Intellect",3,{2544,{2674,1},{2678,1}},75,"Cooking trainer",1),
  food("Royal Tea",249866,5,"Healing Power",7,{1249958,{1179,1},{785,2}},100,"Recipe from Windshear Geomancers in Stonetalon Mountains",1),
  food("Roast Raptor",12210,15,"Intellect",5,{15855,{12184,1},{2692,1}},175,"Recipe from cooking suppliers",1),
  food("Mystery Stew",12214,15,"Stamina",5,{15865,{12037,1},{2596,1}},175,"Recipe: Mystery Stew",1),
  food("Runn Tum Tuber Surprise",18254,35,"Intellect",15,{22761,{18255,1},{3713,1}},275,"Recipe from Pusillin in Dire Maul East",1),
  food("Nightfin Soup",13931,35,"Spell Damage",22,{18243,{13759,1},{159,1}},250,"Recipe from Gikkix in Tanaris",1),
  food("Sage's Tea",249870,45,"Healing Power",44,{1249962,{8766,1},{13465,2}},250,"Recipe from Deadwind Ogre Mages in Deadwind Pass",1),
  food("Swiftstrike Steak",250072,45,"Agility",20,{1250149,{12202,3},{3713,2}},275,"Recipe from Frostsaber Pride Watchers in Winterspring",1),
  buff("Minor Healing Potion",118,1,"Potions","Restores 88-113 health",1,nil,129,1,"First Aid trainer",{1244431,{3371,1},{2678,1},{2447,1}},"Shared potion cooldown: 2 min."),
  buff("Lesser Healing Potion",858,3,"Potions","Restores 175-225 health",1,nil,129,55,"First Aid trainer",{1244432,{3371,1},{2678,2},{2450,1}},"Shared potion cooldown: 2 min."),
  buff("Healing Potion",929,12,"Potions","Restores 350-450 health",1,nil,129,110,"First Aid trainer",{1244433,{3372,1},{2692,1},{2453,1}},"Shared potion cooldown: 2 min."),
  buff("Greater Healing Potion",1710,21,"Potions","Restores 569-731 health",1,nil,129,155,"Manual drops from Syndicate Mercenary",{1244434,{3372,1},{2692,3},{3357,1}},"Shared potion cooldown: 2 min."),
  buff("Superior Healing Potion",3928,35,"Potions","Restores 875-1,125 health",1,nil,129,215,"Manual drops from Gordunni Shaman",{1244435,{8925,1},{3713,1},{8838,1}},"Shared potion cooldown: 2 min."),
  buff("Major Healing Potion",13446,45,"Potions","Restores 1,313-2,188 health",1,nil,129,275,"A Rest Without Pain (Elderwild, level 54) or Mount Hyjal vendor",{1244436,{8925,1},{3713,3},{13464,1}},"Shared potion cooldown: 2 min."),
  buff("Minor Mana Potion",2455,5,"Potions","Restores 140-180 mana",1,nil,171,25,"Alchemy trainer",{2331,{785,1},{2447,1},{3371,1}},"Shared potion cooldown: 2 min."),
  buff("Lesser Mana Potion",3385,14,"Potions","Restores 280-360 mana",1,nil,171,120,"Alchemy trainer",{3173,{785,1},{3820,1},{3371,1}},"Shared potion cooldown: 2 min."),
  buff("Mana Potion",3827,22,"Potions","Restores 455-585 mana",1,nil,171,160,"Alchemy trainer",{3452,{3820,1},{3356,1},{3372,1}},"Shared potion cooldown: 2 min."),
  buff("Greater Mana Potion",6149,31,"Potions","Restores 700-900 mana",1,nil,171,205,"Alchemy trainer",{11448,{3358,1},{3821,1},{3372,1}},"Shared potion cooldown: 2 min."),
  buff("Superior Mana Potion",13443,41,"Potions","Restores 900-1,500 mana",1,nil,171,260,"Recipe from Algernon in Undercity or Ulthir in Darnassus",{17553,{8838,1},{8839,1},{8925,1}},"Shared potion cooldown: 2 min."),
  buff("Major Mana Potion",13444,49,"Potions","Restores 1,350-2,250 mana",1,nil,171,295,"Darkmaster Gandling in Scholomance or Western Plaguelands vendor",{17580,{13463,2},{13467,1},{8925,1}},"Shared potion cooldown: 2 min."),
  buff("Minor Wizard Oil",20744,5,"Weapon Buffs","+8 spell damage and healing for 30 min",5,1800,333,5,"Nata Dawnstrider in Thunder Bluff or Tilli Thistlefuzz in Ironforge",{25124,{10940,1},{17034,1},{3371,1}},"Replaces a temporary weapon coating."),
  buff("Minor Mana Oil",20745,20,"Weapon Buffs","+5 mana per 5 sec, +10 Healing Power for 30 min",5,1800,333,150,"Enchanting suppliers in Thunder Bluff, Ironforge and other capitals",{25125,{11083,1},{17034,2},{3372,1}},"Replaces a temporary weapon coating."),
  buff("Lesser Wizard Oil",20746,30,"Weapon Buffs","+16 spell damage and healing for 30 min",5,1800,333,200,"Thaddeus Webb in Undercity or Tilli Thistlefuzz in Ironforge",{25126,{11137,1},{17035,2},{3372,1}},"Replaces a temporary weapon coating."),
  buff("Lesser Mana Oil",20747,40,"Weapon Buffs","+10 mana per 5 sec, +20 Healing Power for 30 min",5,1800,333,250,"Formula sold by Kania in Silithus",{25127,{11176,1},{8831,1},{8925,1}},"Replaces a temporary weapon coating."),
  buff("Wizard Oil",20750,40,"Weapon Buffs","+24 spell damage and healing for 30 min",5,1800,333,275,"Formula sold by Kania in Silithus",{25128,{16204,3},{4625,2},{8925,1}},"Replaces a temporary weapon coating."),
  buff("Solid Sharpening Stone",7964,25,"Weapon Buffs","+6 sharp weapon damage for 30 min",1,1800,164,175,"Blacksmithing trainer",{9918,{7912,1}},"Replaces a coating. Feral damage benefit remains unverified.",sharp),
  buff("Dense Sharpening Stone",12404,35,"Weapon Buffs","+8 sharp weapon damage for 30 min",1,1800,164,225,"Blacksmithing trainer",{16641,{12365,1}},"Replaces a coating. Feral damage benefit remains unverified.",sharp),
  buff("Dense Weightstone",12643,35,"Weapon Buffs","+8 blunt weapon damage for 30 min",1,1800,164,225,"Blacksmithing trainer",{16640,{12365,1}},"Replaces a coating. Feral damage benefit remains unverified.",blunt),
  buff("Elixir of the Mongoose",13452,46,"Other Buffs","+25 Agility and +2% physical crit for 1 hr",1,3600,171,280,"Recipe drops from high-level enemies, including Commander Eligor Dawnbringer",{17571,{13465,2},{13466,2},{8925,1}},"Overlapping elixir stats can conflict."),
  buff("Arcane Elixir",9155,37,"Other Buffs","+20 spell damage for 1 hr",1,3600,171,235,"Alchemy trainer",{11461,{8839,1},{3821,1},{8925,1}},"Conflicts with stronger versions of the same elixir effect."),
  buff("Greater Arcane Elixir",13454,47,"Other Buffs","+35 spell damage for 1 hr",1,3600,171,285,"High-level world drop recipe",{17573,{13463,2},{13465,1},{8925,1}},"Conflicts with Arcane Elixir."),
  buff("Flask of Distilled Wisdom",13511,50,"Other Buffs","+2,000 maximum Mana for 2 hr",1,7200,171,300,"Recipe drops from Balnazzar in Stratholme. Requires an alchemy laboratory.",{17636,{13463,20},{13467,6},{13468,1},{8925,1}},"One flask at a time. Persists through death."),
  buff("Scroll of Intellect IV",10308,50,"Other Buffs","+16 Intellect for 30 min",1,1800,nil,nil,"World drop",nil,"Overlapping Intellect buffs may conflict."),
  buff("Flask of Supreme Power",13512,50,"Other Buffs","+150 spell damage for 2 hr",1,7200,171,300,"Ras Frostwhisper in Scholomance. Requires an alchemy laboratory.",{17637,{13463,20},{13465,6},{13468,1},{8925,1}},"One flask at a time. Persists through death."),
  buff("Flask of the Titans",13510,50,"Other Buffs","+1,200 maximum health for 2 hr",1,7200,171,300,"General Drakkisath in Upper Blackrock Spire. Requires an alchemy laboratory.",{17635,{8846,20},{13423,6},{13468,1},{8925,1}},"One flask at a time. Persists through death."),
  buff("Major Spellblasting Potion",250937,55,"Potions","+47 spell damage for 30 sec",1,30,171,285,"Durelle (The Barrens) or Nina Surefire (Redridge), Honored and 180 Merchant's Favor",{1251734,{13463,2},{13465,1},{8925,1}},"Shared potion cooldown: 2 min."),
  buff("Major Frenzy Potion",250943,55,"Potions","+80 Attack Power for 30 sec",1,30,171,290,"Supply faction alchemist, Honored and 180 Merchant's Favor",{1251740,{13466,2},{8839,2},{8925,1}},"Shared potion cooldown: 2 min."),
  buff("Greater Stoneshield Potion",13455,46,"Potions","+2,000 Armor for 2 min",1,120,171,280,"High-level world drop recipe, including Shy-Rotam in Winterspring",{17570,{13423,3},{10620,1},{8925,1}},"Shared potion cooldown: 2 min."),
  buff("Mighty Rage Potion",13442,46,"Potions","Restores 45-75 Rage and grants +60 Strength for 20 sec",1,20,171,255,"Recipe drops from Blackrock Slayers in Burning Steppes",{17552,{8846,2},{8925,1}},"Warrior and Druid. Shared potion cooldown: 2 min."),
}
ns.consumables[#ns.consumables].allowedClasses={Warrior=true,Druid=true}
ns.consumables[#ns.consumables].classRequirement="Warrior or Druid"

local function addClassBuff(class,entry)
  entry.allowedClasses={[class]=true}
  entry.classRequirement=class
  ns.consumables[#ns.consumables+1]=entry
end

addClassBuff("Rogue",buff("Instant Poison VI",8928,60,"Weapon Buffs",
  "20% chance on hit to deal 91-121 Nature damage, up to 250 hits",1,1800,nil,nil,
  "Rogue trainer at level 60 after unlocking Poisons through the class quest",
  {11343,{8924,4},{8925,1}},"Replaces a temporary weapon coating."))
addClassBuff("Rogue",buff("Deadly Poison IV",8985,54,"Weapon Buffs",
  "30% chance on hit to deal 96 Nature damage over 12 sec, stacks to 5",1,1800,nil,nil,
  "Rogue trainer at level 54 after unlocking Poisons through the class quest",
  {11358,{5173,5},{8925,1}},"Replaces a temporary weapon coating."))
addClassBuff("Warlock",buff("Major Firestone",13701,56,"Weapon Buffs",
  "+2% spell critical strike and +21 Fire spell damage",1,nil,nil,nil,"Warlock trainer at level 56",
  {17953,{6265,1,"Create with Drain Soul"}},"Conjured. Replaces a temporary weapon coating."))
addClassBuff("Warlock",buff("Major Spellstone",13603,60,"Weapon Buffs",
  "+2% spell haste and +21 Shadow spell damage",1,nil,nil,nil,"Warlock trainer at level 60",
  {17728,{6265,1,"Create with Drain Soul"}},"Conjured. Replaces a temporary weapon coating."))
addClassBuff("Shaman",{
  name="Windfury Weapon (Rank 4)",spell=16362,level=60,category="Weapon Buffs",needsWeapon=true,
  source="Shaman trainer at level 60. No reagents.",
  effect="20% chance on hit to gain 2 extra attacks with bonus melee Attack Power",
  restrictions="Costs 165 Mana and replaces a temporary weapon coating.",
})

function ns.consumableEffect(entry)
  if entry.xp then
    return string.format("+%d%% kill XP, +%d %s for %d min",entry.xp,entry.value,entry.stat,entry.duration/60)
  end
  return entry.effect
end

function ns.consumableEligibility(entry,level,weapon,class)
  if entry.allowedClasses and not entry.allowedClasses[class] then
    return "Locked","Requires "..entry.classRequirement
  end
  if not level or not entry.level then return "Unknown","Character level requirement unavailable" end
  if level<entry.level then return "Locked","Requires level "..entry.level end
  if entry.targetLevel and weapon and weapon.level and weapon.level<entry.targetLevel then
    return "Locked","Equipped weapon is below ilvl "..entry.targetLevel
  end
  if entry.needsWeapon and not weapon then
    return "Unknown","No equipped melee weapon could be checked"
  end
  if entry.targetClass and (not weapon or not weapon.subclass) then
    return "Unknown","Weapon compatibility is unknown"
  end
  if entry.targetClass and not entry.targetClass[weapon.subclass] then
    return "Locked","Equipped weapon is not compatible"
  end
  return "Usable"
end

function ns.consumableQuote(entry)
  local buy,age
  if entry.item then buy,age=ns.itemQuote(entry.item) end
  local craft,_,materials,craftAge=ns.quoteRecipe(entry.recipe)
  local charges=entry.charges
  return {
    buy=buy and charges and buy/charges, buyAge=age,
    craft=craft and entry.yield and charges and craft/(entry.yield*charges), craftAge=craftAge,
    craftTotal=craft,materials=materials,held=entry.item and ns.itemCount(entry.item),
  }
end

function ns.hourlyCost(cost,entry)
  if cost and entry.category~="Potions" and entry.duration and entry.duration>0 then return cost*3600/entry.duration end
end

local roles={
  Warrior={Arms="melee",Fury="melee",Protection="tank"},
  Paladin={Holy="healer",Protection="tank",Retribution="melee"},
  Hunter={["Beast Mastery"]="hunter",Marksmanship="hunter",Survival="melee"},
  Rogue={Assassination="melee",Combat="melee",Subtlety="melee"},
  Priest={Discipline="healer",Holy="healer",Shadow="caster"},
  Shaman={Elemental="caster",Enhancement="melee",Restoration="healer"},
  Mage={Arcane="caster",Fire="caster",Frost="caster"},
  Warlock={Affliction="caster",Demonology="caster",Destruction="caster"},
  Druid={Cat="melee",Bear="tank",Balance="caster",Restoration="healer"},
}
local commonMelee={"Elixir of the Mongoose","Major Frenzy Potion","Dense Sharpening Stone","Dense Weightstone"}
local roleBuffs={
  melee={"Smoked Desert Dumplings","Swiftstrike Steak",unpack(commonMelee)},
  hunter={"Swiftstrike Steak","Elixir of the Mongoose","Major Frenzy Potion","Lesser Mana Oil","Major Mana Potion"},
  tank={"Savory Turtle Stew","Flask of the Titans","Greater Stoneshield Potion","Elixir of the Mongoose","Dense Weightstone","Dense Sharpening Stone"},
  healer={"Sage's Tea","Flask of Distilled Wisdom","Major Mana Potion","Lesser Mana Oil"},
  caster={"Baked Salmon","Lobster Stew","Flask of Supreme Power","Greater Arcane Elixir","Major Spellblasting Potion","Wizard Oil"},
}
local specBuffs={
  ["Rogue:Assassination"]={["Instant Poison VI"]=true,["Deadly Poison IV"]=true},
  ["Rogue:Combat"]={["Instant Poison VI"]=true,["Deadly Poison IV"]=true},
  ["Rogue:Subtlety"]={["Instant Poison VI"]=true,["Deadly Poison IV"]=true},
  ["Shaman:Enhancement"]={["Windfury Weapon (Rank 4)"]=true},
  ["Warlock:Affliction"]={["Major Spellstone"]=true},
  ["Warlock:Demonology"]={["Major Spellstone"]=true,["Major Firestone"]=true},
  ["Warlock:Destruction"]={["Major Firestone"]=true},
  ["Druid:Cat"]={["Mighty Rage Potion"]=true},
  ["Warrior:Arms"]={["Mighty Rage Potion"]=true},
  ["Warrior:Fury"]={["Mighty Rage Potion"]=true},
  ["Paladin:Protection"]={["Greater Arcane Elixir"]=true,["Wizard Oil"]=true},
}
local statPreference={
  melee={Agility=3,Strength=3,["Attack Power"]=2},
  hunter={Agility=3,["Attack Power"]=2,Intellect=1},
  tank={Stamina=3,Agility=2,Armor=1},
  healer={["Healing Power"]=3,Intellect=2,Spirit=1},
  caster={["Spell Damage"]=3,Intellect=2,Spirit=1},
}
function ns.profileRole(class,spec)
  return roles[class] and roles[class][spec]
end

function ns.guideBuff(entry,class,spec)
  local role=ns.profileRole(class,spec)
  local extra=class and spec and specBuffs[class..":"..spec]
  if extra and extra[entry.name] then return true end
  for _,name in ipairs(roleBuffs[role] or {}) do
    if name==entry.name then return true end
  end
  return false
end

local potionGroups={
  [118]="Healing",[858]="Healing",[3928]="Healing",[929]="Healing",[1710]="Healing",[13446]="Healing",
  [2455]="Mana",[3385]="Mana",[13443]="Mana",[3827]="Mana",[6149]="Mana",[13444]="Mana",
  [250937]="Offense",[250943]="Offense",[13442]="Offense",[13455]="Defense",
}

function ns.consumableGroup(entry)
  return potionGroups[entry.item] or entry.category
end

function ns.sortConsumables(rows,sortMode,spec,class,descending)
  local weights=statPreference[ns.profileRole(class or "Druid",spec)] or {}
  local function key(row)
    local entry=row.entry
    if sortMode=="name" then return entry.name end
    if sortMode=="level" then return entry.level end
    if sortMode=="bonus" then return entry.stat or ns.consumableGroup(entry) end
    if sortMode=="stat" then return -(weights[entry.stat] or 0) end
    return row.quote[sortMode=="craft" and "craft" or "buy"]
  end
  table.sort(rows,function(a,b)
    local x,y=key(a),key(b)
    if x~=y then
      if x==nil then return false end
      if y==nil then return true end
      if descending then return x>y end
      return x<y
    end
    if sortMode=="bonus" or (sortMode=="stat" and x<0) then
      local v,w=a.entry.value or 0,b.entry.value or 0
      if v~=w then
        if descending then return v<w end
        return v>w
      end
    end
    if a.entry.name==b.entry.name then return (a.entry.item or a.entry.spell)<(b.entry.item or b.entry.spell) end
    return a.entry.name<b.entry.name
  end)
end
