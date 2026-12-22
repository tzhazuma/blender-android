# Blender for Android (arm64-v8a) — community port

Unofficial Android port of [Blender](https://www.blender.org/) built from the official
[`blender/blender` `android` branch](https://projects.blender.org/blender/blender/src/branch/android)
with the port patches in `patches/` (see `patches/README.md`) and the official prebuilt
`lib-android_arm64` dependency archive.

- `patches/` — the four patches applied on top of the upstream `android` branch
  (`blender-android-port`, `blender-android-saf-native`, `blender-android-saf-hook`,
  `blender-android-saf-java`), applied in that order with `git apply -p1`; newer `android`
  branch commits also need `blender-android-ndk28-compile-fixes.patch` (Clang 19 compile fix).
- `STATUS.md` — detailed port log from the original macOS build (CMake/Ninja commands,
  pitfalls §3.1–§3.15, runtime verification notes).
- `.github/workflows/build-blender-android.yml` — full cross-compile workflow run on
  GitHub Actions (`workflow_dispatch`, `ubuntu-latest`, NDK 28.2.13676358):
  clones Blender `android` branch + `lib-android_arm64` + host `lib-linux_x64`,
  copies Vulkan 1.4 headers into the android deps, applies the 4 patches, configures
  with `platform_android_toolchain.cmake` (`Release`, ccache), builds `ninja blender`
  plus the draco/meshopt bridge libs and all OSL `.oso` objects, strips `libblender.so`,
  runs `cmake --install` + `platform_android_stage.cmake`, builds the APK with
  Gradle 9.4.1 / AGP 9.2.0 on JDK 21, verifies it (`aapt2 dump badging`,
  `apksigner verify`, `llvm-readelf`, exported `_ZNSt6__ndk113__hash_memoryEPKvm`),
  and publishes a GitHub Release with the APK and `SHA256SUMS.txt`.
  Build progress is posted to the pinned `[CI] Blender Android APK build progress` issue.
- `scripts/ci-verify-patches.sh`, `.github/workflows/verify-upstreams.yml` — check that
  the four patches still apply to upstream refs.

## Releases

APKs are published on the [Releases](../../releases) page. Each release note records the
exact upstream commit, Blender version (`versionName`), CI run, and verification output.
APKs are signed with the Android debug keystore (upstream `release/android` default) and
are not tested on a physical device by CI.

## Building manually

See `STATUS.md` §2.2 / §3 (macOS host) or the CI workflow (Linux host, substitute
`lib/linux_x64` for `lib/macos_arm64` as host deps and copy Vulkan headers from it).
