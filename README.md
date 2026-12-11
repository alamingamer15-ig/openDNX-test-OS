# openDNX test OS

Experimental test operating-system image and initramfs workspace for the
[openDNX](https://github.com/alamingamer15-ig/def-not-linux) kernel.

This repository is kept separate from the kernel so test root filesystems,
userspace utilities, and boot images can evolve independently.

## Current state

The repository starts with an initramfs scaffold. It is not yet a complete
bootable OS: the kernel must provide the corresponding initramfs loading,
userspace execution, and system-call support.

## Layout

```text
rootfs/                 Root filesystem contents
  init                  Initial userspace entry point (PID 1)
  bin/                  Userspace utilities added during the build
  etc/                  Basic OS configuration
scripts/
  build-initramfs.sh    Build a compressed newc initramfs archive
build/                  Generated artifacts (not committed)
```

## Build the initramfs

Requirements:

- A POSIX-compatible shell
- GNU `cpio`
- `gzip`
- A **statically linked** BusyBox binary built for the target architecture

Run:

```sh
BUSYBOX=/path/to/static/busybox sh ./scripts/build-initramfs.sh
```

The output is:

```text
build/initramfs.cpio.gz
```

The archive uses the Linux-compatible `newc` cpio format. This only defines
the archive format; it does not imply that openDNX already implements every
Linux initramfs or userspace interface.

## Notes

- Do not commit generated archives or copied BusyBox binaries.
- The BusyBox binary must match the architecture and ABI supported by the
  kernel's userspace execution path.
- The initial `/init` expects a `/bin/sh` applet provided by BusyBox.
- Mounting procfs, sysfs, and devtmpfs is best-effort and depends on kernel
  support.

## License

See [LICENSE](LICENSE).
