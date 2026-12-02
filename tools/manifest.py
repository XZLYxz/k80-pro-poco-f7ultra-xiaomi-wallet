from pathlib import Path
import sys
import struct
output=Path(sys.argv[1])
S=[]
def si(v):
 if v not in S:S.append(v)
 return S.index(v)
U='http://schemas.android.com/apk/res/android';si('android');si(U)
RID={'name':0x01010003,'label':0x01010001,'value':0x01010024,'minSdkVersion':0x0101020c,'targetSdkVersion':0x01010270,'versionCode':0x0101021b,'versionName':0x0101021c,'hasCode':0x0101000c,'allowBackup':0x01010280}
N=0xffffffff
def attr(name,value,typ=3,android=True):
 return (si(U) if android else N,si(name),si(value) if typ==3 else N,typ,si(value) if typ==3 else value)
nodes=[]
def start(name,attrs=[]):
 ni=si(name);a=b''.join(struct.pack('<IIIHBBI',ns,k,raw,8,0,t,v) for ns,k,raw,t,v in attrs)
 nodes.append(struct.pack('<HHIII',0x102,16,36+len(a),1,N)+struct.pack('<IIHHHHHH',N,ni,20,20,len(attrs),0,0,0)+a)
def end(name):nodes.append(struct.pack('<HHIIIII',0x103,16,24,1,N,N,si(name)))
start('manifest',[attr('package','local.wallet.modelprobe',android=False),attr('versionCode',3,16),attr('versionName','1.2-compat')])
start('uses-sdk',[attr('minSdkVersion',26,16),attr('targetSdkVersion',28,16)]);end('uses-sdk')
start('application',[attr('label','Wallet Device Model Compatibility'),attr('hasCode',1,18),attr('allowBackup',0,18)])
for name,value,typ in [('xposedmodule',1,18),('xposeddescription','Exact CN TSM 4230 only: correct deviceModel to miro in smart-card main process; normal official synchronization; no Android permissions',3),('xposedminversion',82,16)]:
 start('meta-data',[attr('name',name),attr('value',value,typ)]);end('meta-data')
end('application');end('manifest')
def u8len(n):return bytes([n]) if n<128 else bytes([128|(n>>8),n&255])
data=b'';offs=[]
for s in S:
 raw=s.encode();offs.append(len(data));data+=u8len(len(s))+u8len(len(raw))+raw+b'\0'
data+=b'\0'*((-len(data))%4);startoff=28+4*len(S);pool=struct.pack('<HHI5I',1,28,startoff+len(data),len(S),0,256,startoff,0)+struct.pack('<'+'I'*len(offs),*offs)+data
ids=[RID.get(s,0) for s in S];rm=struct.pack('<HHI',0x180,8,8+4*len(ids))+struct.pack('<'+'I'*len(ids),*ids)
ns_start=struct.pack('<HHIIIII',0x100,16,24,1,N,si('android'),si(U));ns_end=struct.pack('<HHIIIII',0x101,16,24,1,N,si('android'),si(U));body=pool+rm+ns_start+b''.join(nodes)+ns_end
output.write_bytes(struct.pack('<HHI',3,8,8+len(body))+body)
print('Binary manifest built:',len(body)+8)
