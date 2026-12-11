# lfs-build-log

My build of **Linux From Scratch 13.1 (systemd)** on an Ubuntu host, logged step by step.

- **Book:** [LFS 13.1 systemd](https://www.linuxfromscratch.org/lfs/) (released 2026-09-01)
- **Toolchain built:** GCC 16.2.0, Binutils 2.47, Glibc 2.44, Linux 7.1.8
- **Host:** Ubuntu 24.04.3 LTS in UTM (emulated x86_64 on a Mac) · 8 cores · 8 GB RAM · 50 GB disk for LFS ([details](docs/host-setup.md))
- **Goal:** boot my own Linux system that I compiled from source code

## Progress

| # | Stage | Book chapter | Status | Time | Log |
|---|-------|--------------|--------|------|-----|
| 0 | Host prep (Ubuntu + tools) | Ch 2.2 | Done | 2026-12-07 → 12-11 | [00](logs/00-host-prep.md) |
| 1 | Partition and mount | Ch 2.4 – 2.7 | Done | 2026-12-12 | [01](logs/01-partition.md) |
| 2 | Download sources | Ch 3 | Not started | | [02](logs/02-sources.md) |
| 3 | Final prep (dirs, lfs user) | Ch 4 | Not started | | [03](logs/03-final-prep.md) |
| 4 | Cross toolchain | Ch 5 | Not started | | [04](logs/04-cross-toolchain.md) |
| 5 | Temporary tools | Ch 6 | Not started | | [05](logs/05-temp-tools.md) |
| 6 | Chroot + more temp tools | Ch 7 | Not started | | [06](logs/06-chroot.md) |
| 7 | System software (~80 packages) | Ch 8 | Not started | | [07](logs/07-system-software.md) |
| 8 | System config (systemd) | Ch 9 | Not started | | [08](logs/08-config.md) |
| 9 | Kernel + GRUB | Ch 10 | Not started | | [09](logs/09-kernel-boot.md) |
| 10 | First boot | Ch 11 | Not started | | [10](logs/10-first-boot.md) |

Status values: Not started · In progress · Done · Stuck

## How the build flows

```text
Ubuntu host
   │  (Ch 5) build a cross compiler that targets x86_64-lfs-linux-gnu
   ▼
Cross toolchain in $LFS/tools
   │  (Ch 6) use it to cross-compile basic tools into $LFS
   ▼
Temporary system in $LFS
   │  (Ch 7) chroot: now the host is no longer used
   ▼
Inside chroot
   │  (Ch 8–9) build and configure the real system
   ▼
Final LFS system
   │  (Ch 10) kernel + GRUB
   ▼
Reboot into my own Linux
```

## Repo layout

| Folder | What goes there |
|--------|-----------------|
| `logs/` | One log per stage, using `logs/TEMPLATE.md` |
| `scripts/` | Scripts I ran (`run.sh` helper, per-package build scripts) |
| `configs/` | Config files I wrote (`/etc`, kernel `.config`) |
| `docs/` | Notes: host setup, lessons learned, errors I hit |
| `build-output/` | Raw build output (git-ignored, too big) |

## What I learned

- [docs/linux-basics.md](docs/linux-basics.md): the Linux file system, /dev names, cfdisk, dash vs bash, chown and chmod, explained simply
- [docs/lessons.md](docs/lessons.md): short lessons from each stage
