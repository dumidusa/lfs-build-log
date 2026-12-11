# Linux basics I learned (Chapter 2)

Simple notes on things I did not understand at first. Written so anyone can follow.

1. [The Linux file system](#1-the-linux-file-system)
2. [Why disks are called /dev/sda, /dev/vda](#2-why-disks-are-called-devsda-devvda)
3. [Partitioning with cfdisk](#3-partitioning-with-cfdisk)
4. [Ubuntu uses dash for /bin/sh, LFS needs bash](#4-ubuntu-uses-dash-for-binsh-lfs-needs-bash)
5. [chown and chmod](#5-chown-and-chmod)

---

## 1. The Linux file system

Windows has separate drives (`C:`, `D:`). Linux has **one tree** that starts at `/`, called **root**. Everything lives somewhere under it.

```text
/                 root, the top of everything
├── bin           programs (commands like ls, cp)
├── boot          files needed to start the system
├── dev           devices (disks, terminals)
│   ├── sda       my 20 GB Ubuntu disk
│   ├── sda1      its first partition
│   ├── sda2      its second partition
│   ├── vda       my 50 GB LFS disk
│   └── vda1      its first partition
├── etc           settings (config files)
├── home          users' personal folders
│   └── dumidu
├── mnt           a place to attach other disks
│   └── lfs       where my LFS disk is attached
├── root          the root user's home folder
├── tmp           temporary files
├── usr           most installed programs and libraries
└── var           changing data, like logs
```

| Folder | In one sentence |
|--------|-----------------|
| `/bin` | The commands you type. |
| `/dev` | Your hardware, shown as files. |
| `/etc` | Settings for the whole system, as text files. Example: `/etc/fstab`. |
| `/home` | Your own files. |
| `/mnt` | Where you attach extra disks by hand. |
| `/tmp` | Scratch space anyone can use. |

Every Linux system uses this same layout. In LFS I build this whole tree myself inside `/mnt/lfs`.

---

## 2. Why disks are called /dev/sda, /dev/vda

In Linux, **hardware shows up as a file**. When the system starts, it finds each disk and makes a file for it inside the `/dev` folder.

```text
real disk        ->   file Linux creates
50 GB LFS disk   ->   /dev/vda
its partition    ->   /dev/vda1
```

Programs like `cfdisk` and `mkfs` open that file to work on the disk.

**Why the full path `/dev/vda` and not just `vda`?**

A path is an address that starts at `/` (root).

| Typed | Meaning | Works? |
|-------|---------|--------|
| `/dev/vda` | the file `vda` inside the folder `dev` | Yes |
| `/vda` | a file `vda` directly under root | No, nothing is there |
| `dev/vda` | `dev/vda` starting from the folder I am in now | No, wrong place |

`lsblk` shows short names like `vda` only to be easy to read. Commands need the full path.

**How the names work**

| Name | Meaning |
|------|---------|
| `sda`, `sdb` | normal disks (SATA, USB): first, second ... |
| `vda`, `vdb` | virtual disks in a VM (VirtIO) |
| a number at the end | a partition: `vda1` is the first partition on `vda` |

Try it:

```bash
lsblk              # list disks and partitions
ls -l /dev/vda     # the "b" at the start means block device (a disk)
```

---

## 3. Partitioning with cfdisk

A **partition** is a section of a disk. The book (2.4) says to use a program "such as cfdisk or fdisk". I used **cfdisk** because it has simple menus.

```text
whole disk /dev/vda (50 GB)
+------------------------------------------+
|  vda1  (50 GB, Linux filesystem)         |
+------------------------------------------+
```

I made one partition that uses the whole disk. The book also mentions optional extra partitions (swap, /home). I did not need them.

**Steps**

```bash
cfdisk /dev/vda
```

1. Label type: `gpt`
2. `New`, press Enter to use the full size
3. `Type`, choose `Linux filesystem`
4. `Write`, type `yes`
5. `Quit`

Nothing changes on the disk until you choose `Write`.

**Then put a filesystem in the partition (2.5)**

```bash
mkfs -v -t ext4 /dev/vda1
```

The filesystem goes in the **partition** (`vda1`), not the whole disk (`vda`).

```text
disk  ->  partition  ->  filesystem  ->  files
vda       vda1           ext4            /mnt/lfs/...
```

Always check the name with `lsblk` first. Running these on the wrong disk (`sda`) would wipe Ubuntu.

---

## 4. Ubuntu uses dash for /bin/sh, LFS needs bash

`/bin/sh` is the standard shell that scripts use. On Ubuntu it is a **shortcut (link) to dash**, a small, fast shell. The LFS build scripts expect **bash**, which has more features. With dash, some build steps fail in confusing ways.

```text
Before:   /bin/sh  ->  dash      (Ubuntu default)
After:    /bin/sh  ->  bash      (what LFS needs)
```

The fix changes where the shortcut points:

```bash
sudo ln -sf bash /bin/sh
```

| Part | Meaning |
|------|---------|
| `ln` | make a link (a shortcut) |
| `-s` | symbolic link, a shortcut that points to another file |
| `-f` | force: replace the old link |
| `bash` | what the link should point to |
| `/bin/sh` | the link being changed |

Check it:

```bash
ls -l /bin/sh      # shows: /bin/sh -> bash
```

The book's `version-check.sh` checks this too: `OK: sh is Bash`.

I did the same kind of fix for yacc: `sudo ln -sf /usr/bin/bison.yacc /usr/bin/yacc`, so `yacc` runs bison.

---

## 5. chown and chmod

Every file and folder has an **owner** and **permissions** (who can do what).

```text
ls -ld /mnt/lfs
drwxr-xr-x  3  root  root  4096  Dec 11  /mnt/lfs
|            |     |
|            |     group
|            owner
permissions
```

### chown: change the owner

```bash
chown root:root /mnt/lfs
#     user:group
```

The LFS folder will become the top (`/`) of my new system, and `/` always belongs to root.

### chmod: change the permissions

There are three kinds of permission:

| Letter | Name | On a file | On a folder |
|--------|------|-----------|-------------|
| `r` | read | open it | list what is inside |
| `w` | write | change it | add or delete files inside |
| `x` | execute | run it as a program | go into it |

They are set for three groups of people:

```text
rwx   r-x   r-x
 |     |     |
owner group others
```

**The numbers.** Each permission has a value. Add them up:

```text
r = 4    w = 2    x = 1

rwx = 4+2+1 = 7
r-x = 4+0+1 = 5
r-- = 4+0+0 = 4
```

So `chmod 755` means:

| Who | Number | Letters | Can |
|-----|--------|---------|-----|
| owner | 7 | rwx | read, write, enter |
| group | 5 | r-x | read, enter |
| others | 5 | r-x | read, enter |

That is the normal setting for the top folder of a system, so I ran:

```bash
chmod 755 /mnt/lfs
```

### Practical examples

**1. Make a script runnable**

```bash
echo 'echo hello' > hi.sh
./hi.sh            # Permission denied (no x)
chmod +x hi.sh     # add execute
./hi.sh            # hello
```

**2. Keep a file private**

```bash
chmod 600 notes.txt    # rw------- : only I can read and write it
```

SSH keys need this. SSH refuses a key that others can read.

**3. Common numbers**

| Number | Letters | Used for |
|--------|---------|----------|
| 755 | rwxr-xr-x | folders and programs |
| 644 | rw-r--r-- | normal files |
| 600 | rw------- | private files |

**Coming in Chapter 3:** `chmod a+wt $LFS/sources` means everyone (`a`) can write (`w`), and with the sticky bit (`t`) people can only delete their own files. The `/tmp` folder works the same way.
