#!/usr/bin/env bash
# OrangeFox ramdisk callback for Samsung Galaxy J3 (2016) SM-J320H (j3x3g / Linux 3.10.65)
set -e

FOX_RAMDISK="$1"
STAGE="$2"

if [ "$STAGE" != "--first-call" ]; then
    echo "[j3x3g-callback] Skipping stage $STAGE (only runs on --first-call)"
    exit 0
fi

if [ -z "$FOX_RAMDISK" ] || [ ! -d "$FOX_RAMDISK" ]; then
    echo "[j3x3g-callback] Invalid FOX_RAMDISK: $FOX_RAMDISK"
    exit 1
fi

echo "[j3x3g-callback] Running ($STAGE) on $FOX_RAMDISK"

# 0. Ensure freshly built recovery shared libs are always synced into ramdisk (relink_libraries is phony and skips incremental updates)
if [ -n "$OUT" ] && [ -d "$OUT/system/lib" ]; then
    for SO in libminuitwrp.so libtwrpmtp-ffs.so libopenaes.so; do
        if [ -f "$OUT/system/lib/$SO" ]; then
            cp -f "$OUT/system/lib/$SO" "$FOX_RAMDISK/system/lib/$SO"
            [ -d "$OUT/recovery/root/system/lib" ] && cp -f "$OUT/system/lib/$SO" "$OUT/recovery/root/system/lib/$SO"
            echo "[j3x3g-callback] Synced fresh $SO into ramdisk"
        fi
    done
fi

# 1. Patch init.rc for 32-bit ARM + real /cache partition + Linux 3.10.65 (no binderfs, no fastboot ffs)
for INIT_RC in "$FOX_RAMDISK/system/etc/init/hw/init.rc" "$FOX_RAMDISK/init.rc"; do
    if [ -f "$INIT_RC" ]; then
        sed -i 's|export LD_LIBRARY_PATH /system/lib64:/vendor/lib64/hw|export LD_LIBRARY_PATH /system/lib:/vendor/lib/hw:/sbin|g' "$INIT_RC"
        sed -i 's|symlink /data/cache /cache|mkdir /cache|g' "$INIT_RC"
        # Remove binderfs lines (Linux 3.10.65 creates /dev/binder, /dev/hwbinder, /dev/vndbinder natively)
        sed -i '/binderfs/d' "$INIT_RC"
        # Do not import logd (Linux 3.10.65 rejects Android 12.1 logd cap_set_proc(), causing 5s crash loop)
        sed -i '/init\.recovery\.logd\.rc/d' "$INIT_RC"
        # Remove duplicate generic sys.usb.configfs=0 and fastboot ffs blocks (handled by init.recovery.sc8830.rc)
        sed -i '/usb-ffs\/fastboot/d; /f_ffs\/aliases adb,fastboot/d' "$INIT_RC"
        python3 - "$INIT_RC" << 'PYEOF'
import sys, re
p = sys.argv[1]
txt = open(p).read()
# Remove generic configfs=0 USB sections so init.recovery.sc8830.rc owns them cleanly
txt = re.sub(r'(?ms)^on (?:fs|property:sys\.usb\.config=[^\n]+) && property:sys\.usb\.configfs=0\n(?:[ \t]+[^\n]*\n)*\n?', '', txt)
# Also remove generic "on fs && property:ro.debuggable=1" that forces sys.usb.config=adb over mtp,adb
txt = re.sub(r'(?ms)^on fs && property:ro\.debuggable=1\n(?:[ \t]+[^\n]*\n)*\n?', '', txt)
open(p, "w").write(txt)
PYEOF
        echo "[j3x3g-callback] Patched $INIT_RC for 32-bit ARM + Linux 3.10.65 + dedicated /cache"
    fi
done

# 1b. Disable logd auto-start (Linux 3.10.65 rejects Android 12.1 logd cap_set_proc(), causing 5s crash loop)
if [ -f "$FOX_RAMDISK/init.recovery.logd.rc" ]; then
    sed -i '/start logd/d' "$FOX_RAMDISK/init.recovery.logd.rc"
    if ! grep -q "disabled" "$FOX_RAMDISK/init.recovery.logd.rc"; then
        sed -i '/service logd/a \    disabled' "$FOX_RAMDISK/init.recovery.logd.rc"
    fi
    echo "[j3x3g-callback] Disabled logd crash-loop in init.recovery.logd.rc"
fi

# 2. Ensure /cache mountpoint exists as a directory (not symlink)
if [ -L "$FOX_RAMDISK/cache" ]; then
    rm -f "$FOX_RAMDISK/cache"
fi
mkdir -p "$FOX_RAMDISK/cache" "$FOX_RAMDISK/efs" "$FOX_RAMDISK/productinfo" "$FOX_RAMDISK/preload" "$FOX_RAMDISK/external_sd" "$FOX_RAMDISK/usb-otg"

# 3. Prune unused Treble/FBE/A/B daemons & bloated desktop tools not used on non-Treble SC8830
PRUNE_BINS=(
    system/bin/vim
    system/bin/htop
    system/bin/openvpn
    system/bin/powertop
    system/bin/lsof
    system/bin/bash
    system/bin/fastbootd
    system/bin/lpdump
    system/bin/lpdumpd
    system/bin/update_engine_sideload
    system/bin/strace
    system/bin/keystore_cli_v2
    system/bin/hwservicemanager
    system/bin/servicemanager
    system/bin/vndservicemanager
    system/bin/vold_prepare_subdirs
    system/bin/android.hardware.health@2.0-service
    system/bin/android.hardware.health@2.1-service
    sbin/vim
    sbin/bash
)
for b in "${PRUNE_BINS[@]}"; do
    if [ -e "$FOX_RAMDISK/$b" ]; then
        rm -f "$FOX_RAMDISK/$b"
    fi
done
rm -f "$FOX_RAMDISK/system/etc/init/servicemanager.rc" \
      "$FOX_RAMDISK/system/etc/init/android.hardware.health@2.0-service.rc" \
      "$FOX_RAMDISK/system/etc/init/android.hardware.health@2.1-service.rc"
rm -rf "$FOX_RAMDISK/system/etc/terminfo" "$FOX_RAMDISK/etc/terminfo" "$FOX_RAMDISK/system/usr/share/vim" \
       "$FOX_RAMDISK/FFiles/OF_avb10" "$FOX_RAMDISK/FFiles/OF_avb20" "$FOX_RAMDISK/FFiles/OF_verity_crypt" \
       "$FOX_RAMDISK/FFiles/OF_Dynamic" "$FOX_RAMDISK/FFiles/Tools/system_sar_mount"

# 3b. Garbage-collect strictly unreferenced orphan .so libraries via ELF DT_NEEDED graph
python3 - "$FOX_RAMDISK" << 'PYEOF'
import os, sys, subprocess, collections

root = sys.argv[1]
readelf = "/root/fox_12.1/prebuilts/gcc/linux-x86/arm/arm-linux-androideabi-4.9/bin/arm-linux-androideabi-readelf"
if not os.path.exists(readelf):
    sys.exit(0)

def needed(p):
    try:
        out = subprocess.check_output([readelf, "-d", p], stderr=subprocess.DEVNULL).decode(errors="ignore")
    except Exception:
        return []
    res = []
    for line in out.splitlines():
        if "(NEEDED)" in line and "[" in line:
            res.append(line.split("[", 1)[1].split("]", 1)[0])
    return res

lib_map = {}
for d in ("system/lib", "vendor/lib", "vendor/lib/hw", "sbin"):
    full = os.path.join(root, d)
    if not os.path.isdir(full):
        continue
    for fn in os.listdir(full):
        fp = os.path.join(full, fn)
        if fn.endswith(".so") and os.path.exists(fp):
            lib_map[fn] = fp

seeds = []
for d in ("system/bin", "sbin", "vendor/bin", "vendor/bin/hw"):
    full = os.path.join(root, d)
    if not os.path.isdir(full):
        continue
    for fn in os.listdir(full):
        fp = os.path.join(full, fn)
        if os.path.isfile(fp) and not os.path.islink(fp):
            seeds.append(fp)

# Always retain core libc/linker runtime libs
keep = {"libc.so", "libm.so", "libdl.so", "libstdc++.so", "libc++.so", "liblog.so", "libselinux.so", "libz.so"}
used = set(keep)
q = collections.deque(seeds + [lib_map[k] for k in keep if k in lib_map])
while q:
    p = q.popleft()
    for lib in needed(p):
        if lib not in used and lib in lib_map:
            used.add(lib)
            q.append(lib_map[lib])

removed = 0
saved = 0
for fn, fp in list(lib_map.items()):
    if fn not in used and not os.path.islink(fp):
        saved += os.path.getsize(fp)
        os.remove(fp)
        removed += 1
print(f"[j3x3g-callback] Pruned {removed} orphan .so libraries ({saved/1048576:.2f} MiB uncompressed)")
PYEOF

# 4. Compile native Linux 3.10.65 policyvers=28 SELinux policy (xperm-stripped)
# Samsung Linux 3.10.65 avtab_read_item uses pre-upstream 1-byte avtab_operation for v30,
# which rejects AOSP 12.1 2-byte xperms in v30 policies! policyvers=28 loads 100% cleanly.
SEPOLICY_CONF="${OUT}/obj/ETC/sepolicy.recovery_intermediates/sepolicy.recovery.conf"
CHECKPOLICY_BIN="/root/fox_12.1/out/host/linux-x86/bin/checkpolicy"
V28_BUILDER="/root/fox_12.1/device/samsung/j3x3g/build_sepolicy_v28.py"
if [ -f "$SEPOLICY_CONF" ] && [ -x "$CHECKPOLICY_BIN" ] && [ -f "$V28_BUILDER" ]; then
    python3 "$V28_BUILDER" "$CHECKPOLICY_BIN" "$SEPOLICY_CONF" "${OUT}/sepolicy.recovery.v28.conf" "$FOX_RAMDISK/sepolicy"
else
    echo "[j3x3g-callback] WARNING: could not rebuild policyvers=28 sepolicy (conf=$SEPOLICY_CONF)" >&2
fi

echo "[j3x3g-callback] Done."
