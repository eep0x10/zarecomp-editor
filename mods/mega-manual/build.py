"""Build the small, self-contained MegaManual NSO using ZA Recomp's Zig.

No game data is read or redistributed. Python 3.10+ standard library only.
"""
import argparse
import hashlib
from pathlib import Path
import struct
import subprocess
import tempfile


def build(zig, output):
    source = Path(__file__).parent / 'src/mega_manual.S'
    with tempfile.TemporaryDirectory(prefix='mega-manual-') as work:
        obj = Path(work) / 'mega.o'
        subprocess.run([str(zig), 'cc', '-target', 'aarch64-freestanding-none',
                        '-c', str(source), '-o', str(obj)], check=True)
        elf = obj.read_bytes()
    if elf[:6] != b'\x7fELF\x02\x01':
        raise ValueError('Expected ELF64 little-endian object')
    shoff = struct.unpack_from('<Q', elf, 40)[0]
    size, count, names_index = struct.unpack_from('<HHH', elf, 58)
    sections = [struct.unpack_from('<IIQQQQIIQQ', elf, shoff + i * size) for i in range(count)]
    name_section = sections[names_index]
    names = elf[name_section[4]:name_section[4] + name_section[5]]
    text = None
    for section in sections:
        name = names[section[0]:].split(b'\0', 1)[0]
        if name == b'.rela.text' and section[5]:
            raise ValueError('Unresolved assembly relocations')
        if name == b'.text':
            text = elf[section[4]:section[4] + section[5]]
    if text is None:
        raise ValueError('Missing .text')
    mod0 = struct.unpack_from('<I', text, 4)[0]
    if text[mod0:mod0 + 4] != b'MOD0':
        raise ValueError('Missing MOD0 metadata')
    ro_rva = mod0 + struct.unpack_from('<I', text, mod0 + 4)[0]
    data_end = mod0 + struct.unpack_from('<I', text, mod0 + 8)[0]
    data_rva = data_end & ~0xfff
    if len(text) > ro_rva or ro_rva + 32 > data_rva or not 0 < data_end - data_rva <= 4096:
        raise ValueError('Overlapping module sections')
    rodata = struct.pack('<QQQQ', 12, 0x100, 0, 0)  # DT_INIT and DT_NULL
    data = bytes(data_end - data_rva)
    header = bytearray(256)
    header[:4] = b'NSO0'
    struct.pack_into('<I', header, 12, 0x38)  # section SHA-256, uncompressed
    file_offset = 256
    for index, (rva, blob) in enumerate([(0, text), (ro_rva, rodata), (data_rva, data)]):
        struct.pack_into('<III', header, 0x10 + index * 16, file_offset, rva, len(blob))
        struct.pack_into('<I', header, 0x60 + index * 4, len(blob))
        header[0xa0 + index * 32:0xc0 + index * 32] = hashlib.sha256(blob).digest()
        file_offset += len(blob)
    header[0x40:0x60] = hashlib.sha256(text + rodata + data).digest()
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_bytes(header + text + rodata + data)
    print(f'{output.name}: {output.stat().st_size} bytes, SHA256 {hashlib.sha256(output.read_bytes()).hexdigest()}')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--zig', required=True, type=Path)
    parser.add_argument('--out', type=Path, default=Path(__file__).parent / 'mods/MegaManual/exefs/subsdk9')
    args = parser.parse_args()
    build(args.zig, args.out)
