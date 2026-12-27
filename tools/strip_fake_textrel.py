#!/usr/bin/env python3
import struct, sys

SHT_DYNAMIC = 6
SHT_REL = 9
SHT_RELA = 4
SHF_EXECINSTR = 0x4
DT_NULL = 0
DT_TEXTREL = 0x16
DT_FLAGS = 0x1e
DF_TEXTREL = 0x04

def main():
    if len(sys.argv) != 2:
        sys.exit(f"Usage: {sys.argv[0]} <elf32_so>")
    path = sys.argv[1]
    data = bytearray(open(path, "rb").read())
    assert data[:4] == b"\x7fELF" and data[4] == 1 and data[5] == 1, f"Not ELF32 LE: {path}"

    e_shoff = struct.unpack_from("<I", data, 32)[0]
    e_shentsize, e_shnum = struct.unpack_from("<HH", data, 46)

    exec_ranges = []
    rel_secs = []
    dyn_off = dyn_sz = None

    for i in range(e_shnum):
        off = e_shoff + i * e_shentsize
        sh_name, sh_type, sh_flags, sh_addr, sh_offset, sh_size, sh_link, sh_info, sh_align, sh_entsize = struct.unpack_from("<10I", data, off)
        if (sh_flags & SHF_EXECINSTR) and sh_size > 0:
            exec_ranges.append((sh_addr, sh_addr + sh_size))
        if sh_type in (SHT_REL, SHT_RELA) and sh_size > 0:
            rel_secs.append((sh_type, sh_offset, sh_size, sh_entsize or (8 if sh_type == SHT_REL else 12)))
        if sh_type == SHT_DYNAMIC:
            dyn_off, dyn_sz = sh_offset, sh_size

    assert dyn_off is not None and dyn_sz, f"No SHT_DYNAMIC in {path}"

    exec_relocs = 0
    for stype, roff, rsz, entsz in rel_secs:
        for pos in range(roff, roff + rsz, entsz):
            r_offset = struct.unpack_from("<I", data, pos)[0]
            if any(lo <= r_offset < hi for lo, hi in exec_ranges):
                exec_relocs += 1

    assert exec_relocs == 0, f"REFUSING: {path} has {exec_relocs} REAL executable relocations!"

    entries = [struct.unpack_from("<II", data, o) for o in range(dyn_off, dyn_off + dyn_sz, 8)]
    new_entries = []
    removed = cleared = 0
    for tag, val in entries:
        if tag == DT_TEXTREL:
            removed += 1
            continue
        if tag == DT_FLAGS and (val & DF_TEXTREL):
            val &= ~DF_TEXTREL
            cleared += 1
        new_entries.append((tag, val))
    while len(new_entries) < len(entries):
        new_entries.append((DT_NULL, 0))
    for idx, (tag, val) in enumerate(new_entries):
        struct.pack_into("<II", data, dyn_off + idx * 8, tag, val)

    with open(path, "wb") as fh:
        fh.write(data)
    print(f"[0-TEXTREL OK] {path}: exec_relocs=0 removed_DT_TEXTREL={removed} cleared_DF_TEXTREL={cleared}")

if __name__ == "__main__":
    main()
