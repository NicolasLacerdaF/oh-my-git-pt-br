import struct, hashlib, sys, os, io
from pathlib import Path
ROOT=Path(__file__).resolve().parent
def getdata(src):
    with open(src,'rb') as f:
        hdr=f.read(84)
        assert hdr[:4]==b'GDPC'
        n=struct.unpack('<I',f.read(4))[0]
        d={f.read(struct.unpack('<I',f.read(4))[0]).rstrip(b'\0').decode():struct.unpack('<QQ16s',f.read(32)) for _ in range(n)}
        items={}
        for k,(pos,l,md) in d.items():
            f.seek(pos)
            v=f.read(l)
            assert hashlib.md5(v).digest()==md, k
            items[k]=v
        return hdr,items

def writepack(hdr,items,target):
    def name(k):
        s=k.encode()
        return s+b'\0'*(-len(s)%4)
    off=88+sum(36+len(name(k)) for k in items)
    body=io.BytesIO()
    with open(target,'wb') as f:
        f.write(hdr+struct.pack('<I',len(items)))
        for k,v in sorted(items.items()):
            a=name(k)
            f.write(struct.pack('<I',len(a))+a+struct.pack('<QQ16s',off+body.tell(),len(v),hashlib.md5(v).digest()))
            body.write(v)
            body.write(b'\0'*(-len(v)%16))
        assert f.tell()==off
        f.write(body.getvalue())
    assert getdata(target)[1]==items
