# Stage 01 — Partition and mount

- **Book section:** Ch 2.4 – 2.7
- **Date:** 2026-12-12
- **Status:** Done
- **Time taken:** about 1 hour (most of it fixing typos in `/etc/fstab`)

## Goal

Make a dedicated ext4 partition for LFS, mount it at `$LFS=/mnt/lfs`, and make the mount survive reboots.

## Commands run

```bash
# added a 50 GB VirtIO drive in UTM, then inside the VM:
lsblk                       # new empty disk: vda 50G
sudo -i                     # root shell (the book assumes root for Ch 2-4)

# 2.6 — set $LFS and umask
export LFS=/mnt/lfs
umask 022

# 2.4 — partition: gpt label, one partition, type "Linux filesystem"
cfdisk /dev/vda

# 2.5 — filesystem
mkfs -v -t ext4 /dev/vda1

# 2.7 — mount, ownership, permissions
mkdir -pv $LFS
mount -v -t ext4 /dev/vda1 $LFS
chown root:root $LFS
chmod 755 $LFS

# 2.7 — mount automatically at boot
echo '/dev/vda1 /mnt/lfs ext4 defaults,nofail 1 2' >> /etc/fstab
systemctl daemon-reload
umount $LFS
mount -a                    # same thing boot does; must print nothing
```

## Output (important lines only)

```text
Disk: /dev/vda   Size: 50 GiB   Label: gpt
/dev/vda1   2048   104855551   104853504   50G   Linux filesystem

mount: /dev/vda1 mounted on /mnt/lfs.
drwxr-xr-x 3 root root 4096 Dec 11 19:58 /mnt/lfs
/dev/vda1 on /mnt/lfs type ext4 (rw,relatime)

TARGET   SOURCE    FSTYPE OPTIONS
/mnt/lfs /dev/vda1 ext4   rw,relatime
```

## Checkpoint

- [x] What I ran to prove it worked: `echo $LFS`, `umask`, `ls -ld $LFS`, `mount | grep lfs`, `findmnt $LFS`
- [x] What I saw: `/mnt/lfs`, `0022`, `root root` with `drwxr-xr-x` (755), `rw,relatime` (no `nosuid`/`nodev`), `vda1` mounted

## Errors and fixes

| Error (first line) | Cause | Fix |
|--------------------|-------|-----|
| `lsblk` showed only `sda` | The 50 GB LFS disk wasn't added yet | UTM → Edit → Drives → New: VirtIO, 50 GiB, Raw Image unticked |
| `sudo: i: command not found` | Typed `sudo i` | `sudo -i` (with the dash) |
| `mount: /mnt/lfs: wrong fs type, bad option ...` | fstab option typo: `default` | It's `defaults` |
| Same error again | Typed `defaults.nofail` (dot) | Options are comma-separated: `defaults,nofail` |
| nano opened an empty file | Ran `nano etc/fstab` (relative path → `/root/etc/fstab`) | `nano /etc/fstab` with the leading `/` |
| `Command 'system' not found` | Typo | `systemctl daemon-reload` |

## What I learned

Full simple explanations: [docs/linux-basics.md](../docs/linux-basics.md)

- I used **cfdisk** (the book says "cfdisk or fdisk") because it has menus.
- Disks are files in `/dev` (`/dev/vda`, partition `/dev/vda1`). `mkfs` goes on the **partition**, not the whole disk.
- `mount` only lasts until reboot. `/etc/fstab` makes it permanent. Test fstab with `umount` + `mount -a` **before** rebooting.
- `nofail`: if the LFS disk is ever missing, Ubuntu still boots instead of dropping to emergency mode. The trade-off: `/mnt/lfs` is silently empty, so check `findmnt $LFS` before building.
- `$LFS` is a shell variable: each new root shell needs `export LFS=/mnt/lfs` (or put it in `/root/.bashrc`).
- 755 = `rwxr-xr-x`; `nosuid`/`nodev` would break later chapters (setuid programs, device files for chroot).
