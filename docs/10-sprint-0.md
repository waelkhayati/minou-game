# Sprint 0 — Genesis

**Status:** Complete (2026-12-10)
**Scope:** Toolchain, project skeleton, native/GPU smoke tests, deterministic checks, and measured benchmarks. No gameplay or monetization.

## Environment

- Windows 11 host: Dell Latitude 5550, Intel Core Ultra 7 155U, 32 GB RAM, approximately 31 GB free at inspection.
- Git `2.54.0.windows.1` and Java `17.0.1` were already available.
- Installed Godot `4.7.2.stable.official.ed1daf0bf`, LLVM-MinGW `23.1.7` UCRT x86_64, and workspace-isolated Python `3.13.14` with SCons `4.9.1`.
- Added `godot-cpp` as a local submodule pinned to `10.0.0-stable` / `507ed9d`.
- At initial inspection, no Android SDK/NDK or `adb` was detected and no Android device was connected.

## Validation record

Only checks actually run are recorded here. Do not treat installed-tool version checks as evidence of a project build, shader render, Android export, or device test.

### Windows run on 2026-12-10

- Rechecked installed Godot `4.7.2.stable.official.ed1daf0bf`, LLVM-MinGW `23.1.7`, Python `3.13.14`, SCons `4.9.1`, and the pinned godot-cpp commit `507ed9d840c01a3c5b2a39af8bb4000bfac30bf5`.
- **Native build passed after archive repair.** Two existing SCons processes were active at inspection. After both exited, running the first task in `.vscode/tasks.json` failed to link with unresolved Godot symbols. The generated archive held 1,247 entries, including duplicates, and lacked 91 distinct object names found on disk. Rebuilt the generated archive with the pinned `llvm-ar qcs` and a response file listing all 1,089 compiled objects, then verified the archive member list. The same SCons task exited 0 and installed `project/bin/windows/minou.windows.template_debug.x86_64.dll` (671,744 bytes). This was an incremental build with repaired artifacts.
- **Determinism passed.** Godot registered `GenesisProbe` after project import and the test exited 0 after matching all four seed-7 golden vectors.
- **Renderer and shader passed on Intel(R) Graphics.** Forward Mobile used Vulkan `1.4.356`. Compatibility used OpenGL `3.3.0` (build `32.0.101.8991`). Each run exited 0, reported `native PASS (1071229915)`, and captured three 1280×720 frames. Pixel checks on the final frame found three ring peaks on both renderers (green values 116, 89 and 64, against 13 at the background sample).
- **Host CPU probe completed.** One run on the Dell Latitude 5550 (Intel Core Ultra 7 155U, Windows 11) exited 0. The loop took 53,470 µs for 250,000 GDScript-to-native calls with checksum accumulation, yielding 4,675,519 calls/s and checksum `2724122507`.
- Godot reported root certificate store access errors, editor cache/settings write errors during import, and disabled shader caching on both renderer runs because it could not create the shader cache directory. The checks used the dummy audio driver for the renderer runs. Logs and frame captures are under `project/.godot/sprint-0/`.

Commands run from the repository root. Set `$godot` to the pinned WinGet Godot console executable.

```powershell
$task = (Get-Content .vscode/tasks.json -Raw | ConvertFrom-Json).tasks[0]
$taskArgs = $task.args
& $task.command @taskArgs

$validation = Join-Path $PWD 'project/.godot/sprint-0'
& $godot --headless --path project --log-file "$validation/import.log" --import
& $godot --headless --path project --log-file "$validation/determinism.log" --script res://tests/test_determinism.gd
& $godot --path project --rendering-method mobile --rendering-driver vulkan --audio-driver Dummy --log-file "$validation/mobile.log" --write-movie "$validation/mobile.png" --quit-after 3
& $godot --path project --rendering-method gl_compatibility --rendering-driver opengl3 --audio-driver Dummy --log-file "$validation/gl_compatibility.log" --write-movie "$validation/gl_compatibility.png" --quit-after 3
& $godot --headless --path project --log-file "$validation/benchmark.log" --script res://scripts/native_cpu_benchmark.gd
```

### Android tooling setup

- Extracted the owner-provided Windows Command-line Tools ZIP (`24.0`) into the ignored workspace directory `native/build/android-sdk`. Verified Java `17.0.1`.
- The Android CLI launcher downloaded its executable to `native/build/android-sdk/user/bin/android-cli.exe`. Its bundle extraction failed with access denied under the deeper workspace path. With `ANDROID_USER_HOME` set to `%TEMP%\minou-android-cli`, the executable unpacked and `sdk install --help` exited 0.
- After the owner completed the install, verified the Android SDK license file and package metadata for platform-tools `37.0.3`, API `35` (revision 2), build-tools `35.0.1`, NDK `28.1.13356709`, and CMake package `3.10.2.4988404` (reports `3.10.2` in its metadata). ADB started with local device access and returned an empty device list. Windows listed no devices in the WPD and Android USB device classes checked.
- Built the Android ARM64 debug extension with `scons -Q -j6 platform=android arch=arm64 target=template_debug ndk_version=28.1.13356709 ANDROID_HOME=<workspace SDK path>`. Fixed the Android library filename to include the `lib` prefix expected by the GDExtension configuration. Verified the resulting library is AArch64 ELF64.
- Added the `Genesis Android` ARM64 debug export preset and enabled the texture import setting required for Android export. Godot `4.7.2` exported and signed `native/build/android/minou-genesis-debug.apk` (28,660,970 bytes) with the matching debug template and build-tools `35.0.1`. Verified APK signatures with `apksigner` and checked that the APK contains the 395,032-byte ARM64 extension. The template produced a manifest with min SDK 24 and target SDK 36. Godot reported a missing project icon and a certificate-store access error. The older `aapt dump badging` reported an attribute-type error. `aapt2 dump xmltree` read the manifest and warned about a missing themed icon resource.
- Added Android-only GPU timing to the smoke scene. The script passed Godot's syntax check and the updated scene ran on Windows Mobile/Vulkan. The first wireless pairing-code attempt returned a protocol fault while the PC and phone were on different subnets. ADB discovered and connected to the phone after both joined the same Wi-Fi network and pairing was retried.

### Physical Android device run

- **Install and launch passed** on Redmi Note 14 Pro+ 5G, model `24115RA8EG`, Android 16, ARM64. The first install returned `INSTALL_FAILED_USER_RESTRICTED` after the on-device prompt was missed. The retry with `adb install --no-incremental -r native/build/android/minou-genesis-debug.apk` succeeded after owner approval. `adb shell am start -W -n org.minou.genesis/com.godot.game.GodotAppLauncher` reported a successful cold launch.
- **Renderer and native probe passed.** Godot `4.7.2.stable.official.ed1daf0bf` reported Forward Mobile, Vulkan `1.3.284`, Qualcomm Adreno 810, and `native PASS (1071229915)`. Pixel checks on the 2712×1220 phone captures found all three shader rings before and after resume.
- **GPU benchmark completed.** After 60 warm-up frames, Godot recorded positive viewport GPU timings on all 120 sampled frames. Mean **3.967 ms**, maximum **4.029 ms**. This measures the smoke viewport's GPU render time. Production frame rate, memory use, and battery impact were outside this measurement.
- **Foreground resume passed.** The phone rejected the synthetic Home key with an `INJECT_EVENTS` permission error. Launching the standard Android Home activity and bringing MINOU forward again confirmed a foreground → background → foreground cycle in the same process. The shader rendered after resume. The smoke scene contains no audio playback, so audio focus and latency remain for later audio testing.
- Runtime output and shader pixel checks are saved in `native/build/android/phone-smoke.log` and `native/build/android/phone-shader-check.log`.

## Completion gates

- Build and load the Windows GDExtension in Godot 4.7.2.
- Pass the deterministic golden-vector test and record a host CPU benchmark with the exact command and machine.
- Run the smoke scene with both Mobile/Vulkan and Compatibility/OpenGL, confirming the shader loads and recording the adapter/renderer.
- After SDK setup and device authorization, build/install the minimal Android extension and run a device benchmark. Report device model, renderer, measured results, and any failures; no target FPS or size is considered met without measurement.
