local addon, ns = ...
-- Source evidence and thresholds are recorded in docs/RecipeResearch.md.
local function supply(price,standing)
  return "Beneris (Barrens) / Alynsia (Redridge), "..price.." Merchant's Favor"..(standing and ", "..standing or "")
end
local hyjal="Dust to Dust (60), Aisarra Nightmeadow in Mount Hyjal. Choose one of four."
-- Provisional glove spell IDs and consumed item quantities. Tools excluded.
local recipes = {
  ["Superior Strength"]={1248640,{20725,4},{16203,8},{7076,2},effect=2563,output=273623,skill=300,stats={Strength=15},source=supply(240,"Honored")},
  ["Greater Strength"]={20013,{16203,4},{16204,4},effect=8207,output=273550,skill=295,stats={Strength=10},source="Formula drops from Spirestone Mystics in Blackrock Spire"},
  ["Greater Agility"]={20012,{16202,2},{16204,2},effect=8206,output=273549,skill=270,stats={Agility=10},source="Formula drops in Azshara"},
  Agility={13815,{11137,1},effect=1887,skill=210,stats={Agility=7},source="Enchanting trainer"},
  Strength={13887,{11174,1},{11137,2},effect=927,skill=225,stats={Strength=7},source="Enchanting trainer"},
  ["Arcane Power"]={1213626,{20725,2},{14344,5},{12753,1,"Gather in Scholomance"},effect=7647,skill=300,stats={["Arcane Damage"]=20},source=supply(240,"Honored")},
  ["Natural Power"]={1248645,{20725,2},{14344,5},{248822,4},effect=8213,skill=300,stats={["Nature Damage"]=20},source=supply(240,"Honored")},
  ["Advanced Skinning"]={1248528,{11176,2},{15407,1},effect=8210,skill=250,stats={Skinning=10},source="Formula from Spitelash Myrmidons in Azshara"},
  ["Advanced Mining"]={13841,{11137,2},{6037,1},effect=906,skill=215,stats={Mining=5},source="Formula: Enchant Gloves - Advanced Mining"},
  ["Advanced Herbalism"]={13868,{11137,2},{8838,1},effect=909,skill=225,stats={Herbalism=5},source="Formula drops in Swamp of Sorrows"},
  Skinning={13698,{11137,1},{7392,1},effect=865,skill=200,stats={Skinning=5},source="Formula: Enchant Gloves - Skinning"},
  Mining={13612,{11083,1},{2772,1},effect=844,skill=145,stats={Mining=2},source="Formula: Enchant Gloves - Mining"},
  Herbalism={13617,{11083,1},{3356,1},effect=845,skill=145,stats={Herbalism=2},source="Formula: Enchant Gloves - Herbalism"},
  Fishing={13620,{11083,1},{6370,1},effect=846,skill=145,stats={Fishing=2},source="Formula: Enchant Gloves - Fishing"},
}
local function safe(fn,...)
  if type(fn)=="function" then
    local ok,v=pcall(fn,...)
    if ok then return v end
  end
end
local function market()
  return Auctionator and Auctionator.API and Auctionator.API.v1 or {}
end
function ns.money(n)
  if n==nil then return "N/A" end
  n=math.floor(n+.5)
  if n<100 then return string.format("|cffec955c%dc|r",n) end
  if n<10000 then return string.format("|cffc7d3e0%ds|r |cffec955c%02dc|r",math.floor(n/100),n%100) end
  return string.format("|cffffd34e%dg|r |cffc7d3e0%02ds|r |cffec955c%02dc|r",math.floor(n/10000),math.floor(n/100)%100,n%100)
end
-- Keep text-only amounts in exports and native tooltips.
function ns.coins(n)
  local text=ns.money(n)
  local icons={g="Gold",s="Silver",c="Copper"}
  return (text:gsub("(%d)([gsc])|r",function(digit,unit)
    return digit.."|r|TInterface\\MoneyFrame\\UI-"..icons[unit].."Icon:11:11:1:0|t"
  end))
end
function ns.quoteAge(n)
  if not n then return "age unknown" end
  if n==0 then return "today" end
  if n==1 then return "yesterday" end
  return n.." days ago"
end
-- Forever spell, applied effect and purchasable scroll are separate IDs.
local catalog={
  Gloves=recipes,
  Back={
    Agility={1219587,{16203,3},{16204,9},{7078,1},effect=7667,skill=300,stats={Agility=5},source=supply(240,"Honored")},
    ["Lesser Agility"]={13882,{11174,1},effect=849,skill=225,stats={Agility=3},source="Formula: Enchant Cloak - Lesser Agility"},
    ["Minor Protection"]={7771,{10940,2},effect=783,skill=70,stats={Armor=10},source="Enchanting trainer"},
  },
  Wrists={
    ["Superior Strength"]={20010,{16204,6},{16203,6},effect=1885,output=273547,skill=295,stats={Strength=9},source="Formula drops from Deadwind Warlocks in Deadwind Pass"},
    ["Inferior Stamina"]={7418,{247786,1},effect=41,skill=1,stats={Stamina=2},source="Enchanting trainer"},
    ["Minor Agility"]={7779,{10940,1},{10938,2},effect=247,skill=80,stats={Agility=3},source="Enchanting trainer"},
    ["Minor Strength"]={7782,{10940,3},effect=248,skill=80,stats={Strength=3},source="Formula: Enchant Bracer - Minor Strength"},
    ["Minor Stamina"]={7457,{10940,2},effect=66,skill=50,stats={Stamina=3},source="Enchanting trainer"},
    ["Lesser Stamina"]={13501,{11083,1},effect=254,skill=130,stats={Stamina=4},source="Enchanting trainer"},
  },
  Feet={
    ["Greater Agility"]={20023,{16203,8},effect=1887,skill=295,stats={Agility=7},source="High-level world drop formula"},
    ["Lesser Agility"]={13637,{11083,1},effect=8204,output=273500,skill=160,stats={Agility=4},source="Enchanting trainer"},
    ["Minor Stamina"]={7863,{10940,4},effect=66,skill=125,stats={Stamina=3},source="Enchanting trainer"},
    ["Minor Speed"]={13890,{11177,1},{7909,1},{11174,1},effect=911,skill=225,bonus="+4% Movement Speed",source="Enchanting trainer"},
  },
  Chest={
    ["Greater Stats"]={20025,{14344,4},{16204,15},{16203,10},effect=1891,skill=300,bonus="+4 to all stats",stats={Strength=4,Agility=4,Stamina=4,Intellect=4,Spirit=4},source="Formula is a high-level world drop"},
    ["Minor Stats"]={13626,{10998,1},{11083,1},{11084,1},effect=847,skill=150,bonus="+1 to all stats",stats={Strength=1,Agility=1,Stamina=1,Intellect=1,Spirit=1},source="Enchanting trainer"},
    ["Inferior Stamina"]={7420,{10940,1},effect=41,skill=15,stats={Stamina=2},source="Enchanting trainer"},
  },
}
-- Additional Forever formulas, organized by the equipment slot they affect.
catalog["Neck"]=catalog["Neck"] or {}
catalog["Neck"]["Agility"]={1249059,{11175,2},{11178,2},{11176,6},{249410,4},{249430,2},effect=904,skill=210,stats={["Agility"]=5},source=supply(120,"Friendly")}
catalog["Neck"]["Strength"]={1249019,{11175,4},{11178,2},{11176,10},{249410,4},{249425,4},effect=856,skill=210,stats={["Strength"]=5},source=supply(120,"Friendly")}
catalog["Neck"]["Healing Power"]={1249058,{11175,3},{11178,2},{11176,4},{249391,4},{249424,4},effect=8219,skill=210,stats={["Healing"]=11,["Spell Damage"]=4},source=supply(120,"Friendly")}
catalog["Neck"]["Spell Power"]={1249057,{11175,5},{11178,2},{11176,8},{249409,2},{249430,2},effect=8218,skill=210,stats={["Healing"]=6,["Spell Damage"]=6},source=supply(120,"Friendly")}
catalog["Neck"]["Deflection"]={1249060,{11175,8},{11178,2},{11176,2},{249409,2},{249430,2},effect=925,skill=210,output=273634,stats={["Defense"]=5},source=supply(120,"Friendly")}

catalog["Wrists"]=catalog["Wrists"] or {}
catalog["Wrists"]["Superior Agility"]={1248599,{16204,3},{16203,3},{14344,1},effect=7656,skill=295,stats={["Agility"]=9},source="Formula drops from Thuzadin Acolytes in Stratholme"}
catalog["Wrists"]["Greater Agility"]={1248500,{11176,3},{11174,1},effect=1887,skill=240,output=273616,stats={["Agility"]=7},source="Formula drops from Deadwood Gardener"}
catalog["Wrists"]["Superior Stamina"]={20011,{16204,15},effect=1886,skill=300,output=273548,stats={["Stamina"]=9},source="High-level world drop formula"}
catalog["Wrists"]["Superior Intellect"]={1248661,{16203,10},effect=1901,skill=300,stats={["Intellect"]=9},source=supply(240,"Honored")}
catalog["Wrists"]["Healing Power"]={23802,{14344,2},{16204,20},{16203,4},{12803,6},effect=2566,skill=300,output=273575,stats={["Healing"]=24,["Spell Damage"]=8},source="Argent Dawn quartermasters at Revered"}
catalog["Wrists"]["Lesser Healing Power"]={1248498,{11134,2},effect=8209,skill=205,output=273615,stats={["Healing"]=16,["Spell Damage"]=6},source="Formula: Enchant Bracer - Lesser Healing Power"}
catalog["Wrists"]["Greater Spellpower"]={1220624,{16203,3},{16204,9},{12808,12},{8831,2},effect=7665,skill=300,stats={["Healing"]=16,["Spell Damage"]=16},source=supply(240,"Honored")}

catalog["Back"]=catalog["Back"] or {}
catalog["Back"]["Superior Defense"]={20015,{16204,8},effect=1889,skill=285,stats={["Armor"]=70},source="Lorelae Wintersong in Moonglade"}
catalog["Back"]["Greater Resistance"]={20014,{16202,1},{7077,1},{7075,1},{7079,1},{7081,1},{7972,1},effect=1888,skill=265,stats={["All Resistances"]=5},source="Formula drops from Atal'ai Witch Doctors in the Sunken Temple"}

catalog["Chest"]=catalog["Chest"] or {}
catalog["Chest"]["Major Stamina"]={20026,{16204,6},{14343,1},effect=1892,skill=275,stats={["Stamina"]=10},source="Qia in Everlook, Winterspring"}
catalog["Chest"]["Major Intellect"]={20028,{16203,3},{14343,1},effect=1893,skill=290,stats={["Intellect"]=10},source="Formula drops from Scarlet Enchanters in Eastern Plaguelands"}

catalog["Feet"]=catalog["Feet"] or {}
catalog["Feet"]["Greater Stamina"]={20020,{11176,6},effect=929,skill=260,stats={["Stamina"]=7},source="High-level world drop formula"}
catalog["Feet"]["Speed"]={1328948,{11178,2},{11176,8},{11175,2},{12361,1},effect=8737,skill=280,bonus="+8% Movement Speed",source=supply(180,"Honored")}
catalog["Feet"]["Spirit"]={20024,{16203,2},{16202,1},effect=851,skill=275,stats={["Spirit"]=5},source="Formula 16220. Forever source not confirmed"}

catalog["Off hand"]=catalog["Off hand"] or {}
catalog["Off hand"]["Wisdom"]={1219579,{14344,6},{16204,18},{7082,1},{7080,1},effect=7661,skill=300,stats={["Intellect"]=6,["Spirit"]=5},source=supply(240,"Honored")}
catalog["Off hand"]["Excellent Spirit"]={1219578,{20725,2},{16204,18},{7080,2},effect=7660,skill=300,stats={["Spirit"]=12},source=hyjal}

catalog["Main hand"]=catalog["Main hand"] or {}
catalog["Main hand"]["Healing Power"]={22750,{14344,4},{16203,8},{12803,6},{7080,6},{12811,1},effect=2505,skill=300,stats={["Healing"]=55,["Spell Damage"]=19},source="Formula listed from Druid of the Claw or Frost Elemental"}
catalog["Main hand"]["Spell Power"]={22749,{14344,4},{16203,12},{7078,4},{7080,4},{7082,4},{13926,2},effect=2504,skill=300,stats={["Spell Damage"]=30},source="Formula listed from Druid of the Claw or Deepscar Wendigo"}
catalog["Main hand"]["Insight"]={1248757,{10940,10},{11084,4},{11082,4},{249391,4},{249399,4},effect=8216,skill=140,bonus="Spellcast proc: +100% Spirit for 10 sec",source=supply(45)}
catalog["Main hand"]["Revelation"]={1248805,{11083,8},{11084,6},{11082,2},{249409,2},{249410,4},effect=8217,skill=140,bonus="Non-periodic spells that fail to crit can grant a critical strike bonus to the next spell",source=supply(45)}

catalog["Two-hand"]=catalog["Two-hand"] or {}
catalog["Two-hand"]["Agility"]={27837,{14344,10},{16203,6},{16204,14},{7082,4},effect=2646,skill=290,stats={["Agility"]=25},source="Meilosh at Timbermaw Hold"}
catalog["Two-hand"]["Mighty Healing Power"]={1248636,{248819,4},{16203,6},{249726,4},{249274,4},{20725,4},{248820,4},effect=8212,skill=300,stats={["Healing"]=100,["Spell Damage"]=34},source=supply(240,"Honored")}
catalog["Two-hand"]["Mighty Spell Power"]={1248607,{248819,2},{16203,6},{7076,4},{12808,4},{20725,2},{248820,2},effect=8211,skill=300,stats={["Healing"]=55,["Spell Damage"]=55},source=supply(240,"Honored")}

catalog.Wrists["Superior Deflection"]={1248665,{14344,3},effect=8214,skill=300,
  stats={Defense=9},source=supply(240,"Honored")}
catalog["Main hand"].Recovery={1248760,{11083,6},{11084,4},{11082,6},{249391,4},{2775,4},effect=8721,skill=140,
  output=273628,bonus="Parried or dodged attacks can restore 5% maximum health, 10 sec cooldown",source=supply(45)}
catalog["Main hand"].Crusader={20034,{14344,4},{12811,2},effect=1900,skill=300,output=273566,
  bonus="Melee proc: heals for 75-125 and grants +100 Strength for 15 sec",source="Formula drops from Scarlet Spellbinders in Western Plaguelands"}
catalog["Main hand"]["Fiery Weapon"]={13898,{11177,2},{7078,1},effect=803,skill=265,
  bonus="Melee proc: 40 Fire damage",source="Formula drops from Pyromancer Loregrain in Blackrock Depths"}
catalog["Two-hand"].Spellblasting={1219580,{20725,3},{16204,24},{12938,1,"Gather in the Plaguelands"},{8831,6},
  effect=7662,skill=300,stats={["Spell Damage"]=65,Healing=65},source=supply(240,"Honored")}

-- Libram turn-ins have their own fee and nonmarket components.
local function arcanum(spell,effect,item,name,stats,bonus,source,reagents,fee)
  local entry={spell,effect=effect,iconItem=item,display=name,stats=stats,bonus=bonus,
    source=source,quest=true,fee=fee}
  for _,reagent in ipairs(reagents) do entry[#entry+1]=reagent end
  return entry
end
local function voracity(spell,effect,item,stat)
  return arcanum(spell,effect,item,"Voracity ("..stat..")",{[stat]=8},nil,
    "Libram of Voracity, Burning Steppes (quest level 50)",
    {{11737,1},{11754,1},{11951,4,"Gather in Felwood"},{11563,4,"Un'Goro Eastern Pylon"}},300000)
end
local headAndLegs={
  ["Voracity (Strength)"]=voracity(15397,1506,11645,"Strength"),
  ["Voracity (Agility)"]=voracity(15402,1508,11647,"Agility"),
  ["Voracity (Stamina)"]=voracity(15400,1507,11646,"Stamina"),
  ["Voracity (Intellect)"]=voracity(15404,1509,11648,"Intellect"),
  ["Arcanum of Focus"]=arcanum(22844,2544,18330,"Arcanum of Focus",
    {Healing=8,["Spell Damage"]=8},nil,"Lorekeeper Lydros in Dire Maul, after Elven Legends",
    {{18333,1},{18335,1},{14344,4},{12753,2,"Gather in Scholomance"}}),
  ["Rapidity"]=arcanum(22840,2543,18329,"Arcanum of Rapidity",nil,"+1% Haste",
    "Lorekeeper Lydros in Dire Maul, after Elven Legends",
    {{18332,1},{18335,1},{14344,2},{12938,2,"Gather in the Plaguelands"}}),
  ["Constitution"]=arcanum(15389,1503,11642,"Lesser Arcanum of Constitution",{Health=150},nil,
    "Libram of Constitution, Burning Steppes (quest level 50)",
    {{11733,1},{11754,1},{8411,1,"Blasted Lands quest reward"},{11952,4,"Gather in Felwood"}},300000),
}
catalog.Head=headAndLegs
catalog.Legs=headAndLegs
catalog.Shoulders={
  ["Chromatic Mantle of the Dawn"]=arcanum(22599,2488,18182,"Chromatic Mantle of the Dawn",nil,
    "+5 to all magic resistances","Argent Dawn Exalted, Light's Hope Chapel (quest level 55)",
    {{12844,25,"Argent Dawn quest turn-in"}}),
}

-- Forever crafting data. Item IDs identify kit icons; enchant IDs identify applied effects.
local kits={
  Light={2152,useLevel=1,targetLevel=1,{2318,1},item=2304,effect=15,bonus="+1 Stamina, +8 Armor",stats={["Stamina"]=1,Armor=8},skill=1,source="Learned with Apprentice Leatherworking",texture=17},
  Medium={2165,useLevel=5,targetLevel=1,{2319,4},{2320,1},item=2313,effect=8481,bonus="+2 Stamina, +16 Armor",stats={["Stamina"]=2,Armor=16},skill=100,source="Leatherworking trainer (100)",texture=04},
  Heavy={3780,useLevel=20,targetLevel=15,{4234,5},{2321,1},item=4265,effect=8484,bonus="+3 Stamina, +24 Armor",stats={["Stamina"]=3,Armor=24},skill=125,source="Leatherworking trainer (125)",texture=16},
  Thick={10487,useLevel=30,targetLevel=25,{4304,5},{4291,1},item=8173,effect=8487,bonus="+4 Stamina, +32 Armor",stats={["Stamina"]=4,Armor=32},skill=175,source="Leatherworking trainer (175)",texture=07},
  Rugged={19058,useLevel=40,targetLevel=35,{8170,5},item=15564,effect=8490,bonus="+5 Stamina, +40 Armor",stats={["Stamina"]=5,Armor=40},skill=225,source="Leatherworking trainer (225)",texture=09},
  ["Forceful Medium"]={1255123,useLevel=15,targetLevel=1,{2313,1},{10940,2},{2454,2},item=252437,effect=8483,bonus="+4 Attack Power, +16 Armor",stats={["Attack Power"]=4,Armor=16},skill=80,source="Leatherworking 80: Pattern from Tamar (Orgrimmar) or Mahu (Thunder Bluff)",texture=04},
  ["Forceful Heavy"]={1255095,useLevel=30,targetLevel=15,{4265,1},{11083,2},{6662,2},item=252453,effect=8486,bonus="+6 Attack Power, +24 Armor",stats={["Attack Power"]=6,Armor=24},skill=135,source="Leatherworking 135: Pattern from Mahu (Thunder Bluff) or Jangdor Swiftstrider (Feralas)",texture=16},
  ["Forceful Thick"]={1255073,useLevel=40,targetLevel=25,{8173,1},{11137,2},{3391,2},item=252463,effect=8488,bonus="+8 Attack Power, +32 Armor",stats={["Attack Power"]=8,Armor=32},skill=185,source="Leatherworking 185: Pattern from Pawani (The Barrens) or Daniel Stitchsong (Redridge)",texture=07},
  ["Forceful Rugged"]={1254965,useLevel=50,targetLevel=35,{15564,1},{11176,2},{9206,2},{249429,1},{248824,1},item=252488,effect=8491,bonus="+10 Attack Power, +40 Armor",stats={["Attack Power"]=10,Armor=40},skill=235,source="Leatherworking 235: Pattern from Jangdor Swiftstrider (Feralas)",texture=09},
  ["Mystic Medium"]={1255124,{2313,1},{10940,2},{2455,2},useLevel=15,targetLevel=1,item=252436,effect=8482,stats={Healing=2,["Spell Damage"]=2,Armor=16},bonus="+2 Spell Power, +16 Armor",skill=80,source="Leatherworking 80: Pattern from leatherworking suppliers",texture=4},
  ["Mystic Heavy"]={1255096,{4265,1},{11083,2},{3385,2},useLevel=30,targetLevel=15,item=252452,effect=8485,stats={Healing=4,["Spell Damage"]=4,Armor=24},bonus="+4 Spell Power, +24 Armor",skill=135,source="Leatherworking 135: Pattern from leatherworking suppliers",texture=16},
  ["Mystic Thick"]={1255074,{8173,1},{11137,2},{3827,2},useLevel=40,targetLevel=25,item=252462,effect=8489,stats={Healing=5,["Spell Damage"]=5,Armor=32},bonus="+5 Spell Power, +32 Armor",skill=185,source="Leatherworking 185: Pattern from leatherworking suppliers",texture=7},
  ["Mystic Rugged"]={1254966,{15564,1},{11176,2},{13444,2},{249429,1},{248824,1},useLevel=50,targetLevel=35,item=252487,effect=8492,stats={Healing=6,["Spell Damage"]=6,Armor=40},bonus="+6 Spell Power, +40 Armor",skill=235,source="Leatherworking 235: Pattern from supply faction vendors at Honored",texture=9},
  ["Wild Leather"]={1306532,{248825,22},{14341,3},useLevel=60,targetLevel=45,item=279258,effect=8719,
    stats={Defense=4,Stamina=10},skill=300,source="Leatherworking 300: Pattern from The Barrow Deeps (10-player)",texture=9},
}
-- Profile guide additions. Applied enchant, crafting spell, and tradable item IDs differ.
recipes["Minor Haste"]={13948,{11178,1},{8153,1},effect=931,skill=250,bonus="+1% attack and casting speed",
  source="Artisan Enchanting trainer"}
recipes["Holy Power"]={1213622,{20725,2},{14344,5},{13180,2,"Gather in Stratholme"},{12735,1},effect=7646,skill=300,
  stats={["Holy Damage"]=20},source=supply(240,"Honored")}
catalog["Off hand"]["Superior Intellect"]={1219577,{20725,2},{16204,18},{7082,2},effect=7659,output=273598,skill=300,
  stats={Intellect=9},source=hyjal}
catalog.Chest.Absorption={1249071,{11176,10},{11175,4},{11178,2},effect=8220,skill=220,
  bonus="25% chance on hit to absorb 50 damage, 5 sec cooldown",source=supply(120,"Friendly")}
catalog.Shield={
  ["Excellent Stamina"]={1219581,{14344,6},{16204,18},{7076,2},effect=7663,output=273602,skill=300,stats={Stamina=12},source=hyjal},
  ["Greater Stamina"]={20017,{11176,6},effect=1886,output=273554,skill=265,stats={Stamina=9},source="Mythrin'dir (Darnassus) or Daniel Bartlett (Undercity), limited stock"},
  ["Critical Strike"]={1220623,{14344,5},{16204,15},{12938,1,"Gather in the Plaguelands"},effect=7664,output=273605,skill=300,bonus="+1% critical strike chance",source=hyjal},
  ["Minor Stamina"]={13378,{10998,1},{10940,1},effect=66,skill=105,stats={Stamina=3},source="Enchanting trainer"},
  ["Lesser Protection"]={13464,{10940,1},{10978,1},effect=848,skill=115,stats={Armor=30},source="World-drop formula"},
  ["Lesser Spirit"]={13485,{10998,1},{10940,2},effect=255,skill=130,stats={Spirit=3},source="Enchanting trainer"},
  Spirit={13659,{11134,1},{11137,1},effect=851,skill=180,stats={Spirit=5},source="Enchanting trainer"},
  ["Lesser Block"]={13689,{11135,1},{11137,1},{11139,1},effect=863,skill=195,bonus="+2% Block Chance",source="World-drop formula"},
  ["Greater Spirit"]={13905,{11174,2},{11176,1},effect=907,skill=230,stats={Spirit=7},source="Enchanting trainer"},
  ["Superior Spirit"]={20016,{16203,2},{16204,4},effect=1890,skill=280,stats={Spirit=9},source="Scarlet Warder in Eastern Plaguelands"},
  ["Iron Shield Spike"]={7221,{3575,6},{3478,4},item=6042,effect=43,profession=164,skill=125,applySkill=150,texture=1,display="Iron Shield Spike",bonus="Deals 8-12 damage on block",source="Plans from drops or fishing"},
  ["Mithril Shield Spike"]={9939,{3860,4},{6037,2},{7966,4},item=7967,effect=463,profession=164,skill=215,applySkill=215,texture=2,display="Mithril Shield Spike",bonus="Deals 16-20 damage on block",source="World-drop plans (learn at Blacksmithing 190)"},
  ["Thorium Shield Spike"]={16651,{12359,4},{12644,4},{7076,2},item=12645,effect=1704,profession=164,skill=275,applySkill=250,display="Thorium Shield Spike",bonus="Deals 20-30 damage on block",source="World-drop plans, including Blackrock Spire trash (learn at 250)"},
}
catalog["Main hand"].Agility={23800,{14344,6},{16203,6},{16204,4},{7082,2},effect=2564,output=273573,skill=290,
  stats={Agility=15},source="Meilosh at Timbermaw Hold"}
catalog["Two-hand"]["Superior Impact"]={20030,{14344,4},{16204,10},effect=1896,output=273562,skill=295,
  stats={["Weapon Damage"]=9},source="Formula drops from Blackhand Elites in Blackrock Spire"}
catalog.Ranged={
  ["Crude Scope"]={3977,{4361,1},{774,1},{4359,1},item=4405,effect=30,profession=202,skill=60,useLevel=5,
    display="Crude Scope",bonus="+1 ranged weapon damage",source="Engineering trainer"},
  ["Standard Scope"]={3978,{4371,1},{1206,1},item=4406,effect=32,profession=202,skill=110,useLevel=10,
    display="Standard Scope",bonus="+2 ranged weapon damage",source="Engineering trainer"},
  ["SAF-T Ultra Precision Scope"]={1306546,{251290,1},{251291,12},item=279272,effect=8720,profession=202,skill=300,useLevel=60,
    display="SAF-T Ultra Precision Scope",bonus="+2% ranged critical strike chance",source="Schematic drops in The Barrow Deeps"},
  ["Sniper Scope"]={12620,{10559,1},{7910,1},{6037,2},item=10548,effect=664,profession=202,skill=240,useLevel=40,
    display="Sniper Scope",bonus="+7 ranged weapon damage",source="Schematic: Sniper Scope (world drop)"},
}
catalog.Shoulders["Shadow Mantle of the Dawn"]=arcanum(22596,2487,18173,"Shadow Mantle of the Dawn",
  nil,"+5 Shadow Resistance","Argent Dawn Revered. Turn in 10 Argent Dawn Valor Tokens for Mantles of the Dawn, then buy from a quartermaster for 9g.",
  {{12844,10,"Argent Dawn unlock quest token"}})
headAndLegs["Voracity (Spirit)"]=voracity(15406,1510,11649,"Spirit")

-- Forever tooltip quantities cross-checked against the local recipe index.
catalog.Back["Minor Resistance"]={7454,{10940,1},{10938,1},effect=65,skill=45,stats={["All Resistances"]=2},source="Enchanting trainer"}
catalog.Shield["Lesser Stamina"]={13631,{11134,1},effect=852,skill=155,stats={Stamina=5},source="Enchanting trainer"}
catalog.Shield.Stamina={13817,{11137,2},effect=929,skill=210,stats={Stamina=7},source="World-drop formula from mid-level enemies"}
catalog["Two-hand"]["Lesser Impact"]={13529,{11083,1},{11084,1},effect=1897,skill=145,stats={["Weapon Damage"]=5},source="Enchanting trainer"}
local weaponRecipes=catalog["Main hand"]
weaponRecipes["Minor Striking"]={7788,{10940,1},{10938,1},{10978,1},effect=250,skill=90,stats={["Weapon Damage"]=1},source="Enchanting trainer"}
weaponRecipes.Striking={13693,{11135,1},{11139,1},effect=943,skill=195,stats={["Weapon Damage"]=3},source="Enchanting trainer"}
weaponRecipes["Greater Striking"]={13943,{11178,1},{11175,1},effect=805,skill=245,stats={["Weapon Damage"]=4},source="Enchanting trainer"}
catalog["Off-hand weapon"]={Agility=weaponRecipes.Agility}
for _,name in ipairs({"Minor Striking","Striking","Greater Striking"}) do
  catalog["Off-hand weapon"][name]=weaponRecipes[name]
  catalog["Two-hand"][name]=weaponRecipes[name]
end

ns.professionNames={[129]="First Aid",[164]="Blacksmithing",[165]="Leatherworking",[171]="Alchemy",[185]="Cooking",[202]="Engineering",[333]="Enchanting"}

-- Profession skill on the item is for application. Plans can have a different threshold.
local chain={7224,{3859,8},{3486,2},{4234,4},item=6041,effect=37,profession=164,skill=165,applySkill=190,
  bonus="Disarm immunity",source="Dropped plans for Steel Weapon Chain"}
for _,slot in ipairs({"Main hand","Off-hand weapon","Two-hand"}) do catalog[slot]["Steel Weapon Chain"]=chain end
catalog["Two-hand"]["Iron Counterweight"]={7222,{3575,4},{3478,2},{1705,1},item=6043,effect=34,profession=164,
  skill=140,applySkill=165,bonus="+3% weapon attack speed",source="Dropped plans for Iron Counterweight"}
catalog.Feet["Mithril Spurs"]={9964,{3860,4},{7966,3},item=7969,effect=464,profession=164,skill=235,applySkill=215,
  bonus="Increases mounted movement speed",source="Dropped plans (210 to learn, 235 on the crafting spell)"}

-- Additional Forever spell records, indexed in docs/Beta12.md.
catalog["Two-hand"]["Greater Impact"]={13937,{11178,1},{11176,1},effect=963,skill=240,stats={["Weapon Damage"]=7},source="Enchanting trainer"}
catalog["Two-hand"]["Impact"]={13695,{11137,2},{11139,1},effect=8205,skill=200,stats={["Weapon Damage"]=6},source="Enchanting trainer"}
catalog["Two-hand"]["Lesser Agility"]={1248510,{11137,2},{11139,1},{11174,1},effect=2618,skill=210,stats={["Agility"]=15},source="Firemane Scout in Dustwallow Marsh"}
catalog["Two-hand"]["Lesser Intellect"]={7793,{10938,4},effect=723,skill=100,stats={["Intellect"]=5},source="Formula vendors"}
catalog["Two-hand"]["Lesser Spirit"]={13380,{10998,1},{10940,3},effect=851,skill=110,stats={["Spirit"]=5},source="Dropped formula"}
catalog["Two-hand"]["Lesser Strength"]={1248511,{11137,1},{11139,1},{11174,2},effect=2563,skill=220,stats={["Strength"]=15},source="Hatecrest Sorceress in Feralas"}
catalog["Two-hand"]["Major Intellect"]={20036,{16203,12},{14344,2},effect=1904,skill=300,stats={["Intellect"]=9},source="Crimson Sorcerer in Stratholme"}
catalog["Two-hand"]["Major Spirit"]={20035,{16203,12},{14344,2},effect=1903,skill=300,stats={["Spirit"]=9},source="Scholomance Adept"}
catalog["Two-hand"]["Minor Impact"]={7745,{10940,1},{10978,1},effect=805,skill=100,stats={["Weapon Damage"]=4},source="Enchanting trainer"}
catalog["Two-hand"]["Strength"]={1248668,{14344,8},{16203,10},{16204,8},{12363,4},effect=8215,skill=290,stats={["Strength"]=25},source="Spectral Tutor in Scholomance"}
catalog["Feet"]["Agility"]={13935,{11175,1},effect=904,skill=235,stats={["Agility"]=5},source="Enchanting trainer"}
catalog["Feet"]["Lesser Spirit"]={13687,{11134,2},effect=8203,skill=190,stats={["Spirit"]=4},source="Dropped formula"}
catalog["Feet"]["Lesser Stamina"]={13644,{11083,2},effect=254,skill=170,stats={["Stamina"]=4},source="Enchanting trainer"}
catalog["Feet"]["Minor Agility"]={7867,{10940,3},{10998,1},effect=247,skill=125,stats={["Agility"]=3},source="Formula vendors"}
catalog["Feet"]["Stamina"]={13836,{11137,2},effect=852,skill=215,stats={["Stamina"]=5},source="Enchanting trainer"}
catalog["Wrists"]["Deflection"]={13931,{11174,2},{11176,1},effect=923,skill=235,stats={["Defense"]=7},source="Formula vendors"}
catalog["Wrists"]["Greater Intellect"]={20008,{16202,2},effect=1883,skill=255,stats={["Intellect"]=7},source="Vilebranch Shadowcaster in the Hinterlands"}
catalog["Wrists"]["Greater Spirit"]={13846,{11174,1},{11137,1},effect=907,skill=220,stats={["Spirit"]=7},source="Drops or fishing"}
catalog["Wrists"]["Greater Stamina"]={13945,{11176,3},effect=929,skill=245,stats={["Stamina"]=7},source="Dropped formula"}
catalog["Wrists"]["Greater Strength"]={13939,{11176,1},{11174,2},effect=927,skill=240,stats={["Strength"]=7},source="Enchanting trainer"}
catalog["Wrists"]["Intellect"]={13822,{11174,1},effect=905,skill=210,stats={["Intellect"]=5},source="Enchanting trainer"}
catalog["Wrists"]["Lesser Agility"]={1248460,{11134,1},effect=8204,skill=140,stats={["Agility"]=4},source="Quest reward or formula vendor"}
catalog["Wrists"]["Lesser Deflection"]={13646,{11134,1},{11083,1},effect=925,skill=170,stats={["Defense"]=5},source="Formula vendors"}
catalog["Wrists"]["Lesser Intellect"]={13622,{11082,1},effect=8734,skill=150,stats={["Intellect"]=3},source="Enchanting trainer"}
catalog["Wrists"]["Lesser Spirit"]={7859,{10998,1},effect=8203,skill=120,stats={["Spirit"]=4},source="Dropped formula"}
catalog["Wrists"]["Lesser Strength"]={13536,{11083,1},effect=823,skill=140,stats={["Strength"]=4},source="Formula vendors"}
catalog["Wrists"]["Mana Regeneration"]={23801,{16204,16},{16203,4},{7080,2},effect=2565,skill=290,stats={MP5=4},bonus="+4 mana per 5 sec",source="Argent Dawn quartermaster at Honored"}
catalog["Wrists"]["Minor Deflect"]={7428,{10938,1},effect=924,skill=1,stats={["Defense"]=3},source="Apprentice Enchanting"}
catalog["Wrists"]["Minor Healing Power"]={1248459,{10938,2},effect=8208,skill=90,stats={Healing=8,["Spell Damage"]=3},source="Dark Strand Cultist"}
catalog["Wrists"]["Minor Intellect"]={1248458,{10938,1},effect=246,skill=70,stats={["Intellect"]=3},source="Dropped formula"}
catalog["Wrists"]["Minor Spirit"]={7766,{10938,1},effect=243,skill=60,stats={["Spirit"]=3},source="Drops, fishing or pickpocketing"}
catalog["Wrists"]["Spirit"]={13642,{11134,1},effect=851,skill=165,stats={["Spirit"]=5},source="Enchanting trainer"}
catalog["Wrists"]["Stamina"]={13648,{11083,3},effect=852,skill=170,stats={["Stamina"]=5},source="Enchanting trainer"}
catalog["Wrists"]["Strength"]={13661,{11137,1},effect=856,skill=180,stats={["Strength"]=5},source="Enchanting trainer"}
catalog["Wrists"]["Superior Spirit"]={20009,{16202,2},{11176,7},effect=1884,skill=270,stats={["Spirit"]=9},source="Dropped formula"}
catalog["Chest"]["Greater Intellect"]={13663,{11134,1},effect=857,skill=185,stats={["Intellect"]=6},source="Enchanting trainer"}
catalog["Chest"]["Greater Stamina"]={13640,{11083,2},effect=850,skill=160,stats={["Stamina"]=6},source="Enchanting trainer"}
catalog["Chest"]["Intellect"]={13607,{11082,1},effect=843,skill=145,stats={["Intellect"]=4},source="Enchanting trainer"}
catalog["Chest"]["Lesser Absorption"]={13538,{10940,1},{10998,1},{11084,1},effect=63,skill=140,bonus="5% chance on hit to absorb 25 damage, once per 5 sec",source="Enchanting trainer"}
catalog["Chest"]["Lesser Intellect"]={7776,{10938,2},effect=246,skill=80,stats={["Intellect"]=3},source="Wrathtail Sea Witch in Ashenvale"}
catalog["Chest"]["Lesser Stamina"]={7748,{10940,1},{10938,1},effect=242,skill=60,stats={["Stamina"]=3},source="Enchanting trainer"}
catalog["Chest"]["Lesser Stats"]={13700,{11135,1},{11137,1},{11139,1},effect=866,skill=200,stats={Agility=2,Intellect=2,Spirit=2,Strength=2,Stamina=2},bonus="+2 to all stats",source="Enchanting trainer"}
catalog["Chest"]["Minor Absorption"]={7426,{10938,1},effect=44,skill=40,bonus="2% chance on hit to absorb 10 damage, once per 5 sec",source="Enchanting trainer"}
catalog["Chest"]["Minor Intellect"]={7443,{10938,1},effect=24,skill=20,stats={["Intellect"]=2},source="Formula vendors"}
catalog["Chest"]["Stamina"]={7857,{10940,2},{10998,1},effect=254,skill=120,stats={["Stamina"]=4},source="Enchanting trainer"}
catalog["Chest"]["Stats"]={13941,{11178,1},{11176,1},{11175,1},effect=928,skill=245,stats={Agility=3,Intellect=3,Spirit=3,Strength=3,Stamina=3},bonus="+3 to all stats",source="Enchanting trainer"}
catalog["Chest"]["Superior Intellect"]={13917,{11175,1},effect=913,skill=230,stats={["Intellect"]=8},source="Enchanting trainer"}
catalog["Chest"]["Superior Stamina"]={13858,{11137,3},effect=908,skill=220,stats={["Stamina"]=8},source="Enchanting trainer"}
catalog["Back"]["Defense"]={13635,{11138,1},{11083,1},effect=848,skill=155,stats={["Armor"]=30},source="Enchanting trainer"}
catalog["Back"]["Fire Resistance"]={13657,{11134,1},{7068,1},effect=2463,skill=175,bonus="+12 Fire Resistance",source="Enchanting trainer"}
catalog["Back"]["Greater Defense"]={13746,{11137,1},effect=884,skill=205,stats={["Armor"]=60},source="Enchanting trainer"}
catalog["Back"]["Lesser Fire Resistance"]={7861,{6371,1},{10998,1},effect=256,skill=125,bonus="+10 Fire Resistance",source="Enchanting trainer"}
catalog["Back"]["Lesser Protection"]={13421,{10940,3},{10978,1},effect=744,skill=115,stats={["Armor"]=20},source="Enchanting trainer"}
catalog["Back"]["Lesser Shadow Resistance"]={13522,{10998,1},{6048,1},effect=804,skill=135,bonus="+10 Shadow Resistance",source="Dropped formula"}
catalog["Back"]["Minor Agility"]={13419,{10998,1},effect=247,skill=110,stats={["Agility"]=3},source="Drops or formula vendor"}
catalog["Back"]["Resistance"]={13794,{11174,1},effect=903,skill=205,bonus="+3 All Resistances",source="Enchanting trainer"}
catalog["Gloves"]["Lotus Claw"]={1294054,{248822,1},{14343,2},{16204,12},{16202,4},effect=8695,skill=295,bonus="Chance for Death Lotus when gathering herbs in Hyjal",source="Dala Fairmaw in Mount Hyjal"}
catalog["Gloves"]["Riding Skill"]={13947,{11178,1},{11176,2},effect=930,skill=250,bonus="Increases mounted movement speed",source="Dropped formula"}
catalog["Shield"]["Frost Resistance"]={13933,{11178,1},{3829,1},effect=926,skill=235,bonus="+8 Frost Resistance",source="Dropped formula"}
catalog["Main hand"]["Demonslaying"]={13915,{11177,1},{11176,1},{9224,1},effect=912,skill=230,bonus="Chance to stun and damage demons",source="Dropped formula"}
catalog["Main hand"]["Icy Chill"]={20029,{14343,4},{7080,1},{7082,1},{13467,1},effect=1894,skill=285,bonus="Chance to slow movement and attacks",source="Anguished Highborne in Winterspring"}
catalog["Main hand"]["Lesser Beastslayer"]={13653,{5637,1},{11138,1},effect=853,skill=175,stats={["Beastslaying"]=6},source="Dropped formula"}
catalog["Main hand"]["Lesser Elemental Slayer"]={13655,{7067,1},{11138,1},effect=854,skill=175,stats={["Elemental Slayer"]=6},source="Dropped formula"}
catalog["Main hand"]["Lesser Striking"]={13503,{11083,1},{11084,1},effect=241,skill=140,stats={["Weapon Damage"]=2},source="Enchanting trainer"}
catalog["Main hand"]["Lifestealing"]={20032,{14344,6},{12808,6},{12803,6},effect=1898,skill=300,bonus="Chance to drain health on hit",source="Spectral Researcher in Scholomance"}
catalog["Main hand"]["Mighty Intellect"]={23804,{14344,15},{16203,12},{16204,20},effect=2568,skill=300,stats={["Intellect"]=22},source="Thorium Brotherhood at Revered, Lokhtos Darkbargainer"}
catalog["Main hand"]["Mighty Spirit"]={23803,{14344,10},{16203,8},{16204,15},effect=2567,skill=300,stats={["Spirit"]=22},source="Thorium Brotherhood at Honored, Lokhtos Darkbargainer"}
catalog["Main hand"]["Minor Beastslayer"]={7786,{10940,2},{10939,1},effect=249,skill=90,stats={["Beastslaying"]=2},source="Dropped formula"}
catalog["Main hand"]["Strength"]={23799,{14344,6},{16203,6},{16204,4},{7076,2},effect=2563,skill=290,stats={["Strength"]=15},source="Thorium Brotherhood at Friendly, Lokhtos Darkbargainer"}
catalog["Main hand"]["Superior Striking"]={20031,{14344,2},{16203,10},effect=1897,skill=300,stats={["Weapon Damage"]=5},source="Spirestone Warlord in Blackrock Spire"}
catalog["Main hand"]["Unholy Weapon"]={20033,{14344,4},{12808,4},effect=1899,skill=295,bonus="Chance to reduce enemy melee damage",source="Thuzadin Shadowcaster in Stratholme"}
catalog["Main hand"]["Winter's Might"]={21931,{11135,1},{11137,1},{11139,1},{3819,1},effect=2443,skill=190,stats={["Frost Damage"]=15},source="A Ticking Present during Winter Veil"}
-- Generic melee recipes also apply to the second weapon and to two-handers.
-- Preserve the distinct two-hand Strength recipe and avoid ambiguous IDs.
for _,name in ipairs({"Demonslaying","Icy Chill","Lesser Beastslayer","Lesser Elemental Slayer",
  "Lesser Striking","Lifestealing","Mighty Intellect","Mighty Spirit","Minor Beastslayer",
  "Strength","Superior Striking","Unholy Weapon","Winter's Might"}) do
  catalog["Off-hand weapon"][name]=weaponRecipes[name]
  local key=name=="Strength" and "Strength (weapon)" or name
  catalog["Two-hand"][key]=weaponRecipes[name]
end
catalog.Ranged["Accurate Scope"]={3979,{4371,1},{1529,1},{3864,1},item=4407,effect=33,profession=202,
  skill=180,useLevel=20,bonus="+3 ranged weapon damage",source="Engineering schematic vendors"}
catalog.Ranged["Deadly Scope"]={12597,{10559,1},{7909,2},{4304,2},item=10546,effect=663,profession=202,
  skill=210,useLevel=30,bonus="+5 ranged weapon damage",source="Engineering schematic vendors"}
catalog.Ranged["Biznicks 247x128 Accurascope"]={22793,{17011,2},{7076,2},{16006,4},{11371,6},{16000,1},
  item=18283,effect=2523,profession=202,skill=300,useLevel=50,bonus="+3% ranged hit",source="Molten Core schematic, Forever access unconfirmed"}
kits.Core={22727,{17012,3},{14341,2},item=18251,effect=2503,skill=300,useLevel=50,targetLevel=45,
  stats={Defense=3},source="Golemagg pattern, Forever access unconfirmed"}

catalog.Wrists.Agility={1248497,{11137,1},effect=904,skill=190,stats={Agility=5},source="Formula drops from Mage Hunter"}
catalog.Back["Greater Fire Resistance"]={25081,{20725,3},{14344,8},{7078,4},effect=2619,skill=300,
  bonus="+15 Fire Resistance",source="Kania in Silithus at Cenarion Circle Friendly"}
catalog.Back["Greater Nature Resistance"]={25082,{20725,2},{14344,8},{12803,4},effect=2620,skill=300,
  bonus="+15 Nature Resistance",source="Kania in Silithus at Cenarion Circle Honored"}
local kitSlots={Chest=true,Gloves=true,Legs=true,Feet=true}
local function lookup(row)
  local slot,name=row[3],row[5]
  local list=catalog[slot]
  return (kitSlots[slot] and kits[name]) or (list and list[name])
    or ((slot=="Two-hand" or slot=="Off-hand weapon") and catalog["Main hand"][name])
end
ns.catalogRecipe=lookup
function ns.addLocalEnchant(slot,name,recipe)
  catalog[slot]=catalog[slot] or {}
  catalog[slot][name]=recipe
  ns.rows[#ns.rows+1]={"All","Any",slot,"-",name,"Custom entry","Custom","Local editor"}
end
-- Every implemented recipe is searchable. The ranking data supplies its own tiers.
if ns.rows then
  local listed={}
  for _,row in ipairs(ns.rows) do listed[row[3].."|"..row[5]]=true end
  for slot in pairs(kitSlots) do
    for name in pairs(kits) do
      if not listed[slot.."|"..name] then
        ns.rows[#ns.rows+1]={"All","Any",slot,"-",name,"Armor kit.","Unranked","docs/ForeverCatalog.md"}
      end
    end
  end
  for slot,recipesForSlot in pairs(catalog) do
    for name in pairs(recipesForSlot) do
      local key=slot.."|"..name
      if not listed[key] then
        ns.rows[#ns.rows+1]={"All","Any",slot,"-",name,"Catalog entry without a guide tier.","Unranked","docs/ClassGuides.md"}
      end
    end
  end
end

local scopeTargets={[2]=true,[3]=true,[18]=true}
-- Application requirements are independent of the profession needed to craft a kit.
function ns.applicationRequirements(row,level,targetLevel,target)
  local recipe=lookup(row)
  if not recipe then return end
  local requirements={}
  if recipe.applySkill then
    requirements[#requirements+1]="Apply: "..ns.professionNames[recipe.profession].." "..recipe.applySkill
  end
  if recipe.useLevel then requirements[#requirements+1]="Use at level "..recipe.useLevel end
  if recipe.targetLevel and recipe.targetLevel>1 then
    requirements[#requirements+1]="Target item level "..recipe.targetLevel.."+"
  end
  local blocked=level and recipe.useLevel and level<recipe.useLevel
  local targetBlocked=targetLevel and recipe.targetLevel and targetLevel<recipe.targetLevel
  local reason
  if blocked then reason="Requires level "..recipe.useLevel end
  if targetBlocked then
    local targetReason="Equipped item below ilvl "..recipe.targetLevel
    reason=reason and (reason..", "..targetReason) or targetReason
  end
  if row[3]=="Ranged" then
    requirements[#requirements+1]="Requires bow, gun or crossbow"
    if target and target.subclass and (target.itemClass~=2 or not scopeTargets[target.subclass]) then
      local incompatible="Equipped ranged weapon cannot take a scope"
      reason=reason and (reason..", "..incompatible) or incompatible
    end
  end
  if recipe.item==6043 then
    requirements[#requirements+1]="Two-handed sword, mace, axe or polearm"
    local kind=target and target.subclass
    if kind and kind~=1 and kind~=5 and kind~=6 and kind~=8 then reason="Incompatible two-hand weapon" end
  end
  if #requirements>0 then return table.concat(requirements,"  /  "),reason end
end

function ns.effectName(slot,id)
  -- Generic and two-handed recipes can leave the exact same permanent effect.
  if slot=="Two-hand" and id==805 then return "Minor Impact" end
  if slot=="Two-hand" and id==1897 then return "Lesser Impact" end
  if slot=="Two-hand" and id==2563 then return "Lesser Strength" end
  for name,recipe in pairs(catalog[slot] or {}) do
    if recipe.effect==id then return name end
  end
  if slot=="Two-hand" or slot=="Off-hand weapon" then
    for name,recipe in pairs(catalog["Main hand"]) do
      if recipe.effect==id then
        -- A two-hand recipe can share a display name with a generic weapon enchant.
        return name,catalog[slot] and catalog[slot][name] and "Main hand" or nil
      end
    end
  end
  if kitSlots[slot] then
    for name,recipe in pairs(kits) do
      if recipe.effect==id then return name end
    end
  end
end
function ns.displayName(row)
  local recipe=lookup(row)
  if not recipe then return row[5] end
  return recipe.display or (kits[row[5]]==recipe and (row[5].." Armor Kit")) or row[5]
end
local function statText(stats,format)
  local fields={}
  for name,value in pairs(stats) do
    fields[#fields+1]=string.format(format,value,name)
  end
  table.sort(fields)
  return table.concat(fields,", ")
end

-- Only count slots on worn gear we can evaluate. Relics do not take scopes.
function ns.trackedSlot(slot,item)
  if not catalog[slot] and not kitSlots[slot] then return false end
  if slot=="Ranged" then return item.itemClass==2 and scopeTargets[item.subclass]==true end
  return true
end

function ns.enhancementStats(slot,name)
  local recipe=lookup({nil,nil,slot,nil,name})
  return recipe and recipe.stats
end

function ns.effectText(row)
  local recipe=lookup(row)
  if not recipe then return "Effect details not recorded" end
  local spell=recipe[1]
  local description=spell and not recipe.item and safe(C_Spell and C_Spell.GetSpellDescription or GetSpellDescription,spell)
  return recipe.bonus or (recipe.stats and statText(recipe.stats,"%+d %s")) or (description and description~="" and description) or "Effect details not recorded"
end
function ns.recipeSource(row)
  local recipe=lookup(row)
  if not recipe then return "Recipe source not recorded" end
  local source=recipe.source or "Recipe source not recorded"
  local profession=recipe.profession or (recipe.item and 165 or 333)
  if recipe.quest or source:find("^Leatherworking ") then return source end
  return ns.professionNames[profession].." "..(recipe.skill or "skill unverified").."  /  "..source
end
function ns.enhancementLink(row)
  local recipe=lookup(row)
  if not recipe then return end
  local item=recipe.item or recipe.iconItem or recipe.output
  if item then return "item:"..item end
  if recipe[1] then return "spell:"..recipe[1] end
end

-- The owning widget always supplies readable fallback text for an uncached or missing link.
function ns.tooltipLink(link)
  if not link or not GameTooltip.SetHyperlink then return end
  pcall(GameTooltip.SetHyperlink,GameTooltip,link)
end

function ns.materialTooltip(material)
  if not material then return end
  ns.tooltipLink("item:"..material.id)
  GameTooltip:AddLine(material.name.."  /  Bags "..(material.held or "?").."/"..material.qty,1,.9,.66,true)
  local pricing=material.nonmarket or (ns.money(material.price).." each  /  "..material.age)
  GameTooltip:AddLine(pricing,1,1,1,true)
end

function ns.materialReadiness(materials)
  if not materials or #materials==0 then return end
  local missing,unavailable=0,0
  for _,material in ipairs(materials) do
    if material.held==nil then unavailable=unavailable+1
    elseif material.held<material.qty then missing=missing+1 end
  end
  if unavailable>0 then
    return missing>0 and (missing.." short, "..unavailable.." bag counts unavailable")
      or (unavailable.." bag counts unavailable")
  end
  if missing>0 then return missing.." reagent types short" end
  return "All reagents in bags"
end

function ns.icon(row)
  local recipe=lookup(row)
  local iconItem=recipe and (recipe.iconItem or recipe.item)
  if iconItem then
    return ns.itemIcon(iconItem)
      or (recipe.texture and string.format("Interface\\Icons\\INV_Misc_ArmorKit_%02d",recipe.texture))
      or "Interface\\Icons\\INV_Misc_QuestionMark"
  end
  local id=recipe and recipe[1]
  return (id and safe(C_Spell and C_Spell.GetSpellTexture or GetSpellTexture,id))
    or (row[5]:find("Agility",1,true) and "Interface\\Icons\\Spell_Nature_Invisibilty")
    or (row[5]:find("Strength",1,true) and "Interface\\Icons\\Spell_Nature_Strength")
    or (row[5]:find("Stamina",1,true) and "Interface\\Icons\\Spell_Nature_Rejuvenation")
    or (row[5]:find("Healing",1,true) and "Interface\\Icons\\Spell_Holy_Heal")
    or (row[5]:find("Armor",1,true) and "Interface\\Icons\\INV_Misc_ArmorKit_09")
    or "Interface\\Icons\\Trade_Engraving"
end
function ns.marketItemIDs()
  local ids={}
  local function include(recipe,item)
    if item then ids[item]=true end
    if recipe then
      for i=2,#recipe do
        if not recipe[i][3] then ids[recipe[i][1]]=true end
      end
    end
  end
  for _,row in ipairs(ns.rows or {}) do
    local recipe=lookup(row)
    if recipe then include(recipe,recipe.item or recipe.output) end
  end
  for _,entry in ipairs(ns.consumables or {}) do include(entry.recipe,entry.item) end
  return ids
end

function ns.marketAvailable()
  if ns.priceStatus then return ns.priceStatus() end
  return type(market().GetAuctionPriceByItemID)=="function"
end

local quoteCache,countCache,infoCache

function ns.beginMarketRead()
  quoteCache,countCache,infoCache={},{},{}
end

function ns.endMarketRead()
  quoteCache,countCache,infoCache=nil,nil,nil
end

function ns.auctionatorQuote(id)
  local api=market()
  local price=safe(api.GetAuctionPriceByItemID,addon,id)
  if type(price)~="number" or price<=0 or price==math.huge or price~=price then return nil,nil end
  local age=safe(api.GetAuctionAgeByItemID,addon,id)
  if type(age)~="number" or age<0 or age==math.huge or age~=age then age=nil end
  return price,age
end

function ns.itemQuote(id)
  if ns.snapshotQuote then return ns.snapshotQuote(id) end
  if not quoteCache then return ns.auctionatorQuote(id) end
  local result=quoteCache[id]
  if not result then
    local price,age=ns.auctionatorQuote(id)
    result={price=price,age=age}
    quoteCache[id]=result
  end
  return result.price,result.age
end

function ns.itemCount(id)
  if countCache and countCache[id]~=nil then return countCache[id] or nil end
  local count=safe(C_Item and C_Item.GetItemCount or GetItemCount,id,false)
  if countCache then countCache[id]=count or false end
  return count
end

function ns.turnInFee(row)
  local recipe=lookup(row)
  return recipe and recipe.fee
end

function ns.outputQuote(row)
  local recipe=lookup(row)
  local output=recipe and (recipe.item or recipe.output)
  if not output then return end
  local price,age=ns.itemQuote(output)
  return price,age,output
end

function ns.recipeProfession(row)
  local recipe=lookup(row)
  if not recipe or not recipe[1] or recipe.quest then return end
  return recipe.profession or (recipe.item and 165 or 333),recipe[1],recipe.skill
end

local function itemName(id)
  if infoCache and infoCache[id] then return infoCache[id] end
  local name=safe(C_Item and C_Item.GetItemInfo or GetItemInfo,id) or ("Item #"..id)
  if infoCache then infoCache[id]=name end
  return name
end

function ns.gearRecipes(profession)
  local result={}
  for _,row in ipairs(ns.rows or {}) do
    local skillLine,spell=ns.recipeProfession(row)
    if skillLine==profession and spell and not result[spell] then
      local recipe=lookup(row)
      result[spell]={recipe=recipe,item=recipe.item or recipe.output}
    end
  end
  return result
end

function ns.recipeSearchText(row)
  local recipe=lookup(row)
  if not recipe then return "" end
  local fields={ns.recipeSource(row)}
  for i=2,#recipe do
    local id=recipe[i][1]
    fields[#fields+1]=itemName(id)
  end
  return table.concat(fields," ")
end

function ns.matchesQuery(query,text)
  text=text:lower()
  for term in query:lower():gmatch("%S+") do
    if not text:find(term,1,true) then return false end
  end
  return true
end

function ns.quoteRecipe(recipe)
  if not recipe or #recipe<2 then return nil,{"No material mapping yet."} end
  local total,complete,oldest,unknown,pricedInputs=0,true,nil,false,0
  local materials={}
  local lines={recipe.quest and "Quest turn-in  /  bags held vs required" or ("Recipe #"..recipe[1].."  /  bags held vs required")}
  for i=2,#recipe do
    local id,qty,nonmarket=unpack(recipe[i])
    local price,age
    if not nonmarket then price,age=ns.itemQuote(id) end
    local held=ns.itemCount(id)
    local name=itemName(id)
    if not nonmarket then
      pricedInputs=pricedInputs+1
      if price then total=total+price*qty else complete=false end
      if age then oldest=math.max(oldest or 0,age) else unknown=true end
    end
    materials[#materials+1]={id=id,name=name,qty=qty,held=held,price=price,age=ns.quoteAge(age),nonmarket=nonmarket,
      icon=safe(C_Item and C_Item.GetItemIconByID or GetItemIcon,id)}
    local mark=held and held>=qty and "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t " or ""
    local pricing=nonmarket or (ns.money(price).." each   "..ns.money(price and price*qty).."   "..ns.quoteAge(age))
    lines[#lines+1]=mark..name.."  "..(held or "?").."/"..qty.."   "..pricing
  end
  local totalLabel=recipe.quest and "Market inputs " or "Full material cost "
  local summary=pricedInputs>0 and ((complete and totalLabel or "Incomplete. Known subtotal ")..ns.money(total))
    or "Nonmarket requirements"
  if recipe.fee then summary=summary.."  |  Turn-in fee "..ns.money(recipe.fee) end
  lines[#lines+1]=summary
  lines[#lines+1]="Oldest known quote: "..ns.quoteAge(oldest)..(unknown and " (incomplete ages)" or "")
  if not ns.marketAvailable() then lines[#lines+1]="No market data" end
  return complete and pricedInputs>0 and total or nil,lines,materials,oldest,unknown
end
function ns.quote(row)
  return ns.quoteRecipe(lookup(row))
end

function ns.itemIcon(id)
  return safe(C_Item and C_Item.GetItemIconByID or GetItemIcon,id)
end

function ns.status()
  local version,build,_,toc=GetBuildInfo()
  local metadata=C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
  print("Enchantments and Enhancements",safe(metadata,addon,"Version") or "development build",
    "/ client",version,build,"interface",toc,"rows",#ns.rows)
  print("Auctionator price API",type(market().GetAuctionPriceByItemID),"age API",type(market().GetAuctionAgeByItemID))
  print("Bag count API",type(C_Item and C_Item.GetItemCount or GetItemCount))
  print("Equipped gloves",GetInventoryItemLink("player",10) or "none or pending")
end
