#!/bin/sh
set -eu

REPO_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
ROOTFS="$REPO_ROOT/rootfs"
BUILD_DIR="$REPO_ROOT/build"
OUTPUT="$BUILD_DIR/initramfs.cpio.gz"

: "${BUSYBOX:?Set BUSYBOX to a statically linked BusyBox binary for the target architecture}"

if [ ! -f "$BUSYBOX" ] || [ ! -x "$BUSYBOX" ]; then
    echo "error: BUSYBOX must point to an executable file: $BUSYBOX" >&2
    exit 1
fi

for tool in cpio gzip install ln; do
    command -v "$tool" >/dev/null 2>&1 || {
        echo "error: required tool not found: $tool" >&2
        exit 1
    }
done

mkdir -p "$ROOTFS/bin" "$ROOTFS/dev" "$ROOTFS/proc" "$ROOTFS/sys" "$ROOTFS/tmp" "$BUILD_DIR"
install -m 0755 "$BUSYBOX" "$ROOTFS/bin/busybox"

# The kernel executes /init through its #!/bin/sh interpreter.
ln -sf busybox "$ROOTFS/bin/sh"

chmod 0755 "$ROOTFS/init"

(
    cd "$ROOTFS"
    find . -print | LC_ALL=C sort | cpio -o -H newc
) | gzip -n -9 > "$OUTPUT"

echo "Created: $OUTPUT"
