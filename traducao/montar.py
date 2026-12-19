from source_pt import *
from menu_pt import *
def rows(f):
 return (ROOT/f).read_text(encoding='utf-8').splitlines()
def txt(f):
 return dict(line.split('|',1) for line in rows(f) if line)
def trdata():
 table={}
 for n in [1,17,45]:
  for line in rows(f'pt{n}.txt'):
   if not line:continue
   field,t=line.split(' ',1)
   if field.isdigit():
    i=int(field);assert i not in table
    table[i]=dict(title=t,goals=[])
   elif field=='#': table[i]['goals'].append(t)
   else:
    k={'d':'description','f':'congrats','c':'cli'}[field]
    assert k not in table[i]
    table[i][k]=t.replace('|','\n')
 assert len(table)==86
 return table
lit=txt('literals.txt')
used=set()
def replace_text(v):
 for key,value in lit.items():
  if key in v:
   used.add(key)
   v=v.replace(key,value)
 return v
def leveled(ident,entry,pt):
 a,ss=parse(entry)
 out=['title = '+pt['title']]
 if 'cards' in a:out.append('cards = '+a['cards'])
 j=0
 for k,v in ss.items():
  out.extend(['','['+k+']',''])
  if k in ('description','congrats','cli'):
   assert k in pt or not v,(ident,k)
   dest=pt.get(k,'')
   assert v.count('---')==dest.count('---'),ident
   out.append(dest)
  else:
   for line in v.splitlines():
    if k.startswith('win') and line.startswith('#'):
     out.append('# '+pt['goals'][j]);j+=1
    else:
     rendered=replace_text(line)
     # In the hidden plumbing examples, hashes may be part of the question.
     if ident in (55,56,57,68):
      rendered=rendered.replace('echo "file ', 'echo "arquivo ')
     out.append(rendered)
 assert j==len(pt['goals']),(ident,j)
 assert set(pt)-{'goals','title'}==set(ss)&{'description','congrats','cli'},ident
 result='\n'.join(out)+'\n'
 a2,s2=parse(result)
 assert a2['title']==pt['title'] and a.get('cards')==a2.get('cards') and list(ss)==list(s2)
 assert len(re.findall('^([a-z ]+)=',entry,re.M))+(0 if 'title' in a else 1)==len(re.findall('^([a-z ]+)=',result,re.M)),ident
 return result
def size(b):return struct.pack('<I',len(b))+b
def variant(s):
 b=s.encode('utf8')
 return struct.pack('<I',4)+size(b)+b'\0'*(-len(b)%4)
def project(raw):
 src=io.BytesIO(raw)
 def val():return src.read(struct.unpack('<I',src.read(4))[0])
 assert src.read(4)==b'ECFG'
 n=struct.unpack('<I',src.read(4))[0]
 items={val():val() for j in range(n)}
 assert not src.read() and len(items)==n and items[b'application/config/custom_user_dir_name']==variant('Oh My Git')
 items[b'application/config/name']=variant('Oh My Git! - PT-BR')
 items[b'autoload/LocalizacaoBr']=variant('*res://localizacao.gd')
 return b'ECFG'+struct.pack('<I',len(items))+b''.join(size(k)+size(v) for k,v in items.items())
def build():
 data=orig.copy()
 records=trdata()
 for ident,slug in enumerate(order,1):
  data['levels/'+slug]=leveled(ident,raw[slug],records[ident]).encode()
 print('Unused strings',set(lit)-used)
 data['scripts/gitconfig']=data['scripts/gitconfig'].replace(b'name = You', 'name = Você'.encode())
 cards=txt('cartas.txt')
 db=json.loads(data['resources/cards.json'])
 assert len(cards)==len(db)==36
 for c in db:c['description']=cards[c['id']]
 data['resources/cards.json']=(json.dumps(db,ensure_ascii=False,indent=4)+'\n').encode()
 gc=set();sc=set()
 for path,val in orig.items():
  if path.endswith('.tscn'):
   def scene(m):
    start,string=m.groups()
    if string in ui:
     sc.add(string)
     return start+'"'+ui[string]+'"'
    for prefix,value in multi.items():
     if string.startswith(prefix):
      sc.add(prefix)
      return start+'"'+value+'"'
    assert string in ['0','3','x','Oh My Git!'] or string.startswith('git '),(path,string)
    return m.group(0)
   body=re.sub(r'^((?:window_title|text|bbcode_text) = )"((?:[^"\\]|\\.)*)"',scene,val.decode(),flags=re.M)
   if path=='scenes/level_select.tscn':
    body=body.replace('margin_left = 138.588','margin_left = 161.0').replace('margin_right = 226.588','margin_right = 287.0').replace('text = "Reiniciar"','text = "Atualizar"').replace('[node name="Button3" parent="." instance=ExtResource( 4 )]','[node name="Button3" parent="." instance=ExtResource( 4 )]\nmargin_left = 301.0\nmargin_right = 410.0')
   if path=='scenes/music_button.tscn':body=body.replace('text = "Música"','text = "Música"\nhint_tooltip = "Ligar ou desligar a música"')
   data[path]=body.encode()
  if path.endswith('.gdc'):
   for english,portuguese in constants.items():
    which=variant(english)
    if which in val:
     assert val.index(which)%4==0
     val=val.replace(which,variant(portuguese))
     gc.add(english)
   data[path]=val
 print('Unused codes',set(constants)-gc,'unused scene strings',(set(ui)|set(multi))-sc)
 data['localizacao.gd']=(ROOT/'localizacao.gd').read_bytes()
 data['project.binary']=project(orig['project.binary'])
 out=Path(sys.argv[2]).resolve() if len(sys.argv)>2 else ROOT.parent/'build';out.mkdir(parents=True,exist_ok=True)
 def save(data,dest):writepack(hdr,{'res://'+k:v for k,v in data.items()},dest)
 save(data,out/'oh-my-git-pt-BR.pck')
 for path,v in data.items():
  if path.endswith('sequence') or path.endswith('.import') or path.startswith('.import/'):assert v==orig[path]
 assert len(data)==len(orig)+1
 print('Translated',len(active),len(order),len(cards),len(gc),len(sc),sum(len(t['goals']) for t in records.values()),'changes',sum(1 for k,v in data.items() if k not in orig or v!=orig[k]))
 return data
if __name__=='__main__':build()
