from pathlib import Path
import argparse,sys,struct,hashlib,math
p=argparse.ArgumentParser(description='Offline timer zero-recovery regression tests; native SetGauge is mocked.');p.add_argument('--artifact',type=Path,default=Path(__file__).resolve().parent.parent/'mods/MegaManual/exefs/subsdk9');p.add_argument('--deps',type=Path,default=Path(__file__).with_name('test-deps'));a=p.parse_args();sys.path.insert(0,str(a.deps))
from unicorn import *
from unicorn.arm64_const import *
M=0x7000000000;O=0x8100000000;S=0x8000000000;STOP=0x8200000000
raw=a.artifact.read_bytes();fo,_,sz=struct.unpack_from('<III',raw,16);code=raw[fo:fo+sz];passed=0
cases=[('zero',0.,100.,'player',2,1),('positive',40.,100.,'player',2,0),('zero_max',0.,0.,'player',2,0),('negative_max',0.,-1.,'player',1,0),('nan_max',0.,float('nan'),'player',1,0),('nan_current',float('nan'),100.,'player',1,0),('npc',0.,100.,'npc',1,0),('other_caller',0.,100.,'other',1,0),('negative_zero',-0.,100.,'player',2,1)]
for B in [0x7006200000,0x7007200000]:
 for name,current,maximum,scope,repeats,expected_setters in cases:
  u=Uc(UC_ARCH_ARM64,UC_MODE_ARM);u.mem_map(M,0x1000000);u.mem_map(B,0x5000);u.mem_write(B,code);u.mem_map(O,0x3000);u.mem_map(S,0x10000);u.mem_map(STOP,0x1000);rw=B+0x3000;sp=S+0x8000;events=[]
  u.mem_write(O+0x190,struct.pack('<Q',O+0x1000));u.mem_write(rw+64,struct.pack('<Q',O+0x2000 if scope=='npc' else O+0x1000));u.mem_write(O+0x1a8,struct.pack('<ff',current,maximum));u.reg_write(UC_ARM64_REG_SP,sp);u.reg_write(UC_ARM64_REG_X0,O);u.reg_write(UC_ARM64_REG_X1,0);u.reg_write(UC_ARM64_REG_Q0,0x123456789abcdef);u.reg_write(UC_ARM64_REG_X30,STOP if scope=='other' else M+0x1f9d30)
  saved=[(UC_ARM64_REG_X19,19),(UC_ARM64_REG_X20,20),(UC_ARM64_REG_X21,21),(UC_ARM64_REG_X22,22),(UC_ARM64_REG_X29,29)]
  for reg,val in saved:u.reg_write(reg,val)
  args0=tuple(u.reg_read(r) for r in (UC_ARM64_REG_X0,UC_ARM64_REG_X1,UC_ARM64_REG_Q0));lr=u.reg_read(UC_ARM64_REG_X30)
  def hook(uc,pc,size,_):
   if pc in (STOP,M+0x1f9d30):uc.emu_stop();return
   if pc==B+0x1710:
    events.append('original');assert tuple(uc.reg_read(r) for r in (UC_ARM64_REG_X0,UC_ARM64_REG_X1,UC_ARM64_REG_Q0))==args0;uc.emu_stop();return
   if pc==M+0x200444:
    events.append('setter');assert uc.reg_read(UC_ARM64_REG_X0)==O
    value=struct.unpack('<f',struct.pack('<I',uc.reg_read(UC_ARM64_REG_Q0)&0xffffffff))[0];assert value==maximum and value>0
    uc.mem_write(O+0x1a8,struct.pack('<f',value));uc.reg_write(UC_ARM64_REG_X0,0xdeadbeef);uc.reg_write(UC_ARM64_REG_PC,uc.reg_read(UC_ARM64_REG_X30))
  u.hook_add(UC_HOOK_CODE,hook)
  for _ in range(repeats):
   u.emu_start(B+0x1c00,0,count=500);assert u.reg_read(UC_ARM64_REG_SP)==sp;assert u.reg_read(UC_ARM64_REG_X30)==lr;assert u.reg_read(UC_ARM64_REG_X0)==O
   for reg,val in saved:assert u.reg_read(reg)==val
  assert events.count('setter')==expected_setters,(name,events)
  recovered=struct.unpack('<I',u.mem_read(rw+88,4))[0];assert recovered==expected_setters
  after=struct.unpack('<f',u.mem_read(O+0x1a8,4))[0]
  if expected_setters:assert after==maximum
  elif math.isnan(current):assert math.isnan(after)
  else:assert after==current
  assert events.count('original')==(repeats if scope!='player' else 0)
  passed+=1
print('PASS',passed,'timer recovery ARM64 cases;',hashlib.sha256(raw).hexdigest(),'; native SetGauge mocked; repeated ticks recover only once')
