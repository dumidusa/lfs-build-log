# Host setup (Ubuntu)

- **Ubuntu version:** 24.04.3 LTS (installed from `ubuntu-24.04.3-live-server-amd64.iso`), kernel 6.8.0
- **VM software:** UTM on a Mac (Apple Silicon), **emulated x86_64** (QEMU, Standard PC Q35 + ICH9)
- **CPU / RAM:** 8 cores (of the Mac's 10), Force Multicore on · 8 GB RAM (of 16 GB)
- **Host disk:** `sda`, 20 GB (`sda1` 953M `/boot/efi`, `sda2` 19.1G `/`)
- **LFS disk:** `/dev/vda`, 50 GB, VirtIO, qcow2 (Raw Image unticked, so it grows only as it fills)
- **Network:** UTM Shared Network (e1000), DHCP

## Why this setup

| Choice | Reason |
|--------|--------|
| x86_64, not arm64 | The LFS 13.1 book is written for x86_64. My first VM was arm64 (Apple Silicon default), so I rebuilt it. |
| Ubuntu 24.04, not 26.04 | 26.04 ships Rust **uutils** coreutils (0.10.0). The old `version-check.sh` read it as "too old", and GNU coreutils is the safer host for LFS. 24.04 has GNU coreutils 9.4. |
| Separate 50 GB disk | A mistake in `cfdisk`/`mkfs` can only hit the LFS disk, never the Ubuntu disk. |
| Emulation | Works exactly like the book, but slow (several times slower than native). |

## `bash version-check.sh` result (final)

```text
OK:    Coreutils 9.4    >= 8.1
OK:    Bash      5.2.21 >= 3.2
OK:    Diffutils 3.10   >= 2.8.1
OK:    Findutils 4.9.0  >= 4.2.31
OK:    Gawk      5.2.1  >= 4.0.1
OK:    GCC       13.3.0 >= 5.4
OK:    GCC (C++) 13.3.0 >= 5.4
OK:    Grep      3.11   >= 2.5.1a
OK:    Gzip      1.12   >= 1.3.12
OK:    M4        1.4.19 >= 1.4.10
OK:    Make      4.3    >= 4.0
OK:    Patch     2.7.6  >= 2.5.4
OK:    Perl      5.38.2 >= 5.8.8
OK:    Python    3.12.3 >= 3.4
OK:    Sed       4.9    >= 4.1.5
OK:    Tar       1.35   >= 1.22
OK:    Texinfo   7.1    >= 5.0
OK:    Xz        5.4.5  >= 5.0.0
OK:    Linux Kernel 6.8.0 >= 5.4
OK:    Linux Kernel supports UNIX 98 PTY
Aliases:
OK:    awk  is GNU
OK:    yacc is Bison
OK:    sh   is Bash
Compiler check:
OK:    g++ works
OK: nproc reports 8 logical cores are available
```
