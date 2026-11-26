# initfrmas lab

A minimal Linux boot lab built with BusyBox, CPIO, and QEMU. 

# How it works

The kernel unpacks the initramfs and runs `/init` as PID 1. 
Scripts mounts `/proc`, prints the process list, and opens an interactive BusyBox shell.
The final `exec` replaces the init script's shell with the interactive shell while keeping PID 1.

## Requirements

The scripts target x86-64 Arch Linux and use:

- A Linux kernel at `/boot/vmlinuz-linux`
- BusyBox from `mkinitcpio-busybox`
- GNU CPIO and `qemu-system-x86_64`
- `sudo` to create the guest's `/dev/console` device

The build uses the host's dynamically linked BusyBox along with its ELF loader and shared libraries(etc dynamic or static).

## Build and run

From the project directory:

```bash
bash build.sh
cpio -itv < build-busybox.cpio
bash run.sh
```

`build.sh` creates a temporary root filesystem and packages it as an uncompressed `newc` CPIO archive. `run.sh` passes the kernel and the archive to QEMU and directs the guest's serial console to the terminal.
```sh
echo $$
/bin/busybox cat /proc/1/status
```
The expected PID is `1`. To exit QEMU, press `Ctrl+A`, then `X`.

## Debugging early boot

The kernel reported `Failed to execute /init (error -2)` even though `/init` was present and executable. 
I checked the CPIO archive and confirmed that `/bin/sh` pointed to `/bin/busybox`.

1. I booted with `rdinit=/bin/sh` to bypass my init script. The shell failed with the same error, so I checked the BusyBox binary itself.
2. `readelf -l` showed that BusyBox expected the ELF loader at `/lib64/ld-linux-x86-64.so.2`. That path was missing inside the guest.
3. After adding the loader, the failure changed. PID 1 started executing and exited with status `127`. I used `ldd` on the host to identify the remaining dependencies, `libcrypt.so.2` and `libc.so.6`.
4. With the loader and both libraries in the archive, BusyBox opened an interactive shell in QEMU.

This experiment showed me why a binary can exist at the correct path and still fail with `ENOENT`. The kernel also needs to find the interpreter declared in the ELF binary.

## Project files

| File | Purpose |
| --- | --- |
| `build.sh` | Assembles the root filesystem and creates `build-busybox.cpio`. |
| `init` | Mounts `/proc`, prints the process list, and starts the guest shell. |
| `run.sh` | Boots the kernel and the generated archive in QEMU. |

