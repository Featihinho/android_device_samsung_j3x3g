# OrangeFox Recovery 12.1 Device Tree — Samsung Galaxy J3 (2016) (`j3x3g`)

<div align="center">
  <img src="https://img.shields.io/badge/OrangeFox-R12.0_(fox__12.1)-FF6F00?style=for-the-badge" alt="OrangeFox 12.1" />
  <img src="https://img.shields.io/badge/Device-SM--J320H_(j3x3g)-1976D2?style=for-the-badge" alt="SM-J320H" />
  <img src="https://img.shields.io/badge/SoC-Spreadtrum_SC8830-455A64?style=for-the-badge" alt="SC8830" />
  <img src="https://img.shields.io/badge/Kernel-Linux_3.10.65-388E3C?style=for-the-badge&logo=linux&logoColor=white" alt="Linux 3.10.65" />
</div>

---

## Device Specifications

| Specification | Details |
| :--- | :--- |
| **Device** | Samsung Galaxy J3 (2016) — `SM-J320H` (`j3x3g`) |
| **SoC / Platform** | Spreadtrum SC8830 (SharkLS), Quad-Core 1.3 GHz ARM Cortex-A7 (`armv7-a-neon`) |
| **RAM** | 1.5 GB (1.4 GB usable) |
| **Display** | 5.0" 720×1280 Super AMOLED (`/dev/graphics/fb0`, `RGBX_8888`, single-buffered) |
| **Touchscreen** | `ist30xxc` (`/dev/input/event3`) |
| **Flashlight / PMIC** | SM5701 (`leds-sm5701`, `/sys/class/leds/movie`, capped at 70 mA torch level) |
| **Kernel** | Linux 3.10.65 (non-Treble, non-A/B, non-Dynamic, non-AVB, legacy non-ConfigFS USB Gadget) |
| **Recovery Partition** | `16.0 MiB` (`16,777,216` bytes) — Samsung DHTB v1 signed + `SEANDROIDENFORCE` + 660B signature slot |
| **Maintainer** | [ReQo](https://github.com/ReQoRB) |

---

## Key Engineering Highlights

- **Fits `16.0 MiB` `RECOVERY` Partition (`15.95 MiB` DHTB-signed):**
  - Minimal recovery Linux 3.10.65 `Image` (`6.49 MiB`, built with `arm-linux-androidkernel-` `ld.bfd` and `-fno-pic`) + LZMA-9 ramdisk compression.
  - Zero missing shared libraries (`134/134` ELF binaries verified via `DT_NEEDED`).
- **Samsung U-Boot DHTB Packaging (`bootimg.mk` + `dhtb_sign.py`):**
  - Produces a ready-to-flash DHTB-signed `recovery.img` (`512B DHTB header + ANDROID! v0+DT + SEANDROIDENFORCE\xff\xff\xff\xff + 660B zero slot`), Odin `ustar` `.tar`, and signed OrangeFox `.zip`.
- **Linux 3.10.65 + Android 12.1 Userspace Compatibility:**
  - Native `policyvers=28` SELinux policy builder (`build_sepolicy_v28.py`, strips v30 xperms incompatible with Samsung 3.10.65 `avtab_read_item`).
  - Sync FunctionFS fallback in `adbd` (`sys.usb.ffs.aio_compat=1`) delivering ~25 MB/s `adb push`, ~19 MB/s `adb pull`, and full `minadbd` ADB Sideload.
  - Legacy `/dev/mtp_usb` exclusive-open fix (`04e8:6860` MTP + ADB with zero driver errors).
  - Non-fatal BCB handling on `reboot recovery` (Samsung SC8830 uses `sec_reboot_notifier` without a `/misc` partition).
- **Hardware & UI Polish:**
  - True `RGBX_8888` color pipeline across PNG, SVG, fills, and screenshots (fixes `sprdfb` inverted `vi.red.offset=16`).
  - Full `ist30xxc` touchscreen tap/drag/scroll fixes (`ABS_MT_PRESSURE=0` handling, MT-B stateful axis retention, `33ms` drag timer, `accelerometer_sensor` blacklisted).
  - Physical Home button (`KEY_HOMEPAGE=172`) screen wake, on-screen navbar/gesture pill disabled (hardware keys), 50% default brightness, 120s screen timeout, cool 70 mA SM5701 torch LED.
  - Full feature set included: all 14 OrangeFox fonts (`GoogleSans`, `FiraCode`, etc.), App Manager (`aapt`), full NTFS (`ntfs-3g`/`mkfs.ntfs`/`fsck.ntfs`), in-kernel `exfat`/`vfat`/`ext4`, `nano`, updated `magiskboot` (Magisk v31.1), `openaes` encrypted backups, and AromaFM.

---

## Partition Layout (Verified from PIT)

| Mount Point | Filesystem | Block Path (`/dev/block/platform/sdio_emmc/by-name/`) | Notes |
| :--- | :--- | :--- | :--- |
| `/boot` | `emmc` | `KERNEL` (16 MiB) | Backup & Flashable |
| `/recovery` | `emmc` | `RECOVERY` (16 MiB) | Backup & Flashable (DHTB) |
| `/system` | `ext4` | `SYSTEM` (2048 MiB) | Backup, Wipe & System Image |
| `/cache` | `ext4` | `CACHE` (200 MiB) | Dedicated real partition |
| `/data` | `ext4` | `userdata` (`length=-16384`) | Unencrypted (`non-FBE`) |
| `/efs` | `ext4` | `efs` (20 MiB) | IMEI / NVRAM backup |
| `/productinfo` | `ext4` | `prodnv` (5 MiB) | Backup |
| `/preload` | `ext4` | `HIDDEN` (40 MiB) | Backup |
| `/external_sd` | `auto` | `/dev/block/mmcblk1p1` | FAT32 / exFAT / NTFS / ext4 |
| `/usb-otg` | `auto` | `/dev/block/sda1` | FAT32 / exFAT / NTFS / ext4 |

---

## Build Instructions

### 1. Sync OrangeFox `fox_12.1`
```bash
mkdir -p ~/fox_12.1 && cd ~/fox_12.1
repo init -u https://gitlab.com/OrangeFox/sync.git -b fox_12.1
repo sync -c -j$(nproc) --force-sync --no-clone-bundle --no-tags
```

### 2. Clone Device Tree & Kernel Source
```bash
git clone -b fox_12.1 https://github.com/ReQoRB/android_device_samsung_j3x3g.git device/samsung/j3x3g
git clone -b fox_12.1 https://github.com/ReQoRB/android_kernel_samsung_j3x3g.git kernel/samsung/j3x3g
```

### 3. Apply Required Compatibility Patches
```bash
git clone https://github.com/ReQoRB/OrangeFox-12.1-j3x3g.git /tmp/OrangeFox-12.1-j3x3g
bash /tmp/OrangeFox-12.1-j3x3g/apply-patches.sh "$PWD"
```

### 4. (Optional) Rebuild Recovery Kernel `Image`
> A prebuilt recovery `Image` compiled from `ReQoRB/android_kernel_samsung_j3x3g` (`fox_12.1`) is already included at `device/samsung/j3x3g/prebuilt/Image`.
```bash
make -C kernel/samsung/j3x3g O=/tmp/kout ARCH=arm \
  CROSS_COMPILE="$PWD/prebuilts/gcc/linux-x86/arm/arm-linux-androideabi-4.9/bin/arm-linux-androidkernel-" \
  KCFLAGS="-mno-android -fno-pic" j3x3g-fox-safe_defconfig
make -C kernel/samsung/j3x3g O=/tmp/kout ARCH=arm \
  CROSS_COMPILE="$PWD/prebuilts/gcc/linux-x86/arm/arm-linux-androideabi-4.9/bin/arm-linux-androidkernel-" \
  KCFLAGS="-mno-android -fno-pic" -j$(nproc) Image
cp /tmp/kout/arch/arm/boot/Image device/samsung/j3x3g/prebuilt/Image
```

### 5. Build OrangeFox Recovery
```bash
source build/envsetup.sh
source device/samsung/j3x3g/fox_j3x3g.sh
lunch twrp_j3x3g-eng
mka recoveryimage
```

Outputs will be generated in `out/target/product/j3x3g/`:
- `OrangeFox-R12.0-Unofficial-j3x3g.img` (DHTB-signed recovery image)
- `OrangeFox-R12.0-Unofficial-j3x3g.img.tar` (Odin flashable `.tar`)
- `OrangeFox-R12.0-Unofficial-j3x3g.zip` (Signed recovery installer `.zip`)

---

## Credits
- **OrangeFox Recovery Team** (MrYacha, fordownloads, DarthJabba9)
- **TeamWin Recovery Project (TWRP)**
- **ReQo** — Device tree, kernel adaptation & maintenance
