<!-- SPDX-License-Identifier: MIT -->
<!-- Copyright (c) 2026 Shawn Chain -->
# Expej Debian packages

[简体中文](README.zh-CN.md)

Expej is pronounced like "X-page". It is an open-source GPU driver for the A733 (PowerVR BXM-4-64), built on Mesa, with a PowerVR kernel module.

## Install on A733

The packages require a Debian 13-compatible ARM64 system, the A733 GPU firmware, and a kernel with a matching module package. This release includes modules for `6.6.98-5-aw2511` and `6.6.98-6-aw2511`.

Download the dated ARM64 ZIP from [GitHub Releases](https://github.com/shawnchain-cxw/expej-packaging/releases), extract it into an empty directory, and run the following there. The command selects the module for the running kernel and installs both userspace drivers.

```sh
sudo apt install \
  ./expej-powervr-"$(uname -r)"_*.deb \
  ./expej-vulkan_*.deb ./expej-opengl_*.deb && sudo reboot
```

Vulkan applications discover Expej through the system loader. Use `expej-gl-run` to select the packaged OpenGL/GLES driver per application.

<details>
<summary>Optional verification and removal</summary>

Run `sha256sum -c SHA256SUMS` in the extracted directory to verify the download. After reboot, check which driver is bound to the DRM render node and install the test tools.

```sh
ls -l /sys/class/drm/renderD*/device/driver
sudo apt install vulkan-tools mesa-utils
```

A DRM render node should be bound to `powervr`. Run the following as your normal user to check that the PowerVR Vulkan device reports an Expej build number in `driverInfo` and EGL reports `Expej vNNNN`.

```sh
vulkaninfo --summary

expej-gl-run eglinfo -B -p surfaceless
```

If a check fails, inspect the kernel log with `sudo journalctl -k -b -n 100`. To remove the packages, run the following and reboot.

```sh
sudo apt remove "expej-powervr-$(uname -r)" expej-vulkan expej-opengl && sudo reboot
```

</details>

## Building a release

Run the [A733 ARM64 release workflow](https://github.com/shawnchain-cxw/expej-packaging/actions/workflows/a733-release.yml) on `main` with one full `expej-mesa` commit SHA. The workflow checks out that commit from the public [expej-mesa](https://github.com/shawnchain-cxw/expej-mesa) repository. It builds both userspace drivers and the two modules in parallel, and verifies all four packages. With `publish` on, it also publishes one ZIP to Releases; with it off, the default, the packages are only kept as workflow artifacts for one day. The run and attempt numbers keep multiple builds from the same date distinct. Packaging revisions follow the Debian version suffix, and driver build identifiers follow the source.

## License

The scripts and documentation in this repository are licensed under the MIT license, see [LICENSE](LICENSE). The kernel driver patches in `packaging/powervr/` are licensed under GPL-2.0-only OR MIT, like the Linux PowerVR driver files they change. The Mesa source of the userspace drivers is licensed under the MIT license.
