local _, ns = ...
ns.order = {BiS=1,A=2,B=3,C=4,D=5,Utility=6}
local colors = {BiS="ffab42",A="d39aff",B="70baff",C="85df88",D="cccccc",Utility="53d6cb"}
local specs = {"Cat","Bear","Restoration","Balance"}
local names = {Cat="Feral (Cat)",Bear="Feral (Bear)",Restoration="Restoration",Balance="Balance"}
local slots = {"Head","Neck","Shoulders","Back","Chest","Wrists","Gloves","Legs","Feet","Main hand","Off hand","Two-hand"}
local window
local function build()
  if type(EEPreferences) ~= "table" then EEPreferences = {} end
  local db = EEPreferences
  if not names[db.spec] then db.spec="Cat" end
  local w=CreateFrame("Frame","EEBrowser",UIParent,"BackdropTemplate")
  w:SetSize(790,550)
  w:SetPoint("CENTER")
  w:SetFrameStrata("DIALOG")
  w:SetMovable(true)
  w:SetClampedToScreen(true)
  w:EnableMouse(true)
  w:RegisterForDrag("LeftButton")
  w:SetScript("OnDragStart",w.StartMoving)
  w:SetScript("OnDragStop",w.StopMovingOrSizing)
  table.insert(UISpecialFrames,"EEBrowser")
  local buttons,labels={},{}
  local function place(f,parent,x,y,width,height)
    f:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y)
    f:SetSize(width,height)
    return f
  end
  local function label(parent,x,y,width,height,value,style)
    local f=place(parent:CreateFontString(nil,"OVERLAY","GameFontNormal"),parent,x,y,width,height)
    f:SetJustifyH("LEFT")
    f:SetText(value)
    labels[f]=style or "body"
    return f
  end
  local function button(parent,x,y,width,value,action)
    local b=place(CreateFrame("Button",nil,parent,"BackdropTemplate"),parent,x,y,width,26)
    b.caption=label(b,5,0,width-10,26,value,"button")
    b.caption:SetJustifyH("CENTER")
    b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    b:SetScript("OnClick",action)
    buttons[#buttons+1]=b
    return b
  end
  local crest=place(w:CreateTexture(nil,"ARTWORK"),w,21,17,44,44)
  crest:SetTexture("Interface\\Icons\\Ability_Druid_Maul")
  local ring=place(w:CreateTexture(nil,"OVERLAY"),w,11,7,64,64)
  ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  ring:SetTexCoord(0,.625,0,.625)
  label(w,80,18,405,25,"Enchants & Enhancements","title")
  label(w,80,44,430,18,"Druid   /   PvE enchantments   /   Unverified research")
  local close=CreateFrame("Button",nil,w,"UIPanelCloseButton")
  close:SetPoint("TOPRIGHT",-7,-7)
  local refresh,skin
  local slot,page="Gloves",1
  local menu=place(CreateFrame("Frame",nil,w,"BackdropTemplate"),w,174,104,208,128)
  local settings=place(CreateFrame("Frame",nil,w,"BackdropTemplate"),w,511,49,240,114)
  for _,panel in ipairs({menu,settings}) do
    panel:SetFrameLevel(w:GetFrameLevel()+30)
    panel:EnableMouse(true)
    panel:Hide()
  end
  w:SetScript("OnHide",function() menu:Hide() settings:Hide() end)
  button(w,629,20,98,"Options",function() menu:Hide() settings:SetShown(not settings:IsShown()) end)
  label(settings,14,10,200,22,"Appearance","title")
  local themes={}
  for i,theme in ipairs({"Classic","Modern"}) do
    themes[theme]=button(settings,12,37+(i-1)*30,216,theme,function()
      db.theme=theme
      settings:Hide()
      skin()
    end)
  end
  label(w,25,76,132,26,"Specialization","heading")
  local selector=button(w,174,76,208,"",function() settings:Hide() menu:SetShown(not menu:IsShown()) end)
  for i,spec in ipairs(specs) do
    button(menu,8,6+(i-1)*29,192,names[spec],function()
      db.spec=spec
      page=1
      menu:Hide()
      refresh()
    end)
  end
  local rail={}
  for i,s in ipairs(slots) do
    rail[s]=button(w,24,123+(i-1)*31,131,s,function()
      slot=s
      page=1
      menu:Hide()
      settings:Hide()
      refresh()
    end)
  end
  label(w,178,119,80,22,"Tier","heading")
  label(w,262,119,330,22,"Enhancement","heading")
  label(w,630,119,135,22,"Context","heading")
  local lines={}
  local size=6
  for i=1,size do
    local y=149+(i-1)*54
    lines[i]={label(w,178,y,80,20,""),label(w,262,y,357,20,"","heading"),
      label(w,630,y,135,20,""),label(w,262,y+20,495,32,"")}
  end
  local status=label(w,178,480,355,32,"")
  local prev=button(w,540,482,100,"Previous",function() page=page-1 refresh() end)
  local nextPage=button(w,649,482,104,"Next",function() page=page+1 refresh() end)
  refresh=function()
    selector.caption:SetText(names[db.spec].."     v")
    for s,b in pairs(rail) do b.caption:SetText(s==slot and ("[ "..s.." ]") or s) end
    local rows={}
    for _,r in ipairs(ns.rows) do
      if r[3]==slot and (r[1]==db.spec or r[1]=="All") then rows[#rows+1]=r end
    end
    table.sort(rows,function(a,b)
      local x,y=ns.order[a[4]] or 7,ns.order[b[4]] or 7
      if x~=y then return x<y end
      return a[5]<b[5]
    end)
    local pages=math.max(1,math.ceil(#rows/size))
    page=math.max(1,math.min(page,pages))
    for i,line in ipairs(lines) do
      local r=rows[(page-1)*size+i]
      for _,f in ipairs(line) do f:SetText("") end
      if r then
        line[1]:SetText("|cff"..(colors[r[4]] or "aaaaaa")..r[4].."|r")
        line[2]:SetText(r[5])
        line[3]:SetText(r[2]=="Any" and "Shared" or r[2])
        line[4]:SetText(r[6])
      end
    end
    status:SetText(#rows==0 and "No entries researched for this slot." or
      (#rows.." unverified entries     "..page.." / "..pages))
    prev:SetEnabled(page>1)
    nextPage:SetEnabled(page<pages)
  end
  local flat={bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1}
  local stone={bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",edgeSize=32,tile=true,tileSize=32,
    insets={left=8,right=8,top=8,bottom=8}}
  local brass={bgFile=flat.bgFile,edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=12,
    insets={left=3,right=3,top=3,bottom=3}}
  skin=function()
    local modern=db.theme=="Modern"
    themes.Classic.caption:SetText(modern and "Classic" or "Classic (selected)")
    themes.Modern.caption:SetText(modern and "Modern (selected)" or "Modern")
    crest:SetDesaturated(modern)
    ring:SetShown(not modern)
    for _,panel in ipairs({w,menu,settings}) do
      panel:SetBackdrop(modern and flat or (panel==w and stone or brass))
      if modern then
        panel:SetBackdropColor(.055,.07,.10,1)
        panel:SetBackdropBorderColor(.30,.38,.46)
      else
        panel:SetBackdropColor(.13,.09,.06,1)
        panel:SetBackdropBorderColor(1,.93,.79)
      end
    end
    for _,b in ipairs(buttons) do
      b:SetBackdrop(modern and flat or brass)
      if modern then
        b:SetBackdropColor(.10,.14,.19,1)
        b:SetBackdropBorderColor(.28,.37,.47)
      else
        b:SetBackdropColor(.28,.065,.045,1)
        b:SetBackdropBorderColor(.95,.73,.42)
      end
    end
    for f,style in pairs(labels) do
      f:SetFontObject(style=="title" and GameFontNormalLarge or GameFontNormal)
      if style=="body" then f:SetTextColor(.88,.88,.86)
      elseif modern then f:SetTextColor(.66,.88,1)
      else f:SetTextColor(1,.82,.34) end
    end
  end
  skin()
  refresh()
  w:Hide()
  return w
end
function ns.Toggle()
  if not window then window=build() end
  window:SetShown(not window:IsShown())
end
