#!/usr/bin/env python3
import hashlib
import os
import re
import struct
import subprocess
import sys
import tempfile

XPERM_CONF_RE = re.compile(r"(?ms)^\s*(?:allow|dontaudit|auditallow|neverallow)xperm\b[^;]*;")
XPERM_CIL_RE = re.compile(r"\((?:allowx|dontauditx|auditallowx|neverallowx)\b")


def strip_cil_xperms(raw):
    out_chars = []
    i, n = 0, len(raw)
    count = 0
    while i < n:
        if raw[i] == "(" and XPERM_CIL_RE.match(raw, i):
            depth = 0
            while i < n:
                ch = raw[i]
                if ch == "(":
                    depth += 1
                elif ch == ")":
                    depth -= 1
                    if depth == 0:
                        i += 1
                        break
                i += 1
            count += 1
        else:
            out_chars.append(raw[i])
            i += 1
    return "".join(out_chars), count


def verify_v28(out_bin):
    blob = open(out_bin, "rb").read()
    magic = struct.unpack("<I", blob[:4])[0]
    if magic != 0xF97CFF8C:
        raise RuntimeError(f"Invalid SELinux magic: {magic:#x}")
    str_len = struct.unpack("<I", blob[4:8])[0]
    vers_off = 8 + str_len
    vers = struct.unpack("<I", blob[vers_off:vers_off + 4])[0]
    if vers != 28:
        raise RuntimeError(f"Expected policyvers=28, got {vers}")
    sha = hashlib.sha256(blob).hexdigest()
    return len(blob), vers, sha


def build_from_cil(secilc_bin, out_bin, cil_files):
    os.makedirs(os.path.dirname(os.path.abspath(out_bin)), exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="sepolicy_v28_cil_") as td:
        cleaned_cils = []
        total_stripped = 0
        for idx, p in enumerate(cil_files):
            raw = open(p, "r", encoding="utf-8", errors="replace").read()
            cleaned, cnt = strip_cil_xperms(raw)
            total_stripped += cnt
            dst = os.path.join(td, f"{idx:02d}_{os.path.basename(p)}")
            with open(dst, "w", encoding="utf-8") as f:
                f.write(cleaned)
            cleaned_cils.append(dst)

        cmd = [
            secilc_bin, "-m", "-M", "true", "-G", "-N", "-c", "28",
            *cleaned_cils, "-o", out_bin, "-f", "/dev/null",
        ]
        subprocess.run(cmd, check=True)

    size, vers, sha = verify_v28(out_bin)
    print(f"[SEPOLICY_V28_CIL] Stripped {total_stripped} CIL xperm exprs -> {out_bin} ({size} B, policyvers={vers}, sha256={sha[:16]}...)")


def build_from_conf(checkpolicy_bin, in_conf, out_conf, out_bin):
    if not os.path.isfile(in_conf):
        alt_conf = in_conf.replace("sepolicy_intermediates/policy.conf", "sepolicy_neverallows_intermediates/policy.conf")
        if os.path.isfile(alt_conf):
            in_conf = alt_conf
    raw = open(in_conf, "r", encoding="utf-8", errors="replace").read()
    matches = XPERM_CONF_RE.findall(raw)
    cleaned = XPERM_CONF_RE.sub("", raw)

    os.makedirs(os.path.dirname(os.path.abspath(out_conf)), exist_ok=True)
    os.makedirs(os.path.dirname(os.path.abspath(out_bin)), exist_ok=True)
    with open(out_conf, "w", encoding="utf-8") as f:
        f.write(cleaned)

    cmd = [checkpolicy_bin, "-M", "-c", "28", "-o", out_bin, out_conf]
    subprocess.run(cmd, check=True)

    size, vers, sha = verify_v28(out_bin)
    print(f"[SEPOLICY_V28] Stripped {len(matches)} xperm rules -> {out_bin} ({size} B, policyvers={vers}, sha256={sha[:16]}...)")


def main():
    if len(sys.argv) >= 5 and sys.argv[1] == "--cil":
        build_from_cil(sys.argv[2], sys.argv[3], sys.argv[4:])
    elif len(sys.argv) == 5:
        build_from_conf(sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4])
    else:
        print(
            f"Usage:\n  {sys.argv[0]} --cil <secilc_bin> <out_sepolicy_v28> <cil1> [cil2 ...]\n"
            f"  {sys.argv[0]} <checkpolicy_bin> <in_policy.conf> <out_clean.conf> <out_sepolicy_v28>",
            file=sys.stderr,
        )
        sys.exit(2)


if __name__ == "__main__":
    main()
