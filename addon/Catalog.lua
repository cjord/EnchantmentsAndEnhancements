local addon,ns=...
local validTiers={BiS=true,A=true,B=true,C=true,D=true,Utility=true}
local version="EE1"
-- Build on demand only. The offline exporter traverses the same references.
function ns.catalogIndex()
  local index,groups,profiles={},{},{}
  for _,g in ipairs(ns.classGuides) do profiles[g.class.." / "..g.spec]=true end
  for _,row in ipairs(ns.rows) do
    local id=row[3].."|"..row[5]
    if not index[id] and row[8]~="Local editor" then
      local recipe=ns.catalogRecipe(row)
      if recipe then
        local obj={data=recipe,recipe=recipe,row=row}
        index[id]=obj
        if not groups[recipe] or id<groups[recipe] then groups[recipe]=id end
      end
    end
  end
  for _,obj in pairs(index) do obj.shared=groups[obj.recipe] end
  for _,e in ipairs(ns.consumables) do
    local id=e.item and ("item:"..e.item) or ("spell:"..e.spell)
    if not e.custom then index[id]={data=e,recipe=e.recipe,shared=id} end
  end
  return index,profiles
end

-- Each writable value has a specific table, key and permitted domain.
local function target(obj,field)
  local data=obj.data
  if field=="source" then return data,field,"text" end
  if field=="level" then return data,obj.row and "useLevel" or "level",60 end
  if field=="targetLevel" and obj.row then return data,field,500 end
  if field=="skill" and (data.skill or (obj.row and not data.quest) or data.profession) then return data,field,300 end
  if field=="value" and data.xp then return data,field,9999 end
  if field=="yield" and not obj.row and data.yield then return data,field,100 end
  if field=="charges" and not obj.row and data.charges then return data,field,1000 end
  local stat=field:match("^stat:(.+)$")
  if obj.row and stat and data.stats and not data.bonus and data.stats[stat] then return data.stats,stat,9999 end
  local n,key=field:match("^mat:(%d+):([12])$")
  if n and obj.recipe and tonumber(n)>=2 then
    local m=obj.recipe[tonumber(n)]
    if m and not m[3] then return m,tonumber(key),key=="1" and 9999999 or 9999 end
  end
end
ns.catalogTarget=target

local function decode(value)
  return (value:gsub("%%(%x%x)",function(code) return string.char(tonumber(code,16)) end))
end

local function integer(s,limit)
  if s and s:match("^%d+$") and tonumber(s)>0 and tonumber(s)<=limit then return tonumber(s) end
end

local function customEntry(id,value,index,profiles,seen)
  if value:find("[%c|]") then return end
  local fields={}
  for part in (value.."~"):gmatch("([^~]*)~") do fields[#fields+1]=part end
  if #fields~=11 then return end
  local kind,name,lvl,effect,source,spell,ingredients,stat,amount,profile,tier=unpack(fields)
  local number=integer(id:match("^new:(%d+)$"),9999999)
  local level=integer(lvl,60)
  if not number or id~="new:"..number or not level or #name>90 or not name:find("%S") or #source>300 or #effect>240 then return end
  local buff=kind=="Other Buffs" or kind=="XP Food" or kind=="Potions"
  local slotOK=false
  for _,obj in pairs(index) do
    if obj.row and obj.row[3]==kind then slotOK=true end
    if buff and (obj.data.item==number or obj.data.output==number) then return end
    if not buff and obj.row and obj.recipe[1]==number then return end
    local other=obj.row and obj.row[5] or obj.data.name
    if other:lower()==name:lower() and ((buff and not obj.row) or (obj.row and obj.row[3]==kind)) then return end
  end
  local token=(buff and "item" or kind)..":"..name:lower()
  if seen[token] or seen[id] or not (buff or slotOK) then return end
  seen[token],seen[id]=true,true
  local stats
  if stat~="" then
    local known=false
    for _,label in pairs(ns.weightLabels) do if label==stat then known=true end end
    if not known or not integer(amount,9999) then return end
    stats={[stat]=tonumber(amount)}
  elseif amount~="" or not effect:find("%S") or kind=="XP Food" then return end
  local recipeID=number
  if buff then
    if profile~="" or tier~="" then return end
    recipeID=integer(spell,9999999)
    if spell~="" and not recipeID or ingredients~="" and not recipeID then return end
  elseif spell~="" or (tier~="" and (not validTiers[tier] or not profiles[profile])) then return end
  local recipe={recipeID}
  if ingredients~="" then
    local ids={}
    for pair in (ingredients.."+"):gmatch("([^+]*)%+") do
      local item,qty=pair:match("^(%d+)x(%d+)$")
      item,qty=integer(item,9999999),integer(qty,9999)
      if not item or not qty or ids[item] or #recipe>=7 then return end
      recipe[#recipe+1]={item,qty}
      ids[item]=true
    end
  end
  source=source~="" and source or "Custom source unconfirmed"
  if effect=="" and stats then effect="+"..amount.." "..stat end
  if not buff then
    recipe.stats,recipe.bonus,recipe.useLevel,recipe.source=stats,effect,level,source
    return {slot=kind,name=name,recipe=recipe,tier=tier,profile=profile}
  end
  local food=kind=="XP Food"
  return {custom=true,name=name,item=number,level=level,effect=effect,category=kind,source=source,
    stats=stats,stat=food and stat or nil,value=food and tonumber(amount) or nil,xp=food and 5 or nil,
    duration=food and 900 or nil,charges=1,recipe=recipeID and #recipe>1 and recipe or nil,
    yield=1,group="Extras"}
end

function ns.catalogPatch(blob,apply)
  if type(blob)~="string" or #blob>60000 or (blob~=version and blob:sub(1,4)~="EE1;") then return nil,"Expected EE1 editor data." end
  local index,profiles=ns.catalogIndex()
  local changes,seen,tiers,weights,extras,models={},{},{},{},{},{}
  for line in blob:sub(4):gmatch(";([^;]*)") do
    local id,field,v=line:match("^([^,]+),([^,]+),(.+)$")
    if not id then return nil,"Malformed edit." end
    id,field,v=decode(id),decode(field),decode(v)
    if field=="model" then
      local m=ns.decodeEffects(v)
      if not m or models[id] then return nil,"Invalid effect model." end
      models[id]=m
    elseif id=="weights" then
      local who,key=field:match("^(.+):(%w+)$")
      local num=tonumber(v)
      if not who or not profiles[who] or not ns.weightLabels[key] or not num or num~=num or num<0 or num>1000 then
        return nil,"Invalid stat weight."
      end
      weights[who]=weights[who] or {}
      if weights[who][key] then return nil,"Duplicate stat weight." end
      weights[who][key]=num
    elseif field=="entry" then
      local extra=customEntry(id,v,index,profiles,seen)
      if not extra then return nil,"Invalid or duplicate custom entry: "..id:sub(1,24) end
      extras[#extras+1]=extra
      if not extra.slot then index[id]={data=extra} end
    else
      local obj=index[id]
      if not obj or obj.data.custom then return nil,"Unknown record: "..id:sub(1,80) end
      local profile=field:match("^tier:(.+)$")
      if profile then
        if not obj.row or not profiles[profile] or not validTiers[v] then return nil,"Invalid profile or tier." end
        tiers[id]=tiers[id] or {}
        if tiers[id][profile] then return nil,"Duplicate tier." end
        tiers[id][profile]=v
      else
        local t,k,limit=target(obj,field)
        if not t or id~=obj.shared then return nil,"Invalid field for "..id end
        if limit=="text" then
          if #v>400 or v:find("[%c|]") or not v:find("%S") then return nil,"Invalid source." end
        else
          if not v:match("^%d+$") or tonumber(v)<1 or tonumber(v)>limit then return nil,"Out of range: "..field end
          v=tonumber(v)
        end
        seen[t]=seen[t] or {}
        if seen[t][k] then return nil,"Duplicate edit." end
        seen[t][k]=true
        changes[#changes+1]={t,k,v}
      end
    end
  end
  for id,m in pairs(models) do
    local obj=index[id]
    if not obj or obj.row then return nil,"Unknown consumable." end
    local e=obj.data
    if (m.family=="XP Food")~=(not not e.xp) then return nil,"XP food requires an XP food record." end
    if e.xp then
      local x=m.effects[1]
      if x.mode~="Always" or not x.low or x.low<=0 or x.high or seen[e] and seen[e].value then return nil,"Check primary food bonus." end
    end
  end
  if apply then
    for _,c in ipairs(changes) do c[1][c[2]]=c[3] end
    for _,e in ipairs(extras) do
      if e.slot then
        ns.addLocalEnchant(e.slot,e.name,e.recipe)
        if e.tier~="" then tiers[e.slot.."|"..e.name]={[e.profile]=e.tier} end
      else
        ns.consumables[#ns.consumables+1]=e
      end
    end
    for _,e in ipairs(ns.consumables) do
      if (e.xp or e.custom) and not e.effectEdited then ns.initializeEffects(e) end
    end
    for id,m in pairs(models) do ns.setEffects(index[id].data,m,true) end
    ns.customTiers,ns.weightOverrides=tiers,weights
  end
  local _,count=blob:gsub(";","")
  return count
end

if not CreateFrame then return end
local events=CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent",function(self,_,name)
  if name~=addon then return end
  self:UnregisterEvent("ADDON_LOADED")
  ns.freshInstall=not EESeenVersion and not EEPreferences and not EECatalogEdits
  local saved=EECharacterEdits or EECatalogEdits
  if saved then
    local count,err=ns.catalogPatch(saved,true)
    if not count then print("EE - Custom data skipped. "..err.." Use /ee data.") end
  end
end)

local panel
function ns.showCatalogImport()
  if not panel then
    panel=CreateFrame("Frame","EECatalogPanel",UIParent,"BackdropTemplate")
    panel:SetSize(510,188)
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")
    panel:EnableMouse(true)
    panel:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",edgeSize=24})
    table.insert(UISpecialFrames,"EECatalogPanel")
    local function label(y,font)
      local f=panel:CreateFontString(nil,"OVERLAY",font)
      f:SetPoint("TOP",0,y)
      f:SetWidth(466)
      return f
    end
    label(-20,"GameFontNormalLarge"):SetText("Catalog edits")
    label(-47,"GameFontHighlightSmall"):SetText("Copy to Editor.html or paste new edits here. Save for this character only.")
    local box=CreateFrame("EditBox",nil,panel,"InputBoxTemplate")
    panel.box=box
    box:SetSize(448,25)
    box:SetPoint("TOP",0,-68)
    box:SetAutoFocus(false)
    box:SetMaxLetters(60001)
    box:SetScript("OnEscapePressed",function() panel:Hide() end)
    local msg=label(-100,"GameFontNormalSmall")
    panel.msg=msg
    local function button(x,title,fn)
      local b=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
      b:SetPoint("BOTTOM",x,23)
      b:SetSize(138,25)
      b:SetText(title)
      b:SetScript("OnClick",fn)
    end
    button(-151,"Save edits",function()
      local blob=box:GetText()
      local count,err=ns.catalogPatch(blob,false)
      if not count then msg:SetText(err) return end
      EECharacterEdits=blob
      msg:SetText(count.." edits saved. Type /reload to apply.")
      box:ClearFocus()
    end)
    button(0,"Stage reset",function() box:SetText(version) msg:SetText("Save edits to remove custom data, then /reload.") end)
    button(151,"Close",function() panel:Hide() end)
  end
  panel:Show()
  panel.msg:SetText("Changes apply after /reload. Stage reset restores the bundled catalog.")
  panel.box:SetText(EECharacterEdits or type(EECatalogEdits)=="string" and EECatalogEdits or version)
  panel.box:SetFocus()
  panel.box:HighlightText()
end
