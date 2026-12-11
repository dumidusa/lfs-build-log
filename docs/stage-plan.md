# Stage plan (LFS 13.1 systemd)

Each stage ends with a **checkpoint**: a command you run to prove it worked. Do not move on until it passes.

| # | Stage | You do | Checkpoint |
|---|-------|--------|------------|
| 0 | Host prep | Make an Ubuntu VM (4 cores, 8 GB RAM) with a **second 30 GB disk** for LFS. Fix Ubuntu (below). Run the book's `version-check.sh`. | Every line says OK; `ls -l /bin/sh` points to `bash` |
| 1 | Partition and mount | Partition the second disk, `mkfs.ext4`, `export LFS=/mnt/lfs`, mount it. | `echo $LFS` → `/mnt/lfs`; `findmnt $LFS` shows your partition |
| 2 | Download sources | Get the book's `wget-list` and `md5sums`, download into `$LFS/sources`. | `md5sum -c md5sums` → all OK |
| 3 | Final prep | Make the directory layout, add the `lfs` user, set up its shell (Ch 4.4). | After `su - lfs`: `echo $LFS_TGT` → `x86_64-lfs-linux-gnu` |
| 4 | Cross toolchain | Binutils pass 1, GCC pass 1, Linux headers, Glibc, Libstdc++. | The Glibc sanity check: compile a tiny C file, `readelf -l a.out` shows `/lib64/ld-linux-x86-64.so.2` |
| 5 | Temporary tools | Cross-compile M4, Ncurses, Bash, Coreutils … then Binutils pass 2, GCC pass 2. | `ls $LFS/usr/bin` has the tools; no errors in the logs |
| 6 | Chroot | Change owner to root, mount virtual filesystems, enter chroot, build Gettext, Bison, Perl, Python, Texinfo, Util-linux. **Make a backup tarball.** | Prompt shows `(lfs chroot) root:/#`; backup file exists |
| 7 | System software | About 80 packages, one by one. Run test suites for Glibc, Binutils, GCC. | Test summaries match the book's "expected failures"; all packages installed |
| 8 | System config | Network (systemd-networkd), hostname, locale, `/etc/hosts`. | Files exist in `/etc`; copy them to `configs/etc/` |
| 9 | Kernel + GRUB | `make menuconfig`, build the kernel, write `/etc/fstab`, install GRUB. | `/boot/vmlinuz-*` exists; `grub.cfg` has your LFS entry |
| 10 | First boot | Leave chroot, unmount, reboot into LFS. | Login prompt on **your** system |

## Ubuntu fixes (stage 0)

Ubuntu's defaults do not match what the book needs:

| Problem on Ubuntu | Why it matters | Fix |
|-------------------|----------------|-----|
| `/bin/sh` is `dash` | Book needs `/bin/sh` → bash | `sudo ln -sf bash /bin/sh` |
| `awk` is `mawk` | Book needs gawk | `sudo apt install gawk` |
| No `yacc` | Book needs bison as yacc | `sudo apt install bison` |
| Missing build tools | Needed by version-check | `sudo apt install build-essential m4 texinfo python3` |

Then run `bash version-check.sh` (copy it from book section 2.2) and fix anything it marks as ERROR.

## Logging habit (every package)

```text
copy commands from book → scripts/packages/chN-name.sh
        ↓
./scripts/run.sh name bash scripts/packages/chN-name.sh   (saves output + time)
        ↓
fill the stage log (errors, fixes, lessons)
        ↓
git commit -m "ch5: binutils pass 1 done (1 SBU)"
```

## Tips

- **Time your first package** (Binutils pass 1). That is 1 SBU. The book gives every other package in SBU, so you can plan.
- **Use a VM snapshot** after stages 3, 6 and 7. A broken step then costs minutes, not days.
- **`$LFS` must be set** every time you open a terminal as root. Check with `echo $LFS` before each command that uses it.
- **Stages 5 and 6 run as the `lfs` user**, not root. Running them as root can damage your Ubuntu.
