#!/bin/bash
qemu-system-x86_64 -kernel /boot/vmlinuz-linux -initrd ./build-busybox.cpio  -append 'console=tty50' -nographic 2>&1
