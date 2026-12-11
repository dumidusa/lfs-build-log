# Stage 00 — Host prep

- **Book section:** Ch 2.2 (Host System Requirements)
- **Date:** 2026-12-07 → 2026-12-11
- **Status:** Done
- **Time taken:** several sessions (most of it was the Ubuntu install under emulation)

## Goal

Get an Ubuntu host where every line of the book's `version-check.sh` says OK.

## Commands run

```bash
# inside the new x86_64 Ubuntu 24.04 VM
sudo apt update
sudo apt install -y build-essential bison gawk texinfo m4 patch python3
sudo ln -sf bash /bin/sh
sudo ln -sf /usr/bin/bison.yacc /usr/bin/yacc

# version-check.sh copied from book section 2.2
bash version-check.sh
```

## Output (important lines only)

```text
OK:    Coreutils 9.4    >= 8.1
OK:    GCC       13.3.0 >= 5.4
OK:    yacc is Bison
OK:    sh   is Bash
OK:    g++ works
OK: nproc reports 8 logical cores are available
```

Full result: [docs/host-setup.md](../docs/host-setup.md)

## Checkpoint

- [x] What I ran to prove it worked: `bash version-check.sh`
- [x] What I saw: every line OK, no ERROR lines

## Errors and fixes

| Error (first line) | Cause | Fix |
|--------------------|-------|-----|
| `ERROR: Coreutils is TOO OLD (8.1 or later required)` | First VM was Ubuntu 26.04, which uses uutils coreutils 0.10.0 | Rebuilt the VM with Ubuntu 24.04 (GNU coreutils 9.4) |
| `coreutils-from-gnu : Conflicts: coreutils-from` | Can't install GNU and uutils coreutils side by side | Not needed after switching to 24.04 (the swap would be `apt install coreutils-from-gnu coreutils-from-uutils-`) |
| VM was `arm64` | UTM on Apple Silicon virtualizes arm64 by default; the book targets x86_64 | New UTM VM with **Emulate → x86_64** |
| Installer booted again after "Reboot Now" | Ubuntu ISO was still attached to the CD drive | UTM: CD/DVD → Clear, then start the VM |
| `Cannot find ld / bison / gcc / g++ / m4 / make / texi2any` | Build tools not installed yet | `apt install build-essential bison m4 texinfo` |
| `yacc is NOT Bison` | `bison.yacc` didn't exist until bison was installed | Install bison, then `ln -sf /usr/bin/bison.yacc /usr/bin/yacc` |

## What I learned

- Ubuntu points `/bin/sh` to **dash**. LFS needs bash, so `sudo ln -sf bash /bin/sh` makes `/bin/sh` point to bash. Details: [docs/linux-basics.md](../docs/linux-basics.md#4-ubuntu-uses-dash-for-binsh-lfs-needs-bash)
- The book is x86_64-only. Check `uname -m` before anything else.
- New Ubuntu releases replace GNU tools with Rust rewrites (uutils). For LFS, a host with GNU tools is the easier path.
- Emulating x86_64 on a Mac is slow: the Ubuntu security-updates step alone took 30+ minutes. Builds will be slow too.
- Always eject the ISO before rebooting a fresh install.
