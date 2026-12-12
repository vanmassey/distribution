# Foundation audit

**Status:** Research completed; local host and VM checks still required  
**Date:** 12 December 2026  
**Scope:** Trisquel 12.0 Ecne as the initial prototype base

## 1. Findings

### 1.1 The base is a reasonable choice

Trisquel 12.0 Ecne is the current stable Trisquel release. It was released on 11 April 2026, is based on Ubuntu 24.04 LTS, and is supported until 31 May 2029. Trisquel 13.0 is listed as in development with no release date yet.

The official Trisquel release announcement confirms that Ecne uses APT 3.0 and the deb822 repository format. Its desktop editions include:

- Trisquel: MATE 1.26.1.
- Trisquel Mini: LXDE 0.99.2.
- Triskel: KDE Plasma 5.27.

The official download page currently lists an amd64 Trisquel image of about 3.4 GB, Trisquel Mini at about 1.9 GB, and a network installer at about 79 MB.

**Conclusion:** stay with Ecne for the prototype. Do not switch the base to Ubuntu directly.

### 1.2 Repository configuration

Trisquel 12 stores its APT configuration in:

`/etc/apt/sources.list.d/trisquel.sources`

The documented official suites are:

- `ecne`
- `ecne-updates`
- `ecne-security`

The optional `ecne-backports` suite is disabled by default. The configured URI is `https://archive.trisquel.org/trisquel/`, with the Trisquel archive keyring used for signing.

**Project rule:** the prototype must not add Ubuntu repositories, PPAs, vendor repositories or arbitrary third-party binary sources. The installed VM's APT sources will be inspected before any package operation. Keep backports disabled unless a specific reviewed requirement justifies enabling them.

### 1.3 Upstream build and packaging repositories

The Trisquel project identifies three important repositories:

- `makeiso`: scripts for building the Trisquel ISO editions.
- `package-helpers`: scripts that modify upstream source packages before they enter Trisquel.
- `trisquel-packages`: packages maintained directly by Trisquel.

The currently indexed `makeiso` project includes changes specifically preparing the scripts for the Trisquel 12 release. Its latest visible project-level commit is dated 20 October 2025. However, its README still documents an older command interface and old dependency list, including an estimate of roughly 6 GB of RAM for its ramdisk build. This discrepancy means the README must not be treated as authoritative instructions for a current Ecne build. Inspect the actual script, its history, and release-specific configuration before attempting execution.

The `package-helpers` repository has an Ecne branch with recent maintenance activity. The `trisquel-packages` repository has a `12.0` branch; its main history also shows ongoing maintenance of the Trisquel archive keyring.

**Conclusion:** reuse upstream tools only after reviewing their current Ecne paths and dependencies. Do not fork or modify Trisquel's packaging repositories merely to create a downstream desktop derivative. Our first custom work should be maintained in this repository.

### 1.4 Desktop choice must be tested

The official Ecne desktop editions provide two particularly relevant reference points:

- MATE: the standard Trisquel desktop; the release announcement highlights its accessibility, low hardware requirements and lack of a 3D-acceleration requirement.
- LXDE: Trisquel Mini's lightweight desktop.

Xfce remains a candidate, but it is not the default desktop in the official Ecne editions. We should compare MATE, LXDE and Xfce in the same virtual hardware profile before choosing. Memory use alone is not enough: usability, accessibility, display scaling, panel behaviour, file management and application compatibility also matter.

## 2. Audit decision log

| Area | Finding | Decision |
|---|---|---|
| Upstream release | Ecne is stable and supported through May 2029 | Use for prototype |
| Package archive | Trisquel provides its own free-software archive | Keep official Trisquel sources |
| APT configuration | Ecne uses deb822 `.sources` configuration | Inspect that file; do not assume legacy `sources.list` |
| ISO builder | Trisquel maintains `makeiso`; public README appears older than Ecne release details | Inspect scripts before execution |
| Packaging helpers | Ecne branch is maintained | Do not fork unless custom package work requires it |
| Desktop | Official reference options include MATE and LXDE | Benchmark against Xfce |
| VM build | Host capability not yet known | Gather local inventory before installing tools |

## 3. Required local checks

Before installing development packages or allocating a VM, collect the following read-only host information on the development computer:

- Distribution name and version.
- CPU architecture, model and hardware virtualization support.
- Installed memory.
- Free disk space in the home filesystem.
- Whether the KVM device is available.
- Current desktop session type.

Do not publish this inventory in the public repository. It may disclose details of the owner's hardware.

No host changes are authorised or required for this inventory step. Do not run installers, partition disks, modify APT sources or use `sudo` for the checks.

## 4. First VM profile (proposed)

After confirming host capacity, create a disposable QEMU/KVM virtual machine with:

- Architecture: x86-64.
- Firmware: UEFI.
- vCPUs: 2.
- RAM: start at 4 GiB; repeat at 2 GiB only if the host has sufficient headroom.
- Virtual disk: 30 GiB, dynamically allocated.
- Network: default user-mode NAT.
- Snapshot or disposable disk image before installation tests.

These are initial test settings, not final minimum system requirements. Adjust them to the host's available resources. Never attach the host's physical system disk to the guest.

## 5. Commands for host inventory

Run these in a terminal on the development computer. They are read-only and do not require administrator privileges:

```sh
printf '\n--- Operating system ---\n'
cat /etc/os-release

printf '\n--- Architecture and CPU ---\n'
uname -m
lscpu | grep -E 'Architecture|CPU(s)|Model name|Virtualization'

printf '\n--- Memory ---\n'
free -h

printf '\n--- Home filesystem capacity ---\n'
df -h "$HOME"

printf '\n--- KVM availability ---\n'
if [ -r /dev/kvm ] && [ -w /dev/kvm ]; then
    echo "KVM is accessible by this user"
elif [ -e /dev/kvm ]; then
    echo "KVM device exists, but is not accessible by this user"
else
    echo "KVM device is not present"
fi

printf '\n--- Desktop session ---\n'
printf 'XDG_SESSION_TYPE=%s\n' "${XDG_SESSION_TYPE:-unknown}"
```

Paste the output into the project chat, not into a public issue. It will tell us whether to use hardware-accelerated KVM or a more conservative emulator configuration, and what VM size is safe.

## 6. Next actions

1. Receive and review the host inventory.
2. Choose the QEMU/KVM setup method based on the actual host.
3. Create the disposable Ecne VM.
4. Record an unmodified Trisquel baseline before adding project packages.
5. Inspect the Ecne `makeiso` scripts in a non-executing source checkout.
6. Compare MATE, LXDE and Xfce using the same VM profile.

## 7. Sources

- [Trisquel 12.0 Ecne release announcement](https://trisquel.info/en/trisquel-120-ecne-release-announcement)
- [Current Trisquel download page and image choices](https://trisquel.info/en/download)
- [Trisquel versions and support status](https://trisquel.info/en/wiki/versions)
- [Trisquel 12 APT repository configuration](https://trisquel.info/en/wiki/packages-repository)
- [Trisquel makeiso project](https://gitlab.trisquel.org/trisquel/makeiso)
- [Trisquel package-helpers project](https://gitlab.trisquel.org/trisquel/package-helpers)
- [Trisquel packages project](https://gitlab.trisquel.org/trisquel/trisquel-packages)
- [Trisquel development prerequisites](https://trisquel.info/en/wiki/development-prerequisites) — historical page; repository names are useful, but do not assume the old branch and setup instructions remain current.
- [Trisquel's description of its ISO build process](https://trisquel.info/en/wiki/how-trisquel-made) — historical overview; verify actual current code before reuse.
