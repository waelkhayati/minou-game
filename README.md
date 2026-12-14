# MINOU — Engineering handoff
Find harmony in infinity. MINOU is a single-tap creative precision arcade game. The runnable Godot project in `project/` includes a portrait Classic prototype based on the reconstructed V0.13 specification. Read AGENTS.md and the docs before changing the implementation. The reference assets are included for later validation.

## Play the prototype

Run `godot --path project` from the repository root with Godot 4.7.2. Arrival opens after the Sapphire splash the first time. Complete or skip the tutorial to choose **Classic**, **Expert**, or **Master**. Returning players can choose **Begin journey** from the home screen. Tap or click when the wave outlines align. Expert shows **Tap now** and glow only in the perfect window. Master keeps the timer and hides the alignment hints. The Android export preset is **MINOU MVP Android**. Reference media is maintained locally and excluded from this repository until cleared for publication.

The first journey opens in Nebula. Each retry draws a different palette. Journey setup cycles through one hint at a time. Open **How to play** from home or the setup card for illustrated timing examples, a replayable demonstration, the full rules, and a full-width **Replay tutorial** button. **Settings** offers separate music and sound levels and three visual effects levels. Preferences are stored on the device. On Android, cosmetic motion follows the system animation setting.

Before exporting the Android MVP from a fresh checkout, run **MINOU: Prepare Android splash templates** in VS Code. The task prepares the installed Godot 4.7.2 templates with the same Deep Space color as the opening frame.

Finish a journey with at least one capture to collect a universe made from that run's waves and palette. Tap the artwork in results or open **My universes** from home. The gallery supports favorites, sorting, grid and single-column browsing, naming, fullscreen viewing, and confirmed deletion. **Export image** saves a square, portrait, or landscape PNG with optional stats and signature. Minou uses **Pictures / Minou** when available and opens the system save picker otherwise. The collection is stored locally.

Music picks one of four soundscapes for each journey. Combo milestones add musical layers, and captures play notes in the current chord. The visible **Combo** counts consecutive captures with at least 90% precision and appears at ×2 or higher. **Highest combo** holds the best visible combo in the current journey. On Android, players can enable haptics in Settings, with a shortcut to Android sound settings if system haptics are off.

Open **My journey** to see the next goal, achievements, rank, and personal bests with a recent score chart for each difficulty. **Daily Resonance** adds three rotating objectives to normal journeys at your selected difficulty. The active objective appears above the waves and advances as soon as you clear it. Completed objectives are saved, and a new set arrives at local midnight.

## Genesis verification

Tool versions are recorded in [toolchain.lock](toolchain.lock). See [Sprint 0 results](docs/10-sprint-0.md) and the [test record](tests/README.md) for commands and validation evidence.

Build the Windows extension from PowerShell after adding the LLVM-MinGW `bin` directory to `PATH`:

```powershell
.\.venv\Scripts\scons.exe platform=windows use_mingw=yes use_llvm=yes target=template_debug arch=x86_64
```

Then run the deterministic test with Godot 4.7.2:

```powershell
godot --headless --path project --script res://tests/test_determinism.gd
```

Run the standalone renderer and native smoke scene with `godot --path project res://scenes/genesis_smoke.tscn`.
