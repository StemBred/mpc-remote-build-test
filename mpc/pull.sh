#!/bin/sh
# pull.sh SHA7  - on the MPC: wait for GitHub's build of that commit, download it, verify its checksum.
# Needs PROXY=host:port when the MPC reaches the internet through the PC tunnel.
sha=$1; D=/run/sb-d; B=https://github.com/StemBred/mpc-remote-build-test/releases/download/build-$sha
t0=$(date +%s); cd $D
until ./fetch.sh $B/stereo-delay-arm64.so.sha256 so.sha256 >/dev/null 2>&1; do
  [ $(( $(date +%s) - t0 )) -gt 600 ] && { echo "gave up waiting"; exit 1; }; sleep 5; done
t1=$(date +%s)
./fetch.sh $B/stereo-delay-arm64.so stereo-delay-arm64.so || exit 2
want=$(cut -d' ' -f1 so.sha256); got=$(sha256sum stereo-delay-arm64.so | cut -d' ' -f1)
t2=$(date +%s)
echo "waited_for_build=$((t1-t0))s download=$((t2-t1))s total=$((t2-t0))s size=$(wc -c < stereo-delay-arm64.so)"
[ "$want" = "$got" ] && echo "checksum OK ${got%${got#????????}}" || { echo "CHECKSUM MISMATCH"; exit 3; }
