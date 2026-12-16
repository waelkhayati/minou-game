# Genesis Engineering Decisions

## 2026-12-14

- The owner requested a more classical MINOU presentation. Use the bundled Noto Serif for all button, option-button, and check-button labels and for the static M/I/N/U wordmark glyphs; retain the living O and its launch sequence.
- The owner found the first serif wordmark too plain and then rejected the hand-drawn vector result. Use a generated high-resolution raster of the OFL-licensed Cinzel Roman display face with restrained bronze extrusion, warm-gold highlights, and small glints, guided by the supplied sculpted Roman-letter reference. Keep the existing living blue O and the button serif typography.
- The owner requested a home-screen vignette blended into the background. Add a soft radial edge falloff that transitions the observatory art into deep indigo instead of applying a black overlay.
- The owner requested a perfectly circular timer. Replace the 12-sided rail and progress polyline with a smooth circular arc and the documented 48 evenly spaced ticks; preserve the existing countdown, urgency color, and timer behavior.
- The owner requested gold for Save, red for Delete, a full-width Replay tutorial action on How to play, and a more dramatic home vignette. Preserve the existing button frame art and change only its color; return to How to play after a replay and strengthen the vignette by blending more deeply into Deep Space rather than black.
- Keep reference media outside the published repository until its usage rights are cleared; ignore the local references folder and generated SCons cache.
- Validate the timer geometry and wordmark/button styling in the focused intro/timer and UI tests.

## 2026-12-10

- Pin Godot to `4.7.2-stable`, the latest stable Godot 4 release verified for this setup. Godot 4.8 was still a release candidate.
- Pin `godot-cpp` to `10.0.0-stable` at commit `507ed9d840c01a3c5b2a39af8bb4000bfac30bf5`, targeting GDExtension API `4.7`.
- Pin the Windows host compiler to LLVM-MinGW `23.1.7` with the UCRT runtime. This avoids requiring an elevated Visual Studio installation and meets the Godot Windows compiler minimum.
- Pin SCons to `4.9.1` in the workspace-isolated Python `3.13.14` environment.
- Use Godot's Mobile renderer as the smoke-scene default and keep Compatibility/OpenGL as a separate validation path. This tests the approved renderer options without selecting the final production renderer.
- Record Android export pins from Godot 4.7 documentation: Java 17, Android platform 35, build-tools 35.0.1, NDK `28.1.13356709`, and CMake `3.10.2.4988404`. These SDK components are not installed yet.

These are engineering baseline choices, not changes to the V0.13 product. Android is the first planned delivery platform, but portrait orientation is only recommended in the handoff, not confirmed; no production orientation has been selected. No private remote repository has been created and no changes have been published.

## Playable MVP (2026-12-10)

- The owner selected portrait for the Android MVP.
- For the reconstructed V0.13 sequence, use the pinned Godot seeded RNG, draw only within the selected generation branch, select repeat-count replacements uniformly from the other valid counts, and use the earlier error window at an exact nearest-meeting tie. These were proposed before the owner directed work to continue.
- The MVP exposes the documented Classic rules and Nebula palette. Wave geometry and tap judgment use typed GDScript on the CPU. The GPU shader renders the outlines, cue, capture rings and a basic bloom preview. The local Android debug package ID is `org.minou.mvp`. Sprint 0's smoke build retains its own package ID and scene.
- After testing the MVP on the phone, the owner approved a trial limit of 0.20 lobes per revolution between the highest and lowest effective wave frequencies. The cue and capture use the same limit in addition to the V0.13 RMS window. Accepted captures keep the V0.13 RMS-based precision and scoring.
- After playing the 1.0.1 build, the owner confirmed the 0.20-lobe trial felt good. Keep the limit across the three MVP presets. The owner chose perfect-only text and glow for Expert. The full Expert hit window remains available for scoring.

## Cosmos visual pass (2026-12-10)

- Use the six V0.13 palette tables with Nebula at app startup and a uniform draw from the other palettes on retry. Palette and particle randomness use separate streams from round generation. This build keeps the palette and reduced-motion selection in memory for the current app session.
- The reconstructed visuals use a 0.55-second bloom and delay each extra shockwave by 15% of that animation. Reduced motion holds star and ring drift in place and suppresses the particles, shockwaves and ascension pulse. The effects intensity selector and broader device performance and accessibility testing remain separate from this pass.

## Symphony audio pass (2026-12-10)

- The owner approved moving ambient notes above MIDI 84 down an octave. SFX pitches are unaffected. The soundscape and scheduling draw from an audio-only RNG, and the soundscape remains fixed throughout a journey.
- Typed GDScript generates looped instrument waveforms at scene initialization and schedules notes on Godot's audio mixer. The first pass uses Godot's shared reverb at 19% wet with a compressor and the documented instrument filters. This approximates the reconstructed 2.8-second reverb impulse. Pause clears active voices, delayed notes and reverb tails. Resume starts the current chord with fresh voices.
- Android haptics are opt-in in the current session. The first pass uses the documented balanced pulse lengths and frame-scheduled gaps. Strength presets, saved audio preferences and physical latency measurements remain open.

## Playtest feedback (2026-12-10)

- The owner selected an **Excellent combo** display that counts consecutive captures at 90% precision or above. A lower-grade capture resets the display counter and still advances the original gameplay streak. Music, visuals, score bonuses and milestone events continue to use that original streak.
- The Android haptics choice is stored locally in a versioned preference. First launch offers an opt-in and a skip. When system haptic feedback is off, the opt-in action opens Android sound settings and checks the setting on return.

## Identity (2026-12-10)

- The home wordmark uses the supplied geometric M, I, N and U paths, with the documented nested radial geometry rendered in the living O shader. The launch follows the 3.2-second visual sequence. Android's disabled-animation preference and Minou's Reduced motion mode use a static Sapphire crossfade.
- The Android icon is the supplied Sapphire O on Deep Space. The adaptive foreground is inset to fit the Android safe zone. The existing package ID and launcher label Minou are retained.
- The home screen routes into the playable journey and a Settings card for the two currently supported preferences. **Return home** is available from journey setup and results. Gallery and progression can add their entries when those destinations exist.
- The proposed launch crescendo and returning-player tap skip remain open. The current visual sequence uses the existing Symphony music only after a journey starts.

## Lighting and combo experiment (2026-12-10)

- In 1.4.1, the timer dims the background and stars to a minimum multiplier of 0.84 and the wave outlines to 0.93. The timer, feedback text and bloom pulses keep full brightness. Reduced motion keeps the lighting steady.
- The 90%+ capture counter now appears as **Combo ×N** beneath the grade starting at two successive qualifying captures. A record above the current journey's **Highest combo** moves from the center to the header, where it stays after a lower-grade capture or a miss. Reduced motion updates the header immediately. The original gameplay streak drives scoring, music, visuals and milestones.
- After the owner reported the timer dimming was imperceptible in 1.4.1, 1.4.2 starts the fade earlier in the round and concentrates it on the nebular tint, stars and wave halos. Their minimum light multipliers are 0.30 for the tint and stars and 0.20 for the halos. Wave outlines retain at least a 0.82 light multiplier, and the alignment cue, capture effects and HUD keep their brightness. Reduced motion keeps the lighting steady.
- The owner requested a more dramatic vignette in 1.4.3. The background shader adds a soft radial shadow driven by the existing timer fade, reaching up to 90% extra shading at the outer edges at expiry. The shadow clears at the start of each round and uses the base vignette in Reduced motion.

## Heart HUD (2026-12-10)

- The owner requested a gameplay HUD with hearts and no difficulty label. In 1.4.4 the three lives appear as rose hearts beneath the score. A miss or timeout empties the rightmost filled heart after a brief pulse, collapse and spark animation. Reduced motion empties the heart immediately. Difficulty remains in the journey setup and retry controls.

## HUD and settings navigation (2026-12-10)

- The owner approved hiding difficulty from the live gameplay HUD. Difficulty selection and results context remain available.
- Keep the three-life heart display and its existing life-loss animation. Reduced motion must present the lost heart without animated movement.
- Reduced Motion and Haptics controls belong only in Settings. Remove the first-launch haptics prompt; players can choose haptics from Settings.
- Provide Settings navigation from journey setup, pause, and results. Provide Return home from pause and results. Settings Back returns to the card that opened it without changing the active journey.
- This follow-up supersedes earlier first-launch haptics-prompt behavior; it does not change V0.13 scoring, timing, life-loss rules, or audiovisual effects.

## Sprint 6 Discovery (2026-12-10)

- The owner approved one capture with a wider window in Discovery, one Excellent or Perfect in Precision, three total captures in Creation, and one capture with three waves, a 12-second timer and three lives in Infinity. Misses and expired practice rounds in the first three stages leave all lives intact. Each lesson uses a fixed seed and Discovery uses the documented 120% tolerance bound.
- Arrival opens after the intro for players who have yet to complete or skip the tutorial. Skipping records that the tutorial was seen. Only completing Infinity earns First Light. Replay tutorial is available from How to play; completing or leaving a replay returns to that page. The first real journey retains its own seed and capture history.
- Settings store music, sound effects, visual effects, Reduced motion, contextual hints and tutorial status locally. The audio defaults are 55% music and 65% sound effects. Visual effects start at Immersive and lower levels scale star and particle counts and capture flash intensity. The contextual hint is the setup reminder. Alignment cues continue to follow the difficulty preset.

## Settings cleanup (2026-12-10)

- The owner requested permanent setup reminders and removal of the Contextual hints and Reduced motion toggles. The two setup lines always appear above Difficulty. Minou uses the Android system animation preference for the intro and cosmetic gameplay effects. Saving continues to use the existing preference format for audio, effects and tutorial progress. The retired keys are ignored when loading old preferences.
- The owner removed Replay intro from Settings. The Sapphire sequence plays at launch. Replay tutorial has since moved from Settings into How to play.

## Journey hints and guide (2026-12-11)

- The owner requested one hint per fresh Begin journey popup and a separate How to play guide. Tips cycle through timing, grades, score and combo in each session. Returning to the same popup keeps its current tip and selected difficulty. How to play sits below Begin journey and above Settings on home and in setup.
- The guide includes two still illustrations and an optional replayable demo derived from the game's wave model. The demo stays offline and respects the device's reduced-motion preference.

## Home galaxy (2026-12-11)

- The owner requested moving, twinkling stars on the home screen. The galaxy uses three layers with different drift speeds, individually phased twinkles, and a blue-violet dust band. It appears during the existing Sapphire reveal and stays still with system reduced motion.

## Sprint 7 Universes kickoff (2026-12-11)

- The owner approved collectible artwork, difficulty-specific personal bests, achievements and goals, visible progress after a run, and replayable seeded daily missions. The roadmap assigns collection to Sprint 7, progression and daily missions to Sprint 8, and validation to Sprints 9 and 10.
- Completed regular journeys with captures now save a versioned local record containing the seed, full capture history, palette, soundscape, and run statistics. Each record has its own ID and is staged before it becomes visible on disk. The archive is the first Sprint 7 slice. Gallery rendering, controls, naming, and exports are pending. The handoff leaves the mapping from soundscape to artwork unresolved.

## Universes gallery and export (2026-12-11)

- The owner approved proceeding with captured waves and the run palette for the first artwork version. The soundtrack remains available as metadata. The renderer uses the same seeded artwork for previews, fullscreen, and PNGs and records its version on new universes. Kickoff archives load with the version 1 renderer and a reproducible suggested title.
- Results offer a preview above Play again. My universes opens from home. The gallery uses pages of 12 entries to limit previews rendered at once. The collection has no fixed size cap.
- Names draw from 13,824 combinations of three curated word lists. Players can request a fresh suggestion and save a name up to 60 characters. PNG exports offer the three approved aspect ratios. Signature and stats start off. Android 10 and later try the shared Pictures collection. Minou 1.6.1 offers the system save picker when direct saving is unavailable, including on older Android versions. In-app native sharing remains outside this release.
- The owner reported pixelated navigation icons. The vector originals are rasterized at four times the logical icon size, filtered when drawn, and capped at the existing 24-unit footprint inside each button.
- Gallery detail and fullscreen art use the existing AstralAchievement frame. Favorite actions use a faceted, gold-edged star echoing the life-heart artwork; favorites browsing is a regular action button rather than a CheckButton toggle.

## Sprint 8 Journey (2026-12-11)

- The owner approved local midnight for Daily Resonance and the seven rank thresholds of 0, 3, 7, 12, 18, 24, and 30 achievements. Daily Resonance uses the proposed Classic preset and rotates among five captures, one Perfect, and three consecutive Excellent-or-better captures. The date supplies the shared seed. Runs retain their start date, and a retry after midnight opens today's mission before starting.
- My journey shows the next goal, progress toward 34 achievements, and separate best scores, best capture counts, best combos, and best average precisions for each difficulty. The chart uses the latest 20 finished scores per difficulty. Daily scores are tracked independently. Daily runs can still produce collectible universes. Results prioritize one achievement, score record, combo record, or goal update, with a rank promotion when earned.
- The first launch imports statistics that can be verified from the existing gallery files and First Light from preferences. It cannot recover old zero-capture journeys or tell whether consecutive entries in an old capture history were separated by a miss. Later runs record those details from the live journey model. Progress remains stored on the device in a versioned file.

## Daily objectives in regular play (2026-12-14)

- Daily Resonance and Begin journey use the same run and records. Daily Resonance opens a run directly at the selected difficulty. Three named objectives advance in the HUD during that run. Completed objectives save immediately, and the HUD clears after the third. A run keeps its starting date, and a new run uses the current local date. The previous completed daily mission counts as the first cleared objective when upgrading.

## Astral interface (2026-12-14)

- The owner requested a more astral, mythical visual direction based on the Awards and Daily illustrations. Minou 1.8.0 uses a shared indigo and antique-gold theme, serif display type, and a quieter sans-serif for instructions. The game keeps its living wordmark, wave colors, timing cues, and existing control layout. Major actions have a separate button treatment.
- Background asset `project/brand/astral_observatory.png` was created with the built-in image generation tool. It appears during the home reveal and at reduced intensity behind the journal, gallery, and guide.

### Background generation prompt

> Portrait environmental background plate for MINOU, an artistic mythical astral arcade game. Original richly painted nocturnal celestial observatory suspended beyond the stars, a single colossal antique pale-gold astrolabe of fine concentric circular and elliptical engraved rings, twilight sapphire aurora and soft violet interstellar clouds, tiny jewel stars, antique celestial charts and luminous etched constellation tracery at the margins, subtle from edge to edge. Use deep midnight indigo and cold navy on almost all the canvas with selective antique pale gold and cobalt jewel highlights. Composition of 9:16 mobile UI wallpaper, quiet dark open space across the center at 37-47 percent height for a pale logo and across the lower half at 59-86 percent height for UI controls; suggest astrolabe framing the logo area from the outside with rim at 18%-55% height and strongest highlights in the corners outside the logo location. No bright central star, no areas of pure white, no landscape horizon, no scenery objects in lower half apart from nebula mist, no characters, lettering, symbols resembling text, logo, watermark, mockup, or buttons. Sophisticated visual inspiration matching collectible illustrations of glass constellations, crystalline crowns and celestial relics. Fine handcrafted lines, glowing stardust, bespoke fantasy game art, visually spacious.

- Minou 1.8.1 bundles Noto Serif Regular and its accompanying SIL Open Font License notice from the pinned Android Open Source Project copy. This makes the display type consistent on the Redmi and Windows without changing body text.

## Moving galaxies and astral HUD details (2026-12-14)

- Minou 1.8.3 introduces faceted rose hearts and updates the Home, Settings, and Back icons with engraved gold details. A bottom hint replaces the scrollbar in scrollable screens while content still supports touch and wheel scrolling. 
- Each V0.13 journey palette has its own original galaxy illustration. The background drifts and gently rocks with the active gameplay clock, freezes while paused, and stays still with reduced motion. Dimmer areas behind the wave field and HUD preserve gameplay visibility.
- The existing living wordmark remains in the game. The two wordmark images are concept previews only.

### Built-in image generation prompt

> Generate one cinematic astronomy game artwork atlas with exactly six separate edge-to-edge portraits in strict 3 columns by 2 rows, equal cells, no gutters or borders. Overall image aspect approximately 4:5 so each tile is a tall portrait. Minou gameplay backgrounds. Each tile is a completely different DETAILED natural deep sky galaxy design, scientifically inspired but fictional, no planetary scenery, UI, text, logos, annotation, frame, instruments or characters. Consistent dark exposure, low contrast, absolutely no white highlights. Clear relatively dark inner center of every cell for colored game wave outlines, place the brightest detailed dust to one side or near outer regions. Top left Nebula: blue-indigo and violet cool barred spiral with electric blue wisps. Top middle Sacred: warm old-gold amber broad elegant face-on spiral with dust rings. Top right Abyss: teal and deep indigo edge-on thin galaxy dust lane tilted diagonally. Bottom left Prism: purple and magenta two galaxies colliding with colored tidal stream, restrained cyan. Bottom middle Inferno: copper and ember crimson starburst nebula with smoky outer lobes. Bottom right Silver: charcoal and icy silver loose oval galaxy with faint silver spirals and dust, slightly lavender-gray no strong hue. Every galaxy must remain in its own tile. Precise natural stardust and color, painterly astrophotography texture, mystical atmospheric dark stage artwork, premium game art.

2026-12-14 — Wael approved a 1.20× pace for regular Classic, Expert, and Master rounds. Seeded wave shapes, capture grading, and score weighting use the existing model at corresponding times. Cooldowns and the tutorial use their existing timing. The Daily Resonance ladder uses a fixed order each local day: 50 Excellent-or-better captures in one journey (nonconsecutive), 5 Excellent-or-better captures in a row, then 10,000 points with all three hearts still present. Counts and points start at objective activation or at the start of a later journey. Same-day completions already in legacy saves are preserved.

2026-12-14 — Wael approved the Swan progression values: 1 point per 120 finished-run score (100 per run maximum), 60 per daily clear, 90 extra for clearing the third daily, and five stars of 300 points each. Progress carries between stars and stops at the completed Swan. The final star unlocks the Moonlit Archive My universes backdrop. Existing saves begin the Swan at zero and retain prior records, achievements, and daily completions. The visual update applies to menus, the HUD, and the timer frame, keeping the active wave area clear.

Atlas expansion — The Swan starts at five stars and 300 points for the first star. Each successive constellation adds one star, and each successive star costs 100 more points, continuing across constellation boundaries. The Crown has ten stars, ending at 4,700 points for the last star. Version 1.9.0 saves preserve the Swan stars already lit, the points toward their next star, and any equipped Moonlit Archive background. The scoring and daily contribution rules stay as approved for 1.9.0.
