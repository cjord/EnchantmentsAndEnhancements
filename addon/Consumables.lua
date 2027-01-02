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
  food("Barbecued Buzzard Wing",4457,25,"Intellect",10,{4094,{3404,1},{2692,1}},175,"Recipe vendor in Arathi Highlands",1),
  food("Bat Hachee",250067,45,"Intellect",20,{1250144,{12223,3},{3713,2}},275,"Recipe drop from Monstrous Plaguebat",1),
  food("Bear Brisket",250074,25,"Strength",10,{1250151,{3730,2},{2692,3}},175,"Recipe drop from Ashenvale Bear",1),
  food("Bear Bruscitti",250070,45,"Strength",20,{1250147,{3730,3},{3713,3}},275,"Recipe drop from Rabid Shardtooth",1),
  food("Beer Basted Boar Ribs",2888,1,"Strength",1,{2795,{2886,1},{2894,1}},25,"Recipe vendor in Stormwind City",1),
  food("Big Bear Steak",3726,5,"Strength",3,{3397,{3730,1},{2692,1}},110,"Recipe vendors in Ashenvale or Desolace",1),
  food("Blood Sausage",3220,5,"Strength",3,{3371,{3173,1},{3172,1},{3174,1}},60,"Recipe vendor in Stormwind City",2),
  food("Breakfast Omelette",250080,5,"Stamina",3,{1250157,{6889,1},{2678,4}},75,"Recipe drop from Dire Condor",1),
  food("Briny Seafood Stew",274971,25,"Spell Damage",14,{1295805,{730,2},{12206,1},{2692,1}},200,"Quest reward or recipe vendor",1),
  food("Cooked Crab Claw",2682,1,"Intellect",1,{2545,{2675,1},{2678,1}},85,"Recipe vendor in Stormwind City",1),
  food("Cooked Glossy Mightfish",13927,35,"Attack Power",30,{18239,{13754,1},{3713,1}},225,"Kelsey Yance in Stranglethorn Vale",1),
  food("Coyote Steak",2684,5,"Agility",3,{2541,{2673,1}},50,"Cooking trainer",1),
  food("Crispy Lizard Tail",5479,5,"Stamina",3,{6418,{5470,1},{2692,1}},100,"Recipe vendor in The Barrens",2),
  food("Crocolisk Gumbo",3664,15,"Agility",5,{3373,{3667,1},{2692,1}},120,"Recipe vendor in Stormwind City",1),
  food("Crocolisk Steak",3662,5,"Agility",3,{3370,{2924,1},{2678,1}},80,"Recipe vendor in Stormwind City",1),
  food("Curiously Tasty Omelet",3665,15,"Stamina",5,{3376,{3685,1},{2692,1}},130,"Recipe vendor in Arathi Highlands",1),
  food("Dry Pork Ribs",2687,5,"Strength",3,{2546,{2677,1},{2678,1}},80,"Cooking trainer",1),
  food("Flank au Poivre",250069,45,"Agility",20,{1250146,{12203,3},{3713,3}},275,"Recipe drop from Ghostfang Alpha",1),
  food("Giant Scrambled Eggs",250078,25,"Stamina",10,{1250155,{12207,2},{2692,4}},175,"Recipe drop from Lost One Cook",1),
  food("Gooey Spider Cake",3666,15,"Stamina",5,{3377,{2251,2},{2692,1}},110,"Recipe vendor in Stormwind City",1),
  food("Goretusk Liver Pie",724,5,"Strength",3,{2542,{723,1},{2678,1}},50,"Recipe vendor in Stormwind City",1),
  food("Grilled Squid",13928,35,"Critical Strike",1,{18240,{13755,1},{3713,1}},240,"Recipe vendor in Tanaris",1),
  food("Heavy Crocolisk Stew",20074,25,"Agility",10,{24418,{3667,2},{3713,1}},150,"Recipe vendor in Dustwallow Marsh",1),
  food("Heavy Kodo Stew",12215,25,"Stamina",10,{15910,{12204,2},{3713,1},{159,1}},200,"Recipe vendor in Desolace",2),
  food("Hot Lion Chops",3727,15,"Agility",5,{3398,{3731,1},{2692,1}},125,"Recipe vendor in The Barrens",1),
  food("Hot Smoked Bass",13929,35,"Critical Strike",1,{18242,{13756,1},{2692,2}},240,"Kelsey Yance in Stranglethorn Vale",1),
  food("Hot Wolf Ribs",13851,25,"Agility",10,{15856,{12203,1},{2692,1}},175,"Recipe vendor in Feralas",1),
  food("Jungle Stew",12212,35,"Agility",15,{15861,{12202,1},{159,1},{4536,2}},175,"Recipe vendor in Desolace and Stranglethorn Vale",2),
  food("Lean Venison",5480,15,"Strength",5,{6419,{5471,1},{2678,4}},110,"Recipe vendor in Ashenvale",2),
  food("Lean Wolf Steak",12209,15,"Agility",5,{15853,{1015,1},{2678,1}},125,"Recipe vendor in Desolace",1),
  food("Longjaw Mud Snapper",4592,5,"Attack Power",10,{7753,{6289,1}},50,"Recipe vendor in Darnassus",1),
  food("Mightfish Steak",13934,45,"Attack Power",40,{18246,{13893,1},{2692,1},{3713,1}},275,"Recipe vendor in Feralas",1),
  food("Mithril Head Trout",8364,25,"Attack Power",20,{20916,{8365,1}},175,"Recipe vendors in Orgrimmar or Undercity",1),
  food("Monster Omelet",12218,35,"Stamina",15,{15933,{12207,1},{3713,2}},225,"Recipe vendors in Felwood or Winterspring",1),
  food("Murloc Fin Soup",3663,1,"Stamina",3,{3372,{1468,2},{2692,1}},90,"Recipe vendor in Stormwind City",1),
  food("Plain Ol' Paletusk",274976,25,"Strength",10,{1295834,{769,2},{2678,1}},185,"Recipe vendor in Riverglades",1),
  food("Plated Armorfish",286152,35,"Armor",150,{1319313,{13890,1},{3713,1}},225,"Raw Plated Armorfish in Deadwind Pass",1),
  food("Poached Sunscale Salmon",13932,35,"Attack Power",40,{18244,{13760,1}},250,"Recipe vendor in Tanaris",1),
  food("Prehistoric Pulled Raptor",250075,45,"Intellect",20,{1250152,{12184,3},{3713,4}},275,"Zone drop in The Shaper's Terrace",1),
  food("Raging Raptor Ribs",250073,25,"Intellect",10,{1250150,{12184,2},{2692,3}},180,"Recipe drop from Venomhide Ravasaur",1),
  food("Rainbow Fin Albacore",5095,5,"Spell Damage",1,{7827,{6361,1}},50,"Recipe vendor in Undercity",1),
  food("Raptor Rouladen",250076,35,"Intellect",15,{1250153,{12184,2},{2692,4}},225,"Recipe drop from Bloodfen Lashtail",1),
  food("Redridge Goulash",1082,5,"Intellect",3,{2547,{1081,1},{1080,1}},100,"Recipe vendor in Stormwind City",1),
  food("Roasted Boar Meat",2681,1,"Strength",1,{2540,{769,1}},1,"Apprentice Cooking",1),
  food("Roasted Kodo Meat",5474,1,"Stamina",1,{6414,{5467,1},{2678,1}},35,"Recipe vendor in Mulgore",2),
  food("Sagefish Delight",21217,30,"Spell Damage",7,{25954,{21153,1},{2692,1}},175,"Recipe vendor",1),
  food("Savory Stag Sliders",250065,35,"Strength",15,{1250142,{5471,2},{2692,3}},225,"Recipe vendor in Winterspring",1),
  food("Seasoned Wolf Kabob",1017,15,"Agility",5,{2549,{1015,2},{2678,1}},100,"Recipe vendor in Stormwind City",3),
  food("Skywall Souffle",263509,5,"Stamina",1,{1270633,{6889,1},{2678,1}},25,"Restocking the Larders on Zephras Isle",1),
  food("Slitherskin Mackerel",787,1,"Attack Power",6,{7752,{6303,1}},1,"Recipe vendor in Darnassus",1),
  food("Smoked Bear Meat",6890,1,"Strength",1,{8607,{3173,1}},40,"Recipe vendor in Loch Modan",1),
  food("Smoked Sagefish",21072,10,"Spell Damage",4,{25704,{21071,1},{2678,1}},80,"Recipe vendors include Micha Yance and Derak Nightfall",1),
  food("Soaring Pamplona",250066,45,"Intellect",20,{1250143,{3404,3},{3713,3}},275,"Recipe scroll, source unconfirmed",1),
  food("Spiced Chili Crab",12216,25,"Intellect",10,{15915,{12206,1},{2692,2}},225,"Recipe vendor in Stranglethorn Vale",1),
  food("Spotted Yellowtail",6887,35,"Spell Damage",22,{18238,{4603,1}},225,"Recipe vendor in Tanaris",1),
  food("Steaming Stag Steak",250071,45,"Strength",20,{1250148,{5471,3},{3713,4}},275,"Mount Hyjal quest reward",1),
  food("Strider Stew",5477,1,"Intellect",1,{6416,{5469,1},{4536,1}},50,"Recipe vendor in The Barrens",2),
  food("Succulent Pork Ribs",2685,15,"Strength",5,{2548,{2677,2},{2692,1}},110,"Recipe vendor in Stormwind City",1),
  food("Tasty Lion Steak",3728,25,"Agility",10,{3399,{3731,2},{3713,1}},150,"Recipe vendor in Stormwind City",1),
  food("Tasty Raptor Bites",250079,1,"Intellect",1,{1250156,{3685,1},{2678,4}},25,"Recipe drops from Mottled Raptor or Sunscale Screecher",1),
  food("Tender Wolf Steak",18045,35,"Agility",15,{22480,{12208,1},{3713,1}},225,"Recipe vendor",1),
  food("Twice-Spiced Raptor Slice",250077,5,"Intellect",3,{1250154,{12184,1},{2678,2}},75,"Recipe drop from Young Stranglethorn Raptor",1),
  food("Bristle Whisker Catfish",4593,15,"Fishing Skill",8,{7755,{6308,1}},100,"Recipe vendor in Darnassus",1),
  food("Filet of Redgill",13930,35,"Fishing Skill",18,{18241,{13758,1}},225,"Recipe vendor in Stranglethorn Vale",1),
  food("Fillet of Frenzy",5476,5,"Fishing Skill",5,{6415,{5468,1},{2678,1}},50,"Recipe vendor in Darkshore",2),
  food("Goldthorn Tea",10841,25,"Herbalism",15,{13028,{3821,1},{159,1}},215,"Henry Stern in Razorfen Downs",4),
  food("Loch Frenzy Delight",6316,5,"Fishing Skill",3,{7754,{6317,1},{2678,1}},50,"Recipe vendor in Loch Modan",1),
  food("Peace Tea",249865,1,"Healing Power",2,{1249957,{159,1},{2447,2}},25,"Recipe drop from Frostmane Seer",1),
  food("Pincer Bites",263512,5,"Intellect",1,{1270635,{2675,1},{2678,1}},35,"Crab Season on Zephras Isle",1),
  food("Rockscale Cod",4594,25,"Fishing Skill",12,{7828,{6362,1}},175,"Recipe vendor in Darnassus",1),
  food("Root Tea",249867,15,"Healing Power",11,{1249959,{1205,1},{3357,2}},125,"Recipe drop from Torn Fin Oracle",1),
  food("Spinefin Halibut",8957,45,"Fishing Skill",18,{1247741,{8959,1}},210,"Source unconfirmed",1),
  food("Sunny Tea",249869,35,"Healing Power",33,{1249961,{1645,1},{8838,2}},200,"Recipe drop from Marsh Oracle",1),
  food("Sweetpaw Jam",267341,55,"Speed in Hyjal",15,{1294014,{249796,3},{3713,1}},275,"Recipe vendor in Mount Hyjal",1),
  food("Triage Tea",249868,25,"Healing Power",22,{1249960,{1708,1},{3818,2}},180,"Recipe drop from Woodpaw Mystic",1),
  food("Westfall Stew",733,5,"Speed in Westfall",15,{2543,{729,1},{730,1},{731,1}},75,"Recipe vendor in Stormwind City",1),
  food("Boiled Clams",5525,1,"Stamina",1,{6499,{5503,1},{159,1}},50,"Cooking trainer",1),
  food("Calcified Smoothie",249874,25,"Spirit",10,{1249966,{1708,1},{2692,3},{5637,1}},180,"Recipe vendor in Redridge Mountains",1),
  food("Carrion Surprise",12213,5,"Stamina",3,{15863,{12037,1},{2692,1}},175,"Recipe vendor",1),
  food("Clam Chowder",5526,5,"Stamina",3,{6501,{5503,1},{1179,1},{2678,1}},90,"Recipe vendor in Darkshore and Westfall",1),
  food("Clam Linguine",250081,45,"Stamina",20,{1250158,{7974,3},{3713,4}},275,"Recipe drop from Spitelash Enchantress",1),
  food("Giant Clam Scorcho",6038,25,"Stamina",10,{7213,{4655,1},{2692,1}},175,"Recipe vendor in Stranglethorn Vale",1),
  food("Goblin Deviled Clams",5527,15,"Stamina",5,{6500,{5504,1},{2692,1}},125,"Cooking trainer",1),
  food("Kaldorei Spider Kabob",5472,1,"Stamina",1,{6412,{5465,1}},10,"Recipe of the Kaldorei quest",1),
  food("Mrrggl Smrrthle",249873,15,"Spirit",5,{1249965,{1205,1},{2692,2},{1468,1}},125,"Recipe vendor in Redridge Mountains",1),
  food("Slimy Smoothie",249872,5,"Spirit",3,{1249964,{1179,1},{2678,2},{3174,1}},100,"Recipe vendor in Redridge Mountains",1),
  food("Soothing Turtle Bisque",3729,15,"Stamina",5,{3400,{3712,1},{3713,1}},175,"Soothing Turtle Bisque quest",1),
  food("Spicy Smoothie",249875,35,"Spirit",15,{1249967,{1645,1},{3713,3},{4402,1}},200,"Recipe vendor in Redridge Mountains",1),
  food("Spider Sausage",17222,35,"Stamina",15,{21175,{12205,2}},200,"Cooking trainer",1),
  food("Undermine Clam Chowder",16766,35,"Stamina",15,{20626,{7974,2},{2692,1},{1179,1}},225,"Recipe vendor in Riverglades and Tanaris",2),
  food("Venomous Smoothie",249871,1,"Spirit",1,{1249963,{159,1},{2678,1},{1475,1}},25,"Recipe vendor in Redridge Mountains",1),
  food("Wicked Smoothie",249876,45,"Spirit",20,{1249968,{8766,1},{3713,4},{8146,1}},250,"Recipe vendor in Redridge Mountains",1),
  buff("Minor Healing Potion",118,1,"Potions","Restores 88-113 health",1,nil,129,1,"First Aid trainer",{1244431,{3371,1},{2678,1},{2447,1}}),
  buff("Lesser Healing Potion",858,3,"Potions","Restores 175-225 health",1,nil,129,55,"First Aid trainer",{1244432,{3371,1},{2678,2},{2450,1}}),
  buff("Healing Potion",929,12,"Potions","Restores 350-450 health",1,nil,129,110,"First Aid trainer",{1244433,{3372,1},{2692,1},{2453,1}}),
  buff("Greater Healing Potion",1710,21,"Potions","Restores 569-731 health",1,nil,129,155,"Manual drops from Syndicate Mercenary",{1244434,{3372,1},{2692,3},{3357,1}}),
  buff("Superior Healing Potion",3928,35,"Potions","Restores 875-1,125 health",1,nil,129,215,"Manual drops from Gordunni Shaman",{1244435,{8925,1},{3713,1},{8838,1}}),
  buff("Major Healing Potion",13446,45,"Potions","Restores 1,313-2,188 health",1,nil,129,275,"A Rest Without Pain (Elderwild, level 54) or Mount Hyjal vendor",{1244436,{8925,1},{3713,3},{13464,1}}),
  buff("Minor Mana Potion",2455,5,"Potions","Restores 140-180 mana",1,nil,171,25,"Alchemy trainer",{2331,{785,1},{2447,1},{3371,1}}),
  buff("Lesser Mana Potion",3385,14,"Potions","Restores 280-360 mana",1,nil,171,120,"Alchemy trainer",{3173,{785,1},{3820,1},{3371,1}}),
  buff("Mana Potion",3827,22,"Potions","Restores 455-585 mana",1,nil,171,160,"Alchemy trainer",{3452,{3820,1},{3356,1},{3372,1}}),
  buff("Greater Mana Potion",6149,31,"Potions","Restores 700-900 mana",1,nil,171,205,"Alchemy trainer",{11448,{3358,1},{3821,1},{3372,1}}),
  buff("Superior Mana Potion",13443,41,"Potions","Restores 900-1,500 mana",1,nil,171,260,"Recipe from Algernon in Undercity or Ulthir in Darnassus",{17553,{8838,1},{8839,1},{8925,1}}),
  buff("Major Mana Potion",13444,49,"Potions","Restores 1,350-2,250 mana",1,nil,171,295,"Darkmaster Gandling in Scholomance or Western Plaguelands vendor",{17580,{13463,2},{13467,1},{8925,1}}),
  buff("Minor Wizard Oil",20744,5,"Weapon Buffs","+8 spell damage and healing for 30 min",5,1800,333,5,"Nata Dawnstrider in Thunder Bluff or Tilli Thistlefuzz in Ironforge",{25124,{10940,1},{17034,1},{3371,1}}),
  buff("Minor Mana Oil",20745,20,"Weapon Buffs","+5 mana per 5 sec, +10 Healing Power for 30 min",5,1800,333,150,"Enchanting suppliers in Thunder Bluff, Ironforge and other capitals",{25125,{11083,1},{17034,2},{3372,1}}),
  buff("Lesser Wizard Oil",20746,30,"Weapon Buffs","+16 spell damage and healing for 30 min",5,1800,333,200,"Thaddeus Webb in Undercity or Tilli Thistlefuzz in Ironforge",{25126,{11137,1},{17035,2},{3372,1}}),
  buff("Lesser Mana Oil",20747,40,"Weapon Buffs","+10 mana per 5 sec, +20 Healing Power for 30 min",5,1800,333,250,"Formula sold by Kania in Silithus",{25127,{11176,1},{8831,1},{8925,1}}),
  buff("Wizard Oil",20750,40,"Weapon Buffs","+24 spell damage and healing for 30 min",5,1800,333,275,"Formula sold by Kania in Silithus",{25128,{16204,3},{4625,2},{8925,1}}),
  buff("Solid Sharpening Stone",7964,25,"Weapon Buffs","+6 sharp weapon damage for 30 min",1,1800,164,175,"Blacksmithing trainer",{9918,{7912,1}},nil,sharp),
  buff("Dense Sharpening Stone",12404,35,"Weapon Buffs","+8 sharp weapon damage for 30 min",1,1800,164,225,"Blacksmithing trainer",{16641,{12365,1}},nil,sharp),
  buff("Dense Weightstone",12643,35,"Weapon Buffs","+8 blunt weapon damage for 30 min",1,1800,164,225,"Blacksmithing trainer",{16640,{12365,1}},nil,blunt),
  buff("Cleric's Elixir",250332,45,"Other Buffs","+30 Healing Power for 1 hr",1,3600,171,145,"Xavian Hellcaller Ashenvale",{1250781,{3819,2},{4625,2},{3372,1}}),
  buff("Elixir of Agility",8949,27,"Other Buffs","+15 Agility for 1 hr",1,3600,171,185,"Alchemy trainer",{11449,{3820,1},{3821,1},{3372,1}}),
  buff("Elixir of Brute Force",13453,45,"Other Buffs","+18 Strength and Stamina for 1 hr",1,3600,171,275,"Small Brown-wrapped Package",{17557,{8846,2},{13466,2},{8925,1}}),
  buff("Elixir of Cunning",250328,55,"Other Buffs","+25 Agility and Intellect for 1 hr",1,3600,171,275,"Alchemy recipe vendors",{1250777,{13463,3},{8846,1},{8925,1}}),
  buff("Elixir of Defense",8951,29,"Other Buffs","+250 Armor for 1 hr",1,3600,171,195,"Alchemy trainer",{11450,{3355,1},{3821,1},{3372,1}}),
  buff("Elixir of Ferocity",250350,55,"Other Buffs","+18 Strength and Agility for 1 hr",1,3600,171,275,"Recipe vendor in Redridge or the Barrens",{1250799,{8846,2},{8845,1},{8925,1}}),
  buff("Elixir of Fire Power",6373,18,"Other Buffs","+10 Fire damage for 1 hr",1,3600,171,140,"Alchemy trainer",{7845,{6371,2},{3356,1},{3372,1}}),
  buff("Elixir of Fortitude",250334,45,"Other Buffs","+200 maximum health for 1 hr",1,3600,171,150,"Kolkar Centaur Desolace",{1250783,{3821,4},{3372,1}}),
  buff("Elixir of Frost Power",17708,28,"Other Buffs","+15 Frost damage for 1 hr",1,3600,171,190,"A Ticking Present during Winter Veil",{21923,{3819,2},{3358,1},{3372,1}}),
  buff("Elixir of Giant Growth",6662,8,"Other Buffs","Larger size and +8 Strength for 2 min",1,120,171,90,"Dropped recipe",{8240,{6522,1},{2449,1},{3371,1}}),
  buff("Elixir of Greater Agility",9187,38,"Other Buffs","+25 Agility for 1 hr",1,3600,171,240,"Alchemy trainer",{11467,{8838,1},{3821,1},{8925,1}}),
  buff("Elixir of Greater Defense",13445,43,"Other Buffs","+450 Armor for 1 hr",1,3600,171,265,"Alchemy recipe vendors",{17554,{13423,2},{8838,1},{8925,1}}),
  buff("Elixir of Greater Fortitude",250335,55,"Other Buffs","+400 maximum health for 1 hr",1,3600,171,200,"Alchemy recipe vendors",{1250784,{8838,3},{8925,1}}),
  buff("Elixir of Greater Intellect",9179,37,"Other Buffs","+25 Intellect for 1 hr",1,3600,171,235,"Alchemy trainer",{11465,{8839,1},{3358,1},{8925,1}}),
  buff("Elixir of Greater Spirit",250347,55,"Other Buffs","+18 Spirit for 1 hr",1,3600,171,165,"Alchemy recipe vendors",{1250796,{8836,2},{8831,2},{8925,1}}),
  buff("Elixir of Greater Strength",9206,48,"Other Buffs","+25 Strength for 1 hr",1,3600,171,245,"Drops or fishing",{11472,{8838,1},{8846,1},{8925,1}}),
  buff("Elixir of Holy Power",21546,40,"Other Buffs","+40 Holy damage for 1 hr",1,3600,171,250,"Zone Drop Searing Gorge",{26277,{6371,3},{4625,3},{8925,1}}),
  buff("Elixir of Intellect",250354,45,"Other Buffs","+10 Intellect for 1 hr",1,3600,171,135,"Galak Mauler Thousand Needles",{1250802,{3358,3},{3372,1}}),
  buff("Elixir of Lesser Agility",3390,18,"Other Buffs","+8 Agility for 1 hr",1,3600,171,140,"Drops or fishing",{2333,{3355,1},{2452,1},{3372,1}}),
  buff("Elixir of Lesser Defense",3389,16,"Other Buffs","+150 Armor for 1 hr",1,3600,171,130,"Alchemy trainer",{3177,{3355,1},{3820,1},{3372,1}}),
  buff("Elixir of Lesser Fortitude",3825,25,"Other Buffs","+120 maximum health for 1 hr",1,3600,171,175,"Alchemy trainer",{3450,{3355,1},{3821,1},{3372,1}}),
  buff("Elixir of Lesser Intellect",250353,25,"Other Buffs","+6 Intellect for 1 hr",1,3600,171,95,"Recipe vendor in Redridge or the Barrens",{1250801,{3356,3},{3372,1}}),
  buff("Elixir of Lesser Spirit",250345,25,"Other Buffs","+6 Spirit for 1 hr",1,3600,171,65,"Recipe vendor in Redridge or the Barrens",{1250794,{3355,2},{785,1},{3371,1}}),
  buff("Elixir of Minor Agility",2457,2,"Other Buffs","+4 Agility for 1 hr",1,3600,171,50,"Dropped recipe",{3230,{2452,1},{765,1},{3371,1}}),
  buff("Elixir of Minor Defense",5997,1,"Other Buffs","+50 Armor for 1 hr",1,3600,171,1,"Apprentice Alchemy",{7183,{765,1},{2447,1},{3371,1}}),
  buff("Elixir of Minor Force",247755,1,"Other Buffs","+1 physical damage for 1 hr",1,3600,171,10,"Apprentice Alchemy",{1245250,{765,1},{3371,1}}),
  buff("Elixir of Minor Fortitude",2458,2,"Other Buffs","+27 maximum health for 1 hr",1,3600,171,50,"Alchemy trainer",{2334,{2449,2},{2447,1},{3371,1}}),
  buff("Elixir of Minor Spirit",250344,5,"Other Buffs","+3 Spirit for 1 hr",1,3600,171,15,"Recipe drops from Gnarlpine Gardener or Kul Tiras Sailor",{1250793,{2449,2},{2447,1},{3371,1}}),
  buff("Elixir of Minor Strength",2454,1,"Other Buffs","+4 Strength for 1 hr",1,3600,171,15,"Alchemy trainer",{2329,{2449,1},{765,1},{3371,1}}),
  buff("Elixir of Nature Power",250343,55,"Other Buffs","+40 Nature damage for 1 hr",1,3600,171,285,"Alchemy recipe vendors",{1250792,{13464,3},{8838,1},{8925,1}}),
  buff("Elixir of Ogre Strength",3391,20,"Other Buffs","+8 Strength for 1 hr",1,3600,171,150,"World drop from levels 15-30",{3188,{2449,1},{3356,1},{3372,1}}),
  buff("Elixir of Sages",250338,55,"Other Buffs","+25 Spirit and +2% crit for 1 hr",1,3600,171,275,"Alchemy recipe vendors",{1250787,{13463,3},{13464,2},{8925,1}}),
  buff("Elixir of Shadow Power",9264,40,"Other Buffs","+40 Shadow damage for 1 hr",1,3600,171,250,"Recipe vendors in Undercity or Stormwind",{11476,{8845,2},{8925,1}}),
  buff("Elixir of Spirit",250346,45,"Other Buffs","+10 Spirit for 1 hr",1,3600,171,115,"Bloodfury Harpy Stonetalon Mountains",{1250795,{3358,3},{3356,1},{3372,1}}),
  buff("Elixir of Strength",250349,45,"Other Buffs","+10 Strength for 1 hr",1,3600,171,150,"Shadethicket Oracle Ashenvale",{1250798,{3355,3},{3821,1},{3372,1}}),
  buff("Elixir of Wicked Regeneration",250336,55,"Other Buffs","+9 health and +10 mana per 5 sec for 1 hr",1,3600,171,285,"Alchemy recipe vendors",{1250785,{13464,3},{13463,1},{8925,1}}),
  buff("Elixir of Wisdom",3383,10,"Other Buffs","+3 Intellect for 1 hr",1,3600,171,90,"Alchemy trainer",{3171,{785,1},{2450,2},{3371,1}}),
  buff("Elixir of the Grizzly",250351,55,"Other Buffs","+25 Strength and +2% crit for 1 hr",1,3600,171,300,"Alchemy recipe vendors",{1250800,{8846,2},{8839,1},{8925,1}}),
  buff("Elixir of the Owl",250337,55,"Other Buffs","+25 Intellect and +2% crit for 1 hr",1,3600,171,280,"Alchemy recipe vendors",{1250786,{13463,3},{13465,2},{8925,1}}),
  buff("Elixir of the Phalanx",250329,55,"Other Buffs","+400 maximum health and +500 Armor for 1 hr",1,3600,171,250,"Alchemy recipe vendors",{1250778,{13464,2},{8838,2},{8925,1}}),
  buff("Elixir of the Sages",13447,38,"Other Buffs","+18 Intellect and Spirit for 1 hr",1,3600,171,270,"Zone Drop Eastern Plaguelands",{17555,{13463,1},{13466,2},{8925,1}}),
  buff("Elixir of the Whale",250348,55,"Other Buffs","+25 Spirit and +2% crit for 1 hr",1,3600,171,275,"Alchemy recipe vendors",{1250797,{13463,2},{8846,1},{8925,1}}),
  buff("Flask of Chromatic Resistance",13513,50,"Other Buffs","+25 all magic resistances for 2 hr",1,7200,171,300,"Dropped or vendor recipe. Requires an alchemy laboratory.",{17638,{13467,20},{13465,6},{13468,1},{8925,1}}),
  buff("Flask of Natural Accuracy",274273,55,"Other Buffs","+30 Stamina for 2 hr, +2% Hit in Hyjal zones",1,7200,171,300,"A Useful Concoction in Mount Hyjal. Requires an alchemy laboratory.",{1293559,{248822,1},{248821,12},{13464,9},{18256,1}},"Extra bonus in Mount Hyjal, Hyjal Summit and the Barrow Deeps."),
  buff("Flask of Natural Aggression",274274,55,"Other Buffs","+30 Stamina for 2 hr, +2% crit in Hyjal zones",1,7200,171,300,"A Useful Concoction in Mount Hyjal. Requires an alchemy laboratory.",{1293560,{248822,1},{248821,18},{13465,6},{18256,1}},"Extra bonus in Mount Hyjal, Hyjal Summit and the Barrow Deeps."),
  buff("Flask of Natural Precision",274275,55,"Other Buffs","+30 Stamina for 2 hr, +2% reduced dodge/parry chance in Hyjal zones",1,7200,171,300,"A Useful Concoction in Mount Hyjal. Requires an alchemy laboratory.",{1293561,{248822,1},{248823,12},{13463,9},{18256,1}},"Extra bonus in Mount Hyjal, Hyjal Summit and the Barrow Deeps."),
  buff("Flask of Natural Swiftness",274276,55,"Other Buffs","+30 Stamina for 2 hr, +2% haste in Hyjal zones",1,7200,171,300,"A Useful Concoction in Mount Hyjal. Requires an alchemy laboratory.",{1293562,{248822,1},{248823,18},{13467,6},{18256,1}},"Extra bonus in Mount Hyjal, Hyjal Summit and the Barrow Deeps."),
  buff("Flask of Petrification",13506,50,"Other Buffs","Immune to attacks and spells, unable to act for 1 min",1,60,171,300,"Recipe vendor in Stranglethorn Vale. Requires an alchemy laboratory.",{17634,{13423,30},{13465,10},{13468,1},{8925,1}}),
  buff("Greater Cleric's Elixir",250333,55,"Other Buffs","+40 Healing Power for 1 hr",1,3600,171,195,"Alchemy recipe vendors",{1250782,{8836,2},{8831,1},{8925,1}}),
  buff("Greater Mageblood Elixir",250341,55,"Other Buffs","+20 mana per 5 sec for 1 hr",1,3600,171,175,"Alchemy recipe vendors",{1250790,{8839,2},{8836,1},{8925,1}}),
  buff("Lesser Cleric's Elixir",250331,25,"Other Buffs","+20 Healing Power for 1 hr",1,3600,171,95,"Alchemy recipe vendors",{1250780,{3356,2},{3357,2},{3372,1}}),
  buff("Lesser Mageblood Elixir",250340,25,"Other Buffs","+6 mana per 5 sec for 1 hr",1,3600,171,75,"Alchemy recipe vendors",{1250789,{3356,3},{3371,1}}),
  buff("Lesser Troll's Blood Elixir",3388,15,"Other Buffs","+6 health per 5 sec for 1 hr",1,3600,171,125,"Alchemy trainer",{3176,{2453,2},{2450,2},{3372,1}}),
  buff("Lesser Arcane Elixir",250342,25,"Other Buffs","+15 spell damage for 1 hr",1,3600,171,120,"Recipe vendors in Redridge Mountains and the Barrens",{1250791,{3356,4},{3372,1}}),
  buff("Minor Arcane Elixir",247754,1,"Other Buffs","+5 spell damage for 1 hr",1,3600,171,10,"Apprentice Alchemy",{1245246,{2447,1},{3371,1}}),
  buff("Minor Cleric's Elixir",250330,5,"Other Buffs","+10 Healing Power for 1 hr",1,3600,171,45,"Recipe drops from Murloc Forager or Vile Fin Muckdweller",{1250779,{785,2},{2453,1},{3371,1}}),
  buff("Minor Mageblood Elixir",250339,5,"Other Buffs","+3 mana per 5 sec for 1 hr",1,3600,171,25,"Dropped recipe",{1250788,{785,2},{3371,1}}),
  buff("Minor Troll's Blood Elixir",3382,1,"Other Buffs","+2 health per 5 sec for 1 hr",1,3600,171,15,"Alchemy trainer",{3170,{2447,1},{2449,2},{3371,1}}),
  buff("Troll's Blood Elixir",3826,26,"Other Buffs","+12 health per 5 sec for 1 hr",1,3600,171,180,"Dropped recipe",{3451,{3357,1},{2453,1},{3372,1}}),
  buff("Elixir of the Mongoose",13452,46,"Other Buffs","+25 Agility and +2% physical crit for 1 hr",1,3600,171,280,"Recipe drops from high-level enemies, including Commander Eligor Dawnbringer",{17571,{13465,2},{13466,2},{8925,1}}),
  buff("Arcane Elixir",9155,37,"Other Buffs","+20 spell damage for 1 hr",1,3600,171,235,"Alchemy trainer",{11461,{8839,1},{3821,1},{8925,1}}),
  buff("Greater Arcane Elixir",13454,47,"Other Buffs","+35 spell damage for 1 hr",1,3600,171,285,"High-level world drop recipe",{17573,{13463,2},{13465,1},{8925,1}}),
  buff("Flask of Distilled Wisdom",13511,50,"Other Buffs","+2,000 maximum Mana for 2 hr",1,7200,171,300,"Recipe drops from Balnazzar in Stratholme. Requires an alchemy laboratory.",{17636,{13463,20},{13467,6},{13468,1},{8925,1}}),
  buff("Dragonbreath Chili",12217,25,"Other Buffs","Melee hits can breathe fire for 10 min",1,600,185,200,
    "Recipe vendors in Desolace and Dustwallow Marsh",{15906,{12037,1},{4402,1},{2692,1}}),
  buff("Winterfall Firewater",12820,45,"Other Buffs","+35 melee attack power and increased size for 30 min",1,1800,nil,nil,
    "Winterfall furbolgs in Winterspring"),
  buff("Rumsey Rum Black Label",21151,1,"Other Buffs","+15 Stamina for 15 min",1,900,nil,nil,
    "Fish in Stranglethorn Vale, Tanaris or Feralas",nil,"Causes intoxication."),
  buff("Kreeg's Stout Beatdown",18284,1,"Other Buffs","+25 Spirit and -5 Intellect for 15 min",1,900,nil,nil,
    "Stomper Kreeg in Dire Maul North",nil,"Bind on pickup. Causes intoxication."),
  buff("Flask of Supreme Power",13512,50,"Other Buffs","+150 spell damage for 2 hr",1,7200,171,300,"Ras Frostwhisper in Scholomance. Requires an alchemy laboratory.",{17637,{13463,20},{13465,6},{13468,1},{8925,1}}),
  buff("Flask of the Titans",13510,50,"Other Buffs","+1,200 maximum health for 2 hr",1,7200,171,300,"General Drakkisath in Upper Blackrock Spire. Requires an alchemy laboratory.",{17635,{8846,20},{13423,6},{13468,1},{8925,1}}),
  buff("Major Spellblasting Potion",250937,55,"Potions","+47 spell damage for 30 sec",1,30,171,285,"Durelle (The Barrens) or Nina Surefire (Redridge), Honored and 180 Merchant's Favor",{1251734,{13463,2},{13465,1},{8925,1}}),
  buff("Major Frenzy Potion",250943,55,"Potions","+80 Attack Power for 30 sec",1,30,171,290,"Supply faction alchemist, Honored and 180 Merchant's Favor",{1251740,{13466,2},{8839,2},{8925,1}}),
  buff("Greater Stoneshield Potion",13455,46,"Potions","+2,000 Armor for 2 min",1,120,171,280,"High-level world drop recipe, including Shy-Rotam in Winterspring",{17570,{13423,3},{10620,1},{8925,1}}),
  buff("Caustic Smog Potion",250951,45,"Potions","Area cloud deals 31-35 Nature damage per second for 12 sec",1,12,171,265,"Recipe vendor in Redridge Mountains",{1251749,{8845,2},{3369,2},{8925,1}}),
  buff("Discolored Healing Potion",247240,12,"Potions","Heals 750-850, then deals 75% back as poison or disease",1,nil,171,110,"Special Alchemy trainer",{1244646,{3372,1},{2453,1},{730,1}}),
  buff("Dragonfire Potion",250953,35,"Potions","Fire cone deals 280 damage plus 35 every 2 sec for 8 sec",1,8,171,245,"Recipe vendor in Redridge Mountains",{1251751,{13465,2},{4625,2},{8925,1}}),
  buff("Dreamless Sleep Potion",12190,35,"Potions","Sleep for 12 sec to recover 1500 health and 1200 mana",1,12,171,230,"Alchemy trainer",{15833,{8831,3},{8925,1}}),
  buff("Fire Protection Potion",6049,23,"Potions","Absorbs 975-1625 fire damage for 2 min",1,120,171,165,"Recipe vendor in Stonetalon Mountains",{7257,{4402,1},{6371,1},{3372,1}}),
  buff("Free Action Potion",5634,20,"Potions","Prevents new stuns and movement impairments for 30 sec",1,30,171,150,"Recipe vendor in Darnassus",{6624,{6370,2},{3820,1},{3372,1}}),
  buff("Frenzy Potion",250940,25,"Potions","+28 Attack Power for 30 sec",1,30,171,140,"Recipe vendor in Redridge Mountains",{1251737,{3818,2},{2450,2},{3372,1}}),
  buff("Frost Protection Potion",6050,28,"Potions","Absorbs 1350-2250 frost damage for 2 min",1,120,171,190,"Recipe vendor in Arathi Highlands",{7258,{3819,1},{3821,1},{3372,1}}),
  buff("Great Rage Potion",5633,25,"Potions","Restores 30-60 Rage",1,nil,171,175,"Recipe vendor in Darnassus",{6618,{5637,1},{3356,1},{3372,1}}),
  buff("Greater Arcane Protection Potion",13461,48,"Potions","Absorbs 1950-3250 arcane damage for 2 min",1,120,171,290,"Recipe drop from Cobalt Mageweaver",{17577,{11176,1},{13463,1},{8925,1}}),
  buff("Greater Discolored Healing Potion",247241,21,"Potions","Heals 1219-1381, then deals 75% back as poison or disease",1,nil,171,155,"Special Alchemy trainer",{1244647,{3372,1},{3356,1},{730,1}}),
  buff("Greater Fire Protection Potion",13457,48,"Potions","Absorbs 1950-3250 fire damage for 2 min",1,120,171,290,"Recipe drops in Blackrock Spire",{17574,{7068,1},{13463,1},{8925,1}}),
  buff("Greater Frenzy Potion",250941,35,"Potions","+40 Attack Power for 30 sec",1,30,171,190,"Recipe vendor in Desolace",{1251738,{4625,3},{3818,2},{3372,1}}),
  buff("Greater Frost Protection Potion",13456,48,"Potions","Absorbs 1950-3250 frost damage for 2 min",1,120,171,290,"Recipe drop from Frostmaul Giant",{17575,{7070,1},{13463,1},{8925,1}}),
  buff("Greater Holy Protection Potion",13460,48,"Potions","Absorbs 1950-3250 holy damage for 2 min",1,120,171,290,"Recipe drops from Scarlet Alchemist",{17579,{7069,1},{13463,1},{8925,1}}),
  buff("Greater Mender's Potion",250947,35,"Potions","+44 Spell Healing for 30 sec",1,30,171,180,"Badlands Reagent Run II (level 40)",{1251744,{8836,2},{8831,1},{8925,1}}),
  buff("Greater Nature Protection Potion",13458,48,"Potions","Absorbs 1950-3250 nature damage for 2 min",1,120,171,290,"Recipe drops from Rotting Behemoth or Decaying Horror",{17576,{7067,1},{13463,1},{8925,1}}),
  buff("Greater Shadow Protection Potion",13459,48,"Potions","Absorbs 1950-3250 shadow damage for 2 min",1,120,171,290,"Recipe drops in Eastern Plaguelands",{17578,{3824,1},{13463,1},{8925,1}}),
  buff("Greater Spellblasting Potion",250935,35,"Potions","+23 Spell Damage for 30 sec",1,30,171,185,"Recipe vendor in Desolace",{1251732,{3356,2},{3818,1},{3372,1}}),
  buff("Holy Protection Potion",6051,10,"Potions","Absorbs 300-500 holy damage for 2 min",1,120,171,100,"Recipe vendor",{7255,{2453,1},{2452,1},{3371,1}}),
  buff("Invisibility Potion",9172,37,"Potions","Invisibility for 18 sec",1,18,171,235,"World drop from levels 34-50",{11464,{8845,1},{8838,1},{8925,1}}),
  buff("Lesser Discolored Healing Potion",247239,3,"Potions","Heals 375-425, then deals 75% back as poison or disease",1,nil,171,55,"Special Alchemy trainer",{1244645,{3371,1},{2450,1},{730,1}}),
  buff("Lesser Frenzy Potion",250939,15,"Potions","+18 Attack Power for 30 sec",1,30,171,90,"Recipe drop from Raging Rot Hide",{1251736,{2450,1},{2449,2},{3371,1}}),
  buff("Lesser Invisibility Potion",3823,23,"Potions","Lesser invisibility for 15 sec",1,15,171,165,"Alchemy trainer",{3448,{3818,1},{3355,1},{3372,1}}),
  buff("Lesser Mender's Potion",250945,15,"Potions","+20 Spell Healing for 30 sec",1,30,171,80,"Recipe drops from Stormscale Siren or Theramore Preserver",{1251742,{3356,2},{3357,2},{3372,1}}),
  buff("Lesser Spellblasting Potion",250933,15,"Potions","+11 Spell Damage for 30 sec",1,30,171,85,"Recipe drops from Blackwood Totemic or Witchwing Windcaller",{1251730,{785,1},{765,2},{3371,1}}),
  buff("Lesser Stoneshield Potion",4623,33,"Potions","+1000 Armor for 90 sec",1,90,171,215,"Liquid Stone quest in the Badlands",{4942,{3858,1},{3821,1},{3372,1}}),
  buff("Limited Invulnerability Potion",3387,45,"Potions","Physical immunity for 6 sec",1,6,171,250,"World drop from levels 35-50",{3175,{8839,2},{8845,1},{8925,1}}),
  buff("Magic Resistance Potion",9036,32,"Potions","+50 to all magic resistances for 3 min",1,180,171,210,"World drop from levels 30-45",{11453,{3358,1},{8831,1},{8925,1}}),
  buff("Major Discolored Healing Potion",241650,60,"Potions","Heals 3281-3719, then deals 75% back as poison or disease",1,nil,171,270,"Special Alchemy trainer",{1231583,{8925,1},{13466,1},{730,1}}),
  buff("Major Mender's Potion",250949,55,"Potions","+88 Spell Healing for 30 sec",1,30,171,280,"Recipe vendor in Redridge Mountains",{1251747,{13463,2},{8838,1},{8925,1}}),
  buff("Mender's Potion",250946,25,"Potions","+31 Spell Healing for 30 sec",1,30,171,130,"Recipe vendor in Redridge Mountains",{1251743,{3819,2},{4625,2},{3372,1}}),
  buff("Minor Discolored Healing Potion",4596,5,"Potions","Heals 188-213, then deals 75% back as poison or disease",1,nil,171,50,"Special Alchemy trainer",{4508,{3371,1},{2447,1},{730,1}}),
  buff("Minor Frenzy Potion",250938,5,"Potions","+12 Attack Power for 30 sec",1,30,171,40,"Recipe drops from Bloodfeather Harpy or Windfury Wind Witch",{1251735,{2449,1},{765,1},{3371,1}}),
  buff("Minor Magic Resistance Potion",3384,12,"Potions","+25 to all magic resistances for 3 min",1,180,171,110,"World drop from levels 12-25",{3172,{785,3},{3355,1},{3371,1}}),
  buff("Minor Mender's Potion",250944,5,"Potions","+13 Spell Healing for 30 sec",1,30,171,30,"Recipe drops from Tirisfal Farmer or Gnarlpine Mystic",{1251741,{785,2},{2453,1},{3371,1}}),
  buff("Major Rejuvenation Potion",18253,50,"Potions","Restores 1440-1760 health and mana",1,nil,171,300,
    "Recipe listed from Druid of the Claw or Frost Elemental",{22732,{10286,1},{13464,4},{13463,4},{18256,1}}),
  buff("Minor Rejuvenation Potion",2456,5,"Potions","Restores 113-188 health and 90-150 mana",1,nil,171,40,"Alchemy trainer",{2332,{785,2},{2447,1},{3371,1}}),
  buff("Minor Spellblasting Potion",250932,5,"Potions","+7 Spell Damage for 30 sec",1,30,171,35,"Kobold Geomancer in Elwynn Forest",{1251729,{765,1},{2447,1},{3371,1}}),
  buff("Nature Protection Potion",6052,28,"Potions","Absorbs 1350-2250 nature damage for 2 min",1,120,171,190,"Recipe vendor in Feralas",{7259,{3357,1},{3820,1},{3372,1}}),
  buff("Purification Potion",13462,47,"Potions","Attempts to remove a curse or bane, a disease and a poison",1,nil,171,285,"World drop from levels 50-60",{17572,{13467,2},{13466,2},{8925,1}}),
  buff("Rage Potion",5631,4,"Potions","Restores 20-40 Rage",1,nil,171,60,"Recipe vendor in Loch Modan",{6617,{5635,1},{2450,1},{3371,1}}),
  buff("Restorative Potion",9030,32,"Potions","Cleanses one magic, curse, poison or disease every 5 sec for 30 sec",1,30,171,225,"Source unconfirmed",{11452,{7067,1},{3821,1},{8925,1}}),
  buff("Shadow Protection Potion",6048,17,"Potions","Absorbs 675-1125 shadow damage for 2 min",1,120,171,135,"Recipe vendor in Hillsbrad Foothills",{7256,{3369,1},{3356,1},{3372,1}}),
  buff("Spellblasting Potion",250934,25,"Potions","+16 Spell Damage for 30 sec",1,30,171,135,"Recipe vendor in Redridge Mountains",{1251731,{3355,1},{3369,1},{3371,1}}),
  buff("Superior Discolored Healing Potion",247242,35,"Potions","Heals 1875-2125, then deals 75% back as poison or disease",1,nil,171,215,"Special Alchemy trainer",{1244648,{8925,1},{8838,1},{730,1}}),
  buff("Superior Frenzy Potion",250942,45,"Potions","+56 Attack Power for 30 sec",1,30,171,240,"Recipe drop from Northspring Roguefeather",{1251739,{8839,3},{4625,2},{8925,1}}),
  buff("Superior Mender's Potion",250948,45,"Potions","+62 Spell Healing for 30 sec",1,30,171,230,"Recipe drop from Vilebranch Witch Doctor",{1251745,{8838,2},{8836,1},{8925,1}}),
  buff("Superior Spellblasting Potion",250936,45,"Potions","+33 Spell Damage for 30 sec",1,30,171,235,"Recipe drop from Spitelash Screamer",{1251733,{3819,2},{3358,2},{3372,1}}),
  buff("Swiftness Potion",2459,5,"Potions","+50% run speed for 15 sec",1,15,171,60,"Recipe drop from Eric \"The Swift\"",{2335,{2452,1},{2450,1},{3371,1}}),
  buff("Swim Speed Potion",6372,10,"Potions","+100% swim speed for 20 sec",1,20,171,100,"Alchemy trainer",{7841,{2452,1},{6370,1},{3371,1}}),
  buff("Wildvine Potion",9144,35,"Potions","Restores 1-1875 health and 1-1875 mana",1,nil,171,225,"Zone drop in Stranglethorn Vale or the Hinterlands",{11458,{8153,1},{8831,1},{8925,1}}),
  buff("Potion of Beast Slaying",250955,40,"Potions","+180 Attack Power against beasts for 5 min",1,300,171,280,"Recipe vendor in Undercity",{1251753,{8846,2},{13466,2},{18256,1}}),
  buff("Potion of Demon Slaying",9224,40,"Potions","+180 Attack Power against demons for 5 min",1,300,171,250,"Recipe vendor in Blasted Lands",{11477,{8846,1},{8845,1},{8925,1}}),
  buff("Potion of Elemental Purging",250954,40,"Potions","+105 Spell Damage against elementals for 5 min",1,300,171,280,"Recipe vendor in Redridge Mountains",{1251752,{4625,2},{3819,2},{8925,1}}),
  buff("Potion of Poison Cleansing",3386,14,"Potions","Cleanses up to four poisons through level 60",1,nil,171,120,"World drop from levels 15-30",{3174,{1288,1},{2453,1},{3372,1}}),
  buff("Potion of Predatory Senses",250327,45,"Potions","90 sec of stealth detection. Stand still for 3 sec to spot trails",1,90,171,195,"Recipe drop from Nether Sorceress",{1250776,{3818,2},{3821,2},{3372,1}}),
  buff("Potion of Venomous Blood",250950,30,"Potions","Bleeds spread up to 10 doses for 20 sec. Each deals 325 Nature on expiry",1,20,171,275,"Recipe vendor in Redridge Mountains",{1251748,{8846,3},{13466,2},{8925,1}}),
  buff("Mighty Rage Potion",13442,46,"Potions","Restores 45-75 Rage and grants +60 Strength for 20 sec",1,20,171,255,"Recipe drops from Blackrock Slayers in Burning Steppes",{17552,{8846,2},{8925,1}}),
}
-- The first scroll rank has no suffix. A missing use requirement is displayed as level 1.
for _,line in ipairs({
  {"Agility",10,5,4,3012,1477,4425,10309},
  {"Strength",10,5,4,954,2289,4426,10310},
  {"Stamina",5,4,4,1180,1711,4422,10307},
  {"Intellect",5,4,4,955,2290,4419,10308},
  {"Spirit",0,3,4,1181,1712,4424,10306},
  {"Protection",0,60,60,3013,1478,4421,10305},
}) do
  for rank,suffix in ipairs({""," II"," III"," IV"}) do
    local stat=line[1]=="Protection" and "Armor" or line[1]
    local value=line[3]+(rank-1)*line[4]
    ns.consumables[#ns.consumables+1]=buff("Scroll of "..line[1]..suffix,line[4+rank],
      math.max(1,line[2]+15*(rank-1)),"Other Buffs","+"..value.." "..stat.." for 30 min",
      1,1800,nil,nil,"World loot")
  end
end

-- The first recipe field here is a quest ID, never a crafting spell.
for _,reward in ipairs({
  {"R.O.I.D.S.",8410,"Strength","Snickerfang Jowls",{2581,{8391,3},{8392,2},{8393,1}}},
  {"Lung Juice Cocktail",8411,"Stamina","A Boar's Vitality",{2583,{8392,3},{8393,2},{8394,1}}},
  {"Ground Scorpok Assay",8412,"Agility","The Decisive Striker",{2585,{8393,3},{8396,2},{8392,1}}},
  {"Cerebral Cortex Compound",8423,"Intellect","The Basilisk's Bite",{2601,{8394,10},{8396,2}}},
  {"Gizzard Gum",8424,"Spirit","Vulture's Vigor",{2603,{8396,10},{8391,2}}},
}) do
  local name,id,stat,quest,materials=unpack(reward)
  materials.quest=true
  local npc=materials[1]<2600 and "Drazial" or "Lynnore"
  local entry=buff(name,id,45,"Other Buffs","+25 "..stat.." for 1 hr",1,3600,nil,nil,
    "Bloodmage "..npc.." in the Blasted Lands. "..quest,materials,
    "Quest reward. Level shown is the acquisition level. One Blasted Lands buff at a time.")
  entry.group,entry.bound="Blasted Lands",true
  ns.consumables[#ns.consumables+1]=entry
end

-- These are quest turn-ins. The level gate is for acquiring the bound item.
for _,j in ipairs({
  {"Power",12451,"Winterfall","+30 Strength for 30 min",1800},
  {"Might",12460,"Frostmaul","+40 melee attack power for 10 min",600},
  {"Guile",12458,"Wildkin","+30 Intellect for 30 min",1800},
  {"Escape",12459,"Ice Thistle","+5% dodge for 10 sec",10},
  {"Flurry",12450,"Frostsaber","+3% attack speed for 20 sec",20},
  {"Chill",12457,"Chillwind","+15 Frost resistance for 10 min",600},
  {"Ember",12455,"Shardtooth","+15 Fire resistance for 10 min",600},
}) do
  local entry=buff("Juju "..j[1],j[2],55,"Other Buffs",j[4],1,j[5],nil,nil,
    "Witch Doctor Mau'ari, Everlook. Turn in 3 "..j[3].." E'ko for 3.",
    nil,"Requires Cache of Mau'ari. Level shown is the quest requirement.")
  entry.bound=true
  ns.consumables[#ns.consumables+1]=entry
end
for _,entry in ipairs(ns.consumables) do
  if entry.item==18284 then entry.bound=true end
  if entry.item==13442 or entry.item==5631 or entry.item==5633 then
    entry.allowedClasses={Warrior=true,Druid=true}
    entry.classRequirement="Warrior or Druid"
  end
end

local function addClassBuff(class,entry)
  entry.allowedClasses={[class]=true}
  entry.classRequirement=class
  ns.consumables[#ns.consumables+1]=entry
end

addClassBuff("Rogue",buff("Crippling Poison",3775,20,"Weapon Buffs",
  "30% chance on hit to slow movement by 50% for 12 sec",1,1800,nil,nil,
  "Rogue Poisons after the level 20 class quest",{3420,{2930,1},{3371,1}}))
addClassBuff("Rogue",buff("Instant Poison VI",8928,60,"Weapon Buffs",
  "20% chance on hit to deal 91-121 Nature damage, up to 250 hits",1,1800,nil,nil,
  "Rogue trainer at level 60 after unlocking Poisons through the class quest",
  {11343,{8924,4},{8925,1}}))
addClassBuff("Rogue",buff("Deadly Poison IV",8985,54,"Weapon Buffs",
  "30% chance on hit to deal 96 Nature damage over 12 sec, stacks to 5",1,1800,nil,nil,
  "Rogue trainer at level 54 after unlocking Poisons through the class quest",
  {11358,{5173,5},{8925,1}}))
addClassBuff("Warlock",buff("Major Firestone",13701,56,"Weapon Buffs",
  "+2% spell critical strike and +21 Fire spell damage",1,nil,nil,nil,"Warlock trainer at level 56",
  {17953,{6265,1,"Create with Drain Soul"}}))
addClassBuff("Warlock",buff("Major Spellstone",13603,60,"Weapon Buffs",
  "+2% spell haste and +21 Shadow spell damage",1,nil,nil,nil,"Warlock trainer at level 60",
  {17728,{6265,1,"Create with Drain Soul"}}))
-- Keep rank-specific use requirements separate from recipe skill.
local function addWeapon(entry,group)
  entry.group=group
  ns.consumables[#ns.consumables+1]=entry
end
for _,rank in ipairs({
  {"Rough",1,1,2835,2,2862,2660,3239,3115},
  {"Coarse",5,40,2836,3,2863,2665,3240,3116},
  {"Heavy",15,100,2838,4,2871,2674,3241,3117},
  {"Solid",25,175,7912,6,nil,nil,7965,9921},
}) do
  local name,level,skill,stone,damage=unpack(rank,1,5)
  local source=skill==1 and "Apprentice Blacksmithing" or "Blacksmithing trainer"
  local function stoneBuff(item,spell,title,kind,targets)
    local entry=buff(name..title,item,level,"Weapon Buffs","+"..damage.." "..kind.." weapon damage for 30 min",
      1,1800,164,skill,source,{spell,{stone,1}},nil,targets)
    addWeapon(entry,"Melee")
  end
  if rank[6] then stoneBuff(rank[6],rank[7]," Sharpening Stone","sharp",sharp) end
  stoneBuff(rank[8],rank[9]," Weightstone","blunt",blunt)
end
addWeapon(buff("Elemental Sharpening Stone",18262,50,"Weapon Buffs","+2% melee critical chance for 30 min",
  1,1800,164,300,"Plans listed from Druid of the Claw or Elder Shardtooth",{22757,{7067,2},{12365,3}}),"Melee")
local function procOil(name,item,level,effect,skill,source,recipe)
  local entry=buff(name,item,level,"Weapon Buffs",effect,1,1800,171,skill,source,recipe)
  entry.yield=2
  addWeapon(entry,"Melee")
end
procOil("Frost Oil",3829,30,"10% chance to cast Frostbolt on hit for 30 min",200,
  "Recipe sold by Bro'kin",{3454,{3358,4},{3819,2},{3372,1}})
procOil("Shadow Oil",3824,24,"15% chance to cast Shadow Bolt III on hit for 30 min",165,
  "Bliztik, Montarr or Vendor-Tron 1000",{3449,{3818,4},{3369,4},{3372,1}})

for _,rank in ipairs({
  {"Instant Poison",6947,20,"20% chance for 16-20 Nature damage",{8681,{2928,1},{3371,1}}},
  {"Instant Poison II",6949,28,"20% chance for 25-31 Nature damage",{8687,{2928,3},{3372,1}}},
  {"Instant Poison III",6950,36,"20% chance for 35-45 Nature damage",{8691,{8924,1},{3372,1}}},
  {"Instant Poison IV",8926,44,"20% chance for 54-68 Nature damage",{11341,{8924,2},{8925,1}}},
  {"Instant Poison V",8927,52,"20% chance for 74-96 Nature damage",{11342,{8924,3},{8925,1}}},
  {"Deadly Poison",2892,30,"30% chance for 32 Nature over 12 sec, stacks to 5",{2835,{5173,1},{3372,1}}},
  {"Deadly Poison II",2893,38,"30% chance for 48 Nature over 12 sec, stacks to 5",{2837,{5173,2},{3372,1}}},
  {"Deadly Poison III",8984,46,"30% chance for 76 Nature over 12 sec, stacks to 5",{11357,{5173,3},{8925,1}}},
  {"Crippling Poison II",3776,50,"30% chance to slow movement by 70% for 12 sec",{3421,{8923,3},{8925,1}}},
  {"Mind-numbing Poison",5237,24,"20% chance to increase cast time by 40% for 10 sec",{5763,{2928,1},{2930,1},{3371,1}}},
  {"Mind-numbing Poison II",6951,38,"20% chance to increase cast time by 50% for 12 sec",{8694,{2928,4},{2930,4},{3372,1}}},
  {"Mind-numbing Poison III",9186,52,"20% chance to increase cast time by 60% for 14 sec",{11400,{8924,2},{8923,2},{8925,1}}},
  {"Wound Poison",10918,32,"30% chance to reduce healing received by 67 for 15 sec, stacks to 5",{13220,{2930,1},{5173,1},{3372,1}}},
  {"Wound Poison II",10920,40,"30% chance to reduce healing received by 92 for 15 sec, stacks to 5",{13228,{2930,1},{5173,2},{3372,1}}},
  {"Wound Poison III",10921,48,"30% chance to reduce healing received by 128 for 15 sec, stacks to 5",{13229,{8923,1},{5173,2},{8925,1}}},
  {"Wound Poison IV",10922,56,"30% chance to reduce healing received by 165 for 15 sec, stacks to 5",{13230,{8923,2},{5173,2},{8925,1}}},
}) do
  local name,item,level,effect,recipe=unpack(rank)
  local entry=buff(name,item,level,"Weapon Buffs",effect,1,1800,nil,nil,
    "Rogue Poisons at level "..level.." after the class quest",recipe)
  entry.group=(name:find("^Instant") or name:find("^Deadly")) and "Melee" or "Other"
  addClassBuff("Rogue",entry)
end
for _,rank in ipairs({
  {"Lesser Firestone",1254,28,6366,1,10},{"Firestone",13699,36,17951,1,14},
  {"Greater Firestone",13700,46,17952,2,17},{"Spellstone",5522,36,2362,1,14},
  {"Greater Spellstone",13602,48,17727,2,17},
}) do
  local name,item,level,spell,pct,power=unpack(rank)
  local fire=name:find("Firestone")
  local effect="+"..pct..(fire and "% spell crit, +" or "% spell haste, +")..power..(fire and " Fire damage" or " Shadow damage")
  local entry=buff(name,item,level,"Weapon Buffs",effect,1,nil,nil,nil,
    "Warlock trainer at level "..level,{spell,{6265,1,"Create with Drain Soul"}})
  entry.stats={[fire and "Critical Strike" or "Haste"]=pct,[fire and "Fire Damage" or "Shadow Damage"]=power}
  entry.group="Casters"
  addClassBuff("Warlock",entry)
end
local function imbues(name,ranks,describe)
  for i,rank in ipairs(ranks) do
    local id,level,amount=unpack(rank)
    addClassBuff("Shaman",{
      name=name.." Weapon (Rank "..i..")",spell=id,level=level,category="Weapon Buffs",
      needsWeapon=true,group="Melee",duration=3600,source=level==1 and "Starting spell" or "Shaman trainer at level "..level,
      stats=name=="Rockbiter" and {["Attack Power"]=amount} or nil,effect=describe(amount).." (1 hr)",
    })
  end
end
imbues("Windfury",{{8232,30,104},{8235,40,221},{10486,50,315},{16362,60,433}},
  function(n) return "20% chance for 2 extra attacks with +"..n.." melee Attack Power" end)
imbues("Rockbiter",{{8017,1,50},{8018,8,79},{8019,16,118},{10399,24,194},{16314,34,355},{16315,44,522},{16316,54,686}},
  function(n) return "+"..n.." melee Attack Power and increased threat" end)
imbues("Frostbrand",{{8033,20,45},{8038,28,72},{10456,38,117},{16355,48,159},{16356,58,203}},
  function(n) return "Chance for "..n.." Frost damage and a 25% slow for 8 sec" end)
imbues("Flametongue",{{8024,10},{8027,18},{8030,26},{16339,36},{16341,46},{16342,56}},
  function() return "Adds Fire damage on hit based on weapon speed" end)

-- Resting time and lasting bonuses are separate. See docs/Food.md for Forever item records.
local function provisions(name,id,level,resource,amount,seconds,bonus,kind)
  local source=bonus and "Argent Dawn vendors, Revered required" or "Food and drink vendors"
  local text=("Restores %d %s over %d sec"):format(amount,resource,seconds)
  local entry=buff(name,id,level,"Other Buffs",text,1,bonus and 600 or seconds,nil,nil,source)
  entry.bound=bonus~=nil
  entry.foodBonusStat=bonus
  entry.drink=kind=="Drink"
  entry.restores=resource=="health" and "Health restored" or "Mana restored"
  entry.restoreAmount=amount
  entry.restText=text
  ns.consumables[#ns.consumables+1]=entry
end
provisions("Tough Jerky",117,1,"health",59,18)
provisions("Dalaran Sharp",414,5,"health",295,21)
provisions("Dwarven Mild",422,15,"health",665,24)
provisions("Stormwind Brie",1707,25,"health",1054,27)
provisions("Soft Banana Bread",4601,35,"health",1673,30)
provisions("Roasted Quail",8952,45,"health",2585,30)
provisions("Refreshing Spring Water",159,1,"mana",191,18)
provisions("Ice Cold Milk",1179,5,"mana",546,21)
provisions("Melon Juice",1205,15,"mana",1046,24)
provisions("Sweet Nectar",1708,25,"mana",1679,27)
provisions("Moonberry Juice",1645,35,"mana",2394,30)
provisions("Morning Glory Dew",8766,45,"mana",3525,30)
provisions("Blessed Sunfruit",13810,45,"health",2326,27,"Strength")
provisions("Blessed Sunfruit Juice",13813,45,"mana",5302,30,"Spirit","Drink")

-- Only accept a rank from a node whose definition actually names Gourmand.
local function treeRank(api,tree)
  local config=api.GetConfigIDByTreeID(tree)
  if not config or config<=0 then return end
  for _,id in ipairs(api.GetTreeNodes(tree) or {}) do
    local node=api.GetNodeInfo(config,id)
    for _,ref in ipairs(node and node.entryIDs or {}) do
      local entry=api.GetEntryInfo(config,ref)
      local def=entry and entry.definitionID and api.GetDefinitionInfo(entry.definitionID)
      if def and def.spellID==1225499 then
        local n=node.activeRank
        if type(n)=="number" and n>=0 and n<=3 and n==math.floor(n) then return n end
      end
    end
  end
end
local detected,checked
function ns.resetGourmand() detected,checked=nil,nil end
function ns.gourmandRank()
  local manual=EEPreferences and EEPreferences.gourmandRank
  if type(manual)=="number" and manual>=0 and manual<=3 and manual%1==0 then return manual,"manual" end
  if not checked and C_Traits then
    checked=true
    for _,tree in ipairs({1188,1189,1187}) do
      local ok,n=pcall(treeRank,C_Traits,tree)
      if ok and n then detected=n break end
    end
  end
  if detected then return detected,"auto" end
  return 0,"unknown"
end
local gourmand={[0]=100,133,167,200}
local function effectiveTime(e)
  if e.duration and (e.xp or e.foodBonusStat and not e.drink or e.item==12217) then
    return math.floor(e.duration*gourmand[ns.gourmandRank()]/100+.5)
  end
  return e.duration
end

function ns.foodBonus(entry)
  local percent=ns.effectPercent and ns.effectPercent[entry.stat] or entry.stat=="Critical Strike" or entry.stat:find("^Speed in ")
  return "+"..entry.value..(percent and "% " or " ")..entry.stat
end

function ns.consumableEffect(entry)
  if entry.effectEdited then
    local text=(entry.xp and "+5% kill XP, " or "")..entry.effect
    if entry.duration and effectiveTime(entry)~=entry.duration then
      if entry.model.note=="" and not entry.model.review then text=text:gsub(" for %d+ %a+$","") end
      text=text.."  (Gourmand: "..ns.durationInfo(entry)..")"
    end
    return text
  end
  if entry.foodBonusStat then return entry.restText..", +10 "..entry.foodBonusStat.." for "..ns.durationInfo(entry) end
  if entry.item==12217 then return "Melee hits can breathe fire for "..ns.durationInfo(entry) end
  if entry.xp then
    return string.format("+%d%% kill XP, %s for %s",entry.xp,ns.foodBonus(entry),ns.durationInfo(entry))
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
  if entry.item and not entry.bound then buy,age=ns.itemQuote(entry.item) end
  local craft,_,materials,craftAge,incompleteAge=ns.quoteRecipe(entry.recipe)
  local charges=entry.charges
  return {
    buy=buy and charges and buy/charges, buyAge=age,
    craft=craft and entry.yield and charges and craft/(entry.yield*charges), craftAge=craftAge,
    craftTotal=craft,incompleteAge=incompleteAge,materials=materials,held=entry.item and ns.itemCount(entry.item),
  }
end

function ns.hourlyCost(cost,entry)
  if cost and entry.category~="Potions" and entry.duration and entry.duration>=300 then return cost*3600/effectiveTime(entry) end
end

-- An absent duration can also mean unknown, particularly on weapon items.
function ns.buffDuration(e)
  if e.duration and e.duration>0 then return effectiveTime(e) end
  if e.category=="Potions" and e.model then
    for _,x in ipairs(e.model.effects) do
      if x.stat:find(" restored$") or x.stat=="Cleanse" then return 0 end
    end
  end
end

ns.durationBands={"Instant","Under 5m","5 - 29m","30 - 59m","1h or more","Unspecified"}
function ns.durationInfo(e)
  local n=ns.buffDuration(e)
  local index=not n and 6 or n==0 and 1 or n<300 and 2 or n<1800 and 3 or n<3600 and 4 or 5
  local text
  if not n then text="--"
  elseif n==0 then text="Instant"
  elseif n%3600==0 then text=(n/3600).."h"
  elseif n%60==0 then text=(n/60).."m"
  elseif n>=60 then text=math.floor(n/60).."m "..(n%60).."s"
  else text=n.."s" end
  return text,ns.durationBands[index]
end

function ns.buffPrice(entry,quote,mode,perUse)
  local cost=quote[mode]
  if not perUse and ns.hourlyCost(1,entry) then return ns.hourlyCost(cost,entry),"/h" end
  return cost,"/use"
end

function ns.buffMatches(e,family,stat,band)
  if family and family~=e.model.family then return false end
  if band and band~=select(2,ns.durationInfo(e)) then return false end
  if not stat then return true end
  for _,x in ipairs(e.model.effects) do if x.stat==stat then return true end end
  return false
end

local roles={
  Warrior={Arms="melee",Fury="melee",Protection="tank"},
  Paladin={Holy="healer",Protection="tank",Retribution="melee"},
  Hunter={["Beast Mastery"]="hunter",Marksmanship="hunter",Survival="hunter"},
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
  healer={"Sage's Tea","Major Mender's Potion","Flask of Distilled Wisdom","Major Mana Potion","Lesser Mana Oil"},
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
function ns.profileRole(class,spec)
  return roles[class] and roles[class][spec]
end

function ns.guideBuff(entry,class,spec)
  local role=ns.profileRole(class,spec)
  if entry.item==12217 and (role=="tank" or role=="melee") then return true end
  if (entry.item==12451 or entry.item==12460) and (role=="melee" or role=="tank") then return true end
  local extra=class and spec and specBuffs[class..":"..spec]
  if extra and extra[entry.name] then return true end
  for _,name in ipairs(roleBuffs[role] or {}) do
    if name==entry.name then return true end
  end
  return false
end

-- Raw spell healing gives comparable potency across all 30-second Mender ranks.
local menders={[250944]=13,[250945]=20,[250946]=31,[250947]=44,[250948]=62,[250949]=88}
for _,entry in ipairs(ns.consumables) do
  if menders[entry.item] then entry.stats={Healing=menders[entry.item]} end
end

local potionGroups={
  [18253]="Health + Mana",
  [250951]="Offense",
  [250953]="Offense",
  [250940]="Offense",
  [5633]="Offense",
  [250941]="Offense",
  [250935]="Offense",
  [250939]="Offense",
  [250933]="Offense",
  [250938]="Offense",
  [250932]="Offense",
  [5631]="Offense",
  [250934]="Offense",
  [250942]="Offense",
  [250936]="Offense",
  [250955]="Offense",
  [9224]="Offense",
  [250954]="Offense",
  [250950]="Offense",
  [247240]="Risky heals",
  [12190]="Health + Mana",
  [247241]="Risky heals",
  [250947]="Healing Power",
  [247239]="Risky heals",
  [250945]="Healing Power",
  [241650]="Risky heals",
  [250949]="Healing Power",
  [250946]="Healing Power",
  [4596]="Risky heals",
  [250944]="Healing Power",
  [2456]="Health + Mana",
  [247242]="Risky heals",
  [250948]="Healing Power",
  [9144]="Health + Mana",
  [6049]="Defense",
  [5634]="Defense",
  [6050]="Defense",
  [13461]="Defense",
  [13457]="Defense",
  [13456]="Defense",
  [13460]="Defense",
  [13458]="Defense",
  [13459]="Defense",
  [6051]="Defense",
  [4623]="Defense",
  [3387]="Defense",
  [9036]="Defense",
  [3384]="Defense",
  [6052]="Defense",
  [6048]="Defense",
  [9172]="Utility",
  [3823]="Utility",
  [13462]="Utility",
  [9030]="Utility",
  [2459]="Utility",
  [6372]="Utility",
  [3386]="Utility",
  [250327]="Utility",
  [118]="Health",[858]="Health",[3928]="Health",[929]="Health",[1710]="Health",[13446]="Health",
  [2455]="Mana",[3385]="Mana",[13443]="Mana",[3827]="Mana",[6149]="Mana",[13444]="Mana",
  [250937]="Offense",[250943]="Offense",[13442]="Offense",[13455]="Defense",
}

local weaponGroups={
  [20744]="Casters",[20746]="Casters",[20750]="Casters",[13701]="Casters",[13603]="Casters",
  [20745]="Healers",[20747]="Healers",
  [7964]="Melee",[12404]="Melee",[12643]="Melee",[8928]="Melee",[8985]="Melee",[16362]="Melee",
}
function ns.consumableGroup(entry)
  if entry.classRequirement=="Rogue" and entry.needsWeapon then return "Poisons" end
  if entry.model then
    if entry.category=="Other Buffs" then return entry.model.family end
    return entry.model.primary
  end
  if entry.needsWeapon then return entry.group or weaponGroups[entry.item or entry.spell] or "Other" end
  if entry.category=="Other Buffs" then
    if entry.group then return entry.group end
    if entry.name:find("^Flask") then return "Flasks" end
    if entry.name:find("Elixir") then return "Elixirs" end
    if entry.name:find("^Scroll") then return "Scrolls" end
    if entry.name:find("^Juju") then return "Juju" end
    if entry.item==21151 or entry.item==18284 then return "Alcohol" end
    return "Extras"
  end
  return potionGroups[entry.item] or entry.group or entry.category
end

function ns.sortConsumables(rows,sortMode,spec,class,descending,weights)
  if sortMode=="stat" and not weights then
    weights=ns.weightProfile(class or "Druid",spec)
    for _,row in ipairs(rows) do
      local entry=row.entry
      row.score=ns.consumableScore(entry,weights)
    end
  end
  local function key(row)
    local entry=row.entry
    if sortMode=="name" then return entry.name end
    if sortMode=="level" then return entry.level end
    if sortMode=="duration" then return ns.buffDuration(entry) end
    if sortMode=="display" then return row.displayCost end
    if sortMode=="bonus" then return entry.stat or ns.consumableGroup(entry) end
    if sortMode=="stat" then return -(row.score or 0) end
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
