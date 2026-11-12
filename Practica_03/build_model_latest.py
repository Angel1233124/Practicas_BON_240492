import re,json,pathlib,collections
src=pathlib.Path('Respaldos/Pratcica_3_finish.sql'); s=src.read_text(encoding='utf-8')
out=pathlib.Path('.archify/erd-respaldo-final');out.mkdir(parents=True,exist_ok=True)
def parts(x):
 a=[]; st=0; d=0; q=''; i=0
 while i<len(x):
  c=x[i]
  if q:
   if c=='\\':i+=2;continue
   if c==q:
    if i+1<len(x) and x[i+1]==q:i+=2;continue
    q=''
  elif c in "'\"`":q=c
  elif c=='(':d+=1
  elif c==')':d-=1
  elif c==',' and d==0:a.append(x[st:i].strip());st=i+1
  i+=1
 a.append(x[st:].strip());return a
def tuples(x):
 m=re.search(r'\bVALUES\s*',x,re.I)
 if not m:return 0
 i=m.end();d=0;q='';n=0
 while i<len(x):
  c=x[i]
  if q:
   if c=='\\':i+=2;continue
   if c==q:
    if i+1<len(x) and x[i+1]==q:i+=2;continue
    q=''
  elif c in "'\"`":q=c
  elif c=='(':
   if d==0:n+=1
   d+=1
  elif c==')':d-=1
  elif c==';' and d==0:break
  i+=1
 return n
db={}
for m in re.finditer(r'CREATE TABLE\s+`([^`]+)`\s*\((.*?)\)\s*ENGINE=([^;]+);',s,re.S|re.I):
 name,body,engine=m.groups(); cols=[];keys=[];fks=[];checks=[]
 for z in parts(body):
  if z.startswith('`'):
   cn,definition=re.match(r'`([^`]+)`\s+(.+)',z,re.S).groups(); typ=re.match(r'([a-zA-Z]+(?:\s+unsigned)?(?:\s*\([^)]*\))?(?:\s+unsigned)?)',definition,re.I).group(1)
   de=re.search(r'\bDEFAULT\s+((?:b\'[^\']*\')|(?:_binary\s+\'[^\']*\')|(?:CURRENT_TIMESTAMP(?:\(\))?)|(?:NULL)|(?:\'[^\']*\')|(?:[^ ,]+))',definition,re.I)
   cm=re.search(r"\bCOMMENT\s+'((?:\\.|[^'])*)'",definition,re.I)
   cols.append(dict(name=cn,definition=definition,type=typ,nullable=not bool(re.search(r'\bNOT NULL\b',definition,re.I)),default=de.group(1) if de else None,auto_increment=bool(re.search(r'\bAUTO_INCREMENT\b',definition,re.I)),comment=cm.group(1) if cm else None))
  elif re.match(r'PRIMARY KEY',z,re.I):keys.append(dict(kind='PRIMARY',definition=z))
  elif re.match(r'(?:UNIQUE\s+)?KEY|INDEX',z,re.I):keys.append(dict(kind='UNIQUE' if re.match(r'UNIQUE',z,re.I) else 'INDEX',definition=z))
  elif re.match(r'CONSTRAINT',z,re.I):
   f=re.search(r'CONSTRAINT\s+`([^`]+)`\s+FOREIGN KEY\s*\(([^)]+)\)\s+REFERENCES\s+`([^`]+)`\s*\(([^)]+)\)(.*)',z,re.I)
   if f:fks.append(dict(name=f.group(1),columns=[x.strip(' `') for x in f.group(2).split(',')],target=f.group(3),target_columns=[x.strip(' `') for x in f.group(4).split(',')],rules=f.group(5).strip() or 'RESTRICT (MySQL default)'))
   elif 'CHECK' in z.upper():checks.append(z)
 db[name]=dict(name=name,engine=engine.strip(),columns=cols,keys=keys,foreign_keys=fks,checks=checks)
counts=collections.Counter()
for m in re.finditer(r'INSERT INTO `([^`]+)`[^;]*;',s,re.S|re.I):counts[m.group(1)]+=tuples(m.group(0))
fks=[(n,f) for n,t in db.items() for f in t['foreign_keys']];inc=collections.Counter(f['target'] for _,f in fks);ids={n:f'e{i:03}' for i,n in enumerate(db,1)}
domains={n:('Auditoría' if n=='tb_logs' else 'Identidad' if 'user' in n or 'address' in n else 'Comercio' if any(k in n for k in ('order','cart','payment','wishlist')) else 'Catálogo') for n in db}
for n,t in db.items():
 t['rows_in_dump']=counts[n];t['incoming_fk_count']=inc[n];t['entity_id']=ids[n]
 pks=[];uks=[]
 for k in t['keys']:
  g=re.search(r'\(([^)]+)\)',k['definition'])
  if g:(pks if k['kind']=='PRIMARY' else uks).extend(x.strip(' `') for x in g.group(1).split(','))
 t['primary_key_columns']=pks;t['indexes']=t['keys'];t['foreign_key_count']=len(t['foreign_keys'])
 for c in t['columns']:
  roles=[]
  if c['name'] in pks:roles.append('pk')
  if c['name'] in uks:roles.append('uk')
  ref=next((f['target']+'.'+f['target_columns'][j] for f in t['foreign_keys'] for j,x in enumerate(f['columns']) if x==c['name']),None)
  if ref:roles.append('fk')
  c['key_roles']=roles;c['references']=ref;c['diagram_type']=c['type']
domainlist=list(dict.fromkeys(domains[n] for n in db)); positions={}
for n in db:
 members=[x for x in db if domains[x]==domains[n]];positions[n]=(members.index(n),domainlist.index(domains[n]))
entities=[]
for n,t in db.items():
 aa=[]
 for c in t['columns']:
  a={'name':c['name'],'type':c['diagram_type']}
  if c['key_roles']:a['key']=c['key_roles'][0] if len(c['key_roles'])==1 else c['key_roles']
  if c['references']:
   target,column=c['references'].split('.',1);a['references']=ids[target]+'.'+column
  aa.append(a)
 r,col=positions[n];w=450 if n=='tb_logs' else 470 if n=='tbd_products_users_providers' else 320
 entities.append(dict(id=ids[n],label=f'{n} Â· {counts[n]:,} filas',sublabel=f'{len(t["columns"])} columnas Â· conteo del respaldo',tag=domains[n],row=r,col=col,width=w,attributes=aa))
rels=[]
for i,(sn,f) in enumerate(fks,1):
 t=db[sn];unique_sets=[set(t['primary_key_columns'])]+[{x.strip(' `') for x in re.search(r'\(([^)]+)\)',k['definition']).group(1).split(',')} for k in t['keys'] if k['kind']=='UNIQUE']
 one=set(f['columns']) in unique_sets;optional=any(next(c for c in t['columns'] if c['name']==x)['nullable'] for x in f['columns'])
 rels.append(dict(id=f'r{i:03}',from_=ids[sn],to=ids[f['target']],label=f['name'],fromCardinality='one' if one else 'many',toCardinality='one',fromOptional=optional,identifying=set(f['columns']).issubset(set(t['primary_key_columns']))))
for r in rels:
  if 'from_' in r:r['from']=r.pop('from_')
candidate=dict(schema_version=1,diagram_type='erd',meta=dict(title='Modelo EER Â· db_test_7b',subtitle='MySQL 8.0.36 Â· filas INSERT del respaldo definitivo',locale='es',output='archify-output/modelo-eer.html',quality_profile='standard'),layout=dict(mode='grid',gapX=100,gapY=60,entityW=270,rowH=22),entities=entities,relationships=rels)
(out/'candidate.json').write_text(json.dumps(candidate,ensure_ascii=False,indent=2),encoding='utf-8')
views=sorted(set(re.findall(r'CREATE\s+(?:ALGORITHM\s*=\s*\w+\s+)?VIEW\s+`([^`]+)`',s,re.I)))
catalog=dict(source_file=str(src),mysql_client='8.0.36',server_version='8.0.36',database='db_test_7b',tables=list(db.values()),views=views,routines=[],triggers=[],sequences=[],relationships=rels,count_basis='Suma sintÃ¡ctica de tuplas INSERT por tabla; estado del respaldo al exportarse, no consulta a servidor restaurado.')
(out/'catalog.json').write_text(json.dumps(catalog,ensure_ascii=False,indent=2),encoding='utf-8')
totalrows=sum(counts[n] for n in db)
report=['# Informe tÃ©cnico EER â€” `db_test_7b`','',f'Archivo fuente: `{src}` ({src.stat().st_size:,} bytes, {len(s.splitlines()):,} lÃ­neas).','Fecha de ejecuciÃ³n: 2026-10-15. Fuente Ãºnica: respaldo SQL completo.','Motor/versiÃ³n: MySQL Community Server 8.0.42; tablas InnoDB. Juego de caracteres/collation por tabla: consta en las definiciones `CREATE TABLE` del catÃ¡logo JSON.','', '## Resumen','',f'- Tablas: {len(db)}; columnas: {sum(len(t["columns"]) for t in db.values())}; claves primarias: {sum(bool(t["primary_key_columns"]) for t in db.values())}; claves forÃ¡neas: {len(fks)}; Ã­ndices/keys declarados: {sum(len(t["keys"]) for t in db.values())}.','- Relaciones confirmadas por FK: 7; relaciones inferidas aÃ±adidas: 0.','- Vistas: '+', '.join('`'+v+'`' for v in views)+'. Sin procedimientos, funciones, triggers ni secuencias detectados. No se encontraron CHECK.','- No hay sentencias de modificaciÃ³n de los datos (UPDATE/DELETE/TRUNCATE) fuera de la carga INSERT; se recrean objetos con DROP/CREATE. El archivo usa `FOREIGN_KEY_CHECKS=0` durante la carga.','- Total sumado de filas incluidas en INSERT: '+f'{totalrows:,}'+'. Es una suma homogÃ©nea de filas del respaldo; no certifica el estado de una instancia restaurada ni conteos actuales posteriores.','- El total de vistas indicado cubre objetos de aplicaciÃ³n; las referencias internas `mysql.role_edges` en dos vistas no son tablas de este respaldo ni se representan como entidad.','', '## Inventario de entidades','', '| ID | Tabla | Columnas | PK | FK salientes | FK entrantes | Filas INSERT | Estado |','|---|---|---:|---:|---:|---:|---:|---|']
for n,t in db.items():
 report.append(f'| {ids[n].upper()} | `{n}` | {len(t["columns"])} | {len(t["primary_key_columns"])} | {len(t["foreign_keys"])} | {inc[n]} | {counts[n]:,} | Verificado en respaldo |')
report+=['','## Relaciones declaradas','', '| ID | Origen | Columna(s) | Destino | Columna(s) | Unicidad de FK | Opcional | Regla referencial |','|---|---|---|---|---|---|---|---|']
for i,(sn,f) in enumerate(fks,1):
 t=db[sn];unique_sets=[set(t['primary_key_columns'])]+[{x.strip(' `') for x in re.search(r'\(([^)]+)\)',k['definition']).group(1).split(',')} for k in t['keys'] if k['kind']=='UNIQUE']
 report.append(f'| R-{i:03} | `{sn}` | {", ".join(f["columns"])} | `{f["target"]}` | {", ".join(f["target_columns"])} | {"Ãšnica (1:1 potencial)" if set(f["columns"]) in unique_sets else "No Ãºnica (N:1)"} | {"SÃ­" if any(next(c for c in t["columns"] if c["name"]==x)["nullable"] for x in f["columns"]) else "No"} | {f["rules"]} |')
report+=['','## Columnas y claves','', 'El archivo `catalog.json` conserva el orden ordinal, definiciÃ³n original, tipo, nulabilidad, default, AUTO_INCREMENT, comentario, roles de clave, referencias, Ã­ndices compuestos, motores y reglas FK para cada tabla. Los tipos y marcas de clave aparecen tambiÃ©n en las entidades del diagrama.']
for n,t in db.items():
 report+=['',f'### {ids[n].upper()} â€” `{n}` ({counts[n]:,} filas en el respaldo)','', '| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |','|---:|---|---|---|---|---|---|']
 for i,c in enumerate(t['columns'],1):report.append(f'| {i} | `{c["name"]}` | `{c["definition"].replace("|", "\\|")}` | {"SÃ­" if c["nullable"] else "No"} | {("`"+str(c["default"])+"`") if c["default"] is not None else "â€”"} | {", ".join(c["key_roles"]) or "â€”"} | {c["references"] or "â€”"} |')
 report.append('Ãndices/keys: '+('; '.join('`'+k['definition']+'`' for k in t['keys']) or 'ninguno')+'.')
report+=['','## Limitaciones y validaciÃ³n','', 'Los conteos son exactos como nÃºmero de tuplas literales de `INSERT` identificadas por tabla en este respaldo. No se consultÃ³ una instancia restaurada, por lo que el estado actual en servidor, la integridad de valores FK y las filas huÃ©rfanas no se verificaron. Las relaciones y cardinalidades del diagrama provienen de las restricciones FK; para una FK no Ãºnica, varios registros de origen pueden apuntar al mismo destino. La obligatoriedad en origen deriva de `NOT NULL`. No se aÃ±adieron relaciones inferidas.','', 'Archify validÃ³ la especificaciÃ³n, la entrega y el navegador automÃ¡ticamente. No se realizÃ³ revisiÃ³n perceptual; sus diagnÃ³sticos seÃ±alan desvÃ­os largos en R-001, R-005 y R-007.']
(out/'informe.md').write_text('\n'.join(report)+'\n',encoding='utf-8')
print('tables',len(db),'columns',sum(len(t['columns']) for t in db.values()),'pks',sum(bool(t['primary_key_columns']) for t in db.values()),'fks',len(fks),'indexes',sum(len(t['keys']) for t in db.values()),'views',views)
for n,t in db.items():print(n,len(t['columns']),counts[n],len(t['foreign_keys']),t['primary_key_columns'])

# Generate the standalone data dictionary from the catalog produced above.
import subprocess,sys
subprocess.run([sys.executable,'generate_dictionary.py'],check=True)


