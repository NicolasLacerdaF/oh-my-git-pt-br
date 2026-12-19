from pack import *
import re,json,collections
if len(sys.argv)<2:
    raise SystemExit('Uso: python traducao/montar.py CAMINHO_DO_PCK [DESTINO]')
entrada=Path(sys.argv[1]).resolve()
if hashlib.sha256(entrada.read_bytes()).hexdigest() != '76478f64de103a8f7342fa31f9fde2a1e8d46da6411d20b5e7e6ab8bc22f200e':
    raise SystemExit('Use o pacote original Windows 0.6.5 verificado.')
hdr,orig=getdata(entrada)
orig={k[6:]:v for k,v in orig.items()}
chapters=orig['levels/sequence'].decode().split()
active=[c+'/'+l for c in chapters for l in orig['levels/'+c+'/sequence'].decode().split()]
raw={k[7:]:v.decode() for k,v in orig.items() if k.startswith('levels/') and not k.endswith('/sequence')}
order=active+[k for k in raw if k not in active]
def parse(s):
 parts=re.split(r'^\[([a-z0-9 ]+)\][ \t]*$',s,flags=re.M)
 sect=collections.OrderedDict(zip(parts[1::2],(x.strip() for x in parts[2::2])))
 args=dict(re.findall('^(title|cards) *= *(.*)$',parts[0],re.M))
 return args,sect
