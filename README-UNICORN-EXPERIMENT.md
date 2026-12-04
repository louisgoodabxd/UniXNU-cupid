# Unicorn iOS 27 kernel experiment

This branch changes the iOS 27 reference build to an experimental Xiaomi 12S Pro (unicorn, SM8475) **kernel-only** configuration. It does not produce a bootable or flashable image. Never use the retained cupid firmware, payload, userdata configuration or scripts for unicorn.

The target profile is iPhone17,2 iOS 27.0.1 build 24A446. The profile builds public XNU 12377.121.6 while the original kernelcache is XNU 13432.2.10; `--allow-missing` permits unresolved mappings. Check `kernel.json` for `mapping_complete`, stubs and missing entries. A successful job does not establish boot or device support. The reference build had 29 stub targets and 2 missing targets.

The pinned public SM8475 source is a research build dependency, **not a device support claim**. Its CPU classification and PSCI assumptions require independent verification. The skeleton DTS inherits its resources and must not be used for firmware, ADT generation or boot. Memory ownership, CPU/PAuth/4 KiB gates, Gunyah behavior, DarwinBoot ABI, firmware, display pitch/format and runtime are unverified on this phone. UFS, display, GPU and input are not implemented by this configuration. Do not use cupid's userdata geometry, UFS runtime, framebuffer probe or boot arguments.

Known porting work: adapt and validate SM8475 UFS/SMMU, its block and root policy against XNU 12377 and iOS 27; establish a safe boot-time memory map and DarwinBoot ABI; implement panel and input support; address every unresolved prelink target. Earlier community iOS16 and Darwin24 drivers are separate implementations requiring API and ABI porting, not drop-in components. No device boot or write was performed.

Run the manual `Experimental unicorn iOS 27 kernel build` workflow from this branch. Logs and `kernel.json` must be reviewed along with the artifact. The output includes prelinked Apple-derived data; the temporary workflow artifact must be removed after retrieval. No private device evidence or identifiers belong in this repository or CI.
