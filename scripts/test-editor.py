"""Exercise the packaged offline editor and apply its real transfer code in Lua 5.1."""
from pathlib import Path
import html
import re
import subprocess
import tempfile
import sys
from lupa.lua51 import LuaRuntime

browser=sys.argv[1] if len(sys.argv)>1 else r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
page=Path("addon/Editor.html").read_text(encoding="utf8")
test=r"""
function smoke(){
 function check(ok,msg){if(!ok)throw Error(msg)}
 function find(s){
   $("search").value=s;$("search").oninput();
   check(selected && selected.name.includes(s),"Search "+s)
 }
 function set(label,v){
    const item=[...$("detail").querySelectorAll("label")].find(l=>l.textContent===label)
    check(item,"Label "+label)
    const input=item.querySelector("input");input.value=v;input.oninput()
 }
 check(rows.length===645 && profiles.length===28,"Coverage")
 find("Sage's Tea")
 set("Food bonus","48")
 set("Source","User: Alchemy, A; B & C")
 set("Quantity","7")
 find("Forceful Thick Armor Kit")
 set("Crafting skill","201")
 const selector=$("detail").querySelector('[aria-label="Tier"]')
 selector.value="C";selector.onchange()
 check(edits.size===5,"Five edits")
 const code=encode()
 edits=parse(code)
 check(encode()===code,"Round trip")
 $("search").value=""
 $("filter").value="Edited";$("filter").onchange()
 check($("list").querySelectorAll("button").length===5,"Shared armor kits")
 let refused=false
 try{parse("EE1;item:249870,level,999")}catch{refused=true}
 check(refused,"Out of range")
 $("weights").click()
 $("tools").querySelector('[data-stat="agi"]').value="1.75"
 $("tools").querySelector(".primary").click()
 $("custom").click()
 const fields=$("tools").querySelectorAll(".fields input, .fields select")
 fields[1].value="987654";fields[2].value="Test Soup";fields[4].value="Agility";fields[5].value="11"
 $("tools").querySelector(".primary").click()
 check(edits.size===7,"Custom entry and weights")
 $("past").click()
 check($("tools").textContent.includes("Restore"),"Draft history")
 document.body.textContent="RESULT:"+encode()
}
"""
with tempfile.NamedTemporaryFile(dir=Path.cwd(),suffix=".html",delete=False) as tmp:
    path=Path(tmp.name)
try:
    path.write_text(page.replace("init().catch",test+"\ninit().then(smoke).catch"),encoding="utf8")
    command=[browser,"--headless","--disable-gpu","--disable-background-networking",
             "--user-data-dir="+tempfile.mkdtemp(),"--virtual-time-budget=2500","--dump-dom",path.resolve().as_uri()]
    result=subprocess.run(command,input=b"",capture_output=True,timeout=12)
    output=result.stdout.decode("utf8","replace")
    match=re.search(r"RESULT:(EE1;[^<]+)",output)
    if not match:
        raise RuntimeError(output[output.find('id="list"'):][:300] or result.stderr[:300])
    code=html.unescape(match.group(1))
finally:
    path.unlink()
lua=LuaRuntime()
lua.globals().code=code
lua.execute("""
local ns={}
for _,file in ipairs({"Tiers","ClassGuides","Market","Gear","Consumables","Weights","Catalog"}) do
  assert(loadfile("addon/"..file..".lua"))("EE",ns)
end
assert(ns.catalogPatch(code,true)==7)
assert(ns.weightProfile("Druid","Cat",60).agi==1.75)
local food=ns.consumables[#ns.consumables]
assert(food.item==987654 and food.value==11 and food.stat=="Agility")
local index=ns.catalogIndex()
local e=index["item:249870"].data
assert(e.value==48 and e.recipe[2][2]==7 and e.source=="User: Alchemy, A; B & C")
assert(ns.customRank("Chest","Forceful Thick","Druid","Cat")=="C")
assert(index["Legs|Forceful Thick"].data.skill==201)
""")
print("Offline editor search, shared recipes, tier, export, import and Lua integration passed")
