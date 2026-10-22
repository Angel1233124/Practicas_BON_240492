"""Render a self-contained interactive ERD page from Archify JSON + dictionary."""
import html
import json
import re
from pathlib import Path

ROOT = Path(__file__).parent
MODEL_PATH = ROOT / ".archify/erd-respaldo-20261022/candidate.json"
DICT_PATH = ROOT / "diccionario_datos.md"
OUT_PATH = ROOT / "archify-output/modelo-eer.html"

model = json.loads(MODEL_PATH.read_text(encoding="utf-8"))
dictionary = DICT_PATH.read_text(encoding="utf-8")

# Extract the human-readable field descriptions from the Markdown table rows.
descriptions = {}
for line in dictionary.splitlines():
    if not line.startswith("| `"):
        continue
    cells = [cell.strip() for cell in line.strip("|").split("|")]
    if len(cells) == 7:
        table_name = cells[0].strip("`")
        field_name = cells[1].strip("`")
        descriptions[(table_name, field_name)] = cells[5]

catalog_path = ROOT / ".archify/erd-respaldo-20261022/catalog.json"
catalog = json.loads(catalog_path.read_text(encoding="utf-8"))
catalog_tables = {table["name"]: table for table in catalog["tables"]}

entities = []
for entity in model["entities"]:
    name = entity["label"].split(" ", 1)[0]
    source = catalog_tables[name]
    fields = []
    for attr in entity["attributes"]:
        field = next(col for col in source["columns"] if col["name"] == attr["name"])
        roles = ", ".join(field["key_roles"]) or "â€”"
        fields.append({
            "name": attr["name"], "type": attr["type"], "roles": roles,
            "description": descriptions.get((name, attr["name"]), ""),
            "nullable": field["nullable"], "default": field["default"],
        })
    entities.append({
        "id": entity["id"], "name": name, "label": entity["label"],
        "tag": entity.get("tag", ""), "sublabel": entity.get("sublabel", ""),
        "fields": fields, "rows": source["rows_in_dump"],
        "foreign_keys": source["foreign_keys"],
    })

data = json.dumps({"title": model["meta"]["title"], "entities": entities, "relationships": model["relationships"]}, ensure_ascii=False).replace("</", "<\\/")
page = r'''<!DOCTYPE html>
<html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Modelo EER Â· db_test_7b</title>
<style>
:root{color-scheme:dark;--bg:#0c1220;--panel:#141d2d;--card:#172338;--line:#34445c;--text:#e7edf6;--muted:#a6b4c8;--accent:#71c7b2;--blue:#8eb8ff}*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--text);font:14px/1.45 system-ui,Segoe UI,sans-serif}header{position:sticky;top:0;z-index:4;background:#101827ee;border-bottom:1px solid var(--line);padding:16px 24px;backdrop-filter:blur(12px)}h1{font-size:20px;margin:0 0 4px}.sub{color:var(--muted);font-size:12px}.toolbar{display:flex;gap:10px;align-items:center;margin-top:12px;flex-wrap:wrap}input{background:#0c1422;color:var(--text);border:1px solid var(--line);border-radius:8px;padding:9px 12px;min-width:260px}.count{color:var(--accent);font-weight:700}.layout{max-width:1800px;margin:auto;padding:22px;display:grid;grid-template-columns:minmax(0,1fr) 330px;gap:20px}.cards{display:grid;grid-template-columns:repeat(3,minmax(300px,1fr));gap:16px;align-items:start}.card{background:var(--card);border:1px solid var(--line);border-radius:11px;overflow:hidden;box-shadow:0 5px 18px #0002}.head{padding:13px 15px;background:#1d2d42;border-bottom:1px solid var(--line)}.name{font-weight:750;font-size:15px}.meta{color:var(--muted);font-size:11px;margin-top:3px}.tag{float:right;color:#b9d3ff;font-size:10px;border:1px solid #486080;border-radius:99px;padding:2px 8px}.fields{width:100%;border-collapse:collapse;font:11px/1.4 ui-monospace,Consolas,monospace}.fields td{padding:6px 8px;border-bottom:1px solid #263449;vertical-align:top}.fields tr:last-child td{border:0}.field{color:#d8e5f5;white-space:nowrap}.type{color:#8eb8ff;white-space:nowrap}.keys{color:#f2c879;white-space:nowrap}.side{position:sticky;top:142px;align-self:start;background:var(--panel);border:1px solid var(--line);border-radius:11px;padding:16px;max-height:calc(100vh - 165px);overflow:auto}.side h2{font-size:15px;margin:0 0 10px}.side p,.side li{font-size:12px;color:var(--muted)}.side ul{padding-left:18px}.relation{padding:9px 0;border-bottom:1px solid #263449;font-size:11px}.relation b{color:var(--blue)}.empty{color:var(--muted);padding:30px}.hidden{display:none}footer{max-width:1800px;margin:0 auto;padding:0 22px 24px;color:var(--muted);font-size:11px}@media(max-width:1150px){.layout{grid-template-columns:1fr}.side{position:static;max-height:none}.cards{grid-template-columns:repeat(2,minmax(280px,1fr))}}@media(max-width:700px){.cards{grid-template-columns:1fr}.layout{padding:12px}header{padding:12px}}
</style></head><body>
<header><h1>Modelo EER Â· db_test_7b</h1><div class="sub">MySQL Â· 15 tablas Â· diccionario de datos y relaciones declaradas por FK</div><div class="toolbar"><input id="search" type="search" placeholder="Filtrar tablas o camposâ€¦" aria-label="Filtrar tablas o campos"><span class="count" id="count"></span><span class="sub">Conteos estimados desde el respaldo SQL; campos con PK/FK marcados.</span></div></header>
<main class="layout"><section class="cards" id="cards"></section><aside class="side"><h2>Relaciones</h2><p>Linaje explÃ­cito por claves forÃ¡neas del esquema.</p><div id="relations"></div></aside></main><footer>Generado desde el modelo Archify y <code>diccionario_datos.md</code>. Los valores de enum y las restricciones se conservan en el diccionario.</footer>
<script id="erd-data" type="application/json">__DATA__</script><script>
const model=JSON.parse(document.getElementById('erd-data').textContent), cards=document.getElementById('cards'), rel=document.getElementById('relations');
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
for(const t of model.entities){const card=document.createElement('article');card.className='card';card.dataset.search=(t.name+' '+t.fields.map(f=>f.name+' '+f.type+' '+f.description).join(' ')).toLowerCase();card.innerHTML=`<div class="head"><span class="tag">${esc(t.tag)}</span><div class="name">${esc(t.name)}</div><div class="meta">${t.fields.length} campos Â· ${Number(t.rows).toLocaleString('es-MX')} filas en respaldo</div></div><table class="fields"><tbody>${t.fields.map(f=>`<tr title="${esc(f.description)}"><td class="field">${esc(f.name)}</td><td class="type">${esc(f.type)}</td><td class="keys">${esc(f.roles)}</td></tr>`).join('')}</tbody></table>`;cards.append(card)}
const names=Object.fromEntries(model.entities.map(t=>[t.id,t.name]));for(const r of model.relationships){rel.insertAdjacentHTML('beforeend',`<div class="relation"><b>${esc(names[r.from])}</b> â†’ <b>${esc(names[r.to])}</b><br>${esc(r.label)}</div>`)}
const search=document.getElementById('search'), count=document.getElementById('count');function filter(){const q=search.value.trim().toLowerCase();let n=0;for(const c of cards.children){const show=!q||c.dataset.search.includes(q);c.classList.toggle('hidden',!show);if(show)n++}count.textContent=`${n} de ${model.entities.length} tablas`}search.addEventListener('input',filter);filter();
</script></body></html>'''.replace("__DATA__", data)
OUT_PATH.write_text(page, encoding="utf-8")
print(f"Generado {OUT_PATH}: {len(entities)} tablas, {sum(len(e['fields']) for e in entities)} campos")
