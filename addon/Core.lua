local _, ns = ...
SLASH_ENCHANTSANDENHANCEMENTS1 = "/enchantsande"
if not SLASH_ENCHANTSANDENHANCEMENTS2 then SLASH_ENCHANTSANDENHANCEMENTS2 = "/ee" end
SlashCmdList.ENCHANTSANDENHANCEMENTS = function(query)
  query = query:lower():match("^%s*(.-)%s*$")
  if query == "" then
    print("Enchants & Enhancements | Unverified research preview. Try /ee restoration gloves or /ee cat leveling feet.")
    return
  end
  local order = {BiS=1,A=2,B=3,C=4,D=5,Utility=6}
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
