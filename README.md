# mpc-remote-build-test

Test: can the **MPC Sample** get a plugin built *somewhere else* and loaded on the device,
instead of compiling on the MPC itself?

- Push a change to `main` -> GitHub builds it on a native **arm64 Linux** machine -> the result
  is published as the `latest` release file `stereo-delay-arm64.so`.
- Anyone (including the MPC) can download it without a token:
  `https://github.com/StemBred/mpc-remote-build-test/releases/download/latest/stereo-delay-arm64.so`

## What's inside
- `src/`, `framework/`, `tools/exports.map`, `plugin.json`: the **Stereo Delay** example from
  inMusic's official MPC Plugin SDK (MIT, see `LICENSE-akai-sdk`).
- `build.sh`: the exact arm64 flags from the SDK's `build.py`, using Zig 0.13.
- `.github/workflows/build.yml`: the build job.

## Reference
Unchanged source must give sha256 `dfdd81e5...` = the same bytes as Akai's own `build.py`
output and the copy compiled **on the MPC**.

## Compare
| where it builds | first build | rebuild |
|---|---|---|
| on the MPC (Zig 0.13) | 4.2 min | ~13-14 s |
| GitHub arm64 runner | (this test) | (this test) |
