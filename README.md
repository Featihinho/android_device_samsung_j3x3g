<div align="center"><img src="./.github/m3/hero.svg" width="100%" align="top" alt="Galaxy J3 (2016)" /><img src="./.github/m3/specs.svg" width="100%" align="top" alt="Device Specifications" /><a href="https://github.com/Featihinho/OrangeFox-12.1-j3x3g"><img src="./.github/m3/row-rom.svg" width="100%" align="top" alt="OrangeFox R12.0 Build Guide &amp; Releases" /></a></div>

<br />

### Build Instructions

#### 1. Initialize & Sync OrangeFox 12.1
```bash
mkdir -p ~/fox_12.1 && cd ~/fox_12.1
repo init -u https://gitlab.com/OrangeFox/sync.git -b fox_12.1
repo sync -c -j$(nproc) --force-sync --no-clone-bundle --no-tags
```

#### 2. Clone Device Tree, Kernel & Patches
```bash
git clone -b fox_12.1 https://github.com/Featihinho/android_device_samsung_j3x3g.git device/samsung/j3x3g
git clone -b fox_12.1 https://github.com/Featihinho/android_kernel_samsung_j3x3g.git kernel/samsung/j3x3g
git clone https://github.com/Featihinho/OrangeFox-12.1-j3x3g.git /tmp/OrangeFox-12.1-j3x3g
bash /tmp/OrangeFox-12.1-j3x3g/apply-patches.sh "$PWD"
```

#### 3. Start the Build
```bash
source build/envsetup.sh
source device/samsung/j3x3g/fox_j3x3g.sh
lunch twrp_j3x3g-eng
mka recoveryimage
```
