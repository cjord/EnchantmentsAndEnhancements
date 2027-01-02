local addon,ns=...
local getVersion=C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
local version=getVersion and getVersion(addon,"Version") or "0.1.0-beta.21"
local releases={
  {version,"Quick shopping",
   "Check List to save an item. Open Shopping to adjust quantities or click Buy or Craft to switch methods.\n\nAt the Auction House, click Search missing to look up everything you still need in Auctionator. You choose what to buy."},
  {"0.1.0-beta.20.1","Food, potions and poisons",
   "Browse XP food, non-XP buffs, mana drinks and health food in Food. Click Gourmand to override the detected rank.\n\nAll Potions includes elixirs. Choose Spell Healing for stronger heals or Health for direct recovery.\n\nRogue poisons have their own page. Class weapon spells are hidden."},
  {"0.1.0-beta.20","Consumable browser",
   "Keep multiple categories open and scroll the sidebar separately. Combine type, stat and duration filters.\n\nAuto prices show upkeep per hour for sustained buffs and cost per use elsewhere. Click Cost to sort or switch Cost: Auto to Per use.\n\nFull Details compares buy, craft and upkeep prices."},
  {"0.1.0-beta.19","Consumable effects",
   "Browse overlapping categories, including Scrolls and Healing. Inspect multiple stats and conditional effects in Editor.html.\n\nPersonal edits now save per character. Existing account edits remain your starting point until you save."},
  {"0.1.0-beta.18","Enchantments and Enhancements",
   "Add missing enchants, potions and food in Editor.html.\n\nTune stat weights for each specialization and restore earlier drafts in History.\n\nUse /ee data to import edits. Reopen these notes with /ee changes."},
  {"0.1.0-beta.17","Offline catalog editor",
   "Browse the bundled catalog, correct recipe data and adjust tiers by specialization. Exchange your edits with the game using /ee data."},
  {"0.1.0-beta.16","Other buffs and shopping",
   "Find more buffs under Other Buffs. Collect recommended recipes in one click and review a gear suggestion in For You."},
  {"0.1.0-beta.15","For You",
   "Browse leveling picks below 60 and raid consumables at 60. Compare bag counts, cost per use and stacking hints."},
  {"0.1.0-beta.14","Potion categories",
   "Find Health, Mana, Health + Mana, Healing Power and Risky heals separately. Compare Mender ranks by healing bonus."},
}
local panel
function ns.showUpdates(manual)
  if not manual then
    if EESeenVersion==version then return end
    if EESeenVersion==nil and ns.freshInstall then EESeenVersion=version return end
  end
  if not panel then
    panel=CreateFrame("Frame","EEUpdatesPanel",UIParent,"BackdropTemplate")
    panel:SetSize(464,270)
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")
    panel:EnableMouse(true)
    panel:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",edgeSize=24})
    table.insert(UISpecialFrames,"EEUpdatesPanel")
    local function label(y,font)
      local f=panel:CreateFontString(nil,"OVERLAY",font)
      f:SetPoint("TOPLEFT",26,-y)
      f:SetWidth(410)
      f:SetJustifyH("LEFT")
      return f
    end
    local title=label(24,"GameFontNormalLarge")
    local sub=label(54,"GameFontNormal")
    local body=label(83,"GameFontHighlight")
    local function button(x,text,fn)
      local b=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
      b:SetSize(116,25)
      b:SetPoint("BOTTOMLEFT",x,21)
      b:SetText(text)
      b:SetScript("OnClick",fn)
      return b
    end
    local page
    local older=button(24,"Older",function() panel.select(page+1) end)
    local newer=button(146,"Newer",function() panel.select(page-1) end)
    button(324,"Close",function() panel:Hide() end)
    function panel.select(i)
      page=i
      local entry=releases[i]
      title:SetText(entry[2])
      sub:SetText("What's new in "..entry[1])
      body:SetText(entry[3])
      older:SetShown(i<#releases)
      newer:SetShown(i>1)
    end
  end
  panel.select(1)
  panel:Show()
  EESeenVersion=version
end
