# devine-machinery kernel — Xiaomi 13 (fuxi) / SM8550

**Project:** [devine-machinery](https://github.com/devine-machinery)  
**Device:** Xiaomi 13 (`fuxi`)  
**SoC:** Qualcomm SM8550 (Kalama)  
**Base:** Linux **5.15.202** (Android Common Kernel / vendor GKI tree)  
**Release string (`uname -r`):** `5.15.202-devine-machinery`

```
CONFIG_LOCALVERSION="-devine-machinery"
```

## Maintainer

- **Devine Machinery** \<matyxa.belot@gmail.com\>

## Features (devine-machinery)

- Default cpufreq governor: **schedhorizon**
- Governor persistence: `CONFIG_DEVINE_GOVERNOR_PERSIST`
  - persist path: `/mnt/vendor/persist/devine/cpu_governor`
  - sysfs: `/sys/kernel/devine/cpu_governor`
- fuxi product fragment: `arch/arm64/configs/vendor/fuxi_GKI.config`

## Build (inside Android tree)

```bash
# From AOSP / Evolution X top
source build/envsetup.sh
lunch lineage_fuxi-userdebug   # or your lunch target

# optional: switch clean / ksu branch
bash kernel/xiaomi/sm8550/build_kernel.sh switch clean
# bash kernel/xiaomi/sm8550/build_kernel.sh switch ksu

m kernel -j$(nproc)
```

Or full ROM:

```bash
KERNEL_LINE=5.15 bash ~/android/build-fuxi.sh
# or
bash ~/android/build-evox-5.15.sh
```

## Variants

| Variant | Branch | Notes |
|---------|--------|--------|
| clean   | `main` | Production, no KernelSU |
| ksu     | `ksu`  | KernelSU Next + SUSFS (if present) |

```bash
bash build_kernel.sh status
bash build_kernel.sh switch clean
bash build_kernel.sh switch ksu
```

## Related trees

| Tree | Path in Android |
|------|-----------------|
| Kernel | `kernel/xiaomi/sm8550` |
| Modules | `kernel/xiaomi/sm8550-modules` |
| Devicetrees | `kernel/xiaomi/sm8550-devicetrees` |

## License

Linux kernel sources remain under **GPL-2.0** (see `COPYING` / `LICENSES/`).  
devine-machinery product configuration and drivers added in this tree are GPL-2.0-compatible.

## Provenance

Based on the public SM8550 GKI kernel tree used for Xiaomi fuxi device bring-up.  
Product branding, configuration, and additional drivers are maintained by **Devine Machinery**.
