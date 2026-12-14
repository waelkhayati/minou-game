# Sprint 0 checks

Run the deterministic extension check from the repository root:

```powershell
godot --headless --path project --script res://tests/test_determinism.gd
```

Run the host CPU probe benchmark:

```powershell
godot --headless --path project --script res://scripts/native_cpu_benchmark.gd
```

For native builds, prepend the installed LLVM-MinGW `bin` directory to `PATH`, then run:

```powershell
.\.venv\Scripts\scons.exe platform=windows use_mingw=yes use_llvm=yes target=template_debug arch=x86_64
```

Open the project and run its main scene once the extension is built to exercise the GPU shader. Repeat with the Compatibility renderer. Record the machine, renderer, adapter, exact command, and observed result in `docs/10-sprint-0.md`; host measurements do not establish Android performance.

## HUD and settings navigation regression

Run the focused UI check from the repository root:

```powershell
godot --headless --path project --script res://tests/test_ui_feedback.gd
```

It verifies rotation of the setup hint, both How to play entry points, the alignment demo, Settings navigation, and the gameplay HUD.

Verified on 2026-12-10 with Godot `4.7.2.stable.official.ed1daf0bf`: all UI assertions passed, including activating Return home from pause. Godot still reports two ObjectDB instances at headless shutdown; the test exits successfully, but this warning remains to investigate.

## Sprint 1 entry verification

Verified on 2026-12-10 with Godot `4.7.2.stable.official.ed1daf0bf`.

- Reran the first SCons task in `.vscode/tasks.json`. The incremental Windows build exited 0. Reran the native deterministic script above. All four seed-7 golden vectors matched and the script exited 0.
- Reran the host CPU probe above. The script exited 0 after 250,000 calls in 46,190 µs, reporting 5,412,427 calls/s and checksum `2724122507`. Both headless runs reported a root certificate store access error. Fresh runtime logs are under `project/.godot/sprint-1-verification/`.
- Rechecked the saved Windows Mobile/Vulkan and Compatibility/OpenGL logs and final 1280×720 captures. Both captures had three expected ring peaks. The renderer scenes were checked from saved evidence for this entry.
- Rechecked the saved Android device and shader-check logs, the APK signature, and the packaged ARM64 binary hash against `project/bin/android/libminou.android.template_debug.arm64.so`. The device logs show the native probe pass and 120/120 GPU samples with a 3.967 ms mean and 4.029 ms maximum. The physical device was not rerun for this entry. See [Sprint 0 report](../docs/10-sprint-0.md).

## Playable MVP validation

Run from the repository root with pinned Godot 4.7.2:

```powershell
godot --headless --path project --script res://tests/test_wave_round.gd
godot --headless --path project --script res://tests/test_wave_journey.gd
godot --headless --path project --script res://tests/test_determinism.gd
```

Verified on 2026-12-10:

- The wave model passed focused tests for the motion and radius equations, exact alignment, seeded replay, midpoint ties and generated bounds. The Classic play-loop test passed for captures, score, combo, cooldown input lock, lives, timeout and end of journey. The existing native golden-vector test passed, and the standalone Genesis scene reported its native probe pass in a headless run.
- Launched the playable scene under Windows Forward Mobile / Vulkan on Intel(R) Graphics. The scene reached its ready marker. Godot reported certificate-store and shader-cache access errors in the Windows validation environment.
- Exported `MINOU MVP Android` as `native/build/android/minou-mvp-debug.apk` (28,694,832 bytes) and verified its signatures and packaged ARM64 library. Manifest inspection confirmed package `org.minou.mvp` and portrait orientation. Export reported certificate-store access and missing icon errors, and manifest inspection warned of a missing themed icon resource.
- Installed with `adb install --no-incremental -r` and launched on Redmi Note 14 Pro+ 5G, Android 16, ARM64. Confirmed the app was foregrounded, with a 1220×2712 portrait capture and Forward Mobile / Vulkan 1.3.284 on Adreno 810. App logs verified touch captures, misses, combo milestones and a completed journey with **10 captures and 774 points**, followed by a retry and fresh captures.

Host logs are under `project/.godot/mvp-validation/`. The device log is `native/build/android/mvp-phone.log`. Audio, gallery persistence, onboarding, the other difficulty presets and the full visual effects pass remain outside this MVP. The Sprint 0 GPU measurements apply to the Genesis scene.

### Alignment feedback investigation

Reconstructed the sequence of rounds for two seeds from the phone playtest, using the recorded capture and miss outcomes, and sampled each recreated round at 120 Hz. This check sampled candidate tap times and did not recover the owner's exact tap timestamps.

- Of 7,155 samples accepted by the current RMS rule, 1,208 had an effective frequency spread above 0.20 lobes per revolution.
- In round 3 of seed `1636985583`, the current rule accepted a tap candidate at 0.000 s with an RMS ratio of 0.804. Effective frequencies ranged from 6.367 to 7.927 lobes per revolution, a spread of 1.560.
- The diagnostic log is `project/.godot/mvp-validation/alignment-gap.log`. This investigation preceded the approved trial change.

### MINOU 1.0.1 frequency-limit validation

- The wave test passed at effective frequency spreads of 0.00, 0.19, and 0.20, returned the original RMS ratio for those samples, and rejected 0.201. The exact meeting retained a zero ratio. The Classic journey test confirmed that the reproduced opening tap now costs one life and awards no points. The native golden vectors passed again.
- Exported and signature-verified `native/build/android/minou-mvp-1.0.1-debug.apk`. ADB installed it over the existing MVP and reported version name `1.0.1`, version code 2.
- The first cold-start process failed to create its Vulkan surface. The next startup on the Redmi Note 14 Pro+ 5G initialized Adreno 810 with Mobile/Vulkan and logged `MINOU_MVP ready renderer=mobile`. The phone check verified startup. The frequency-limit behavior was exercised by the host regression tests. Logs are in `project/.godot/mvp-validation/frequency-limit/` and `native/build/android/mvp-1.0.1-phone.log`.

### MINOU 1.1.0 difficulty validation

- The wave, journey, and Genesis golden-vector scripts passed on Godot 4.7.2. The journey test verified 100/75/55 percent timing tolerances, unchanged seeded meeting times, Expert's perfect-only cue and valid non-perfect captures, and Master's hidden cue with an active timer.
- A headless scene check selected Expert through the implemented picker and verified **Tap now** was shown at exact alignment and hidden at a valid non-perfect tap time. In Master, the indicator was hidden and the timer was visible.
- Exported and signature-verified `native/build/android/minou-mvp-1.1.0-debug.apk`. The installed APK matched the exported SHA-256. ADB reported version name `1.1.0`, version code 3, and a successful cold launch on the Redmi Note 14 Pro+ 5G. Device logs showed Mobile/Vulkan initialization and Classic touch captures, a milestone, and misses. Expert and Master behavior was verified on the host.
- Logs are in `project/.godot/mvp-validation/difficulty/` and `native/build/android/mvp-1.1.0-phone.log`.

### Minou 1.2.0 Cosmos validation

- The visual scene check passed under Windows Forward Mobile/Vulkan 1.4.356 and Compatibility/OpenGL 3.3.0. It verified Nebula at startup, palette changes on retry, the 240-star cap, one shockwave and 19 particles for the first ordinary capture, three shockwaves for enhanced captures, 65 milestone particles, and burst suppression with Reduced motion. Readback on both renderers confirmed that the background tint varied across the viewport.
- The wave-round, journey, and native deterministic test scripts all passed. Logs and visual captures are under `project/.godot/mvp-validation/`.
- Exported and signature-verified `native/build/android/minou-mvp-1.2.0-debug.apk` (28,707,529 bytes). The first device update was interrupted when wireless ADB dropped. After reconnecting, installation succeeded on the Redmi Note 14 Pro+ 5G. ADB reported version 1.2.0, version code 5, and the installed APK hash matched the signed export.
- Device logs in `native/build/android/mvp-1.2.0-phone.log` show a cold launch on Mobile/Vulkan 1.3.284 (Adreno 810), a Classic journey in Nebula, and two successful touch captures.

### Minou 1.3.0 Symphony validation

- An engine mixer capture with the Dummy audio driver saw ambient pads and capture effects on their expected buses. It verified ducking, a silent paused mix, and nonzero output when the journey resumed. The measured normalized peaks were 0.014312 for the ambient sample, 0.270487 for the effects bus capture, 0.000000 during pause, and 0.015047 after resume.
- A scheduler test observed all six layers, exercised layer fade-in and fade-out, and confirmed MIDI 85 schedules as 73 in the music queue and stays 85 in the SFX queue. The wave-round, journey, and native deterministic tests passed.
- Exported and signature-verified `native/build/android/minou-mvp-1.3.0-debug.apk` (28,720,133 bytes). The installed APK on the Redmi matched its SHA-256 and reported version 1.3.0, version code 6, and the granted Android VIBRATE permission. The cold launch reached the playable screen on Mobile/Vulkan 1.3.284.
- Host logs are under `project/.godot/mvp-validation/symphony/`. The device startup log is `native/build/android/mvp-1.3.0-phone.log`. Perceived sound balance, physical vibration feel and device audio latency require separate checks.
- When the owner reported no vibration, the Redmi showed system `haptic_feedback_enabled=0`. Its vibrator service recorded Minou's touch pulses (including the 12/18/24 ms milestone pulses) as `ignored_for_settings`. The installed app had the VIBRATE permission granted.

### Minou 1.3.1 playtest validation

- The wave-round, journey and native deterministic tests passed. The journey regression verifies that a Great capture resets the 90%+ display counter while the gameplay streak still reaches its milestone.
- The Windows Mobile/Vulkan scene check verified the **Difficulty** label, feedback positioning, capture and life-loss text, the visible combo counter, **You lost** and **Play again**, and local haptics-choice persistence. Host logs are under `project/.godot/mvp-validation/feedback/`.
- Exported and signature-verified `native/build/android/minou-mvp-1.3.1-debug.apk`. The Redmi reported version 1.3.1, version code 7, with the installed APK matching the signed export. The first-launch dialog recognized system haptics were off, opened MIUI Sound & vibration, and detected the setting enabled on return. The local preference contained `version=1` and `enabled=true`.
- Device logs recorded ordinary captures and a combo milestone after enabling haptics. Android's vibrator service reported the 12 ms capture pulse and the 12/18/24 ms milestone pulses as `finished`. This confirms Android completed those requests. The app log is `native/build/android/mvp-1.3.1-phone.log`.

### Minou 1.3.2 feedback validation

- The Windows Mobile/Vulkan scene check verified that **Tap now** stays above the waves, the reaction text aligns with the wave center, and **Excellent** appears without a prefix. It checked expansion from the center on the same bloom clock, fading as the bloom ends, the static grade under Reduced motion, and centered life-loss text.
- The wave-round, journey, and native deterministic tests passed. The signed portrait APK is `native/build/android/minou-mvp-1.3.2-debug.apk`. Host logs and a capture frame are under `project/.godot/mvp-validation/center-feedback/`.
- ADB installed version 1.3.2 (version code 8) on the Redmi Note 14 Pro+ 5G. The installed APK matched the signed export. Device logs in `native/build/android/mvp-1.3.2-phone.log` verified startup on Mobile/Vulkan, the start of a Classic journey, and a successful touch capture.

### Minou 1.3.3 capture color validation

- The Windows Mobile/Vulkan scene check compared the centered grade color with the Stellar Bloom shader accent for all six palettes, including the base accent and all five milestone tiers. The capture and life-loss placement, bloom timing, static Reduced motion grade and separate **Tap now** cue also passed.
- The wave-round, journey and native deterministic tests passed. The local capture frame and logs are under `project/.godot/mvp-validation/feedback-color/`. The exported APK is `native/build/android/minou-mvp-1.3.3-debug.apk`.
- Installed and launched version 1.3.3 (version code 9) on the Redmi Note 14 Pro+ 5G. The installed APK matched the signed export. Device logs in `native/build/android/mvp-1.3.3-phone.log` recorded seven touch captures, including two milestone events and a perfect capture.

### Minou 1.3.4 feedback exit validation

- The Windows Mobile/Vulkan scene check verified that centered capture text stays fully opaque through its initial display, then grows as its opacity falls and reaches zero before the next round. It also verified the life-loss exit, the still Reduced motion feedback, and **Tap now** remaining in its separate upper label.
- The wave-round, journey and native deterministic regressions passed. The host logs are under `project/.godot/mvp-validation/feedback-exit/`, and the signed APK is `native/build/android/minou-mvp-1.3.4-debug.apk`.
- Installed version 1.3.4 (version code 10) on the Redmi Note 14 Pro+ 5G and matched its APK to the signed export. Logs in `native/build/android/mvp-1.3.4-phone.log` show a Mobile/Vulkan cold start and five touch captures, including two milestones.

### Minou 1.3.5 stroke removal validation

- The Windows Mobile/Vulkan scene check verified the centered feedback label resolves to outline size zero. The expanding fade, static Reduced motion presentation and separate cue also passed. The validation log is `project/.godot/mvp-validation/no-stroke/visual-test.log`.
- Installed version 1.3.5 (version code 11) on the Redmi. The installed APK matched the signed export. `native/build/android/mvp-1.3.5-phone.log` records the launch, a capture and a miss.

### Minou 1.4.0 Identity validation

- The Windows launch and menu check passed on Forward Mobile/Vulkan 1.4.356 and Compatibility/OpenGL 3.3.0. It exercised the opening Sapphire mark, O morph and centering, Stellar Bloom and star reveal, Reduced motion crossfade, Settings, difficulty setup, a capture and Return home. Menu captures and host logs are under `project/.godot/mvp-validation/identity/`.
- The wave-round, journey and native deterministic regressions passed. Exported and signature-verified `native/build/android/minou-mvp-1.4.0-debug.apk` (29,028,974 bytes).
- Decoded the packaged classic and adaptive launcher resources. The classic icon is 192×192 at xxxhdpi and retains blue ring detail at 48×48 mdpi. The adaptive foreground and background are 432×432. The colored foreground reached a measured maximum radius of 120 px from the center within the 132 px safe zone. The export reported the pre-existing missing themed icon resource warning.
- The Redmi disappeared from wireless ADB before the first transfer. After reconnecting, ADB installed version 1.4.0 (version code 12) and its APK hash matched the signed export. The device log at `native/build/android/mvp-1.4.0-phone.log` shows a Mobile/Vulkan cold launch, completion of the Identity menu transition, and a successful capture after starting a Classic journey.

### Minou 1.4.1 lighting and combo experiment

- The Windows scene check passed on Forward Mobile/Vulkan 1.4.356 and Compatibility/OpenGL 3.3.0. It verified the lighting from full timer to expiry, including 84% background and star brightness and 93% wave brightness at expiry. It exercised the first capture without a combo line, **Combo ×2** beneath the second qualifying grade, the flight to **Highest combo**, ties leaving the header unchanged, and a new record replacing it. The scene showed **Miss** on a missed tap. Reduced motion kept lighting steady and updated the record immediately.
- The wave-round, journey, and native deterministic regressions passed on Godot 4.7.2. The journey test verified that a lower grade or a timeout resets the current combo while the highest combo stays, and that a new journey clears the record. Host logs are in `project/.godot/mvp-validation/combo-light/`.
- Exported and signature-verified `native/build/android/minou-mvp-1.4.1-debug.apk` (29,033,070 bytes). Windows Godot reported the existing certificate-store error, and the export reported the existing themed icon warning.
- Installed version 1.4.1 (version code 13) on the Redmi Note 14 Pro+ 5G. The installed APK matched the signed export. The device log at `native/build/android/mvp-1.4.1-phone.log` shows a Mobile/Vulkan cold launch, arrival at the home screen, and a capture in a Classic journey. The lighting and combo visuals were checked on Windows.

### Minou 1.4.2 timer fade validation

- Compared rendered pixels at four timer positions in all six palettes on Windows Forward Mobile/Vulkan 1.4.356 and Compatibility/OpenGL 3.3.0. In Nebula, the center sky's normalized RGB luma fell from 0.085 at full time to 0.076 at 75% time remaining and 0.059 at 1% remaining. Sampled wave pixels remained at least four times brighter than the center sky at 1% time remaining in all palettes. The Pause button sample stayed steady, and Reduced motion held the lighting multipliers at full strength.
- The wave-round, journey and native deterministic regressions passed. Logs and test frames are in `project/.godot/mvp-validation/visible-light/`. Godot reported the known Windows certificate-store error and an object cleanup warning at the end of the scene harness.
- Exported and signature-verified `native/build/android/minou-mvp-1.4.2-debug.apk`. Its manifest reports version 1.4.2 (version code 14), and the APK contains the updated script and shaders. The manifest tool reported the existing themed icon warning.
- Installed version 1.4.2 on the Redmi Note 14 Pro+ 5G and verified that the installed APK matched the signed export. The device log at `native/build/android/mvp-1.4.2-phone.log` records a Mobile/Vulkan cold launch, the home screen, and the start of a Classic journey. Fade visibility was measured from the Windows render captures.

### Minou 1.4.3 timer vignette validation

- Windows Forward Mobile/Vulkan 1.4.356 and Compatibility/OpenGL 3.3.0 passed the rendered check across all six palettes. At four timer positions, the sampled edge darkened at each step. With 1% time remaining the edge was 79% or more darker than the corresponding frame with the extra vignette disabled. The center and Pause button samples stayed clear of the added vignette. Full time and Reduced motion both used the base vignette.
- The wave-round, journey and native deterministic tests passed. The render harness reported the known Windows certificate-store error and a cleanup warning on the Vulkan run. Captures and logs are under `project/.godot/mvp-validation/timer-vignette/`.
- Exported and signature-verified `native/build/android/minou-mvp-1.4.3-debug.apk`; the manifest reported version 1.4.3, version code 15, and the existing themed icon resource warning.
- ADB installed 1.4.3 on the Redmi Note 14 Pro+ 5G and matched the installed APK to the signed export. `native/build/android/mvp-1.4.3-phone.log` records Forward Mobile/Vulkan initialization and arrival at the home screen. The vignette measurements come from the Windows render captures.

### Minou 1.4.4 heart HUD validation

- The Windows scene check passed on Forward Mobile/Vulkan 1.4.356 and Compatibility/OpenGL 3.3.0. It exercised Expert setup, the HUD without difficulty text, three filled hearts at start, and the rightmost filled heart pulsing and settling into an outline after a miss. It also checked a timeout, final loss before the result, refill on retry, the accessibility name, and the immediate update in Reduced motion.
- The wave-round, journey and native deterministic tests passed. Render captures and logs are under `project/.godot/mvp-validation/life-hearts/`. The Windows scene harness reported the existing root certificate error and ObjectDB cleanup warning.
- Exported and signature-verified `native/build/android/minou-mvp-1.4.4-debug.apk` and confirmed it contains the heart script. The manifest has version 1.4.4 (version code 16) and the existing themed icon warning.
- The Redmi reported version 1.4.4 (version code 16) and the installed APK matched the signed export. The first process lookup returned no PID. A follow-up launch request reached a running instance, and `native/build/android/mvp-1.4.4-phone.log` verifies Mobile/Vulkan initialization, arrival at the home screen, and Classic journeys started.

### Sprint 6 Discovery validation

Run from the repository root with Godot 4.7.2.

```powershell
godot --headless --path project --script res://tests/test_discovery.gd
```

- The Discovery test passed headless and on Windows Forward Mobile/Vulkan 1.4.356 and Compatibility/OpenGL 3.3.0. It verified first-launch Arrival, skip without First Light, replay, the wider Discovery window, the Precision grade threshold, three total Creation captures across a failed attempt, the 12-second Infinity timer and its retry, and First Light after completion.
- Verified independent mixer gain and mute, Minimal capture particle count, the setup hint toggle and persistence of player choices and First Light after relaunch. The wave-round, journey, native golden-vector and UI navigation checks passed. Logs and Windows captures are under `project/.godot/discovery-validation/`. Godot reported the existing Windows certificate-store error.
- Exported and signature-verified `native/build/android/minou-mvp-1.5.0-debug.apk` (29,062,569 bytes), version code 17, and verified the installed APK SHA-256 on the Redmi Note 14 Pro+ 5G. The manifest tool reported the existing themed icon resource warning.
- The Redmi started the signed build on Mobile/Vulkan 1.3.284. `native/build/android/mvp-1.5.0-phone.log` records successful touch captures in Discovery, Precision, Creation and Infinity and records First Light awarded at completion. Device readback confirmed `tutorial_seen=true` and `first_light=true` in the local file. Replay and full preference reload checks were exercised on Windows.

### Minou 1.5.1 padding validation

- Rendered the current home, setup, difficulty and effects pickers, Settings, About and haptics dialogs, tutorial, pause, result and live HUD. Compared compact 365×650 and tall 365×810 windows on Forward Mobile/Vulkan and a 320×568 window on Compatibility/OpenGL using the project’s portrait stretch settings. The Windows haptics layout check enabled the UI row without opening system settings.
- Verified that the menu cards stayed within the viewport with the gameplay header and footer hidden, in-card buttons used at least 44 logical units in those layouts, and the padded dialog actions measured 45 logical units. Also checked the timer, hearts, capture grade expansion and combo presentation. Logs and captures are under `project/.godot/ui-padding/`.
- The Discovery, navigation, wave-round, journey and native golden-vector tests passed. Exported and signature-verified `native/build/android/minou-mvp-1.5.1-debug.apk` with version code 18. The tools reported the existing Windows root certificate and Android themed icon warnings.
- The installed APK matched the signed export on the Redmi. `native/build/android/mvp-1.5.1-phone.log` verifies Mobile/Vulkan startup, and a foreground capture shows the Arrival card. The stored tutorial completion and First Light flags remained set after the update.

### Minou 1.5.2 settings cleanup

- Navigation and Discovery passed headless on Godot 4.7.2. The scene test checked that the hint and motion controls are gone and that both setup reminders show even when a legacy save had hints turned off. The retired motion value was ignored, and saving preserved the current audio, effects and First Light data without either retired key.
- Discovery also passed on Forward Mobile/Vulkan and Compatibility/OpenGL. The wave-round, journey and native golden-vector checks passed. Logs and captures are under `project/.godot/settings-cleanup/`. Godot reported the known Windows certificate-store error, and the navigation harness reported its existing ObjectDB cleanup warning.
- Exported and signature-verified `native/build/android/minou-mvp-1.5.2-debug.apk`, version code 19, and matched its hash after installation on the Redmi. `native/build/android/mvp-1.5.2-phone.log` verifies a cold launch to the menu on Mobile/Vulkan. The intro reported reduced motion off with the device animator duration scale at 1.0. Device readback still showed `tutorial_seen=true` and `first_light=true`.

### Minou 1.5.3 Settings layout

- The navigation and Discovery tests passed with Godot 4.7.2. Discovery verified the removed button, opening About, replaying the tutorial, and the launch behavior for new and returning players. Its scene checks passed on Forward Mobile/Vulkan and Compatibility/OpenGL. Logs and Settings captures are under `project/.godot/settings-no-intro/`.
- Exported and signature-verified `native/build/android/minou-mvp-1.5.3-debug.apk`, version code 20. The manifest tool reported the existing themed icon warning.
- The installed APK matched the signed export on the Redmi. The first launch failed to create a Vulkan surface. After retry, `native/build/android/mvp-1.5.3-phone.log` shows Mobile/Vulkan initialization, the home screen, and the start of a Classic journey.

### Minou 1.5.4 gameplay hints

- The final setup card fit with 28 logical pixels above and below it in a 365×650 Mobile/Vulkan window and in a 320×568 Compatibility/OpenGL window with portrait stretch applied. The difficulty picker and action buttons stayed visible. Logs and captures are under `project/.godot/mechanics-hints/`.
- The navigation, Discovery, wave-round, journey and native golden-vector tests passed. The navigation check covers the hint content, visibility in setup, and return from Settings.
- Exported and signature-verified `native/build/android/minou-mvp-1.5.4-debug.apk`, version code 21. The manifest tool reported the existing themed icon warning.
- The Redmi did not appear in the ADB device list. Its discovered wireless endpoint refused a reconnect, so device installation remained pending.

### Minou 1.5.5 How to play

- The navigation test verified all four tips rotate on fresh setup openings and that Back from the guide or Settings keeps the current tip. It also checked both guide entry points, the mechanics text, and the demo reaching Perfect. The Discovery, wave-round, journey and native golden-vector tests passed.
- The guide rendered on Windows with Mobile/Vulkan at 365×650 and Compatibility/OpenGL at 320×568. Both diagrams, the animated alignment and the final scroll section were visible. See the logs and captures under `project/.godot/how-to-play/`.
- Exported and signature-verified `native/build/android/minou-mvp-1.5.5-debug.apk`, version code 22. The Android manifest tool reported the existing themed icon warning.
- ADB found no connected Redmi or advertised wireless debugging endpoint. Installation remains pending.

### Minou 1.5.6 home galaxy

- Mobile/Vulkan and Compatibility/OpenGL captures at 365×650 showed the stars moving and changing brightness over time. The two reduced-motion frames matched pixel for pixel. Both runs verified that the main menu fit and that How to play opened the guide. Logs and captures are under `project/.godot/galaxy-menu/`.
- The headless UI and Discovery tests passed, including the main menu order of Begin journey, How to play and Settings. Godot logged the existing Windows certificate-store and navigation harness cleanup warnings.
- Exported and signature-verified `native/build/android/minou-mvp-1.5.6-debug.apk`, version code 23. The packaged home shader matched the tested source. The Android manifest tool reported the existing themed icon warning.
- When the Redmi reconnected, installed 1.5.6 and verified the APK hash. `native/build/android/mvp-1.5.6-phone.log` records a cold Mobile/Vulkan start. The Redmi foreground capture shows the galaxy and **How to play** directly below **Begin journey**.

### Minou 1.5.7 splash and glow

- Godot rendered the updated sky on Windows Mobile/Vulkan and Compatibility/OpenGL. The reduced-motion captures matched pixel for pixel. Captures and logs are under `project/.godot/moving-glow/`.
- Exported and signature-verified `native/build/android/minou-mvp-1.5.7-debug.apk`. The packaged splash image matched the solid dark adaptive icon background byte for byte.
- Installed 1.5.7 on the Redmi, verified the installed APK hash, and confirmed a cold Mobile/Vulkan launch reached the menu. The native splash frames were not captured on-device.

### Minou 1.5.8 buttons and icons

- UI navigation and Discovery tests passed. Mobile/Vulkan captures show matching outlined buttons and icon navigation on the home and setup screens. The guide rendered and returned to setup. Signed Android export verified.
- Installed build 1.5.8 on the Redmi. The installed APK matched the signed export, and Android reported a successful cold launch.

### Minou 1.5.9 launch and navigation layout

- Cold-start captures on the Redmi showed the 1.5.8 Android launch background at RGB (239, 237, 244). In 1.5.9 the sampled launch background was RGB (8, 13, 25), matching the intro. ADB installed the signed export, confirmed version 1.5.9, and recorded a successful cold start to the home menu on Mobile/Vulkan. Captures are under `native/build/android/cold-before-*.png` and `cold-after-*.png`.
- UI navigation and Discovery tests passed with workspace-local user data. Inspected Mobile/Vulkan captures of home, setup, settings, pause, and results under `project/.godot/navigation-layout/`.

### Sprint 7 Universes archive

- On Windows, Godot 4.7.2 passed `test_universe_archive.gd`, `test_ui_feedback.gd`, and `test_discovery.gd` with workspace-local user data. The archive test exercised the normal journey result route and read the exact capture and seed back from disk. A zero-capture result produced no record, and returning from Settings produced no duplicate. Logs are under `project/.godot/universes-validation/`. The headless run reported a certificate-store error and object cleanup warnings.

### Sprint 7 Universes gallery, Minou 1.6.0

- Windows Mobile/Vulkan and Compatibility/OpenGL passed `res://tests/test_universe_gallery.gd`. The test ran a 13-capture journey, opened the result artwork, renamed and favorited it, reopened the saved values from disk, switched layouts, checked fullscreen, and confirmed deletion. It rendered PNGs at 1080×1080, 1080×1920, and 1920×1080 and found that repeat square exports matched pixel for pixel within each renderer. Archive, UI, Discovery, and native golden-vector tests also passed. Captures, PNGs, and logs are under `project/.godot/sprint-7/`.
- Godot exported `native/build/android/minou-mvp-1.6.0-debug.apk`, version code 27. APK signature verification passed and the installed APK SHA-256 matched the export. The Redmi Note 14 Pro+ 5G cold-launched to the menu on Mobile/Vulkan. On-device logs and the local archive verified a real Classic run with a capture produced a saved universe.
- The Redmi saved two completed Classic runs, including a 17-capture run with 2,780 points. A phone capture shows the two artworks in My universes. The Windows Mobile/Vulkan gallery test passed again for 1.6.1. The signed 1.6.1 APK installed and cold-launched on the Redmi, its SHA-256 matched, and both gallery records remained on disk. Android rejected injected touch events, so the phone export requires a physical tap.

### Sprint 8 Journey, Minou 1.7.0

- `test_journey_progress.gd` passed on Windows Mobile/Vulkan and Compatibility/OpenGL. It exercised result feedback, rank thresholds, persistent records by preset, migration without duplication, Daily Resonance completion and independent records, exact seeded retries, and a simulated date rollover. Reviewed the rendered records, awards, daily, and results screens.
- Wave round, journey loop, UI navigation, Discovery, universe archive, gallery, and native golden-vector regressions passed. Evidence is under `project/.godot/sprint-8/`.
- Signature verification passed for `native/build/android/minou-mvp-1.7.0-debug.apk` (version code 29). Its installed SHA-256 matched. The Redmi cold-launched and its saved progress showed three existing gallery runs, 19 captures, the Classic 2,780-point best, and First Light imported. The daily touch-play flow was exercised in the Windows integration test.
- On the Redmi, Daily Resonance started with the expected date seed and logged six captures. Android recorded a SIGKILL with no cause before the run finished. The next launch reached the menu. A completed daily result and its persistence were verified on Windows only.

### Minou 1.7.1 pause menu

- The Windows UI test passed. It verified that Resume has no icon and returns to the active run.
- The signed Android APK installed as version 1.7.1 and cold-launched successfully on the Redmi.

### Minou 1.7.2 daily objectives

- The Windows Mobile/Vulkan integration test verified that Daily Resonance starts regular Expert gameplay with a visible objective, advances to the next objective during play, clears the HUD after the third, and updates the regular records and daily best. The pause/navigation regression also passed. Captures and logs are under project/.godot/sprint-8/.
- Installed 1.7.2 on the Redmi after wireless debugging reconnected. The installed APK matched the signed export and Android reported a successful cold launch.

### Minou 1.7.3 journal artwork

- The Windows Mobile/Vulkan journal test and headless UI test passed. Reviewed the illustrated Awards, Daily, and live objective screens in 450×1000 captures under project/.godot/sprint-8/.
- Installed and cold-launched the signed 1.7.3 build on the Redmi. The installed APK hash matched the export.

### Minou 1.7.4 illustration blending

- Windows Mobile/Vulkan and Compatibility/OpenGL journal tests passed. Reviewed the Awards, Daily, and active objective captures for the blended artwork and tinted UI. The headless UI navigation test passed.
- Installed and cold-launched the signed 1.7.4 build on the Redmi. The installed APK hash matched the export.

### Minou 1.7.5 live achievements

- Windows Mobile/Vulkan verified that achievements unlock during play, save before the result, and do not notify again on repeated evaluation. The capture shows the gold achievement banner above the timer and the daily card near the top. Advanced combo threshold checks, navigation, Discovery, and the wave journey regression passed.
- Installed and cold-launched the signed 1.7.5 build on the Redmi. The installed APK hash matched the export.

### Minou 1.8.0 astral interface

- Windows Mobile/Vulkan and Compatibility/OpenGL journal tests passed. The Mobile/Vulkan gallery test passed, including stable PNG rendering. The headless navigation, Discovery, and wave journey regressions passed. Reviewed compact 365×650 screen captures and taller portrait captures of the redesigned interface under project/.godot/.
- Installed, matched the APK hash, and cold-launched 1.8.0 on the Redmi. The on-device home capture confirmed the observatory artwork and showed that Android fell back to a sans-serif face.
- The 1.8.1 APK signature passed, and its assets include the bundled Noto Serif font and license. Windows compact layout and headless navigation checks passed again.
- Minou 1.8.1 installed and cold-launched on the Redmi. The APK hash matched, and project/.godot/sprint-8/1.8.1-redmi.png confirms the illustrated home screen and bundled serif type.

### Minou 1.8.2 engraved frames

- The Mobile/Vulkan gallery and progression tests and headless navigation test passed on Windows. Inspected 365×650 captures of the home, setup, Settings, pause, and guide screens against the new frames.
- Installed and cold-launched the signed 1.8.2 build on the Redmi. The installed APK hash matched the export.

### Minou 1.8.3 galaxies and HUD

- Windows Mobile/Vulkan and Compatibility/OpenGL checks verified six distinct galaxy tiles, motion during gameplay, and a stationary clock during pause and reduced motion. The guide check confirmed that scrolling works with a bottom hint and a hidden scrollbar. Gallery, journal, and navigation tests passed. Captures are under project/.godot/sprint-8/.
- Installed and cold-launched the signed 1.8.3 build on the Redmi. The installed APK hash matched the export.

### Minou 1.8.4 touch scrolling

- The Windows Mobile/Vulkan touch regression passed. Injected touch swipes starting on Play demo and on a newly created gallery tile moved their scroll views without activating the control. A short tap activated each control.

### Minou 1.8.5 intro and timer frame

- The Windows Mobile/Vulkan and Compatibility/OpenGL intro and timer tests passed. They exercised the O-first sequence, the single lettering reveal, synchronization at the bloom, reduced motion, and timer frame pixels at zero. Wave journey, Discovery, and navigation regressions passed.

### Classical typography and circular timer

- The gameplay timer now draws its rail and countdown as smooth circular arcs with 48 evenly spaced ticks. Button, option-button, and check-button labels use the bundled Noto Serif. The static M/I/N/U artwork uses a generated Roman display PNG; the living O remains unchanged.
- Godot 4.7.2 passed the intro/timer render check on Mobile/Vulkan and Compatibility/OpenGL. Headless UI font/navigation and wave journey regressions also passed. Device reinstallation and visual confirmation are recorded in the task result.

### Home-screen vignette

- Added a soft edge falloff to the Identity sky shader, blended toward the existing Deep Space color. The home screen's galaxy art and stars remain visible beneath it; this is not a black overlay.
- Godot 4.7.2 Mobile/Vulkan and Compatibility/OpenGL render checks passed, along with headless UI and wave journey regressions.
- The home wordmark, tagline, and rule were nudged upward together. The intro/timer regression now checks their alignment and verifies the vignette blends toward Deep Space.

### Framed universe art and star favorites

- The universe detail and fullscreen views now present artwork inside the themed AstralAchievement frame. Favorite from the artwork with a faceted pink-and-gold star echoing the heart icons; favorited thumbnails use the same star, without an extra text glyph.
- Replaced the Favorites CheckButton with a regular action button that switches between “Show favorites” and “Show all.”
- The rendered Mobile/Vulkan gallery regression passed with checks for both frames, star persistence and appearance, the action-button filter, deterministic exports, and confirmed deletion.
- Re-exported and signature-verified Minou 1.8.5, then installed it over Wi-Fi debugging and cold-launched on the Redmi Note 14 Pro+ 5G.

### Cinzel Roman wordmark refinement

- Replaced the rejected plain-serif lettering with a generated transparent PNG rendered from the bundled OFL-licensed Cinzel display font. The old experimental SVG was removed; the living blue O remains separate.
- Godot 4.7.2 intro/timer render tests passed on Mobile/Vulkan and Compatibility/OpenGL. Discovery, UI feedback, wave journey, and deterministic golden-vector regressions passed.
- Exported and signature-verified Minou 1.8.5, confirmed the PNG, Cinzel font, and OFL license are packaged, then installed and cold-launched over Wi-Fi debugging on the Redmi Note 14 Pro+ 5G (Android 16). The captured screen at `../native/build/android/minou-wordmark-review.png` shows the active journey; the home-screen composition was inspected in the desktop render capture.

### Serif combo and feedback HUD

- Both the persistent highest-combo label and in-round combo callout now use Noto Serif in warm gold with a dark outline and offset shadow. Grade feedback and the tap cue use the same serif font without changing their event colors.
- The UI regression verifies serif font assignment, the gold relief treatment, and that combo text does not inherit a grade tint.
- Re-exported and verified the signed 1.8.5 APK, then installed it over Wi-Fi debugging and cold-launched it on the Redmi Note 14 Pro+ 5G.

### Gallery actions, tutorial replay, and home vignette

- Save and Delete now use distinct full-fill gold and red button treatments with hover and pressed styles. Replay tutorial is a full-width action at the bottom of How to play; finishing or leaving the replay returns to the guide and preserves its prior home/setup context.
- The home vignette now has a stronger radial falloff blended toward Deep Space. The current Mobile/Vulkan capture was inspected to confirm the dramatic edge shading still belongs to the existing observatory palette.
- Godot 4.7.2 `test_universe_gallery.gd` passed on Mobile/Vulkan, including name save, favorite persistence, framed artwork, and confirmed deletion; the rendered capture showed gold Save and red Delete.
- `test_discovery.gd` passed headlessly for tutorial replay, guide return, preservation of the underlying journey and setup hint, and the existing discovery stages. `test_ui_feedback.gd` passed headlessly; Godot reported three ObjectDB instances at shutdown.
- `test_intro_timer.gd` passed on Mobile/Vulkan and Compatibility/OpenGL, including the strengthened vignette checks and circular timer/intro regressions.
- Exported `native/build/android/minou-mvp-1.8.5-ui-review.apk` with Godot 4.7.2 and verified its APK signature. Godot warned that it was falling back to Android build-tools 35.0.1 for the target SDK; export completed successfully.
- Installed the APK over Wi-Fi debugging on the Redmi Note 14 Pro+ 5G (Android 16) at `192.168.20.1:40075`, then cold-launched it. The device reported the app resumed and logged `MINOU_MVP ready renderer=mobile`.
