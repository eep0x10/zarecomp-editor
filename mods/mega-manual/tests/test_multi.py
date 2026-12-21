from pathlib import Path
import sys,struct,hashlib,ast
import argparse
HERE=Path(__file__).resolve().parent
parser=argparse.ArgumentParser(description='Offline ARM64 wrapper regression tests; native callees are mocks.')
parser.add_argument('--artifact',type=Path,default=HERE.parent/'mods/MegaManual/exefs/subsdk9')
parser.add_argument('--deps',type=Path,default=HERE/'test-deps')
parser.add_argument('--builder',type=Path,default=HERE/'test_checks.py')
args=parser.parse_args()
sys.path.insert(0,str(args.deps))
from unicorn import *
from unicorn.arm64_const import *
MAIN=0x7000000000;OBJ=0x8100000000;STACK=0x8000000000;STOP=0x8200000000
raw=args.artifact.read_bytes();sha=hashlib.sha256(raw).hexdigest();fo,_,sz=struct.unpack_from('<III',raw,0x10);CODE=raw[fo:fo+sz]
tree=ast.parse(args.builder.read_text(encoding='utf-8-sig'));CHECKS=next(ast.literal_eval(n.value) for n in tree.body if isinstance(n,ast.Assign) and any(isinstance(t,ast.Name) and t.id=='checks' for t in n.targets))
passed=0

def case(base,kind,selected=1,forms=None,valid=True,present=True,scope='match'):
 global passed
 forms=list(forms if forms is not None else [True,True]);before=forms.copy();events=[];result={};cancel_lr=[None]
 u=Uc(UC_ARCH_ARM64,UC_MODE_ARM);u.mem_map(MAIN,0x1000000);u.mem_map(base,0x5000);u.mem_write(base,CODE);u.mem_map(OBJ,0x8000);u.mem_map(STACK,0x10000);u.mem_map(STOP,0x1000)
 rw=base+0x3000;data=OBJ+0x1000;vt=OBJ+0x2000;helper=MAIN+0xf00000;sp=STACK+0x8000
 def put(at,v,n=8):u.mem_write(at,v.to_bytes(n,'little'))
 def read(at,n=8):return int.from_bytes(u.mem_read(at,n),'little')
 put(OBJ+0x190,data);put(data,vt);put(data+0x68,int(valid),1);put(data+0x60,2,1);put(data+0xd0,selected,1);put(vt+0x90,helper);put(rw+24,OBJ);put(rw+64,data);put(rw+40,1,4);put(rw+44,1,4);put(rw+48,0xabcdef)
 u.reg_write(UC_ARM64_REG_TPIDR_EL0,0xabcdef);u.reg_write(UC_ARM64_REG_SP,sp);u.reg_write(UC_ARM64_REG_X0,OBJ);u.reg_write(UC_ARM64_REG_X1,0x76543210);u.reg_write(UC_ARM64_REG_Q0,0x123456789abcdef);u.reg_write(UC_ARM64_REG_X30,STOP)
 saved=[(UC_ARM64_REG_X19,19),(UC_ARM64_REG_X20,20),(UC_ARM64_REG_X21,21),(UC_ARM64_REG_X22,22),(UC_ARM64_REG_X23,23),(UC_ARM64_REG_X24,24),(UC_ARM64_REG_X25,25),(UC_ARM64_REG_X26,26),(UC_ARM64_REG_X29,29)]
 for reg,v in saved:u.reg_write(reg,v)
 entry=base+{'init_fail':0x100,'other_pred':0x1680,'reason8':0x1800,'reason':0x1800,'mega':0x1000,'npcmega':0x1000,'gate':0x1500,'optional':0x1600,'timer':0x1c00,'cost':0x1480}[kind]
 if kind=='init_fail':
  for i,(at,word) in enumerate(CHECKS):put(MAIN+at,word if i!=selected else 0,4)
 if kind=='other_pred':
  put(rw+72,1,4);put(rw+80,0xabcdef)
  if scope=='disarmed':put(rw+72,0,4)
  if scope=='thread':put(rw+80,0xfeed)
  u.reg_write(UC_ARM64_REG_X0,130);u.reg_write(UC_ARM64_REG_X1,1);u.reg_write(UC_ARM64_REG_X19,OBJ);saved[0]=(UC_ARM64_REG_X19,OBJ);u.reg_write(UC_ARM64_REG_X30,MAIN+0x181b28)
  if scope=='component':u.reg_write(UC_ARM64_REG_X19,OBJ+0x7000);saved[0]=(UC_ARM64_REG_X19,OBJ+0x7000)
  if scope=='owner_same':put(OBJ+0x7190,data);u.reg_write(UC_ARM64_REG_X19,OBJ+0x7000);saved[0]=(UC_ARM64_REG_X19,OBJ+0x7000)
  if scope in ('lr','manual','tick','match','thread','disarmed'):
   u.reg_write(UC_ARM64_REG_X19,0xdead0000);saved[0]=(UC_ARM64_REG_X19,0xdead0000)
   u.reg_write(UC_ARM64_REG_X30,{'lr':STOP,'manual':MAIN+0x234078,'tick':MAIN+0x1f9bfc,'match':MAIN+0x181b28,'thread':MAIN+0x181b28,'disarmed':MAIN+0x181b28}[scope])
 if kind in ('reason','reason8'):u.reg_write(UC_ARM64_REG_X30,MAIN+0x5540e8)
 if kind=='mega':u.reg_write(UC_ARM64_REG_X30,MAIN+0x54c3cc)
 elif kind=='gate':u.reg_write(UC_ARM64_REG_X30,MAIN+0x181560)
 elif kind=='optional':u.reg_write(UC_ARM64_REG_X30,MAIN+0x202450)
 elif kind=='timer':u.reg_write(UC_ARM64_REG_X30,MAIN+0x1f9d30)
 if scope=='lr':u.reg_write(UC_ARM64_REG_X30,STOP)
 if scope=='component' and kind!='other_pred':u.reg_write(UC_ARM64_REG_X0,OBJ+0x7000)
 if scope=='owner_same' and kind!='other_pred':u.reg_write(UC_ARM64_REG_X0,OBJ+0x7000);put(OBJ+0x7190,data)
 if scope=='thread':u.reg_write(UC_ARM64_REG_TPIDR_EL0,0xabcdee)
 if scope=='disarmed':put(rw+44,0,4)
 origargs=tuple(u.reg_read(r) for r in [UC_ARM64_REG_X0,UC_ARM64_REG_X1,UC_ARM64_REG_Q0])
 def ret():u.reg_write(UC_ARM64_REG_PC,u.reg_read(UC_ARM64_REG_X30))
 def hook(uc,pc,size,_):
  if pc in (STOP,MAIN+0x54c3cc,MAIN+0x181560,MAIN+0x1f9d30,MAIN+0x181b28,MAIN+0x5540e8):result['end']=pc;uc.emu_stop();return
  if pc==MAIN+0x202450:
   if cancel_lr[0] is None:result['optional']=uc.reg_read(UC_ARM64_REG_X0);uc.emu_stop();return
   value=uc.reg_read(UC_ARM64_REG_X0);assert value==(1<<32)|selected;forms[value&0xffffffff]=False;uc.reg_write(UC_ARM64_REG_PC,cancel_lr[0]);return
  for offset,name in [(0x1700,'original_mega'),(0x1710,'original_add'),(0x1720,'original_cost'),(0x1730,'original_gate'),(0x1740,'original_optional'),(0x1760,'original_other')]:
   if pc==base+offset:
    events.append(name);result['args']=tuple(uc.reg_read(r) for r in [UC_ARM64_REG_X0,UC_ARM64_REG_X1,UC_ARM64_REG_Q0]);uc.emu_stop();return
  if pc==base+0x1750:events.append('original_reason');uc.reg_write(UC_ARM64_REG_X0,8 if kind=='reason8' else 4);ret();return
  if pc==helper:
   events.append('slot_query');assert uc.reg_read(UC_ARM64_REG_X0)==data;ix=uc.reg_read(UC_ARM64_REG_X1);assert ix==selected
   put(uc.reg_read(UC_ARM64_REG_X8),OBJ+0x3000+ix*0x1000 if present else 0);ret()
  elif pc==MAIN+0x234024:
   events.append('predicate');ix=(uc.reg_read(UC_ARM64_REG_X0)-(OBJ+0x3000))//0x1000;uc.reg_write(UC_ARM64_REG_X0,int(forms[ix]));ret()
  elif pc==MAIN+0x556ab0:
   events.append('cleanup');assert uc.reg_read(UC_ARM64_REG_X0)==sp-48;ret()
  elif pc==MAIN+0x202428:
   events.append('cancel');assert uc.reg_read(UC_ARM64_REG_X0)==OBJ;assert uc.reg_read(UC_ARM64_REG_X1)==1;assert read(rw+44,4)==1;cancel_lr[0]=uc.reg_read(UC_ARM64_REG_X30);uc.reg_write(UC_ARM64_REG_X30,MAIN+0x202450);uc.reg_write(UC_ARM64_REG_PC,base+0x1600)
 def intr(uc,num,_):raise AssertionError(('Unexpected SVC',kind,selected,num))
 u.hook_add(UC_HOOK_INTR,intr);u.hook_add(UC_HOOK_CODE,hook);u.emu_start(entry,0,count=4000)
 assert u.reg_read(UC_ARM64_REG_SP)==sp
 for reg,v in saved:assert u.reg_read(reg)==v,(kind,'callee-save',reg)
 if kind=='init_fail':assert read(rw,4)==1 and result['end']==STOP
 elif kind=='other_pred':
  if scope=='match':assert not events and u.reg_read(UC_ARM64_REG_X0)==0
  else:assert events==['original_other'] and result['args']==origargs
 elif kind=='mega':
  assert events.count('cleanup')==1
  if valid and selected<2 and present and before[selected]:
   assert events==['slot_query','predicate','cleanup','cancel'];assert forms[selected] is False;assert forms[1-selected]==before[1-selected];assert read(rw+44,4)==0;assert u.reg_read(UC_ARM64_REG_X0)==1
  else:assert events[-1]=='original_mega' and forms==before
 elif kind in ('reason','reason8'):
  expected=8 if kind=='reason8' else 4
  assert events==['original_reason'] and u.reg_read(UC_ARM64_REG_X0)==expected;assert read(rw+36,4)==(0 if scope in ('component','lr') else expected)
 elif kind=='npcmega':assert events==['original_mega'] and forms==before
 elif kind=='gate':
  if scope in ('match','owner_same'):assert not events and u.reg_read(UC_ARM64_REG_X0)==0,(sha,events,hex(u.reg_read(UC_ARM64_REG_PC)))
  else:assert events==['original_gate']
 elif kind=='optional':
  if scope=='match':assert not events and result['optional']==(1<<32)|1
  else:assert events==['original_optional']
 elif kind=='timer':
  if scope in ('match','owner_same'):assert not events
  else:assert events==['original_add'] and result['args']==origargs
 elif kind=='cost':
  if scope in ('match','owner_same'):assert not events
  else:assert events==['original_cost'] and result['args']==origargs
 passed+=1
for base in [0x7006200000,0x7007200000]:
 for selected,forms,valid,present in [(1,[True,True],True,True),(0,[True,True],True,True),(1,[True,False],True,True),(2,[True,True],True,True),(1,[True,True],False,True),(1,[True,True],True,False)]:case(base,'mega',selected,forms,valid,present)
 case(base,'npcmega')
 for scope in ['match','lr','component','owner_same']:case(base,'gate',scope=scope)
 for scope in ['match','lr','component','thread','disarmed']:case(base,'optional',scope=scope)
 for scope in ['match','lr','component','owner_same']:case(base,'timer',scope=scope)
 for scope in ['match','component','owner_same']:case(base,'cost',scope=scope)
 for scope in ['match','component','owner_same','lr']:case(base,'reason',scope=scope)
 for scope in ['match','thread','disarmed','lr','manual','tick']:case(base,'other_pred',scope=scope)
 case(base,'reason8')
 for mismatch in range(len(CHECKS)):case(base,'init_fail',selected=mismatch)
print('PASS',passed,'multi-wrapper ARM64 cases; SHA256',sha,'; native callees mocked, selected B cancellation leaves A Mega')
