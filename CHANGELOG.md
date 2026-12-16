# Changelog / decision history
V0.1 slider rejected; V0.2 single tap approved; V0.3 randomized wave geometry; V0.5 Infinity; V0.6 stricter window/white gradient rejected; V0.7 restored window and colors; V0.8 presets; V0.9 tolerance; V0.10 Euphoria multiple opportunities; V0.11 Cosmos; V0.12 Harmony; V0.13 Symphony approved with final ambient pitch tweak pending. Living wordmark Sapphire, launch bloom, free gallery approved subsequently. Godot hybrid architecture approved. Premium deferred until after UAT. V0.14 Genesis not implemented. Handoff reconstructed from available conversation context; exact prototype source absent. Future decisions append date, owner, rationale and affected tests.

2026-12-10 — Sprint 0 Genesis started. Added a test-only Godot project, pinned Godot/godot-cpp/compiler/SCons versions, and deterministic native/render probes. No gameplay or premium features added. Android SDK installation and physical-device validation remain pending owner acceptance of the Android SDK license and device access; see docs/10-sprint-0.md.

2026-12-10 — Sprint 0 completion evidence rechecked before Sprint 1. The pinned Windows build and native golden-vector test passed again, and the host CPU probe completed. Existing renderer captures and Android device logs supported the recorded smoke results. The signed Android APK contains the matching ARM64 library. Sprint 1 wave implementation is pending owner clarification of underspecified seed and meeting-selection behavior. See [test record](tests/README.md#sprint-1-entry-verification).

2026-12-10 — Implemented and tested the Sprint 1 deterministic V0.13 wave and meeting-time model in typed GDScript. Added the Sprint 2 Classic play loop and a portrait MVP with GPU wave outlines, alignment cues, retained capture rings and an orbital timer. Installed the signed ARM64 Android debug build on the Redmi Note 14 Pro+ 5G and verified touch captures, score and combo milestones in app logs. See [MVP validation](tests/README.md#playable-mvp-validation).

2026-12-10 — MINOU MVP 1.0.1 adds the owner-approved trial limit of 0.20 lobes per revolution to the alignment cue and capture. The seeded false-alignment regression passed, and the update was installed and launched on the Redmi Note 14 Pro+ 5G.

2026-12-10 — MINOU MVP 1.1.0 adds selectable Expert and Master presets alongside Classic. Host tests verified the three tolerances and cue rules. The signed update was installed and launched on the Redmi, where Classic touch captures and misses were recorded in the app log.

2026-12-10 — Android build 1.1.1 changes the launcher label to Minou. Verified the exact label in the signed APK and matched the APK hash after installing it on the Redmi.

2026-12-10 — Minou 1.2.0 adds the first Cosmos visual pass with the six V0.13 palettes, nebular tint, stars, capture particles, Stellar Bloom, Chromatic Ascension and a Reduced motion toggle. Verified the visual scene on Windows Vulkan and OpenGL and reran the wave and scoring regressions. Installed the signed update on the Redmi and verified launch and touch captures.

2026-12-10 — Minou 1.3.0 adds the first Symphony pass with four procedural soundscapes, six combo-driven layers, capture and round feedback, and opt-in Android haptics. Verified mixer output, layer fades, audio lifecycle, and the ambient octave cutoff on the host. Installed and verified launch on the Redmi.

2026-12-10 — Minou 1.3.1 adds a first-launch Android haptics choice with a sound-settings shortcut. Playtest changes move feedback above the waves, clarify lives and difficulty, and simplify the loss screen. The visible Excellent combo counts consecutive captures at 90% precision or above. Installed on the Redmi and verified the haptics settings flow and completed vibration requests.

2026-12-10 — Minou 1.3.2 centers capture grades and miss feedback in bold sans-serif type. Capture text expands on the same clock as Stellar Bloom, and the Tap now cue stays above the waves. Installed on the Redmi and verified launch and a touch capture.

2026-12-10 — Minou 1.3.3 matches the centered capture text to the active Stellar Bloom accent and uses a thinner, darker outline in the same hue. Verified all six palettes and milestone tiers on Windows, then installed and tested captures on the Redmi.

2026-12-10 — Minou 1.3.4 gives centered capture and life-loss feedback an expanding fade after its readable hold. Verified the fade timing and still Reduced motion feedback on Windows, then installed the update on the Redmi and verified launch and touch captures.

2026-12-10 — Minou 1.3.5 removes the centered feedback text outline. Verified the resolved outline size is zero, then verified installation and play on the Redmi.

2026-12-10 — Minou 1.4.0 adds Identity with a 3.2-second Sapphire launch, living wordmark, Android O launcher icon, and home routes to journey setup and the available settings. Verified the launch and navigation on Windows Vulkan and OpenGL and validated the packaged icons. Installed the signed update on the Redmi and verified the home transition and a touch capture.

2026-12-10 — Minou 1.4.1 follows the owner's playtest request for gentle timer dimming, a centered **Combo ×N** line from the second qualifying capture, and an animated **Highest combo** record for each journey. A missed tap displays **Miss**. Verified the scene on Windows Vulkan and OpenGL, reran the wave and native tests, and installed the signed update on the Redmi. Device logs show a cold launch and a capture. See [test record](tests/README.md#minou-141-lighting-and-combo-experiment).

2026-12-10 — Minou 1.4.2 makes the timer fade easier to see by starting it earlier and dimming the nebular tint, stars and wave glow more strongly than the outlines. Verified the rendered fade across all six palettes on Windows Vulkan and OpenGL. Installed the signed APK on the Redmi and verified startup and the beginning of a Classic journey. See [test record](tests/README.md#minou-142-timer-fade-validation).

2026-12-10 — Minou 1.4.3 deepens the vignette as the timer runs down, with a soft falloff toward the center. Verified the effect across all six palettes on Windows Vulkan and OpenGL, then installed the signed build and verified startup on the Redmi. See [test record](tests/README.md#minou-143-timer-vignette-validation).

2026-12-10 — Minou 1.4.4 replaces the difficulty and lives text in the gameplay HUD with three hearts that animate on a miss or timeout. Verified the HUD on Windows Vulkan and OpenGL, installed the signed build on the Redmi, and confirmed launch and the start of a Classic journey. See [test record](tests/README.md#minou-144-heart-hud-validation).

2026-12-10 — Applied owner-approved HUD and settings navigation feedback: keep difficulty off the live HUD, restrict Reduced Motion/Haptics controls to Settings, remove the first-launch haptics prompt, and expose Settings/Return home from pause and results. Retained the existing animated heart-life display. Added a focused UI regression test; see [test instructions](tests/README.md#hud-and-settings-navigation-regression).

2026-12-10 — Minou 1.5.0 adds Sprint 6 Discovery with the five-stage skippable and replayable tutorial, First Light on completion and local Settings. Verified the tutorial and settings on Windows Vulkan and OpenGL and reran the wave, journey, native and navigation checks. Installed and launched the signed build on the Redmi. See [test record](tests/README.md#sprint-6-discovery-validation).

2026-12-10 — Minou 1.5.1 adds padding inside buttons, checkboxes and pickers, increases spacing in dialogs, and keeps the gameplay header and footer clear of menu cards. Verified compact and tall portrait layouts, reran the gameplay, navigation and Discovery checks, and installed the signed update on the Redmi. See [test record](tests/README.md#minou-151-padding-validation).

2026-12-10 — Minou 1.5.2 makes the setup reminders permanent and removes their toggle and the Reduced motion toggle from Settings. The intro and cosmetic gameplay effects use the Android animation preference. Verified Settings, legacy preference loading and Discovery on Windows. Installed the signed update on the Redmi and verified launch and saved tutorial progress. See [test record](tests/README.md#minou-152-settings-cleanup).

2026-12-10 — Minou 1.5.3 removes Replay intro from Settings and centers the About button. Verified the Settings layout and tutorial replay on Windows. Installed the signed build on the Redmi and verified launch on retry. See [test record](tests/README.md#minou-153-settings-layout).

2026-12-10 — Minou 1.5.4 adds journey-setup hints for capture grades, scoring and the visible combo. The displayed thresholds and scoring bonus use the same constants as gameplay. Verified the expanded card in compact portrait layouts. See [test record](tests/README.md#minou-154-gameplay-hints).

2026-12-11 — Minou 1.5.5 rotates one hint per new journey popup and adds an illustrated How to play guide with a replayable alignment demo. See [test record](tests/README.md#minou-155-how-to-play).

2026-12-11 — Minou 1.5.6 adds a drifting, twinkling galaxy to the home screen. Verified the star motion, the still reduced-motion view, and access to How to play from the main menu. Installed and launched on the Redmi. See [test record](tests/README.md#minou-156-home-galaxy).

2026-12-11 — Minou 1.5.7 matches the Android startup artwork and window background to the first intro frame. The blue-violet glow drifts behind the home screen stars.

2026-12-11 — Minou 1.5.8 shares the outlined button style across filled controls and adds labeled icons for Settings, Pause, Back, Return home, and Resume.

2026-12-11 — Minou 1.5.9 matches the native Android splash to the Deep Space intro and groups secondary controls below each primary action. Verified the new layout in Mobile/Vulkan previews, passed UI and Discovery tests, and checked the cold-start transition on the Redmi.

2026-12-11 — Started Sprint 7 Universes with a versioned local archive for completed journeys with captures. Added the owner-approved replay goals to the remaining roadmap. The Windows archive, navigation, and Discovery tests passed.

2026-12-11 — Minou 1.6.0 adds generated result artwork, My universes, favorites, naming, sorting, fullscreen, confirmed deletion, and three PNG export formats. Navigation icons use higher-resolution vector imports. Gallery and export rendering passed on Windows Vulkan and OpenGL. Installed the signed build on the Redmi and verified a completed run created a local universe.

2026-12-11 — Minou 1.6.1 adds a system save picker fallback and insets gallery artwork within outlined cards. The Windows gallery test passed again. Installed and cold-launched on the Redmi and confirmed both saved universes survived the update.

2026-12-11 — Minou 1.7.0 completes Sprint 8 implementation with My journey, per-difficulty records and charts, ranks, achievements, goals, results feedback, and Daily Resonance at local midnight. Windows Mobile/Vulkan and Compatibility/OpenGL progression tests passed. Installed and cold-launched on the Redmi and verified the existing gallery records and First Light imported.

2026-12-11 — Minou 1.7.1 uses a text-only Resume button in the pause menu. The Windows UI test verified that it resumes the active run.

2026-12-14 — Minou 1.7.2 brings Daily Resonance into normal gameplay with themed objectives that advance during the run. The start card is titled Journey setup. Windows progression and navigation checks passed.

2026-12-14 — Minou 1.7.3 adds nine original illustrations across the Awards tab and Daily Resonance, including a matching thumbnail for the active objective. Windows journal and UI tests passed.

2026-12-14 — Minou 1.7.4 blends the illustrated Awards and Daily art into the existing sapphire cards and gameplay HUD. Card borders and progress colors use the artwork's accents. Windows journal and navigation tests passed.

2026-12-14 — Minou 1.7.5 adds 12 advanced achievements and a distinct gold notification for live unlocks. Windows progression, navigation, tutorial, and wave journey tests passed.

2026-12-14 — Minou 1.8.0 applies the owner-requested astral interface across home, setup, settings, pause, results, gallery, guide, journal, and the gameplay HUD. Added the observatory backdrop and shared indigo and antique-gold theme. Windows renderer and gameplay regressions passed.

2026-12-14 — Minou 1.8.1 bundles Noto Serif so the new display typography renders on Android and Windows. The compact layout render and Windows navigation test passed.

2026-12-14 — Minou 1.8.2 replaces rounded control and panel outlines with engraved brass frames. Primary actions have inset gold lines and small corner jewels. Windows navigation, gallery, and progression tests passed.

2026-12-14 — Minou 1.8.3 gives each journey palette a slowly drifting galaxy, adds jeweled hearts and engraved navigation glyphs, and replaces visible scrollbars with bottom hints. Windows Vulkan, OpenGL, navigation, gallery, and journal tests passed.

2026-12-14 — Minou 1.8.4 fixes touch scrolling that starts on buttons in the guide, gallery, or journal. A swipe cancels the pending button tap. The Windows touch regression covered guide buttons and dynamically created gallery tiles.

2026-12-14 — Minou 1.8.5 opens with the spinning O, synchronizes its contours before the bloom, and reveals the lettering once. The timer uses a permanent engraved brass frame with a draining inlay. Windows Vulkan, OpenGL, and gameplay regressions passed.

2026-12-14 — Minou 1.8.6 adds a soft home-screen vignette that fades in with the observatory backdrop.

2026-12-14 — Minou 1.8.7 introduces the approved observatory guide portrait alongside the illustrated Daily Resonance mission. The Windows journal test passed.

2026-12-14 — Minou 1.8.8 makes the observatory guide the written narrator for all four tutorial lessons, the Infinity retry, and First Light. Lesson cards use four poses from the approved sheet. See [tutorial verification](tests/README.md#tutorial-guide).

2026-12-14 — Minou 1.8.9 presents the tutorial guide as transparent character cutouts over a dimmed playfield. Her spoken lines appear as attributed written dialogue.

2026-12-14 — Minou 1.8.10 stages tutorial conversations with a bottom dialogue panel, overlapping character art, an attached speaker tag, and one line at a time.

2026-12-14 — Minou 1.8.11 layers the guide behind the dialogue panel so its frame covers the cropped hem.

2026-12-14 — Minou 1.8.12 displays the three Daily Resonance tasks in separate cards with individual status labels. Removed task artwork from the journal and gameplay objective.

2026-12-14 — Minou 1.8.13 gives My universes, How to play, My journey, and Settings distinct galaxy backdrops. Universe previews and PNGs use the recorded gameplay palette's galaxy. Tightened artwork framing, darkened Save and Delete, moved gold favorite stars to the right, removed the star and heart dashes and wordmark glints, and replaced Settings' About and Back buttons with a header close control.

2026-12-14 — Minou 1.8.14 labels Records streak goals with the saved best and explains qualifying captures, streak breaks, and when the record updates. Settings uses a standalone X icon.

2026-12-14 — Minou 1.8.15 shows the observatory guide beside a short dialogue banner when a daily task is completed. A separate line celebrates finishing all three tasks.

2026-12-14 — Minou 1.8.16 softens the observatory guide's lower edge in the daily task completion banner.

2026-12-14 — Minou 1.8.17 gives How to play a bespoke celestial chart background owned by the guide scene.

2026-12-14 — Minou 1.8.18 gives My universes a bespoke teal observatory background owned by the gallery scene.

2026-12-14 — Minou 1.8.19 centers the Settings header and replaces the boxed haptics control and prompt with one astral switch. Enabling it while Android haptics is disabled opens Android sound settings.

2026-12-14 — Minou 1.8.20 separates the Haptics label from the switch and aligns it with the other Settings labels.

2026-12-14 — Minou 1.8.21 applies Wael’s 20% pace increase to Classic, Expert, and Master regular rounds. Daily Resonance now uses the approved order: fifty Excellent-or-better captures in a journey, five consecutive Excellent-or-better captures, and 10,000 points earned after the final objective activates with all three hearts intact. Existing daily completions carry through the local date.

2026-12-14 — Minou 1.8.22 names the observatory guide Minou and expands her written dialogue for all four tutorial lessons, the Infinity retry, and First Light. Her daily celebrations use the same voice.

2026-12-14 — Minou 1.8.23 seats Minou’s daily celebration portrait on a faceted astral pedestal aligned with the dialogue frame. The portrait keeps a clean silhouette.

2026-12-14 — Minou 1.9.0 adds the Swan constellation, an animated results meter with score and daily contributions, and the equippable Moonlit Archive gallery background. The score halo, new celestial artwork, richer shared gold frames, and engraved timer details bring the approved mockup into the game.

2026-12-14 — Minou 1.9.1 expands Stars into a six-constellation atlas, adding the Moth, Fox, Lyre, Leviathan, and Crown. Each constellation has one more star than the last, and each star increases the cost by 100 points across the atlas. Each constellation unlocks an equippable cosmetic.

2026-12-15 — Minou 1.9.2 keeps ambient music playing between screens, fades between soundscapes, hides upcoming constellations, and fits Minou's portrait inside a dedicated Daily frame. Daily Resonance now draws three tasks per local day from 200 variants in five challenge families. The bank includes 20 Excellent-or-better captures within one run and 50 across runs, with across-run progress saved locally.

2026-12-15 — Minou 1.9.3 expands Daily Resonance to 20 challenge types with 10 variants each, adding timing, preset, wave-count, streak, heart-state, and scoring objectives.

2026-12-15 — Minou 1.9.4 updates the launcher icon with sapphire wave rings, a gold astral frame, and a midnight-violet background. The Android export uses dedicated adaptive foreground and background layers.
