<div align="center">
  <h1>OrangeFox Recovery 12.1</h1>
  <p><strong>Device Tree for Samsung Galaxy J3 (2016) — SM-J320H (<code>j3x3g</code>)</strong></p>

<p>
  <img src="https://img.shields.io/badge/OrangeFox-R12.0_(fox__12.1)-FF6F00?style=for-the-badge" alt="OrangeFox 12.1" />
  <img src="https://img.shields.io/badge/Kernel-Linux_3.10.65-43A047?style=for-the-badge&logo=linux&logoColor=white" alt="Linux 3.10.65" />
</p>
</div>

---

### Device Specifications

| Component | Specification |
| :--- | :--- |
| **Model** | Samsung Galaxy J3 (2016) — `SM-J320H` (`j3x3g`) |
| **SoC** | Spreadtrum SC8830 (Quad-core 1.3 GHz Cortex-A7, 32-bit ARM) |
| **Display** | 5.0" 720×1280 Super AMOLED |
| **RAM** | 1.5 GB |
| **Kernel** | Linux 3.10.65 |

---

### Build

```bash
# 1. Sync OrangeFox 12.1
repo init -u https://gitlab.com/OrangeFox/sync.git -b fox_12.1
repo sync -c -j$(nproc) --force-sync --no-clone-bundle --no-tags

# 2. Clone device tree, kernel & patches
git clone -b fox_12.1 https://github.com/ReQoRB/android_device_samsung_j3x3g.git device/samsung/j3x3g
git clone -b fox_12.1 https://github.com/ReQoRB/android_kernel_samsung_j3x3g.git kernel/samsung/j3x3g
git clone https://github.com/ReQoRB/OrangeFox-12.1-j3x3g.git /tmp/OrangeFox-12.1-j3x3g
bash /tmp/OrangeFox-12.1-j3x3g/apply-patches.sh "$PWD"

# 3. Build
source build/envsetup.sh
source device/samsung/j3x3g/fox_j3x3g.sh
lunch twrp_j3x3g-eng
mka recoveryimage
```
