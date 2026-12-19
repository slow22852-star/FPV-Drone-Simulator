# FPV Drone Simulator

A Godot 4 mobile-first **arcade FPV racing and free-flight** project.

## Playable foundation in this repository

- Main 3D scene and modular GDScript files.
- Three selectable practice environments: open field, industrial yard and forest route.
- Three cosmetic flight presets in the drone-selection menu.
- Arcade flight controller with keyboard fallback.
- Dual touch sticks for throttle/yaw and pitch/roll.
- FPV and external follow-camera toggle.
- Environmental thermal-style color filter (visual atmosphere only).
- Checkpoint gates and a route counter.
- Grey signal-loss overlay with restart and main-menu actions.
- Mobile-friendly Compatibility renderer and landscape layout.

## Run locally

1. Install Godot 4.3 or newer.
2. Clone this repository.
3. Open the folder containing `project.godot`.
4. Press **F6** or **F5** to run.

On Android, use the two on-screen sticks. On desktop, use the arrow keys for basic throttle/yaw testing.

## Android export

The project uses the Compatibility renderer and landscape layout. To export an APK, install matching Godot export templates and configure the Android SDK in Godot Editor, then add an Android export preset. The GitHub Actions workflow currently performs a headless import and startup validation. APK export requires the matching export templates and signing/export configuration.

## Asset policy

Third-party models and audio are not bundled unless their redistribution license is verified. See [ASSET_SOURCES.md](ASSET_SOURCES.md). The current playable scene uses lightweight procedural visuals so it can run without external downloads while licensed GLB assets are integrated.

## Project structure

- `scenes/` — Godot scenes.
- `scripts/` — flight controller, touch controls and game flow.
- `shaders/` — visual effects.
- `assets/` — imported, license-cleared models, textures and audio.
- `.github/workflows/` — automated project checks.

## Scope

This project focuses on civilian-style FPV practice: free flight, racing gates, scenery exploration and visual effects. It does not implement weapon, targeting or attack mechanics.
