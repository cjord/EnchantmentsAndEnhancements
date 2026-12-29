local _, ns = ...
SLASH_ENCHANTMENTSANDENHANCEMENTS1 = "/enchantmentsandenhancements"
SLASH_ENCHANTMENTSANDENHANCEMENTS3 = "/enchantsande"
if not SLASH_ENCHANTMENTSANDENHANCEMENTS2 then SLASH_ENCHANTMENTSANDENHANCEMENTS2 = "/ee" end
SlashCmdList.ENCHANTMENTSANDENHANCEMENTS = function(query)
  query = query:lower():match("^%s*(.-)%s*$")
  if query=="changes" then ns.showUpdates(true) return end
  if query=="data" then ns.showCatalogImport() return end
  local hit=query:match("^hit%s+(.+)$")
  if hit then
    local db=EEPreferences
    if not db or not db.class or not db.spec then print("EE - Open /ee and select a spec first.") return end
    local value=tonumber(hit)
    if hit~="auto" and (not value or value<0 or value>100) then print("EE - /ee hit 6 or /ee hit auto") return end
    db.hitOverrides=db.hitOverrides or {}
    local profile=db.class..":"..db.spec
    db.hitOverrides[profile]=value
    print("EE - "..profile.." level 60 hit "..(value and value.."%" or "automatic"))
    ns.refreshOpenWindow()
    return
  end
  if query == "audit" then
    local report=ns.auditRecipes(C_TradeSkillUI)
    if not report then
      print("EE - Open your own crafting profession window and wait for the recipes to load.")
      return
    end
    print(("EE - %d checked, %d outside catalog, %d differences, %d incomplete."):format(
      report.checked,report.unlisted,report.changed,report.incomplete))
    for id,recipe in pairs(report.recipes) do
      if recipe.status=="changed" then print("EE - Check "..(recipe.name or id).." (#"..id..")") end
    end
    return
  end
  if query == "status" then ns.status() return end
  if query == "gear" then ns.gearDiagnostics() return end
  if query == "" then
    ns.Toggle()
    return
  end
  local order = ns.order
  local results = {}
  for _, r in ipairs(ns.rows) do
    local line = table.concat(r, " | ", 1, 7)
    local searchable = line:lower()
    if r[1] == "All" then searchable = searchable .. " cat bear restoration balance" end
    if r[2] == "Any" then searchable = searchable .. " leveling endgame" end
    local match = true
    for word in query:gmatch("%S+") do
      if not searchable:find(word, 1, true) then match = false break end
    end
    if match then results[#results+1] = r end
  end
  table.sort(results, function(a,b)
    local left, right = order[a[4]] or 7, order[b[4]] or 7
    if left ~= right then return left < right end
    return a[5] < b[5]
  end)
  local previous
  for _, row in ipairs(results) do
    if previous ~= row[4] then
      previous = row[4]
      print(previous == "Utility" and "|cff53d6cbUtility|r" or previous)
    end
    print(table.concat(row, " | ", 1, 7))
  end
  print(#results .. " matching research entries. Eligibility has not been checked.")
end

if Minimap then
  local launcher=CreateFrame("Button","EEMinimapButton",Minimap)
  launcher:SetSize(32,32)
  launcher:SetFrameStrata("MEDIUM")
  local defaultAngle=math.rad(140)
  local angle=defaultAngle

  local function radii()
    return Minimap:GetWidth()/2+6, Minimap:GetHeight()/2+6
  end

  local function position()
    local x,y=math.cos(angle),math.sin(angle)
    local shape=GetMinimapShape and GetMinimapShape() or "ROUND"
    local vertical,oppositeVertical="TOP","BOTTOM"
    local horizontal,oppositeHorizontal="RIGHT","LEFT"
    if y<0 then vertical,oppositeVertical=oppositeVertical,vertical end
    if x<0 then horizontal,oppositeHorizontal=oppositeHorizontal,horizontal end

    local square=shape=="SQUARE"
    if shape:sub(1,7)=="CORNER-" then
      square=shape~="CORNER-"..vertical..horizontal
    elseif shape:sub(1,5)=="SIDE-" then
      square=shape~="SIDE-"..vertical and shape~="SIDE-"..horizontal
    elseif shape:sub(1,10)=="TRICORNER-" then
      square=shape=="TRICORNER-"..oppositeVertical..oppositeHorizontal
    end
    local radiusX,radiusY=radii()
    local distance=square and 1/math.max(math.abs(x),math.abs(y)) or 1
    launcher:ClearAllPoints()
    launcher:SetPoint("CENTER",Minimap,"CENTER",x*radiusX*distance,y*radiusY*distance)
  end

  local function followCursor()
    local centerX,centerY=Minimap:GetCenter()
    if not centerX then return end
    local cursorX,cursorY=GetCursorPosition()
    local scale=Minimap:GetEffectiveScale()
    local radiusX,radiusY=radii()
    local x=(cursorX/scale-centerX)/radiusX
    local y=(cursorY/scale-centerY)/radiusY
    if x==0 and y==0 then return end
    angle=math.atan2(y,x)
    position()
  end

  launcher:RegisterEvent("PLAYER_LOGIN")
  launcher:RegisterEvent("PLAYER_ENTERING_WORLD")
  launcher:SetScript("OnEvent",function(_,event)
    if event=="PLAYER_LOGIN" then
      local saved=type(EEPreferences)=="table" and EEPreferences.minimapAngle
      angle=type(saved)=="number" and saved>=-math.pi and saved<=math.pi and saved or defaultAngle
    end
    position()
  end)
  Minimap:HookScript("OnSizeChanged",position)
  launcher:RegisterForClicks("LeftButtonUp")
  launcher:RegisterForDrag("LeftButton")
  launcher:SetScript("OnDragStart",function(self)
    GameTooltip:Hide()
    followCursor()
    self:SetScript("OnUpdate",followCursor)
  end)
  local function stopDrag(self)
    self:SetScript("OnUpdate",nil)
    if type(EEPreferences)~="table" then EEPreferences={} end
    EEPreferences.minimapAngle=angle
  end
  launcher:SetScript("OnDragStop",stopDrag)
  launcher:SetScript("OnHide",function(self)
    if self:GetScript("OnUpdate") then stopDrag(self) end
  end)
  position()
  local icon=launcher:CreateTexture(nil,"ARTWORK")
  icon:SetSize(20,20)
  icon:SetPoint("CENTER")
  icon:SetTexture("Interface\\Icons\\Trade_Engraving")
  local ring=launcher:CreateTexture(nil,"OVERLAY")
  ring:SetSize(52,52)
  ring:SetPoint("TOPLEFT")
  ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  launcher:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
  launcher:SetScript("OnClick",ns.Toggle)
  launcher:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_LEFT")
    GameTooltip:AddLine("Enchantments and Enhancements")
    GameTooltip:AddLine("Click to open or close the addon.",1,1,1)
    GameTooltip:AddLine("Left-drag to move around the minimap.",1,1,1)
    GameTooltip:Show()
  end)
  launcher:SetScript("OnLeave",function() GameTooltip:Hide() end)
end

ns.watchProfessionRecipes()
