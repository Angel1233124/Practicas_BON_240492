// Rebuild the Practica_04 catalog, Archify ERD, dictionary and self-contained HTML.
// Source is the available 5casos_de_compra.sql plus the schema/data additions in Correcciones.sql.
const fs = require('fs');
const path = require('path');
const root = __dirname;
const requestedSource = path.join(root, 'Respaldos', '5casos_de_prueba.sql');
const source = fs.existsSync(requestedSource) ? requestedSource : path.join(root, 'Respaldos', '5casos_de_compra.sql');
const correctionsPath = path.join(root, 'Correcciones.sql');
const sql = fs.readFileSync(source, 'utf8');
const corrections = fs.readFileSync(correctionsPath, 'utf8');
// Repair UTF-8 text that was previously decoded as Windows-1252 before writing it.
function cleanUtf8(value) {
  const cp1252 = new Map([[0x20ac,0x80],[0x201a,0x82],[0x0192,0x83],[0x201e,0x84],[0x2026,0x85],[0x2020,0x86],[0x2021,0x87],[0x02c6,0x88],[0x2030,0x89],[0x0160,0x8a],[0x2039,0x8b],[0x0152,0x8c],[0x017d,0x8e],[0x2018,0x91],[0x2019,0x92],[0x201c,0x93],[0x201d,0x94],[0x2022,0x95],[0x2013,0x96],[0x2014,0x97],[0x02dc,0x98],[0x2122,0x99],[0x0161,0x9a],[0x203a,0x9b],[0x0153,0x9c],[0x017e,0x9e],[0x0178,0x9f]]);
  const bytes = ch => { const n=ch.codePointAt(0); return n<=255?n:cp1252.get(n); };
  const decoder = new TextDecoder('utf-8', {fatal:true}); let out='';
  for(let i=0;i<value.length;) {
    const n=value.codePointAt(i), ch=String.fromCodePoint(n), suspicious=[0xc2,0xc3,0xe2].includes(n);
    if(suspicious) {
      let repaired=false;
      for(let len=3;len>=2;len--) { const chars=Array.from(value.slice(i,i+len)); if(chars.length!==len)continue;
        const b=chars.map(bytes); if(b.some(x=>x===undefined))continue;
        try { out+=decoder.decode(Uint8Array.from(b)); i+=chars.join('').length; repaired=true; break; } catch {}
      }
      if(repaired)continue;
    }
    out+=ch; i+=ch.length;
  }
  return out;
}
function cleanTree(value) { if(typeof value==='string')return cleanUtf8(value); if(Array.isArray(value))return value.map(cleanTree); if(value&&typeof value==='object')return Object.fromEntries(Object.entries(value).map(([k,v])=>[k,cleanTree(v)])); return value; }
const out = path.join(root, '.archify', 'erd-practica-04');
fs.mkdirSync(out, { recursive: true });

function splitTop(s) {
  const out=[]; let start=0, depth=0, quote='';
  for(let i=0;i<s.length;i++) { const c=s[i];
    if(quote) { if(c==='\\'){i++;continue;} if(c===quote){ if(s[i+1]===quote){i++;continue;} quote=''; } }
    else if(c==='\''||c==='"'||c==='`') quote=c;
    else if(c==='(') depth++;
    else if(c===')') depth--;
    else if(c===','&&depth===0){out.push(s.slice(start,i).trim());start=i+1;}
  }
  out.push(s.slice(start).trim()); return out;
}
function parseTable(name, body, engine) {
  const t={name,engine:engine.trim(),columns:[],keys:[],foreign_keys:[],checks:[],rows_in_dump:0};
  for(const item of splitTop(body)) {
    if(item.startsWith('`') || (/^[A-Za-z_][A-Za-z0-9_]*\s/.test(item) && !/^(?:PRIMARY|CONSTRAINT|UNIQUE|KEY|INDEX|CHECK|FOREIGN)\b/i.test(item))) {
      const m=item.match(/^`([^`]+)`\s+([\s\S]+)$/) || item.match(/^([A-Za-z_][A-Za-z0-9_]*)\s+([\s\S]+)$/); if(!m) continue;
      const [,cn,definition]=m, tm=definition.match(/^([a-zA-Z]+(?:\s+unsigned)?(?:\s*\([^)]*\))?(?:\s+unsigned)?)/i);
      const dm=definition.match(/\bDEFAULT\s+((?:b'[^']*')|(?:_binary\s+'[^']*')|(?:CURRENT_TIMESTAMP(?:\(\))?)|(?:NULL)|(?:'[^']*')|(?:[^ ,]+))/i);
      const cm=definition.match(/\bCOMMENT\s+'((?:\\.|[^'])*)'/i);
      t.columns.push({name:cn,definition,type:tm?tm[1]:'unknown',nullable:!(/\bNOT NULL\b/i.test(definition)),default:dm?dm[1]:null,auto_increment:/\bAUTO_INCREMENT\b/i.test(definition),comment:cm?cm[1]:null});
    } else if(/^PRIMARY KEY/i.test(item)) t.keys.push({kind:'PRIMARY',definition:item});
    else if(/^(?:UNIQUE\s+)?(?:KEY|INDEX)/i.test(item)) t.keys.push({kind:/^UNIQUE/i.test(item)?'UNIQUE':'INDEX',definition:item});
    else if(/^CONSTRAINT/i.test(item)) {
      const f=item.match(/CONSTRAINT\s+`([^`]+)`\s+FOREIGN KEY\s*\(([^)]+)\)\s+REFERENCES\s+`([^`]+)`\s*\(([^)]+)\)(.*)/i);
      if(f)t.foreign_keys.push({name:f[1],columns:f[2].split(',').map(x=>x.trim().replace(/`/g,'')),target:f[3],target_columns:f[4].split(',').map(x=>x.trim().replace(/`/g,'')),rules:f[5].trim()||'RESTRICT (MySQL default)'});
      else if(/CHECK/i.test(item))t.checks.push(item);
    }
  }
  return t;
}
const tables=new Map();
for(const m of sql.matchAll(/CREATE TABLE\s+`([^`]+)`\s*\(([\s\S]*?)\)\s*ENGINE=([^;]+);/gi)) tables.set(m[1],parseTable(m[1],m[2],m[3]));
function insertRecords(text) {
  const triggerSpans=[];
  for(const m of text.matchAll(/\/\*!\d+\s+CREATE\*\/[\s\S]*?\bTRIGGER\b/gi)) {
    const end=/\/\*!\d+\s+END\s*\*\/\s*;?;?/gi; end.lastIndex=m.index+m[0].length; const e=end.exec(text);
    if(e)triggerSpans.push([m.index,e.index+e[0].length]);
  }
  const re=/\b(?:INSERT(?:\s+IGNORE)?|REPLACE)\s+INTO\s+(?:(?:`[^`]+`|[\w$]+)\s*\.\s*)?(`[^`]+`|[\w$]+)/gi;
  const result=[]; let spanIndex=0;
  for(const m of text.matchAll(re)) {
    while(spanIndex<triggerSpans.length&&triggerSpans[spanIndex][1]<=m.index)spanIndex++;
    if(spanIndex<triggerSpans.length&&triggerSpans[spanIndex][0]<=m.index)continue;
    let i=m.index+m[0].length,q='',lineComment=false,blockComment=false;
    for(;i<text.length;i++) {const c=text[i],next=text[i+1];
      if(lineComment){if(c==='\n')lineComment=false;continue;}
      if(blockComment){if(c==='*'&&next==='/'){blockComment=false;i++;}continue;}
      if(q){if(c==='\\'){i++;continue;}if(c===q){if(next===q){i++;continue;}q='';}continue;}
      if(c==="'"||c==='"'||c==='`'){q=c;continue;}
      if(c==='-'&&next==='-'&&/\s/.test(text[i+2]||' ')){lineComment=true;i++;continue;}
      if(c==='#'){lineComment=true;continue;}
      if(c==='/'&&next==='*'){blockComment=true;i++;continue;}
      if(c===';'){i++;break;}
    }
    result.push([m[1].replace(/`/g,''),text.slice(m.index,i)]);
  }
  return result;
}
function rowCount(stmt) {
  const m=stmt.match(/\bVALUES?\s*/i); if(!m)return 0; let n=0,d=0,q='';
  for(let i=m.index+m[0].length;i<stmt.length;i++){const c=stmt[i],next=stmt[i+1];
    if(q){if(c==='\\'){i++;continue;}if(c===q){if(next===q){i++;continue;}q='';}continue;}
    if(c==="'"||c==='"'||c==='`'){q=c;continue;}
    if(c==='-'&&next==='-'&&/\s/.test(stmt[i+2]||' ')){while(i<stmt.length&&stmt[i]!=='\n')i++;continue;}
    if(c==='#'){while(i<stmt.length&&stmt[i]!=='\n')i++;continue;}
    if(c==='/'&&next==='*'){i+=2;while(i<stmt.length&&!(stmt[i]==='*'&&stmt[i+1]==='/'))i++;i++;continue;}
    if(c==='('){if(d===0)n++;d++;}else if(c===')')d--;else if(c===';'&&d===0)break;
  } return n;
}
for(const [table,stmt] of insertRecords(sql)) if(tables.has(table)) tables.get(table).rows_in_dump+=rowCount(stmt);

// Apply the migration DDL from Correcciones.sql; its role grants are not schema objects.
for(const m of corrections.matchAll(/CREATE TABLE\s+(\w+)\s*\(([\s\S]*?)\)\s*ENGINE=([^;]+);/gi)) tables.set(m[1],parseTable(m[1],m[2],m[3]));
function addColumn(t,name,definition){ if(!t.columns.some(c=>c.name===name)){const tm=definition.match(/^([a-zA-Z]+(?:\s+unsigned)?(?:\s*\([^)]*\))?(?:\s+unsigned)?)/i);const dm=definition.match(/\bDEFAULT\s+((?:b'[^']*')|NULL|'[^']*'|[^ ,]+)/i);t.columns.push({name,definition,type:tm?tm[1]:'unknown',nullable:!/\bNOT NULL\b/i.test(definition),default:dm?dm[1]:null,auto_increment:/\bAUTO_INCREMENT\b/i.test(definition),comment:null});}}
const altered=new Set();
for(const m of corrections.matchAll(/ALTER TABLE\s+(\w+)\s+([\s\S]*?);/gi)) {
  const tn=m[1], t=tables.get(tn); if(!t)continue; altered.add(tn);
  for(const item of splitTop(m[2])) {
    let x=item.replace(/^\s*ADD\s+/i,'').trim();
    let c=x.match(/^COLUMN\s+(\w+)\s+([\s\S]+)$/i); if(c){addColumn(t,c[1],c[2]);continue;}
    const fk=x.match(/^CONSTRAINT\s+(\w+)\s+FOREIGN KEY\s*\(([^)]+)\)\s+REFERENCES\s+(\w+)\s*\(([^)]+)\)(.*)$/i);
    if(fk&&!t.foreign_keys.some(f=>f.name===fk[1]))t.foreign_keys.push({name:fk[1],columns:fk[2].split(',').map(v=>v.trim()),target:fk[3],target_columns:fk[4].split(',').map(v=>v.trim()),rules:fk[5].trim()||'RESTRICT (MySQL default)'});
    else if(/^UNIQUE KEY/i.test(x))t.keys.push({kind:'UNIQUE',definition:x});
    else if(/^(?:KEY|INDEX)/i.test(x))t.keys.push({kind:'INDEX',definition:x});
  }
}
// Count only migration seed rows for tables already represented in the catalog.
for(const [table,stmt] of insertRecords(corrections)) if(tables.has(table)) tables.get(table).rows_in_dump+=rowCount(stmt);

const list=[...tables.values()], incoming={}; for(const t of list)incoming[t.name]=0;
for(const t of list)for(const f of t.foreign_keys)if(incoming[f.target]!==undefined)incoming[f.target]++;
const ids={};list.forEach((t,i)=>ids[t.name]=`e${String(i+1).padStart(3,'0')}`);
function describe(table,column){const n=column.name.toLowerCase();if(column.key_roles.includes('pk'))return 'Identificador principal del registro.';if(column.references)return `Referencia a ${column.references}.`;if(/status|state/.test(n))return 'Estado o indicador operativo del registro.';if(/date|time|created|updated/.test(n))return 'Fecha u hora de creación, actualización o evento.';if(/price|cost|amount|subtotal|total|fee/.test(n))return 'Importe monetario asociado a la operación.';if(/quantity|stock/.test(n))return 'Cantidad o unidades asociadas al registro.';if(/email/.test(n))return 'Correo de contacto o identificación.';if(/password/.test(n))return 'Dato de autenticación de la cuenta.';if(/name|title|code|sku/.test(n))return 'Nombre o código usado para identificar el registro.';if(/description|address|city|street|postal/.test(n))return 'Información descriptiva o de localización.';return `Atributo de negocio ${column.name} de ${table}.`;}
const domains={}; for(const t of list)domains[t.name]=t.name.includes('user')||t.name.includes('people')||t.name.includes('address')?'Identidad':/order|cart|payment|shipment|refund|return|coupon|pickup/.test(t.name)?'Comercio':/log/.test(t.name)?'Auditoría':'Catálogo';
for(const t of list){t.entity_id=ids[t.name];t.incoming_fk_count=incoming[t.name];t.primary_key_columns=[];t.indexes=t.keys;t.foreign_key_count=t.foreign_keys.length;
  for(const k of t.keys){const z=k.definition.match(/\(([^)]+)\)/);if(z&&k.kind==='PRIMARY')t.primary_key_columns.push(...z[1].split(',').map(x=>x.trim().replace(/`/g,'')));}
  for(const c of t.columns){c.key_roles=[];if(t.primary_key_columns.includes(c.name))c.key_roles.push('pk');for(const k of t.keys.filter(x=>x.kind==='UNIQUE')){const z=k.definition.match(/\(([^)]+)\)/);if(z&&z[1].split(',').map(x=>x.trim().replace(/`/g,'')).includes(c.name))c.key_roles.push('uk');}
    const f=t.foreign_keys.find(x=>x.columns.includes(c.name));c.references=f?`${f.target}.${f.target_columns[f.columns.indexOf(c.name)]}`:null;c.diagram_type=c.type;if(f)c.key_roles.push('fk');c.description=describe(t.name,c);}}
const entities=list.map(t=>({id:ids[t.name],label:`${t.name} · ${t.rows_in_dump.toLocaleString('en-US')} filas`,rows:t.rows_in_dump,sublabel:`${t.columns.length} columnas · respaldo + Correcciones.sql`,tag:domains[t.name],row:list.filter(x=>domains[x.name]===domains[t.name]).indexOf(t),col:[...new Set(list.map(x=>domains[x.name]))].indexOf(domains[t.name]),width:320,attributes:t.columns.map(c=>({name:c.name,type:c.type,description:c.description,...(c.key_roles.length?{key:c.key_roles.length===1?c.key_roles[0]:c.key_roles}:{}),...(c.references?{references:ids[c.references.split('.')[0]]+'.'+c.references.split('.')[1]}:{})}))}));
const relationships=[];for(const t of list)for(const f of t.foreign_keys){const unique=t.primary_key_columns.length>0&&f.columns.every(c=>t.primary_key_columns.includes(c));relationships.push({id:`r${String(relationships.length+1).padStart(3,'0')}`,from:ids[t.name],to:ids[f.target]||null,label:f.name,fromCardinality:unique?'one':'many',toCardinality:'one',fromOptional:f.columns.some(c=>t.columns.find(x=>x.name===c)?.nullable),identifying:f.columns.every(c=>t.primary_key_columns.includes(c))});}
const views=[...new Set([...sql.matchAll(/CREATE\s+(?:ALGORITHM\s*=\s*\w+\s+)?VIEW\s+`([^`]+)`/gi)].map(x=>x[1]))];
const catalog={source_file:'Respaldos/5casos_de_compra.sql',corrections_file:'Correcciones.sql',database:'db_test_7b',tables:list,views,routines:[],triggers:[...new Set([...sql.matchAll(/TRIGGER\s+`([^`]+)`/gi)].map(x=>x[1]))],sequences:[],relationships,count_basis:'Tuplas INSERT literales del respaldo más INSERT de datos de prueba en Correcciones.sql; esquema migrado según su DDL.'};
const model={schema_version:1,diagram_type:'erd',meta:{title:'Modelo EER · db_test_7b · Práctica 04',subtitle:'Respaldo 5casos_de_compra.sql + migración Correcciones.sql',locale:'es',output:'archify-output/modelo-eer.html',quality_profile:'standard'},layout:{mode:'grid',gapX:90,gapY:60,entityW:270,rowH:22},entities,relationships};
fs.writeFileSync(path.join(out,'catalog.json'),JSON.stringify(cleanTree(catalog),null,2),'utf8');fs.writeFileSync(path.join(out,'candidate.json'),JSON.stringify(cleanTree(model),null,2),'utf8');
const esc=s=>String(s??'').replace(/[|\n]/g,x=>x==='|'?'\\|':' ');
const lines=['# Diccionario de datos — `db_test_7b` · Práctica 04','','## Alcance y procedencia','','Esquema base: `Respaldos/5casos_de_compra.sql` (archivo disponible; no existe `5casos_de_prueba.sql`). Se incorporan los cambios DDL y los datos de prueba de `Correcciones.sql`. No se alteró ningún SQL fuente. Los conteos son tuplas INSERT identificadas sintácticamente.','','## Resumen','',`- Tablas: ${list.length}; columnas: ${list.reduce((a,t)=>a+t.columns.length,0)}; claves foráneas: ${relationships.length}.`,''];
for(const t of list){lines.push(`## \`${t.name}\``,'',`- Filas INSERT del respaldo y semillas de correcciones: **${t.rows_in_dump.toLocaleString('en-US')}**.`,`- FK salientes: ${t.foreign_keys.map(f=>`\`${f.columns.join(', ')}\` → \`${f.target}\` (\`${f.target_columns.join(', ')}\`)`).join('; ')||'Ninguna.'}`,'','| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |','|---|---|---|---|---|---|');
  for(const c of t.columns){const r=[...c.key_roles.map(x=>x.toUpperCase()),c.nullable?'NULL':'NOT NULL',...(c.auto_increment?['AUTO_INCREMENT']:[])].join(', ');lines.push(`| \`${c.name}\` | \`${esc(c.type)}\` | ${r} | ${c.default===null?'—':`\`${esc(c.default)}\``} | \`${esc(c.definition)}\` | ${c.description} |`);} lines.push('',`Índices y reglas: ${t.keys.map(k=>`\`${esc(k.definition)}\``).concat(t.checks.map(x=>`\`${esc(x)}\``)).join('; ')||'ninguno declarado'}.`,'');}
fs.writeFileSync(path.join(root,'diccionario_datos.md'),cleanUtf8(lines.join('\n')),'utf8');
const report=`# Informe técnico EER — Práctica 04\n\nFuente principal: \`Respaldos/5casos_de_compra.sql\` (${fs.statSync(source).size.toLocaleString('en-US')} bytes). El nombre solicitado \`5casos_de_prueba.sql\` no existe en el repositorio. Se incorporaron los DDL y las semillas de \`Correcciones.sql\`; no se ejecutaron scripts contra una base de datos.\n\n## Resumen\n\n- Tablas: ${list.length}; columnas: ${list.reduce((a,t)=>a+t.columns.length,0)}; FK: ${relationships.length}; vistas: ${views.length}; triggers: ${catalog.triggers.length}.\n- Relaciones del diagrama: restricciones FK declaradas; sin inferencias.\n- Conteos de filas: tuplas literales INSERT del respaldo más las semillas identificables en Correcciones.sql.\n\n## Tablas\n\n| Tabla | Columnas | PK | FK salientes | Filas INSERT |\n|---|---:|---:|---:|---:|\n${list.map(t=>`| \`${t.name}\` | ${t.columns.length} | ${t.primary_key_columns.length} | ${t.foreign_keys.length} | ${t.rows_in_dump.toLocaleString('en-US')} |`).join('\n')}\n\n## Cambios desde Correcciones.sql\n\n- Tablas nuevas: \`tb_gift_coupons\`, \`tbc_pickup_points\`.\n- Columnas nuevas: \`tb_orders.coupon_ID\`, \`tb_buyer_orders.order_ID\`, \`tb_shipments.pickup_point_ID\`, \`tb_shipments.replacement_for_return_ID\`, \`tb_refunds.cancellation_ID\`.\n- Relaciones nuevas: FK de cupón reservado a pedido; pedido a cupón; buyer-order a pedido; shipment a punto de recolección y devolución; refund a cancelación.\n- Índices: UNIQUE \`uk_gift_coupon_code\`; KEY \`idx_buyer_orders_order\`; UNIQUE compuesto \`uk_buyer_order_seller\`. CHECK: importe del cupón > 0.\n- Semillas en tablas existentes: tipos/métodos de pago, un punto de recolección y un cupón.\n\n## Validación\n\nCatálogo, candidato y diccionario se generaron desde SQL mediante análisis sintáctico local. Los archivos SQL fuente no se escribieron. La página HTML es autónoma y no requiere red. Las cardinalidades se derivan de FK y PK; valores FK no se validaron en una instancia MySQL.\n`;
fs.writeFileSync(path.join(out,'informe.md'),cleanUtf8(report),'utf8');
// Self-contained searchable ERD with field lists and explicit relationship panel.
const payload=JSON.stringify(cleanTree({entities:entities.map(e=>({name:e.label.split(' · ')[0],label:e.label,tag:e.tag,rows:e.rows,attributes:e.attributes})),relationships})).replace(/</g,'\\u003c');
let html=`<!doctype html><html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Modelo EER · Práctica 04</title><style>body{font:14px system-ui;background:#101827;color:#e8eef8;margin:0}header{position:sticky;top:0;background:#18243a;padding:16px}input{padding:9px;width:min(420px,90%)}main{display:grid;grid-template-columns:1fr 320px;gap:18px;padding:18px}.cards{display:grid;grid-template-columns:repeat(auto-fit,minmax(300px,1fr));gap:14px}.card,aside{background:#1a2940;border:1px solid #394d69;border-radius:9px;padding:12px;align-self:start}h2{font-size:16px}.tag{color:#9cc2ff}table{width:100%;font:12px ui-monospace,monospace;border-collapse:collapse}td{padding:5px;border-bottom:1px solid #33445c}.type{color:#a9c9ff}.key{color:#f2d18a}aside{max-height:80vh;overflow:auto}@media(max-width:900px){main{grid-template-columns:1fr}}</style><header><h1>Modelo EER · db_test_7b · Práctica 04</h1><div>Respaldos/5casos_de_compra.sql + Correcciones.sql</div><p><input id="q" placeholder="Filtrar tablas o columnas"></p></header><main><section class="cards" id="cards"></section><aside><h2>Relaciones por FK</h2><div id="rels"></div></aside></main><script id="data" type="application/json">${payload}</script><script>const D=JSON.parse(document.querySelector('#data').textContent),C=document.querySelector('#cards'),R=document.querySelector('#rels'),E=s=>String(s).replace(/[&<>"']/g,x=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[x]));for(const t of D.entities){let a=document.createElement('article');a.className='card';a.dataset.q=(t.name+' '+t.attributes.map(x=>x.name).join(' ')).toLowerCase();a.innerHTML='<span class="tag">'+E(t.tag)+'</span><h2>'+E(t.name)+'</h2><table>'+t.attributes.map(x=>'<tr><td>'+E(x.name)+'</td><td class="type">'+E(x.type)+'</td><td class="key">'+E(Array.isArray(x.key)?x.key.join(','):x.key||'')+'</td></tr>').join('')+'</table>';C.append(a)}const names=Object.fromEntries(D.entities.map(x=>[x.label.split(' ')[0],x.name]));for(const r of D.relationships)R.innerHTML+='<p>'+E(r.label)+'<br><b>'+E(names[r.from])+' → '+E(names[r.to]||'?')+'</b></p>';document.querySelector('#q').oninput=e=>{let q=e.target.value.toLowerCase();for(const c of C.children)c.hidden=!c.dataset.q.includes(q)};</script></html>`;
html=cleanUtf8(html)
  .replace('<p><input id="q" placeholder="Filtrar tablas o columnas"></p>','<p><input id="q" placeholder="Filtrar tablas o columnas"></p><div id="count">'+list.length+' de '+list.length+' tablas</div>')
  .replace("+'</h2><table>'","+'</h2><div>'+Number(t.rows).toLocaleString('es-MX')+' filas en respaldo</div><table>'")
  .replace("'<tr><td>'+E(x.name)+'</td>","'<tr title=\"'+E(x.description)+'\"><td>'+E(x.name)+'</td>")
  .replace("document.querySelector('#q').oninput=e=>{let q=e.target.value.toLowerCase();for(const c of C.children)c.hidden=!c.dataset.q.includes(q)};","const Q=document.querySelector('#q'),N=document.querySelector('#count');Q.oninput=()=>{let q=Q.value.toLowerCase(),shown=0;for(const c of C.children){c.hidden=!c.dataset.q.includes(q);if(!c.hidden)shown++}N.textContent=shown+' de '+D.entities.length+' tablas'};");
if(list.some(t=>t.columns.some(c=>!c.type||c.type==='unknown')))throw new Error('Hay columnas sin tipo de dato.');
if(relationships.some(r=>!r.to||!r.from))throw new Error('Hay una relación con entidad no resuelta.');
fs.mkdirSync(path.join(root,'archify-output'),{recursive:true});fs.writeFileSync(path.join(root,'archify-output','modelo-eer.html'),html,'utf8');
console.log(`OK: ${list.length} tablas, ${list.reduce((a,t)=>a+t.columns.length,0)} columnas, ${relationships.length} relaciones; HTML generado.`);
const ownSource=fs.readFileSync(__filename,'utf8'), repairedSource=cleanUtf8(ownSource);
if(repairedSource!==ownSource)fs.writeFileSync(__filename,repairedSource,'utf8');
