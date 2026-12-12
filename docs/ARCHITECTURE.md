# Project architecture

**Status:** Initial engineering blueprint  
**Last reviewed:** 12 December 2026  
**Product name:** Not chosen  
**Release status:** No image has been built; this document describes the intended design and validation work.

## 1. Purpose

This project aims to produce a practical, lightweight GNU/Linux desktop distribution that makes free software pleasant to use every day.

The system should be:

- **Free by design:** the published system, its package sources, installer and documentation must meet the GNU Free System Distribution Guidelines (GNU FSDG).
- **Responsive:** minimise background services and unnecessary preinstalled software; measure performance against an unmodified upstream installation.
- **Approachable:** provide useful defaults, clear first-run guidance and documentation that works offline.
- **Maintainable:** inherit a supported upstream base instead of creating a new package ecosystem before the project has the people and infrastructure to maintain one.
- **Respectful:** no telemetry, compulsory online account, advertising, proprietary application store or non-free firmware in the official image.

The first goal is a reproducible, bootable prototype in a virtual machine. It is not yet a promise of a production release.

## 2. Upstream foundation

### Prototype base: Trisquel GNU/Linux 12.0 LTS (Ecne)

Use **Trisquel 12.0 Ecne** as the initial development base.

Trisquel 12.0 was released on 11 April 2026, is based on Ubuntu 24.04 LTS, and is currently scheduled for security maintenance until 31 May 2029. It follows the GNU FSDG and supplies a GNU Linux-libre kernel. The project will use Trisquel's repositories and packages, not point APT directly at Ubuntu.

Trisquel 13.0 is listed as in development with its release date still to be determined. Ubuntu 26.04 LTS has already been released, but switching directly to Ubuntu would transfer the work of auditing and removing non-free components to this project. Therefore:

1. Prototype against Trisquel 12.0 now.
2. Track Trisquel 13 development.
3. Before a public beta or release, assess whether Trisquel 13 has become stable and whether rebasing is worthwhile.
4. Do not publish a release with an implied support life longer than the upstream packages can actually provide.

**Important:** Trisquel 12 is a prototype foundation, not an automatic commitment that the first public release will be based on Trisquel 12.

### Why a derivative first?

Maintaining a distribution means maintaining repositories, package updates, signing infrastructure, build systems, installer images, security response and release engineering. Creating all of that from scratch would be a poor use of the project's early effort.

The initial project will therefore be a downstream distribution built from Trisquel packages, with its own configuration, metapackage(s), documentation and eventually its own installation image. A separate package archive may be introduced later only when custom packages make it necessary.

## 3. Initial platform decisions

| Area | Initial direction | Status |
|---|---|---|
| Upstream | Trisquel 12.0 Ecne | Chosen for prototype |
| Architecture | x86-64 / amd64 PCs and laptops | Initial target |
| Desktop | LXDE for the first bootable demo; compare Xfce and MATE afterwards | Provisional; must be tested |
| Display session | X11 initially | Provisional |
| Kernel | Trisquel's GNU Linux-libre kernel packages | Chosen |
| Package management | APT; Synaptic may be offered as a graphical frontend | Chosen |
| Init and service management | Retain the Trisquel base defaults | Chosen |
| Filesystem | ext4 for the standard installation | Provisional |
| Disk encryption | Offer upstream-supported LUKS encryption where the installer supports it | To verify |
| Installer | Reuse Trisquel's installer and installation components initially | To investigate |
| Software sources | Trisquel repositories only for the first prototype | Chosen |
| Branding | No final name, logo or codename yet | Intentionally open |

### Desktop environment

The first QEMU demo reuses Trisquel Mini's LXDE desktop because it provides the smallest ready-made Trisquel live-image foundation. This is a practical demonstrator choice, not the final desktop decision. Xfce remains a strong candidate for a conventional, configurable desktop; MATE is the official Trisquel default. Compare all three on identical virtual hardware before freezing the desktop. Any selected package must come from the Trisquel archive; do not mix arbitrary Ubuntu packages into the system.

This is a **provisional decision**, not a benchmark result. Trisquel provides MATE as its standard desktop and LXDE in Trisquel Mini, and its documentation also describes installing Xfce. The prototype must compare Xfce against those available alternatives on identical virtual hardware before the desktop choice is frozen.

The default desktop should avoid unnecessary animations, compositing effects and autostart applications. Accessibility, keyboard navigation, readable defaults, multiple displays and HiDPI scaling must not be sacrificed for a lower memory figure.

### Display server

Start with the display/session stack supported by the chosen Trisquel packages, initially using the conventional X11 session if that is the best-supported Xfce path. Evaluate Wayland later when the complete desktop, display manager, screen locking, accessibility and applications work reliably on the base. Do not make a display-server switch merely for marketing reasons.

## 4. System composition

The first image should contain only the components needed for a useful desktop:

- GNU/Linux-libre kernel and the system packages supplied by Trisquel.
- Xfce desktop, panel, settings and file manager (subject to the comparison above).
- Terminal, text editor, archive handling and PDF viewing.
- A free web browser supplied by Trisquel, with Abrowser as the first candidate.
- A graphical settings experience and standard network, audio, printing and removable-media tools where supported.
- APT for package installation and updates; Synaptic can be included if it remains useful and maintainable.
- A small welcome/help application with practical setup guidance and links to offline documentation.

A full office suite, development toolchain, games, media-production packages and specialist applications should be optional selections rather than mandatory parts of the minimal image. A separate developer collection can later offer tools such as Git, Python, GCC and Emacs without making every installation carry them.

Do not build a replacement software store in the first prototype. First make the existing package-management path clear and safe. A future software catalogue must show where software comes from and include only packages that meet the project's freedom policy.

## 5. Freedom, privacy and software-source policy

The official image must be audited against the GNU FSDG before release.

1. Use Trisquel's GNU Linux-libre kernel packages. Do not replace them with an unreviewed vanilla kernel or add proprietary firmware to improve compatibility.
2. Use the Trisquel archive as the only configured binary package source in the initial prototype. Do not add Ubuntu repositories, PPAs or vendor repositories.
3. Any future external source must be reviewed for software freedom, provenance, update policy, signing and maintenance before inclusion.
4. Do not include non-free drivers, firmware, codecs, fonts, themes, browser extensions or bundled applications.
5. Do not add telemetry, advertising, compulsory cloud accounts or network-dependent activation.
6. Explain hardware limitations honestly. Some Wi-Fi, graphics, Bluetooth and other devices may not work without non-free firmware. Publish compatibility notes instead of quietly compromising the project's principles.
7. Preserve the individual licences and copyright notices of upstream packages. The repository's GPL-3.0 licence applies to original project material where the project has the right to license it; it does not relicense Trisquel or third-party components.

The project should keep a machine-readable package manifest and a human-readable list of configured repositories for every test image.

## 6. Installation and image-building approach

Do not write a new installer at the beginning.

Investigate Trisquel's current image-building scripts, metapackages, installer packages and live-system configuration. Trisquel's published build documentation describes a debootstrap-based system assembled with a metapackage and compressed into a live image, but that documentation is old. Its current scripts and their dependencies must be inspected directly before choosing the build method.

The initial build should:

1. Start from a clean, isolated Trisquel 12 environment.
2. Install a narrowly defined project package set.
3. Apply version-controlled configuration and artwork.
4. Produce a bootable image using a documented, repeatable process.
5. Record the source revision, package versions, build environment and checksums.
6. Be tested without touching the developer's existing installation.

Use a disposable QEMU/KVM virtual machine for the first boot and installer tests. Physical installation testing comes later and must be preceded by a tested backup and explicit confirmation from the machine's owner.

The project must not claim builds are reproducible until independent rebuilds have produced matching outputs or all known sources of variation have been documented.

## 7. Performance and quality measurements

"Lightweight" must be demonstrated, not asserted.

Compare the prototype with a clean Trisquel 12 installation using the same virtual machine configuration. Record the VM's CPU model, allocated memory, storage, graphics settings, kernel, desktop session and package versions.

Measure at least:

- Idle memory use after a defined settling period.
- Idle CPU use over a defined observation window.
- Time from boot start to a usable desktop.
- Cold launch time for the file manager, terminal and browser.
- Installed disk footprint and ISO size.
- Responsiveness during ordinary file browsing, application switching and software updates.

Run tests at more than one memory allocation. Keep raw results and test instructions in the repository. Set numerical minimum requirements only after the baseline has been measured.

### Initial test gates

- The ISO boots in a virtual machine using UEFI.
- The live desktop is usable without a network connection.
- Installation completes without overwriting the host system.
- The installed system boots and can be updated from the approved Trisquel repositories.
- Network, audio, display resizing, suspend/resume and removable storage are tested where the virtual hardware supports them.
- No unapproved repositories, proprietary packages or telemetry are present.
- The system has no critical installation, boot, update or data-loss bugs.

After virtual-machine testing, test the live image on representative physical hardware. Record which devices work with the free kernel and which do not.

## 8. Security and maintenance baseline

Security is part of the architecture from the start, even though deeper hardening can be staged later.

- Prefer signed packages and upstream security updates; never bypass package signature checks.
- Do not invent a custom update mechanism while APT and Trisquel's update infrastructure meet the requirements.
- Keep the base close to upstream. Avoid maintaining private forks of core system packages.
- Track upstream support dates and publish the project's own support policy.
- Review every added service and autostart item; disable unnecessary ones.
- Do not store credentials or collect user data in the welcome application.
- Document how to report vulnerabilities and how security fixes will be delivered before a public beta.

The project cannot claim to provide independent security maintenance merely because it builds an ISO. Any custom package or configuration that affects security creates a maintenance obligation.

## 9. Proposed repository layout

As the project grows, keep source material separated by purpose:

    docs/
      ARCHITECTURE.md
      testing.md
      freedom-policy.md
    packaging/
      metapackages/
      desktop-defaults/
      welcome/
    config/
      desktop/
      system/
    image/
      build/
      manifests/
    tests/
      vm/
      install/
      freedom-audit/

Only add directories when they contain real, maintained work. Do not commit generated ISO files, caches, downloaded package archives or virtual-machine disk images.

## 10. Development milestones

### Milestone 0 — Foundation audit
- Inspect the Trisquel 12 package archive and installation media.
- Inventory the current Trisquel build and installer scripts.
- Confirm that the chosen Xfce packages are available from Trisquel.
- Establish a clean VM test environment and record a stock Trisquel baseline.

### Milestone 1 — Bootable desktop prototype
- Build a bootable image without new branding.
- Install the candidate desktop and minimal application set.
- Boot and install it in QEMU/KVM.
- Compare desktop alternatives and record performance.

### Milestone 2 — Project integration
- Package the desktop configuration as a maintainable metapackage or small set of packages.
- Add the welcome/help application and offline documentation.
- Establish the freedom audit and package manifest.

### Milestone 3 — Installation and upgrade validation
- Validate live boot, installation, encryption options, updates, recovery and removal of project-specific packages.
- Test on physical hardware without risking existing data.
- Document limitations and support policy.

### Milestone 4 — Public testing
- Choose and clear the final distribution name.
- Publish source, build instructions, checksums and a test image.
- Collect bug reports and fix release-blocking issues.

A public release date should be set only when the build, install, update, freedom and maintenance tests pass.

## 11. Open questions to resolve through testing

- Does Xfce offer the best balance against Trisquel's MATE and LXDE options on our test machines?
- Which display manager and session packages are most reliable in Trisquel 12?
- Can the current Trisquel image-building scripts be reused cleanly for a downstream image?
- Does the installer support the encryption and partitioning choices we want?
- Which applications belong in the base image, and which should be optional?
- Will Trisquel 13 be stable in time to serve as the first public-release base?

These are engineering questions, not reasons to delay the first prototype.

## 12. Upstream references

- [Trisquel 12.0 Ecne: base, support period, architectures and editions](https://trisquel.info/en/wiki/ecne)
- [Trisquel version status, including Trisquel 13 development](https://trisquel.info/en/wiki/versions)
- [Trisquel GNU/Linux download and current editions](https://trisquel.info/en/download)
- [Trisquel GNU Linux-libre kernel guidance for Ecne](https://trisquel.info/en/wiki/update-linux-libre-kernel)
- [Trisquel documentation on desktop environments, including Xfce](https://trisquel.info/en/wiki/installinguninstalling-desktops)
- [Trisquel's published explanation of its build process](https://trisquel.info/en/wiki/how-trisquel-made) — historical documentation; verify against current scripts before reuse.
- [GNU Free System Distribution Guidelines](https://www.gnu.org/distros/free-system-distribution-guidelines.html)
- [Ubuntu release list](https://wiki.ubuntu.com/Releases)

---

**Decision summary:** prototype on Trisquel 12.0 Ecne; target amd64 first; test Xfce as the leading desktop; retain Trisquel's GNU Linux-libre kernel, APT and upstream package sources; reuse rather than replace the installer; measure performance and freedom compliance before calling the result a release.
