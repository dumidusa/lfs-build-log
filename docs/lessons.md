# Lessons learned

Short notes, newest first.

- **2026-12-12 — fstab is unforgiving.** `default` (missing `s`) and `defaults.nofail` (dot instead of comma) both gave "bad option". Always test with `umount` + `mount -a` before rebooting.
- **2026-12-12 — Relative vs absolute paths.** `nano etc/fstab` opens `/root/etc/fstab` (empty). The real file is `/etc/fstab`.
- **2026-12-12 — Disks are files.** `/dev/vda` is the whole disk, `/dev/vda1` its first partition. `mkfs` goes on the partition.
- **2026-12-11 — `sudo -i`, not `sudo i`.** And if sudo doesn't ask for the password (it caches it ~15 min), don't type it anyway: it runs as a command and lands in shell history.
- **2026-12-08 — Eject the ISO before rebooting** a fresh install, or the installer starts again.
- **2026-12-07 — The book is x86_64-only.** My first VM on the Mac was arm64; I rebuilt it as emulated x86_64.
- **2026-12-07 — Ubuntu 26.04 uses uutils (Rust) coreutils.** `version-check.sh` failed; Ubuntu 24.04 (GNU coreutils) works.
