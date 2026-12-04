local _, ns = ...
SLASH_ENCHANTSANDENHANCEMENTS1 = "/enchantsande"
if not SLASH_ENCHANTSANDENHANCEMENTS2 then SLASH_ENCHANTSANDENHANCEMENTS2 = "/ee" end
SlashCmdList.ENCHANTSANDENHANCEMENTS = function(query)
  query = query:lower():match("^%s*(.-)%s*$")
  if query == "" then
    print("Enchants & Enhancements | Unverified research preview. Try /ee restoration gloves or /ee cat leveling feet.")
    return
  end
  local count = 0
  for _, r in ipairs(ns.rows) do
    local line = table.concat(r, " | ", 1, 7)
    local match = true
    for word in query:gmatch("%S+") do
      if not line:lower():find(word, 1, true) then match = false break end
    end
    if match then print(line) count = count + 1 end
  end
  print(count .. " matching research entries. Eligibility has not been checked.")
end
