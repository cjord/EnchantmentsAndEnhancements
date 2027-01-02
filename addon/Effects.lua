local _,ns=...
-- Positive keys are items. Negative keys are class spell IDs.
-- Purposes ~ seconds ~ family ~ stat:minimum:maximum:condition (/ separates bonuses).
-- XP food already has numeric bonus fields and is normalized below.
local definitions={
  [118]="Health~0~Potions~Health restored:88:113:Always",
  [858]="Health~0~Potions~Health restored:175:225:Always",
  [929]="Health~0~Potions~Health restored:350:450:Always",
  [1710]="Health~0~Potions~Health restored:569:731:Always",
  [3928]="Health~0~Potions~Health restored:875:1125:Always",
  [13446]="Health~0~Potions~Health restored:1313:2188:Always",
  [2455]="Mana~0~Potions~Mana restored:140:180:Always",
  [3385]="Mana~0~Potions~Mana restored:280:360:Always",
  [3827]="Mana~0~Potions~Mana restored:455:585:Always",
  [6149]="Mana~0~Potions~Mana restored:700:900:Always",
  [13443]="Mana~0~Potions~Mana restored:900:1500:Always",
  [13444]="Mana~0~Potions~Mana restored:1350:2250:Always",
  [20744]="Casters~1800~Weapon Buffs~Spell Power:8::Always",
  [20745]="Healers,Healing~1800~Weapon Buffs~MP5:5::Always/Healing Power:10::Always",
  [20746]="Casters~1800~Weapon Buffs~Spell Power:16::Always",
  [20747]="Healers,Healing~1800~Weapon Buffs~MP5:10::Always/Healing Power:20::Always",
  [20750]="Casters~1800~Weapon Buffs~Spell Power:24::Always",
  [7964]="Melee~1800~Weapon Buffs~sharp weapon damage:6::Always",
  [12404]="Melee~1800~Weapon Buffs~sharp weapon damage:8::Always",
  [12643]="Melee~1800~Weapon Buffs~blunt weapon damage:8::Always",
  [250332]="Healing~3600~Elixirs~Healing Power:30::Always",
  [8949]="Offense~3600~Elixirs~Agility:15::Always",
  [13453]="Defense,Offense~3600~Elixirs~Strength:18::Always/Stamina:18::Always",
  [250328]="Healing,Offense~3600~Elixirs~Intellect:25::Always/Agility:25::Always",
  [8951]="Defense~3600~Elixirs~Armor:250::Always",
  [250350]="Offense~3600~Elixirs~Strength:18::Always/Agility:18::Always",
  [6373]="Offense~3600~Elixirs~Fire Damage:10::Always",
  [250334]="Defense~3600~Elixirs~maximum health:200::Always",
  [17708]="Offense~3600~Elixirs~Frost Damage:15::Always",
  [6662]="Offense~120~Elixirs~Strength:8::Always",
  [9187]="Offense~3600~Elixirs~Agility:25::Always",
  [13445]="Defense~3600~Elixirs~Armor:450::Always",
  [250335]="Defense~3600~Elixirs~maximum health:400::Always",
  [9179]="Healing,Offense~3600~Elixirs~Intellect:25::Always",
  [250347]="Healing~3600~Elixirs~Spirit:18::Always",
  [9206]="Offense~3600~Elixirs~Strength:25::Always",
  [21546]="Offense~3600~Elixirs~Holy Damage:40::Always",
  [250354]="Healing,Offense~3600~Elixirs~Intellect:10::Always",
  [3390]="Offense~3600~Elixirs~Agility:8::Always",
  [3389]="Defense~3600~Elixirs~Armor:150::Always",
  [3825]="Defense~3600~Elixirs~maximum health:120::Always",
  [250353]="Healing,Offense~3600~Elixirs~Intellect:6::Always",
  [250345]="Healing~3600~Elixirs~Spirit:6::Always",
  [2457]="Offense~3600~Elixirs~Agility:4::Always",
  [5997]="Defense~3600~Elixirs~Armor:50::Always",
  [247755]="Offense~3600~Elixirs~physical damage:1::Always",
  [2458]="Defense~3600~Elixirs~maximum health:27::Always",
  [250344]="Healing~3600~Elixirs~Spirit:3::Always",
  [2454]="Offense~3600~Elixirs~Strength:4::Always",
  [250343]="Offense~3600~Elixirs~Nature Damage:40::Always",
  [3391]="Offense~3600~Elixirs~Strength:8::Always",
  [250338]="Healing,Offense~3600~Elixirs~Spirit:25::Always/Critical Strike:2::Always",
  [9264]="Offense~3600~Elixirs~Shadow Damage:40::Always",
  [250346]="Healing~3600~Elixirs~Spirit:10::Always",
  [250349]="Offense~3600~Elixirs~Strength:10::Always",
  [250336]="Defense,Healing~3600~Elixirs~MP5:10::Always/HP5:9::Always",
  [3383]="Healing,Offense~3600~Elixirs~Intellect:3::Always",
  [250351]="Offense~3600~Elixirs~Strength:25::Always/Critical Strike:2::Always",
  [250337]="Healing,Offense~3600~Elixirs~Intellect:25::Always/Critical Strike:2::Always",
  [250329]="Defense~3600~Elixirs~maximum health:400::Always/Armor:500::Always",
  [13447]="Healing,Offense~3600~Elixirs~Intellect:18::Always/Spirit:18::Always",
  [250348]="Healing,Offense~3600~Elixirs~Spirit:25::Always/Critical Strike:2::Always",
  [13513]="Defense~7200~Flasks~all magic resistances:25::Always",
  [274273]="Defense,Offense~7200~Flasks~Stamina:30::Always/Hit:2::Hyjal",
  [274274]="Defense,Offense~7200~Flasks~Stamina:30::Always/Critical Strike:2::Hyjal",
  [274275]="Defense,Offense~7200~Flasks~Stamina:30::Always/Expertise:2::Hyjal",
  [274276]="Defense,Offense~7200~Flasks~Stamina:30::Always/Haste:2::Hyjal",
  [13506]="Defense~60~Flasks~Petrification:::Review",
  [250333]="Healing~3600~Elixirs~Healing Power:40::Always",
  [250341]="Healing~3600~Elixirs~MP5:20::Always",
  [250331]="Healing~3600~Elixirs~Healing Power:20::Always",
  [250340]="Healing~3600~Elixirs~MP5:6::Always",
  [3388]="Defense~3600~Elixirs~HP5:6::Always",
  [250342]="Offense~3600~Elixirs~Spell Damage:15::Always",
  [247754]="Offense~3600~Elixirs~Spell Damage:5::Always",
  [250330]="Healing~3600~Elixirs~Healing Power:10::Always",
  [250339]="Healing~3600~Elixirs~MP5:3::Always",
  [3382]="Defense~3600~Elixirs~HP5:2::Always",
  [3826]="Defense~3600~Elixirs~HP5:12::Always",
  [13452]="Offense~3600~Elixirs~Critical Strike:2::Physical/Agility:25::Always",
  [9155]="Offense~3600~Elixirs~Spell Damage:20::Always",
  [13454]="Offense~3600~Elixirs~Spell Damage:35::Always",
  [13511]="Healing,Offense~7200~Flasks~maximum Mana:2000::Always",
  [12217]="Food buffs~600~Food~On hit:::Review",
  [12820]="Offense~1800~Extras~Attack Power:35::Melee",
  [21151]="Defense~900~Alcohol~Stamina:15::Always",
  [18284]="Healing~900~Alcohol~Spirit:25::Always/Intellect:-5::Always",
  [13512]="Offense~7200~Flasks~Spell Damage:150::Always",
  [13510]="Defense~7200~Flasks~maximum health:1200::Always",
  [250937]="Offense~30~Potions~Spell Damage:47::Always",
  [250943]="Offense~30~Potions~Attack Power:80::Always",
  [13455]="Defense~120~Potions~Armor:2000::Always",
  [250951]="Offense~12~Potions~Nature damage per second:31:35:Always",
  [247240]="Risky heals~0~Potions~Health restored:750:850:Always/Backlash:75::Always",
  [250953]="Offense~8~Potions~Fire burst:280::Always/Fire every 2 seconds:35::Always",
  [12190]="Health + Mana~12~Potions~Health restored:1500::Always/Mana restored:1200::Always",
  [6049]="Defense~120~Potions~Fire absorb:975:1625:Always",
  [5634]="Defense~30~Potions~Free action:::Review",
  [250940]="Offense~30~Potions~Attack Power:28::Always",
  [6050]="Defense~120~Potions~Frost absorb:1350:2250:Always",
  [5633]="Offense~0~Potions~Rage restored:30:60:Always",
  [13461]="Defense~120~Potions~Arcane absorb:1950:3250:Always",
  [247241]="Risky heals~0~Potions~Health restored:1219:1381:Always/Backlash:75::Always",
  [13457]="Defense~120~Potions~Fire absorb:1950:3250:Always",
  [250941]="Offense~30~Potions~Attack Power:40::Always",
  [13456]="Defense~120~Potions~Frost absorb:1950:3250:Always",
  [13460]="Defense~120~Potions~Holy absorb:1950:3250:Always",
  [250947]="Healing Power,Healing~30~Potions~Healing Power:44::Always",
  [13458]="Defense~120~Potions~Nature absorb:1950:3250:Always",
  [13459]="Defense~120~Potions~Shadow absorb:1950:3250:Always",
  [250935]="Offense~30~Potions~Spell Damage:23::Always",
  [6051]="Defense~120~Potions~Holy absorb:300:500:Always",
  [9172]="Utility~18~Potions~Invisibility:::Review",
  [247239]="Risky heals~0~Potions~Health restored:375:425:Always/Backlash:75::Always",
  [250939]="Offense~30~Potions~Attack Power:18::Always",
  [3823]="Utility~15~Potions~Invisibility:::Review",
  [250945]="Healing Power,Healing~30~Potions~Healing Power:20::Always",
  [250933]="Offense~30~Potions~Spell Damage:11::Always",
  [4623]="Defense~90~Potions~Armor:1000::Always",
  [3387]="Defense~6~Potions~Physical immunity:::Review",
  [9036]="Defense~180~Potions~all magic resistances:50::Always",
  [241650]="Risky heals~0~Potions~Health restored:3281:3719:Always/Backlash:75::Always",
  [250949]="Healing Power,Healing~30~Potions~Healing Power:88::Always",
  [250946]="Healing Power,Healing~30~Potions~Healing Power:31::Always",
  [4596]="Risky heals~0~Potions~Health restored:188:213:Always/Backlash:75::Always",
  [250938]="Offense~30~Potions~Attack Power:12::Always",
  [3384]="Defense~180~Potions~all magic resistances:25::Always",
  [250944]="Healing Power,Healing~30~Potions~Healing Power:13::Always",
  [18253]="Health + Mana~0~Potions~Health restored:1440:1760:Always/Mana restored:1440:1760:Always",
  [2456]="Health + Mana~0~Potions~Health restored:113:188:Always/Mana restored:90:150:Always",
  [250932]="Offense~30~Potions~Spell Damage:7::Always",
  [6052]="Defense~120~Potions~Nature absorb:1350:2250:Always",
  [13462]="Utility~0~Potions~Cleanse:::Review",
  [5631]="Offense~0~Potions~Rage restored:20:40:Always",
  [9030]="Utility~30~Potions~Cleanse:::Review",
  [6048]="Defense~120~Potions~Shadow absorb:675:1125:Always",
  [250934]="Offense~30~Potions~Spell Damage:16::Always",
  [247242]="Risky heals~0~Potions~Health restored:1875:2125:Always/Backlash:75::Always",
  [250942]="Offense~30~Potions~Attack Power:56::Always",
  [250948]="Healing Power,Healing~30~Potions~Healing Power:62::Always",
  [250936]="Offense~30~Potions~Spell Damage:33::Always",
  [2459]="Utility~15~Potions~Run speed:50::Always",
  [6372]="Utility~20~Potions~Swim speed:100::Always",
  [9144]="Health + Mana~0~Potions~Health restored:1:1875:Always/Mana restored:1:1875:Always",
  [250955]="Offense~300~Potions~Attack Power:180::beasts",
  [9224]="Offense~300~Potions~Attack Power:180::demons",
  [250954]="Offense~300~Potions~Spell Damage:105::elementals",
  [3386]="Utility~0~Potions~Cleanse:::Review",
  [250327]="Utility~90~Potions~Stealth detection:::Review",
  [250950]="Offense~20~Potions~Bleed trigger:::Review",
  [13442]="Offense~20~Potions~Strength:60::Always/Rage restored:45:75:Always",
  [3012]="Offense~1800~Scrolls~Agility:5::Always",
  [1477]="Offense~1800~Scrolls~Agility:9::Always",
  [4425]="Offense~1800~Scrolls~Agility:13::Always",
  [10309]="Offense~1800~Scrolls~Agility:17::Always",
  [954]="Offense~1800~Scrolls~Strength:5::Always",
  [2289]="Offense~1800~Scrolls~Strength:9::Always",
  [4426]="Offense~1800~Scrolls~Strength:13::Always",
  [10310]="Offense~1800~Scrolls~Strength:17::Always",
  [1180]="Defense~1800~Scrolls~Stamina:4::Always",
  [1711]="Defense~1800~Scrolls~Stamina:8::Always",
  [4422]="Defense~1800~Scrolls~Stamina:12::Always",
  [10307]="Defense~1800~Scrolls~Stamina:16::Always",
  [955]="Healing,Offense~1800~Scrolls~Intellect:4::Always",
  [2290]="Healing,Offense~1800~Scrolls~Intellect:8::Always",
  [4419]="Healing,Offense~1800~Scrolls~Intellect:12::Always",
  [10308]="Healing,Offense~1800~Scrolls~Intellect:16::Always",
  [1181]="Healing~1800~Scrolls~Spirit:3::Always",
  [1712]="Healing~1800~Scrolls~Spirit:7::Always",
  [4424]="Healing~1800~Scrolls~Spirit:11::Always",
  [10306]="Healing~1800~Scrolls~Spirit:15::Always",
  [3013]="Defense~1800~Scrolls~Armor:60::Always",
  [1478]="Defense~1800~Scrolls~Armor:120::Always",
  [4421]="Defense~1800~Scrolls~Armor:180::Always",
  [10305]="Defense~1800~Scrolls~Armor:240::Always",
  [8410]="Offense~3600~Blasted Lands~Strength:25::Always",
  [8411]="Defense~3600~Blasted Lands~Stamina:25::Always",
  [8412]="Offense~3600~Blasted Lands~Agility:25::Always",
  [8423]="Healing,Offense~3600~Blasted Lands~Intellect:25::Always",
  [8424]="Healing~3600~Blasted Lands~Spirit:25::Always",
  [12451]="Offense~1800~Juju~Strength:30::Always",
  [12460]="Offense~600~Juju~Attack Power:40::Melee",
  [12458]="Healing,Offense~1800~Juju~Intellect:30::Always",
  [12459]="Defense~10~Juju~Dodge:5::Always",
  [12450]="Offense~20~Juju~Attack speed:3::Always",
  [12457]="Defense~600~Juju~Frost resistance:15::Always",
  [12455]="Defense~600~Juju~Fire resistance:15::Always",
  [3775]="Other,Utility~1800~Weapon Buffs~On hit:30::Review",
  [8928]="Melee~1800~Weapon Buffs~On hit:20::Review",
  [8985]="Melee~1800~Weapon Buffs~On hit:30::Review",
  [13701]="Casters~0~Weapon Buffs~Fire Damage:21::Always/Critical Strike:2::Always",
  [13603]="Casters~0~Weapon Buffs~Shadow Damage:21::Always/Haste:2::Always",
  [2862]="Melee~1800~Weapon Buffs~sharp weapon damage:2::Always",
  [3239]="Melee~1800~Weapon Buffs~blunt weapon damage:2::Always",
  [2863]="Melee~1800~Weapon Buffs~sharp weapon damage:3::Always",
  [3240]="Melee~1800~Weapon Buffs~blunt weapon damage:3::Always",
  [2871]="Melee~1800~Weapon Buffs~sharp weapon damage:4::Always",
  [3241]="Melee~1800~Weapon Buffs~blunt weapon damage:4::Always",
  [7965]="Melee~1800~Weapon Buffs~blunt weapon damage:6::Always",
  [18262]="Melee~1800~Weapon Buffs~Critical Strike:2::Melee",
  [3829]="Melee~1800~Weapon Buffs~On hit:10::Review",
  [3824]="Melee~1800~Weapon Buffs~On hit:15::Review",
  [6947]="Melee~1800~Weapon Buffs~On hit:20::Review",
  [6949]="Melee~1800~Weapon Buffs~On hit:20::Review",
  [6950]="Melee~1800~Weapon Buffs~On hit:20::Review",
  [8926]="Melee~1800~Weapon Buffs~On hit:20::Review",
  [8927]="Melee~1800~Weapon Buffs~On hit:20::Review",
  [2892]="Melee~1800~Weapon Buffs~On hit:30::Review",
  [2893]="Melee~1800~Weapon Buffs~On hit:30::Review",
  [8984]="Melee~1800~Weapon Buffs~On hit:30::Review",
  [3776]="Other,Utility~1800~Weapon Buffs~On hit:30::Review",
  [5237]="Other,Utility~1800~Weapon Buffs~On hit:20::Review",
  [6951]="Other,Utility~1800~Weapon Buffs~On hit:20::Review",
  [9186]="Other,Utility~1800~Weapon Buffs~On hit:20::Review",
  [10918]="Other,Utility~1800~Weapon Buffs~On hit:30::Review",
  [10920]="Other,Utility~1800~Weapon Buffs~On hit:30::Review",
  [10921]="Other,Utility~1800~Weapon Buffs~On hit:30::Review",
  [10922]="Other,Utility~1800~Weapon Buffs~On hit:30::Review",
  [1254]="Casters~0~Weapon Buffs~Fire Damage:10::Always/Critical Strike:1::Always",
  [13699]="Casters~0~Weapon Buffs~Fire Damage:14::Always/Critical Strike:1::Always",
  [13700]="Casters~0~Weapon Buffs~Fire Damage:17::Always/Critical Strike:2::Always",
  [5522]="Casters~0~Weapon Buffs~Shadow Damage:14::Always/Haste:1::Always",
  [13602]="Casters~0~Weapon Buffs~Shadow Damage:17::Always/Haste:2::Always",
  [-8232]="Melee~3600~Weapon Buffs~On hit:20::Review",
  [-8235]="Melee~3600~Weapon Buffs~On hit:20::Review",
  [-10486]="Melee~3600~Weapon Buffs~On hit:20::Review",
  [-16362]="Melee~3600~Weapon Buffs~On hit:20::Review",
  [-8017]="Melee~3600~Weapon Buffs~Attack Power:50::Always",
  [-8018]="Melee~3600~Weapon Buffs~Attack Power:79::Always",
  [-8019]="Melee~3600~Weapon Buffs~Attack Power:118::Always",
  [-10399]="Melee~3600~Weapon Buffs~Attack Power:194::Always",
  [-16314]="Melee~3600~Weapon Buffs~Attack Power:355::Always",
  [-16315]="Melee~3600~Weapon Buffs~Attack Power:522::Always",
  [-16316]="Melee~3600~Weapon Buffs~Attack Power:686::Always",
  [-8033]="Melee~3600~Weapon Buffs~On hit:::Review",
  [-8038]="Melee~3600~Weapon Buffs~On hit:::Review",
  [-10456]="Melee~3600~Weapon Buffs~On hit:::Review",
  [-16355]="Melee~3600~Weapon Buffs~On hit:::Review",
  [-16356]="Melee~3600~Weapon Buffs~On hit:::Review",
  [-8024]="Melee~3600~Weapon Buffs~On hit:::Review",
  [-8027]="Melee~3600~Weapon Buffs~On hit:::Review",
  [-8030]="Melee~3600~Weapon Buffs~On hit:::Review",
  [-16339]="Melee~3600~Weapon Buffs~On hit:::Review",
  [-16341]="Melee~3600~Weapon Buffs~On hit:::Review",
  [-16342]="Melee~3600~Weapon Buffs~On hit:::Review",
}

ns.effectTags={"Food buffs","Food health","Food mana","Offense","Defense","Healing","Utility","Health","Mana","Health + Mana","Risky heals","Healing Power","Melee","Casters","Healers","Other","XP Food"}
ns.effectTypes={"Food","Potions","Elixirs","Flasks","Scrolls","Mage Scrolls","Juju","Alcohol","Blasted Lands","Weapon Buffs","XP Food","Extras"}
ns.effectModes={"Always","Physical","Melee","Hyjal","beasts","demons","elementals","Review"}
ns.effectKeys={}
local percent={Hit=true,Haste=true,Expertise=true,Dodge=true,Block=true,["Critical Strike"]=true,["Ranged Hit"]=true,
  ["Run speed"]=true,["Swim speed"]=true,["Attack speed"]=true,Backlash=true,["On hit"]=true,["Speed in Hyjal"]=true,["Speed in Westfall"]=true}
local function allowed(list)
  local s={}
  for _,v in ipairs(list) do s[v]=true end
  return s
end
local tags,types,modes=allowed(ns.effectTags),allowed(ns.effectTypes),allowed(ns.effectModes)
local keys={["Ranged Hit"]=true,["Proc chance"]=true,["Periodic damage"]=true,["Periodic healing"]=true}
percent["Proc chance"]=true
for _,name in pairs(ns.weightLabels) do keys[name]=true end
for _,s in pairs(definitions) do
  for stat in s:gmatch("[~/]([^~/:]+):") do keys[stat]=true end
end
for _,e in ipairs(ns.consumables) do if e.xp then keys[e.stat]=true end end
for k in pairs(keys) do ns.effectKeys[#ns.effectKeys+1]=k end
table.sort(ns.effectKeys)
ns.effectPercent=percent

local function number(v)
  if not v:match("^%-?%d+%.?%d*$") then return end
  local x=tonumber(v)
  if x and math.abs(x)<=1000000 then return x end
end
function ns.decodeEffects(s)
  if #s>1800 or s:find("[%c|]") then return end
  local purposes,seconds,family,list,note=s:match("^([^~]+)~(%d+)~([^~]+)~([^~]+)~?([^~]*)$")
  if not purposes or not types[family] or tonumber(seconds)>86400 or #note>400 then return end
  local m={definition=s,tags={},family=family,duration=tonumber(seconds),effects={},note=note}
  for tag in (purposes..","):gmatch("([^,]*),") do
    if not tags[tag] or m.tags[tag] then return end
    m.tags[tag]=true
    m.primary=m.primary or tag
  end
  if (family=="XP Food")~=(m.tags["XP Food"]==true) or (family=="XP Food" and m.duration==0) then return end
  local used={}
  for token in (list.."/"):gmatch("([^/]*)/") do
    local stat,a,b,mode=token:match("^([^:]+):([^:]*):([^:]*):([^:]+)$")
    if not keys[stat] or not modes[mode] or used[stat] or #m.effects>=12 then return end
    local low,high=number(a),number(b)
    if not low and (a~="" or mode~="Review") or b~="" and (not high or not low or high<low) then return end
    if mode=="Review" then m.review=true end
    used[stat]=true
    m.effects[#m.effects+1]={stat=stat,low=low,high=high,mode=mode}
  end
  return m
end

local function describe(m)
  local parts={}
  for _,x in ipairs(m.effects) do
    local amount=x.low and ((x.low>=0 and "+" or "")..x.low..(x.high and "-"..x.high or "")..(percent[x.stat] and "%" or "").." ") or ""
    parts[#parts+1]=amount..x.stat..(x.mode=="Always" and "" or " ("..x.mode..")")
  end
  local t=m.duration
  return table.concat(parts,", ")..(t>0 and (" for "..(t%3600==0 and t/3600 .." hr" or t%60==0 and t/60 .." min" or t.." sec")) or "")
end
function ns.setEffects(e,m,edited)
  e.model=m
  e.duration=m.duration>0 and m.duration or nil
  if edited then
    e.effectEdited=true
    e.effect=m.note~="" and m.note or m.review and e.effect or describe(m)
    e.category=m.family=="Potions" and "Potions" or m.family=="XP Food" and "XP Food" or m.family=="Weapon Buffs" and "Weapon Buffs" or "Other Buffs"
    if e.xp then e.stat,e.value=m.effects[1].stat,m.effects[1].low end
  end
end
local lookup={}
function ns.initializeEffects(e)
  local id=e.item or e.spell and -e.spell
  local code=definitions[id]
  if e.xp then
    local extra=({Armor="Defense",Stamina="Defense",Intellect="Healing,Offense",Spirit="Healing",["Healing Power"]="Healing",
      ["Fishing Skill"]="Utility",Herbalism="Utility",["Speed in Hyjal"]="Utility",["Speed in Westfall"]="Utility"})[e.stat] or "Offense"
    code="XP Food,"..extra.."~"..e.duration.."~XP Food~"..e.stat..":"..e.value.."::Always"
  end
  if e.restores then
    local tag=e.restores=="Health restored" and "Food health" or "Food mana"
    code=tag..(e.foodBonusStat and ",Food buffs" or "").."~"..e.duration.."~Food~"..e.restores..":"..e.restoreAmount.."::Always"
    if e.foodBonusStat then code=code.."/"..e.foodBonusStat..":10::Always" end
  end
  if e.custom and not e.xp then
    local stat,amount=next(e.stats or {})
    local raw=stat and stat..":"..amount.."::Always" or "On hit:::Review"
    code="Utility~0~"..(e.category=="Potions" and "Potions" or "Extras").."~"..raw
  end
  if code then
    local m=assert(ns.decodeEffects(code),code)
    ns.setEffects(e,m)
    if id then lookup[id]=e end
  end
end
for _,e in ipairs(ns.consumables) do ns.initializeEffects(e) end

function ns.effectStats(e,w)
  local m=e.model or (lookup[e.item] and lookup[e.item].model)
  if not m then return e.stats or (e.stat and {[e.stat]=e.value}) end
  local result={}
  for _,x in ipairs(m.effects) do
    local mode=x.mode
    if mode=="Always" or mode=="Hyjal" and ns.inHyjal()
      or (mode=="Physical" or mode=="Melee") and (w.role=="tank" or w.role=="melee" or mode=="Physical" and w.role=="hunter") then
      result[x.stat]=x.high and (x.low+x.high)/2 or x.low
    end
  end
  return result
end
function ns.hiddenBuff(e)
  return e.needsWeapon and (e.classRequirement=="Shaman" or e.classRequirement=="Warlock")
end

function ns.matchesPurpose(e,category)
  if ns.hiddenBuff(e) then return false end
  if category=="All" then return true end
  local family=e.model and e.model.family or e.category
  local weapon=e.needsWeapon or family=="Weapon Buffs"
  local poison=weapon and e.classRequirement=="Rogue"
  if category=="Poisons" then return poison end
  if poison then return false end
  if category=="Food" then return e.xp or family=="Food" end
  if category=="Food buffs" or category=="Food mana" or category=="Food health" then
    return family=="Food" and not e.xp and e.model.tags[category]
  end
  if category=="All Potions" then return family=="Potions" or family=="Elixirs" end
  if category=="Offense" or category=="Defense" or category=="Healing Power" then
    if weapon or (family~="Potions" and family~="Elixirs") then return false end
    if category=="Healing Power" then
      for _,x in ipairs(e.model.effects) do if x.stat=="Healing Power" then return true end end
      return false
    end
  end
  if e.model then return e.model.tags[category] or family==category end
  return e.category==category or ns.consumableGroup(e)==category
end
