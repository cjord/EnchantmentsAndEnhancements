-- Run from the repository root with Lua 5.1. Simulates state changes only.
UISpecialFrames,SlashCmdList,UIParent={},{},{}
local frames={}
local api={}
for name in ("SetPoint SetSize SetFrameStrata SetMovable SetClampedToScreen EnableMouse RegisterForDrag SetJustifyH SetHighlightTexture SetTexture SetTexCoord SetFrameLevel SetDesaturated SetBackdropColor SetBackdropBorderColor SetFontObject SetTextColor StartMoving StopMovingOrSizing"):gmatch("%S+") do
  api[name]=function() end
end
function CreateFrame(kind,name,parent)
  local f=setmetatable({parent=parent,shown=true},{__index=api})
  frames[#frames+1]=f
  if name then _G[name]=f end
  return f
end
function api:CreateFontString() return CreateFrame("text",nil,self) end
api.CreateTexture=api.CreateFontString
function api:SetText(t) self.value=t end
function api:SetScript(k,v) self[k]=v end
function api:GetFrameLevel() return 1 end
function api:SetEnabled(v) self.enabled=v end
function api:SetBackdrop(v) self.style=v end
function api:IsShown() return self.shown end
function api:SetShown(v) self.shown=v if not v and self.OnHide then self:OnHide() end end
function api:Hide() self:SetShown(false) end
function api:visible() return self.shown and (not self.parent or self.parent==UIParent or self.parent:visible()) end
local function find(text)
  for _,f in ipairs(frames) do
    if f.value==text and f:visible() then return f.parent end
  end
  error("Missing "..text)
end
local function click(text)
  local b=find(text)
  assert(b.enabled~=false)
  b.OnClick(b)
end
local function loadAddon()
  local ns={}
  for _,file in ipairs({"Tiers","Window","Core"}) do
    assert(loadfile("addon/"..file..".lua"))("EnchantsAndEnhancements",ns)
  end
  SlashCmdList.ENCHANTSANDENHANCEMENTS("")
end
loadAddon()
assert(EEBrowser.style.edgeSize==32)
find("Superior Agility")
click("Next")
find("Advanced Skinning")
click("Previous")
click("Feral (Cat)     v")
click("Feral (Bear)")
find("Wild Leather")
click("Feral (Bear)     v")
click("Balance")
find("Arcane Power")
click("Balance     v")
click("Restoration")
find("Healing Power")
click("Options")
click("Modern")
assert(EEBrowser.style.edgeSize==1 and EEPreferences.spec=="Restoration")
SlashCmdList.ENCHANTSANDENHANCEMENTS("")
assert(not EEBrowser:IsShown())
loadAddon()
assert(EEBrowser.style.edgeSize==1)
find("Restoration     v")
click("Options")
click("Classic")
assert(EEBrowser.style.edgeSize==32)
print("Window state checks passed")
