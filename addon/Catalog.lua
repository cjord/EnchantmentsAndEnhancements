local addon,ns=...
local validTiers={BiS=true,A=true,B=true,C=true,D=true,Utility=true}
local version="EE1"
-- Build on demand only. The offline exporter traverses the same references.
function ns.catalogIndex()
  local index,groups,profiles={},{},{}
  for _,g in ipairs(ns.classGuides) do profiles[g.class.." / "..g.spec]=true end
  for _,row in ipairs(ns.rows) do
    local id=row[3].."|"..row[5]
    if not index[id] then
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
    index[id]={data=e,recipe=e.recipe,shared=id}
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

function ns.catalogPatch(blob,apply)
  if type(blob)~="string" or #blob>60000 or (blob~=version and blob:sub(1,4)~="EE1;") then return nil,"Expected EE1 editor data." end
  local index,profiles=ns.catalogIndex()
  local changes,seen,tiers={},{},{}
  for line in blob:sub(4):gmatch(";([^;]*)") do
    local id,field,v=line:match("^([^,]+),([^,]+),(.+)$")
    if not id then return nil,"Malformed edit." end
    id,field,v=decode(id),decode(field),decode(v)
    local obj=index[id]
    if not obj then return nil,"Unknown record: "..id:sub(1,80) end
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
  if apply then
    for _,c in ipairs(changes) do c[1][c[2]]=c[3] end
    ns.customTiers=tiers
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
  if EECatalogEdits then
    local count,err=ns.catalogPatch(EECatalogEdits,true)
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
    label(-47,"GameFontHighlightSmall"):SetText("Copy to Editor.html or paste new edits here. Saving replaces all account edits.")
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
      EECatalogEdits=blob
      msg:SetText(count.." edits saved. Type /reload to apply.")
      box:ClearFocus()
    end)
    button(0,"Stage reset",function() box:SetText(version) msg:SetText("Save edits to remove custom data, then /reload.") end)
    button(151,"Close",function() panel:Hide() end)
  end
  panel:Show()
  panel.msg:SetText("Changes apply after /reload. Stage reset restores the bundled catalog.")
  panel.box:SetText(type(EECatalogEdits)=="string" and EECatalogEdits or version)
  panel.box:SetFocus()
  panel.box:HighlightText()
end
