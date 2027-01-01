"""Rebuild the offline snapshot with Python 3 and lupa (Lua 5.1)."""
import base64
import gzip
import json
import os
import sys
from pathlib import Path

from lupa.lua51 import LuaRuntime

root = Path(__file__).resolve().parents[1]
os.chdir(root)
lua = LuaRuntime()
ns = lua.table()
toc = (root / "addon/EnchantmentsAndEnhancements.toc").read_text(encoding="utf8")
for file in toc.splitlines():
    if file.startswith("## Version: "):
        version = file.split()[-1]
    if file.endswith(".lua"):
        lua.eval("function(f,ns) assert(loadfile(f))('EnchantmentsAndEnhancements',ns) end")("addon/"+file,ns)
    if file == "Catalog.lua":
        break

index, profiles = ns.catalogIndex()
profiles = sorted(profiles.keys())
rows = []
# Match the browser's precedence for level-60 guide rows, then role estimates.
rank = lua.eval("""function(ns,slot,name,c,s)
  local best,priority=nil,-1
  for _,r in ipairs(ns.rows) do
    if r[3]==slot and r[5]==name then
      local tier=ns.profileRank(r,c,s,60)
      local p=tier~="-" and (r[9] and 4 or r[1]==s and 3 or 2) or 0
      if p>priority then best,priority=tier,p end
    end
  end
  if best=="-" then best=ns.alternativeRank(slot,name,c,s) end
  return best
end""")
for key, obj in sorted(index.items()):
    e, recipe, row = obj.data, obj.recipe, obj.row
    name = ns.displayName(row) if row else e.name
    category = row[3] if row else ns.consumableGroup(e)
    prof = (ns.recipeProfession(row) or (None,))[0] if row else e.profession
    record = dict(id=key, shared=obj.shared, name=name, group=category,
                  kind="Enchant" if row else "Consumable", profession=ns.professionNames[prof] if prof else None,
                  effect=ns.effectText(row) if row else ns.consumableEffect(e),
                  item=e.item or e.output, spell=recipe[1] if recipe and not recipe.quest else e.spell,
                  quest=recipe[1] if recipe and recipe.quest and not row else None,
                  enchant=e.effect if row else None, fields={}, mats=[], flags=[])
    if not row:
        assert e.model and e.model.definition, name
        record["model"]=e.model.definition
        if e.model.review:
            record["flags"].append("Unverified effect")
    if row:
        record["tiers"] = [rank(ns,row[3],row[5],*profile.split(" / ")) for profile in profiles]
    names = ["source","level","targetLevel","skill","yield","charges","value"]
    if row and e.stats:
        names.extend("stat:"+s for s in sorted(e.stats.keys()))
    if recipe:
        for i in range(2,len(recipe)+1):
            mat = recipe[i]
            record["mats"].append([mat[1],mat[2],mat[3]])
            names.extend([f"mat:{i}:1",f"mat:{i}:2"])
    for field in names:
        result=ns.catalogTarget(obj,field)
        if result:
            tab,k,limit=result
            record["fields"][field]=[tab[k],limit]
    if not e.source or any(word in e.source.lower() for word in ("unconfirmed","unverified","unknown","under review")):
        record["flags"].append("Source")
    if (row and not e.quest or e.profession) and not e.skill:
        record["flags"].append("Skill")
    if (row or e.profession) and not record["mats"]:
        record["flags"].append("Materials")
    if "not recorded" in record["effect"]:
        record["flags"].append("Effect")
    rows.append(record)
rows.sort(key=lambda r:(r["name"].lower(),r["id"]))
weights={}
for profile in profiles:
    c,s=profile.split(" / ")
    profile_weights=ns.weightProfile(c,s,60)[0]
    weights[profile]={k:profile_weights[k] or 0 for k in ns.weightLabels.keys()}
schema=dict(tags=list(ns.effectTags.values()),types=list(ns.effectTypes.values()),
            modes=list(ns.effectModes.values()),stats=list(ns.effectKeys.values()),percent=list(ns.effectPercent.keys()))
schema["percent"].sort()
payload = json.dumps(dict(schema=schema,version=version,profiles=profiles,rows=rows,weights=weights,labels=dict(ns.weightLabels.items())),sort_keys=True,separators=(",",":"))
data = base64.b64encode(gzip.compress(payload.encode(),mtime=0)).decode()
template = (root/"scripts/editor.html").read_text(encoding="utf8")
output = template.replace("__SNAPSHOT__",data)
path = root/"addon/Editor.html"
if "--check" in sys.argv:
    if not path.exists() or output!=path.read_text(encoding="utf8"):
        raise SystemExit("Stale Editor.html. Run scripts/build-editor.py")
else:
    path.write_text(output,encoding="utf8",newline="\n")
for kind in ("Enchant","Consumable"):
    selected=[r for r in rows if r["kind"]==kind]
    print(kind,len(selected),len(set(r["shared"] for r in selected)),{flag:sum(flag in r["flags"] for r in selected) for flag in ["Source","Skill","Materials","Effect"]})
    print([r["name"] for r in selected if "Source" in r["flags"]][:20])
print("Profiles",len(profiles),"payload bytes",len(data))
