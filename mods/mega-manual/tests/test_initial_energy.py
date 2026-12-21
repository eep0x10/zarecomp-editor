"""Command-only initial energy: ARM64 flow with native party/gauge helpers mocked."""
from pathlib import Path
import argparse
import hashlib
import math
import struct
import sys

p = argparse.ArgumentParser(description=__doc__)
p.add_argument('--artifact', type=Path, default=Path(__file__).resolve().parent.parent / 'mods/MegaManual/exefs/subsdk9')
p.add_argument('--deps', type=Path, default=Path(__file__).with_name('test-deps'))
a = p.parse_args()
sys.path.insert(0, str(a.deps))
from unicorn import Uc, UC_ARCH_ARM64, UC_MODE_ARM, UC_HOOK_CODE
from unicorn.arm64_const import *

raw = a.artifact.read_bytes()
fo, _, size = struct.unpack_from('<III', raw, 16)
code = raw[fo:fo + size]
M, O, S, STOP = 0x7000000000, 0x8100000000, 0x8000000000, 0x8200000000
# name, current, maximum, selected, valid-party, present, player, mega, setter
cases = [
    ('empty', 0., 100., 1, True, True, True, False, True),
    ('partial', 25., 100., 1, True, True, True, False, True),
    ('full', 100., 100., 1, True, True, True, False, False),
    ('overfull', 110., 100., 1, True, True, True, False, False),
    ('npc', 0., 100., 1, True, True, False, False, False),
    ('invalid-party', 0., 100., 1, False, True, True, False, False),
    ('sentinel', 0., 100., 2, True, True, True, False, False),
    ('out-of-range', 0., 100., 3, True, True, True, False, False),
    ('null-slot', 0., 100., 1, True, False, True, False, False),
    ('zero-max', 0., 0., 1, True, True, True, False, False),
    ('negative-max', 0., -1., 1, True, True, True, False, False),
    ('nan-max', 0., float('nan'), 1, True, True, True, False, False),
    ('infinite-max', 0., float('inf'), 1, True, True, True, False, False),
    ('nan-current', float('nan'), 100., 1, True, True, True, False, False),
    ('infinite-current', float('-inf'), 100., 1, True, True, True, False, False),
    ('already-mega', 0., 100., 1, True, True, True, True, False),
]
passed = 0
for B in [0x7006200000, 0x7007200000]:
    for name, current, maximum, selected, valid, present, player, mega, setter in cases:
        u = Uc(UC_ARCH_ARM64, UC_MODE_ARM)
        for at, length in [(M, 0x1000000), (O, 0x6000), (S, 0x10000), (STOP, 0x1000), (B, 0x5000)]:
            u.mem_map(at, length)
        u.mem_write(B, code)
        def put(at, value, width=8):
            u.mem_write(at, value.to_bytes(width, 'little'))
        data, vt, helper, sp = O + 0x1000, O + 0x2000, M + 0xf00000, S + 0x8000
        put(O + 0x190, data)
        put(data, vt)
        put(vt + 0x90, helper)
        put(data + 0x68, int(valid), 1)
        put(data + 0x60, 2, 1)
        put(data + 0xd0, selected, 1)
        u.mem_write(O + 0x1a8, struct.pack('<ff', current, maximum))
        lr = M + 0x54c3cc if player else STOP
        for reg, value in [(UC_ARM64_REG_SP, sp), (UC_ARM64_REG_X0, O), (UC_ARM64_REG_X30, lr)]:
            u.reg_write(reg, value)
        saved = [(reg, index + 19) for index, reg in enumerate([
            UC_ARM64_REG_X19, UC_ARM64_REG_X20, UC_ARM64_REG_X21, UC_ARM64_REG_X22,
            UC_ARM64_REG_X23, UC_ARM64_REG_X24, UC_ARM64_REG_X25, UC_ARM64_REG_X26, UC_ARM64_REG_X29])]
        for reg, value in saved:
            u.reg_write(reg, value)
        events = []
        def ret():
            u.reg_write(UC_ARM64_REG_PC, u.reg_read(UC_ARM64_REG_X30))
        def hook(uc, pc, size, _):
            if pc == helper:
                assert uc.reg_read(UC_ARM64_REG_X1) == selected
                put(uc.reg_read(UC_ARM64_REG_X8), O + 0x3000 if present else 0)
                ret()
            elif pc == M + 0x234024:
                uc.reg_write(UC_ARM64_REG_X0, int(mega))
                ret()
            elif pc == M + 0x556ab0:
                events.append('cleanup')
                ret()
            elif pc == M + 0x200444:
                events.append('setter')
                assert uc.reg_read(UC_ARM64_REG_X0) == O
                value = struct.unpack('<f', struct.pack('<I', uc.reg_read(UC_ARM64_REG_Q0) & 0xffffffff))[0]
                assert value == maximum
                uc.mem_write(O + 0x1a8, struct.pack('<f', value))
                # Exercise caller-save clobbering by the native setter.
                uc.reg_write(UC_ARM64_REG_X0, 0xdeadbeef)
                uc.reg_write(UC_ARM64_REG_NZCV, 0xf0000000)
                ret()
            elif pc == B + 0x1700:
                events.append('original')
                assert uc.reg_read(UC_ARM64_REG_X0) == O
                # The actual eligibility gate remains authoritative, even after filling.
                uc.reg_write(UC_ARM64_REG_X0, 0)
                uc.emu_stop()
            elif pc == M + 0x202428:
                events.append('cancel')
                uc.emu_stop()
        u.hook_add(UC_HOOK_CODE, hook)
        u.emu_start(B + 0x1000, 0, count=1500)
        assert events.count('setter') == int(setter), (name, events)
        assert events[-1] == ('cancel' if mega else 'original'), (name, events)
        if not mega:
            assert u.reg_read(UC_ARM64_REG_SP) == sp
            assert u.reg_read(UC_ARM64_REG_X30) == lr
            for reg, value in saved:
                assert u.reg_read(reg) == value, (name, reg)
        after = struct.unpack('<f', u.mem_read(O + 0x1a8, 4))[0]
        expected = maximum if setter else current
        assert (math.isnan(after) and math.isnan(expected)) or after == expected, name
        passed += 1
print('PASS', passed, 'command initial-energy ARM64 cases;', hashlib.sha256(raw).hexdigest(), '; native helpers mocked')
