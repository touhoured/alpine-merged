#!/bin/sh
set -e

cd "$(dirname "$0")"
branch=$1
arch=$(apk --print-arch)
repository="https://cdn.alpinelinux.org/v$branch/main"
release=$(apk --no-cache --repositories-file /dev/null --repository "$repository" search --exact alpine-release)
release=${release#alpine-release-}
release=${release%-r*}
build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT

git clone --quiet --depth 1 --branch "$branch-stable" \
    https://github.com/alpinelinux/aports.git "$build_dir/aports"

BOOTSTRAP_USR_MERGED=1 "$build_dir/aports/scripts/mkimage.sh" \
    --profile minirootfs \
    --tag "$release-merged" \
    --arch "$arch" \
    --repository "$repository" \
    --outdir "$build_dir/out" \
    --checksum

archive="alpine-minirootfs-$release-merged-$arch.tar.gz"
rootfs="$build_dir/rootfs"
mkdir "$rootfs"
tar -xzf "$build_dir/out/$archive" -C "$rootfs"
for dir in bin sbin lib; do
    test "$(readlink "$rootfs/$dir")" = "usr/$dir"
done

mkdir -p dist
cp "$build_dir/out/"* dist/
