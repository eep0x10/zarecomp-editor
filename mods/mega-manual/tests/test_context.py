from pathlib import Path
import sys,struct,hashlib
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
M=0x7000000000;S=0x8000000000;O=0x8100000000;STOP=0x8200000000;T=0xabcdef;CONT=M+0xf00100
raw=args.artifact.read_bytes();fo,_,sz=struct.unpack_from('<III',raw,16);code=raw[fo:fo+sz];passed=0
for B in [0x7006200000,0x7007200000]:
 for mode in ['player','wrong_owner','wrong_lr','nested_same','nested_foreign','foreign_entry','prior_same_wrong_owner']:
  u=Uc(UC_ARCH_ARM64,UC_MODE_ARM);u.mem_map(M,0x1000000);u.mem_map(B,0x5000);u.mem_write(B,code);u.mem_map(S,0x10000);u.mem_map(O,0x4000);u.mem_map(STOP,0x1000);rw=B+0x3000;sp=S+0x8000
  def put(a,v,n=8):u.mem_write(a,v.to_bytes(n,'little'))
  def get(a,n=8):return int.from_bytes(u.mem_read(a,n),'little')
  put(O+0x190,O+0x1000);put(O+0x2190,O+0x3000);put(rw+64,O+0x1000)
  prior=(1,T if mode=='prior_same_wrong_owner' else 0xfeed) if mode in ('foreign_entry','prior_same_wrong_owner') else (0,0x1234)
  put(rw+72,prior[0],4);put(rw+80,prior[1]);u.reg_write(UC_ARM64_REG_SP,sp);u.reg_write(UC_ARM64_REG_X0,O+0x2000 if mode in ('wrong_owner','prior_same_wrong_owner') else O);u.reg_write(UC_ARM64_REG_X19,0xdead0000);u.reg_write(UC_ARM64_REG_X29,29);u.reg_write(UC_ARM64_REG_TPIDR_EL0,T)
  entrylr=STOP if mode=='wrong_lr' else M+0x5540e8;u.reg_write(UC_ARM64_REG_X30,entrylr);stage=[0];outerret=[None];calls=[]
  def ctx():return(get(rw+72,4),get(rw+80))
  def ret():u.reg_write(UC_ARM64_REG_PC,u.reg_read(UC_ARM64_REG_X30))
  def hook(uc,pc,size,_):
   if pc in (STOP,M+0x5540e8):uc.emu_stop();return
   if pc==B+0x1750:
    calls.append('native')
    if stage[0]==1:
     assert ctx()==((1,T) if mode=='nested_foreign' else (0,T)),(mode,'nested-active',ctx());uc.reg_write(UC_ARM64_REG_X0,8);ret();return
    expect=(1,T) if mode in ('player','nested_same','nested_foreign') else prior if mode=='foreign_entry' else (0,prior[1])
    assert ctx()==expect,(mode,'during',ctx(),expect)
    if mode.startswith('nested_'):
     outerret[0]=uc.reg_read(UC_ARM64_REG_X30);stage[0]=1;uc.reg_write(UC_ARM64_REG_X0,O+0x2000);uc.reg_write(UC_ARM64_REG_X30,CONT);uc.reg_write(UC_ARM64_REG_TPIDR_EL0,T+1 if mode=='nested_foreign' else T);uc.reg_write(UC_ARM64_REG_PC,B+0x1800);return
    uc.reg_write(UC_ARM64_REG_X0,8);ret();return
   if pc==CONT:
    assert ctx()==(1,T),(mode,'nested-restored',ctx());uc.reg_write(UC_ARM64_REG_TPIDR_EL0,T);stage[0]=2;uc.reg_write(UC_ARM64_REG_X0,8);uc.reg_write(UC_ARM64_REG_PC,outerret[0]);return
  u.hook_add(UC_HOOK_CODE,hook);u.emu_start(B+0x1800,0,count=1000)
  assert ctx()==prior,(mode,'final',ctx(),prior);assert u.reg_read(UC_ARM64_REG_X0)==8;assert u.reg_read(UC_ARM64_REG_X19)==0xdead0000;assert u.reg_read(UC_ARM64_REG_X29)==29;assert u.reg_read(UC_ARM64_REG_SP)==sp;assert len(calls)==(2 if mode.startswith('nested_') else 1)
  assert get(rw+36,4)==(0 if mode in ('wrong_owner','wrong_lr','prior_same_wrong_owner') else 8)
  passed+=1
print('PASS',passed,'context/nested-thread ARM64 cases;',hashlib.sha256(raw).hexdigest(),'; native gate mocked; result8 preserved')
