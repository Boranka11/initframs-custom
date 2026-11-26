#!/bin/bash

rootfs=$(mktemp -d)
mkdir -p "${rootfs:?}/bin"
install -m 755 /usr/lib/initcpio/busybox "${rootfs:?}/bin/busybox"
ln -s busybox "${rootfs:?}/bin/sh"

install -D -m 755 /usr/lib/libcrypt.so.2 "${rootfs:?}/usr/lib/libcrypt.so.2"                             
install -D -m 755 /usr/lib/libc.so.6 "${rootfs:?}/usr/lib/libc.so.6"
install -Dm755 /usr/lib64/ld-linux-x86-64.so.2  "${rootfs:?}/lib64/ld-linux-x86-64.so.2"

printf '%s\n' '#!/bin/sh' 'exec /bin/sh -i' > "$rootfs/init"
chmod +x "$rootfs/init"


( cd "${rootfs:?}" && find . -print0 | cpio --null -o -H newc  ) > build-busybox.cpio

