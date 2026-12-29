local _,ns=...

-- Level 60 PvE starting points. See docs/ClassGuides.md for guide links and practical alternatives.
ns.classGuides={
  {class="Warrior", spec="Arms", picks={
    ["Head"]="Rapidity",
    ["Neck"]="Strength",
    ["Shoulders"]="Chromatic Mantle of the Dawn",
    ["Back"]="Agility",
    ["Chest"]="Greater Stats",
    ["Wrists"]="Superior Strength",
    ["Gloves"]="Superior Strength",
    ["Legs"]="Rapidity",
    ["Feet"]="Speed",
    ["Two-hand"]="Crusader",
  }},
  {class="Warrior", spec="Fury", picks={
    ["Head"]="Rapidity",
    ["Neck"]="Strength",
    ["Shoulders"]="Chromatic Mantle of the Dawn",
    ["Back"]="Agility",
    ["Chest"]="Greater Stats",
    ["Wrists"]="Superior Strength",
    ["Gloves"]="Greater Strength",
    ["Legs"]="Rapidity",
    ["Feet"]="Speed",
    ["Main hand"]="Crusader",
    ["Off-hand weapon"]="Crusader",
  }},
  {class="Warrior", spec="Protection", picks={
    ["Head"]="Constitution",
    ["Neck"]="Deflection",
    ["Shoulders"]="Chromatic Mantle of the Dawn",
    ["Back"]="Agility",
    ["Chest"]="Wild Leather",
    ["Wrists"]="Superior Stamina",
    ["Gloves"]="Wild Leather",
    ["Legs"]="Wild Leather",
    ["Feet"]="Wild Leather",
    ["Main hand"]="Agility",
    ["Shield"]="Excellent Stamina",
  }},
  {class="Paladin", spec="Holy", picks={
    ["Head"]="Arcanum of Focus",
    ["Neck"]="Healing Power",
    ["Back"]="Greater Resistance",
    ["Chest"]="Major Intellect",
    ["Wrists"]="Healing Power",
    ["Gloves"]="Mystic Rugged",
    ["Legs"]="Arcanum of Focus",
    ["Feet"]="Mystic Rugged",
    ["Main hand"]="Revelation",
    ["Off hand"]="Wisdom",
    ["Two-hand"]="Mighty Healing Power",
  }},
  {class="Paladin", spec="Protection", picks={
    ["Head"]="Voracity (Stamina)",
    ["Neck"]="Deflection",
    ["Shoulders"]="Chromatic Mantle of the Dawn",
    ["Back"]="Agility",
    ["Chest"]="Major Stamina",
    ["Wrists"]="Superior Deflection",
    ["Gloves"]="Rugged",
    ["Legs"]="Voracity (Stamina)",
    ["Feet"]="Greater Stamina",
    ["Main hand"]="Agility",
    ["Shield"]="Greater Stamina",
  }},
  {class="Paladin", spec="Retribution", picks={
    ["Head"]="Rapidity",
    ["Neck"]="Spell Power",
    ["Back"]="Agility",
    ["Chest"]="Greater Stats",
    ["Wrists"]="Greater Spellpower",
    ["Gloves"]="Holy Power",
    ["Legs"]="Rapidity",
    ["Feet"]="Greater Agility",
    ["Two-hand"]="Crusader",
  }},
  {class="Hunter", spec="Beast Mastery", picks={
    ["Head"]="Rapidity",
    ["Neck"]="Agility",
    ["Back"]="Agility",
    ["Chest"]="Greater Stats",
    ["Wrists"]="Superior Agility",
    ["Gloves"]="Greater Agility",
    ["Legs"]="Rapidity",
    ["Feet"]="Greater Agility",
    ["Two-hand"]="Agility",
    ["Ranged"]="SAF-T Ultra Precision Scope",
  }},
  {class="Hunter", spec="Marksmanship", picks={
    ["Head"]="Voracity (Agility)",
    ["Neck"]="Agility",
    ["Back"]="Agility",
    ["Chest"]="Greater Stats",
    ["Wrists"]="Superior Agility",
    ["Gloves"]="Greater Agility",
    ["Legs"]="Voracity (Agility)",
    ["Feet"]="Greater Agility",
    ["Two-hand"]="Agility",
    ["Ranged"]="SAF-T Ultra Precision Scope",
  }},
  {class="Hunter", spec="Survival", picks={
    ["Head"]="Rapidity",
    ["Neck"]="Agility",
    ["Back"]="Agility",
    ["Chest"]="Greater Stats",
    ["Wrists"]="Superior Agility",
    ["Gloves"]="Minor Haste",
    ["Legs"]="Rapidity",
    ["Feet"]="Greater Agility",
    ["Two-hand"]="Agility",
    ["Ranged"]="Sniper Scope",
  }},
  {class="Rogue", spec="Assassination", picks={
    ["Head"]="Voracity (Agility)",
    ["Neck"]="Agility",
    ["Back"]="Agility",
    ["Chest"]="Greater Stats",
    ["Wrists"]="Superior Agility",
    ["Gloves"]="Greater Agility",
    ["Legs"]="Voracity (Agility)",
    ["Feet"]="Speed",
    ["Main hand"]="Crusader",
    ["Off-hand weapon"]="Crusader",
  }},
  {class="Rogue", spec="Combat", picks={
    ["Head"]="Voracity (Agility)",
    ["Neck"]="Agility",
    ["Back"]="Agility",
    ["Chest"]="Greater Stats",
    ["Wrists"]="Superior Agility",
    ["Gloves"]="Greater Agility",
    ["Legs"]="Voracity (Agility)",
    ["Feet"]="Speed",
    ["Main hand"]="Crusader",
    ["Off-hand weapon"]="Crusader",
  }},
  {class="Rogue", spec="Subtlety", picks={
    ["Head"]="Voracity (Agility)",
    ["Neck"]="Agility",
    ["Back"]="Agility",
    ["Chest"]="Greater Stats",
    ["Wrists"]="Superior Agility",
    ["Gloves"]="Greater Agility",
    ["Legs"]="Voracity (Agility)",
    ["Feet"]="Speed",
    ["Main hand"]="Crusader",
    ["Off-hand weapon"]="Crusader",
  }},
  {class="Priest", spec="Discipline", picks={
    ["Head"]="Voracity (Spirit)",
    ["Neck"]="Healing Power",
    ["Back"]="Greater Resistance",
    ["Chest"]="Greater Stats",
    ["Wrists"]="Healing Power",
    ["Gloves"]="Minor Haste",
    ["Legs"]="Voracity (Spirit)",
    ["Feet"]="Speed",
    ["Main hand"]="Insight",
    ["Off hand"]="Wisdom",
    ["Two-hand"]="Insight",
  }},
  {class="Priest", spec="Holy", picks={
    ["Head"]="Voracity (Spirit)",
    ["Neck"]="Healing Power",
    ["Back"]="Greater Resistance",
    ["Chest"]="Greater Stats",
    ["Wrists"]="Healing Power",
    ["Gloves"]="Minor Haste",
    ["Legs"]="Voracity (Spirit)",
    ["Feet"]="Speed",
    ["Main hand"]="Insight",
    ["Off hand"]="Excellent Spirit",
    ["Two-hand"]="Insight",
  }},
  {class="Priest", spec="Shadow", picks={
    ["Head"]="Arcanum of Focus",
    ["Neck"]="Spell Power",
    ["Shoulders"]="Shadow Mantle of the Dawn",
    ["Back"]="Greater Resistance",
    ["Chest"]="Mystic Rugged",
    ["Wrists"]="Greater Spellpower",
    ["Gloves"]="Mystic Rugged",
    ["Legs"]="Arcanum of Focus",
    ["Feet"]="Mystic Rugged",
    ["Main hand"]="Spell Power",
    ["Off hand"]="Wisdom",
    ["Two-hand"]="Spellblasting",
  }},
  {class="Shaman", spec="Elemental", picks={
    ["Head"]="Rapidity",
    ["Neck"]="Spell Power",
    ["Chest"]="Mystic Rugged",
    ["Wrists"]="Greater Spellpower",
    ["Gloves"]="Natural Power",
    ["Legs"]="Rapidity",
    ["Feet"]="Mystic Rugged",
    ["Main hand"]="Revelation",
    ["Off hand"]="Wisdom",
    ["Shield"]="Critical Strike",
    ["Two-hand"]="Spellblasting",
  }},
  {class="Shaman", spec="Enhancement", picks={
    ["Head"]="Rapidity",
    ["Neck"]="Strength",
    ["Back"]="Agility",
    ["Chest"]="Greater Stats",
    ["Wrists"]="Superior Strength",
    ["Gloves"]="Superior Strength",
    ["Legs"]="Rapidity",
    ["Feet"]="Greater Agility",
    ["Main hand"]="Crusader",
    ["Off-hand weapon"]="Crusader",
    ["Two-hand"]="Crusader",
  }},
  {class="Shaman", spec="Restoration", picks={
    ["Head"]="Arcanum of Focus",
    ["Neck"]="Healing Power",
    ["Back"]="Greater Resistance",
    ["Chest"]="Greater Stats",
    ["Wrists"]="Healing Power",
    ["Gloves"]="Mystic Rugged",
    ["Legs"]="Arcanum of Focus",
    ["Feet"]="Speed",
    ["Main hand"]="Insight",
    ["Off hand"]="Wisdom",
    ["Two-hand"]="Mighty Healing Power",
  }},
  {class="Mage", spec="Arcane", picks={
    ["Head"]="Arcanum of Focus",
    ["Neck"]="Spell Power",
    ["Chest"]="Mystic Rugged",
    ["Wrists"]="Greater Spellpower",
    ["Gloves"]="Arcane Power",
    ["Legs"]="Arcanum of Focus",
    ["Feet"]="Mystic Rugged",
    ["Main hand"]="Revelation",
    ["Off hand"]="Wisdom",
    ["Two-hand"]="Spellblasting",
  }},
  {class="Mage", spec="Fire", picks={
    ["Head"]="Arcanum of Focus",
    ["Neck"]="Spell Power",
    ["Chest"]="Mystic Rugged",
    ["Wrists"]="Greater Spellpower",
    ["Gloves"]="Mystic Rugged",
    ["Legs"]="Arcanum of Focus",
    ["Feet"]="Mystic Rugged",
    ["Main hand"]="Revelation",
    ["Off hand"]="Wisdom",
    ["Two-hand"]="Spellblasting",
  }},
  {class="Mage", spec="Frost", picks={
    ["Head"]="Arcanum of Focus",
    ["Neck"]="Spell Power",
    ["Chest"]="Major Intellect",
    ["Wrists"]="Greater Spellpower",
    ["Gloves"]="Minor Haste",
    ["Legs"]="Arcanum of Focus",
    ["Feet"]="Speed",
    ["Main hand"]="Revelation",
    ["Off hand"]="Wisdom",
    ["Two-hand"]="Spellblasting",
  }},
  {class="Warlock", spec="Affliction", picks={
    ["Head"]="Arcanum of Focus",
    ["Neck"]="Spell Power",
    ["Back"]="Superior Defense",
    ["Chest"]="Mystic Rugged",
    ["Wrists"]="Greater Spellpower",
    ["Gloves"]="Mystic Rugged",
    ["Legs"]="Arcanum of Focus",
    ["Feet"]="Speed",
    ["Main hand"]="Spell Power",
    ["Off hand"]="Superior Intellect",
    ["Two-hand"]="Spellblasting",
  }},
  {class="Warlock", spec="Demonology", picks={
    ["Head"]="Arcanum of Focus",
    ["Neck"]="Spell Power",
    ["Back"]="Superior Defense",
    ["Chest"]="Mystic Rugged",
    ["Wrists"]="Greater Spellpower",
    ["Gloves"]="Minor Haste",
    ["Legs"]="Arcanum of Focus",
    ["Feet"]="Speed",
    ["Main hand"]="Spell Power",
    ["Off hand"]="Superior Intellect",
    ["Two-hand"]="Spellblasting",
  }},
  {class="Warlock", spec="Destruction", picks={
    ["Head"]="Arcanum of Focus",
    ["Neck"]="Spell Power",
    ["Back"]="Superior Defense",
    ["Chest"]="Mystic Rugged",
    ["Wrists"]="Greater Spellpower",
    ["Gloves"]="Minor Haste",
    ["Legs"]="Arcanum of Focus",
    ["Feet"]="Speed",
    ["Main hand"]="Spell Power",
    ["Off hand"]="Superior Intellect",
    ["Two-hand"]="Spellblasting",
  }},
  {class="Druid", spec="Cat", picks={
    ["Head"]={"Voracity (Agility)", "Voracity (Strength)"},
    ["Neck"]={"Agility", "Strength"},
    ["Shoulders"]="Chromatic Mantle of the Dawn",
    ["Back"]="Agility",
    ["Chest"]="Greater Stats",
    ["Wrists"]={"Superior Agility", "Superior Strength"},
    ["Gloves"]="Superior Strength",
    ["Legs"]={"Voracity (Agility)", "Voracity (Strength)"},
    ["Feet"]="Greater Agility",
    ["Two-hand"]="Superior Impact",
  }},
  {class="Druid", spec="Bear", picks={
    ["Head"]="Voracity (Stamina)",
    ["Neck"]="Deflection",
    ["Shoulders"]="Chromatic Mantle of the Dawn",
    ["Back"]="Superior Defense",
    ["Chest"]="Rugged",
    ["Wrists"]="Superior Deflection",
    ["Gloves"]="Rugged",
    ["Legs"]="Rugged",
    ["Feet"]="Rugged",
    ["Two-hand"]="Recovery",
  }},
  {class="Druid", spec="Restoration", picks={
    ["Head"]="Voracity (Spirit)",
    ["Neck"]="Healing Power",
    ["Back"]="Greater Resistance",
    ["Chest"]="Greater Stats",
    ["Wrists"]="Healing Power",
    ["Gloves"]="Mystic Rugged",
    ["Legs"]="Voracity (Spirit)",
    ["Feet"]="Speed",
    ["Main hand"]="Insight",
    ["Off hand"]="Excellent Spirit",
    ["Two-hand"]="Insight",
  }},
  {class="Druid", spec="Balance", picks={
    ["Head"]="Arcanum of Focus",
    ["Neck"]="Spell Power",
    ["Chest"]="Mystic Rugged",
    ["Wrists"]="Greater Spellpower",
    ["Gloves"]="Arcane Power",
    ["Legs"]="Arcanum of Focus",
    ["Feet"]="Mystic Rugged",
    ["Main hand"]="Revelation",
    ["Off hand"]="Wisdom",
    ["Two-hand"]="Spellblasting",
  }},
}

local function guideKey(class,spec,slot)
  return class..":"..spec..":"..slot
end

local rankedSlots={}
for _,guide in ipairs(ns.classGuides) do
  for slot,picks in pairs(guide.picks) do
    rankedSlots[guideKey(guide.class,guide.spec,slot)]=true
    if type(picks)=="string" then picks={picks} end
    for _,name in ipairs(picks) do
      ns.rows[#ns.rows+1]={guide.spec,"Endgame",slot,"BiS",name,
        "Level 60 PvE guide pick. Compare with the item and encounter requirements.","Guide pick",
        "docs/ClassGuides.md",guide.class}
    end
  end
end

function ns.rowMatchesProfile(row,class,spec)
  return row[1]=="All" or (row[1]==spec and (row[9] or "Druid")==class)
end

function ns.customRank(slot,name,class,spec)
  local tiers=ns.customTiers and ns.customTiers[slot.."|"..name]
  return tiers and tiers[class.." / "..spec]
end

function ns.profileRank(row,class,spec,level)
  local custom=ns.customRank(row[3],row[5],class,spec)
  if custom then return custom end
  if not ns.rowMatchesProfile(row,class,spec) then return "-" end
  local tier=ns.guideRank(row,level)
  if tier=="BiS" and not row[9] and row[1]~="All" and rankedSlots[guideKey(class,spec,row[3])] then
    return "A"
  end
  return tier
end

function ns.isGuideProfile(class,spec)
  for _,guide in ipairs(ns.classGuides) do
    if guide.class==class and guide.spec==spec then return true end
  end
  return false
end

-- Provisional guide alternatives. Explicit profile rows take precedence.
local priorities={
  melee={Strength="A",Agility="A",["Attack Power"]="A",["Weapon Damage"]="B",Stamina="C"},
  hunter={Agility="A",["Attack Power"]="A",Intellect="B",Stamina="C",Strength="D"},
  tank={Stamina="A",Health="A",Defense="A",Armor="B",Agility="B",Strength="B",["Attack Power"]="C",["Weapon Damage"]="C"},
  healer={Healing="A",Spirit="A",Intellect="A",Stamina="C"},
  caster={["Spell Damage"]="A",Intellect="A",Spirit="B",Stamina="C"},
}
local special={
  ["Lotus Claw"]="Utility",["Riding Skill"]="Utility",["Accurate Scope"]="C",["Deadly Scope"]="B",
  ["Biznicks 247x128 Accurascope"]="A",["Mana Regeneration"]="B",
  ["Lesser Stats"]="C",Stats="B",
  ["Greater Stats"]="A",["Minor Stats"]="C",Speed="A",["Minor Speed"]="B",
  ["Greater Resistance"]="C",["Minor Resistance"]="D",Rapidity="A",["Minor Haste"]="B",
  ["Chromatic Mantle of the Dawn"]="B",["Shadow Mantle of the Dawn"]="C",
  ["SAF-T Ultra Precision Scope"]="A",["Sniper Scope"]="A",["Standard Scope"]="B",["Crude Scope"]="C",
}
local situational={
  Absorption={tank="B",melee="C"},
  Crusader={melee="A",tank="B"},["Fiery Weapon"]={melee="B",tank="C"},
  Recovery={tank="A",melee="C"},Revelation={caster="A",healer="B"},
  Insight={healer="A",caster="B"},
  ["Critical Strike"]={tank="B",caster="A",healer="B"},
  ["Lesser Block"]={tank="A"},
  ["Iron Shield Spike"]={tank="D"},["Mithril Shield Spike"]={tank="C"},["Thorium Shield Spike"]={tank="B"},
}
local weakRanks={Inferior=3,Minor=2,Lesser=1,Light=3,Medium=2,Heavy=1,Thick=1}
local grades={"A","B","C","D"}
local gradeIndex={A=1,B=2,C=3,D=4}

-- Reviewed PvE options from docs/Alternatives.md. Explicit tier rows still win.
ns.reviewedOptions={}
local function options(class,specs,entries)
  local indexed={}
  for _,entry in ipairs(entries) do indexed[entry]=true end
  for _,spec in ipairs(specs) do ns.reviewedOptions[class..":"..spec]=indexed end
end
options("Warrior",{"Arms","Fury"},{
  "Neck/Agility","Feet/Minor Speed","Head/Voracity (Strength)",
})
options("Warrior",{"Protection"},{
  "Head/Constitution","Legs/Constitution","Main hand/Crusader",
  "Neck/Agility","Feet/Speed",
})
options("Paladin",{"Protection"},{
  "Head/Constitution","Head/Rapidity","Neck/Spell Power",
  "Chest/Wild Leather","Chest/Greater Stats","Wrists/Superior Deflection",
  "Wrists/Greater Spellpower","Wrists/Superior Stamina","Gloves/Wild Leather",
  "Gloves/Holy Power","Legs/Wild Leather","Legs/Rapidity",
  "Feet/Wild Leather","Feet/Greater Agility","Main hand/Crusader",
  "Main hand/Fiery Weapon","Shield/Lesser Block","Shield/Excellent Stamina",
})
options("Paladin",{"Holy"},{
  "Shield/Critical Strike","Feet/Mystic Rugged","Chest/Major Intellect",
  "Main hand/Healing Power",
})
options("Paladin",{"Retribution"},{
  "Two-hand/Spellblasting","Two-hand/Crusader","Feet/Greater Agility",
})
options("Hunter",{"Beast Mastery","Marksmanship"},{
  "Wrists/Greater Agility","Gloves/Agility",
  "Feet/Minor Speed","Feet/Greater Agility","Off-hand weapon/Agility",
})
options("Hunter",{"Survival"},{
  "Head/Rapidity","Main hand/Crusader","Off-hand weapon/Agility",
})
options("Rogue",{"Assassination","Combat","Subtlety"},{
  "Off-hand weapon/Agility","Main hand/Crusader","Feet/Minor Speed",
  "Neck/Agility",
})
options("Priest",{"Holy"},{
  "Feet/Speed","Feet/Spirit","Feet/Mystic Rugged",
  "Legs/Arcanum of Focus",
})
options("Priest",{"Discipline"},{
  "Main hand/Insight","Off hand/Excellent Spirit","Off hand/Superior Intellect",
  "Neck/Spell Power",
})
options("Priest",{"Shadow"},{
  "Back/Greater Resistance","Chest/Greater Stats",
  "Gloves/Mystic Rugged","Legs/Mystic Rugged",
})
options("Shaman",{"Elemental"},{
  "Main hand/Revelation","Gloves/Natural Power",
  "Chest/Mystic Rugged",
})
options("Shaman",{"Enhancement"},{
  "Gloves/Minor Haste","Gloves/Superior Strength",
  "Head/Arcanum of Focus","Legs/Forceful Rugged","Feet/Forceful Rugged",
})
options("Shaman",{"Restoration"},{
  "Chest/Mystic Rugged","Feet/Mystic Rugged",
  "Two-hand/Mighty Healing Power",
})
options("Mage",{"Arcane","Fire","Frost"},{
  "Back/Superior Defense","Main hand/Revelation","Off hand/Wisdom",
  "Two-hand/Spellblasting",
})
options("Warlock",{"Affliction","Destruction"},{
  "Back/Greater Resistance","Chest/Greater Stats","Wrists/Superior Intellect",
  "Legs/Mystic Thick","Feet/Greater Stamina","Feet/Minor Speed",
  "Main hand/Spell Power",
})
options("Warlock",{"Demonology"},{
  "Legs/Mystic Thick","Feet/Greater Stamina","Feet/Minor Speed",
})
options("Druid",{"Cat"},{
  "Wrists/Greater Agility","Chest/Forceful Rugged","Two-hand/Crusader",
  "Back/Lesser Agility",
})
options("Druid",{"Bear"},{
  "Back/Agility","Chest/Wild Leather",
  "Gloves/Wild Leather","Legs/Wild Leather","Feet/Wild Leather",
  "Feet/Speed",
})
options("Druid",{"Restoration"},{
  "Chest/Major Intellect","Wrists/Superior Intellect",
  "Gloves/Minor Haste","Feet/Spirit","Feet/Greater Stamina",
  "Two-hand/Mighty Healing Power",
})
options("Druid",{"Balance"},{
  "Back/Greater Resistance","Chest/Greater Stats",
  "Legs/Mystic Rugged","Feet/Speed",
})

-- Compare only pure, like-for-like bonuses. Mixed kits and procs keep their
-- separate logic. Build once after the full catalog is available.
local maxima
local function pureBonus(stats)
  if not stats then return end
  local key,value=next(stats)
  if key and not next(stats,key) and value>0 then return key,value end
end
local function magnitudePenalty(slot,stats)
  local key,value=pureBonus(stats)
  if not key then return end
  if not maxima then
    maxima={}
    for _,entry in ipairs(ns.rows) do
      local where=entry[3]
      local stat,amount=pureBonus(ns.enhancementStats(where,entry[5]))
      if stat then
        maxima[where]=maxima[where] or {}
        maxima[where][stat]=math.max(amount,maxima[where][stat] or 0)
      end
    end
  end
  local peak=maxima[slot] and maxima[slot][key]
  if not peak then return end
  local ratio=value/peak
  return ratio>=.75 and 0 or ratio>=.50 and 1 or ratio>=.25 and 2 or 3
end

function ns.alternativeRank(slot,name,class,spec)
  local custom=ns.customRank(slot,name,class,spec)
  if custom then return custom,"Custom" end
  if name=="Steel Weapon Chain" or name=="Mithril Spurs" then return "Utility" end
  if name=="Iron Counterweight" then
    return (class=="Warrior" or class=="Paladin" or class=="Shaman" or class=="Hunter") and "B" or "D"
  end
  local role=ns.profileRole and ns.profileRole(class,spec)
  if not role then return "-" end
  local reviewed=ns.reviewedOptions[class..":"..spec]
  if reviewed and reviewed[slot.."/"..name] then return "A","Method PvE option" end
  local stats=ns.enhancementStats(slot,name)
  if stats and (stats.Mining or stats.Herbalism or stats.Skinning or stats.Fishing) then return "Utility" end
  if slot=="Ranged" and class~="Hunter" then
    return (class=="Warrior" or class=="Rogue") and "Utility" or "D"
  end
  if name=="Winter's Might" and class=="Mage" and spec=="Frost" then return "B" end
  if special[name] then return special[name] end
  if situational[name] then return situational[name][role] or "D" end
  local best=4
  for stat in pairs(stats or {}) do
    local rank=priorities[role][stat]
    if stat=="Health" and role~="tank" then rank="C" end
    -- A healing-focused enchant may carry a smaller secondary damage bonus.
    if stat=="Spell Damage" and role=="caster" and stats.Healing and stats.Healing>stats[stat] then rank="B" end
    if class=="Paladin" and spec=="Protection" and (stat=="Spell Damage" or stat=="Holy Damage") then rank="B" end
    if stat=="Nature Damage" and class=="Shaman" and spec=="Elemental" then rank="A" end
    if stat=="Arcane Damage" and (spec=="Arcane" or spec=="Balance") then rank="A" end
    if stat=="Holy Damage" and spec=="Retribution" then rank="B" end
    if rank then best=math.min(best,gradeIndex[rank]) end
  end
  local penalty=magnitudePenalty(slot,stats)
  if penalty==nil then penalty=weakRanks[name:match("^%S+")] or weakRanks[name:match("%S+$")] or 0 end
  return grades[math.min(4,best+penalty)]
end
