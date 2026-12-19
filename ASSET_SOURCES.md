# FPV Drone Simulator — Asset Sources

This file tracks external asset libraries selected for the Godot 4 project. Prefer **GLB/glTF** for 3D models because Godot imports them natively.

## Approved sources to integrate

| Project use | Source | Formats / contents | License notes |
|---|---|---|---|
| Trees, bushes, rocks and world props | [CC0Tree](https://github.com/SkywolfGameStudios/CC0Tree) | Low-poly models and lightweight props | Repository states CC0 / public domain. Keep its license notice in the imported asset folder. |
| Buildings, roads, vegetation, skyboxes and ground materials | [FPS Buildings Environment Kit](https://github.com/petroulacl/fps-buildings-env-kit) | FBX, OBJ, GLB, HDR and PBR textures | Repository states CC0. Import only the environment folders needed by this project; do not import unrelated weapon/gameplay content. |
| Humanoid animation reference pack | [Quaternius Universal Animation Library GLTF mirror](https://github.com/J-Ponzo/gltf-universal-animation-library) | GLTF humanoid animation assets | Verify the upstream Quaternius license file and retain it before copying assets into this repository. |
| Godot asset discovery (optional editor tool) | [Assets2Godot](https://github.com/ikonnow/Assets2Godot) | Godot 4 asset browser for Poly Haven and ambientCG | Plugin code is GPL-2.0; imported catalog assets retain their own CC0 licenses. Optional; not required at runtime. |

## Import priorities

1. **Drone models:** use a civilian quadcopter / racing-drone visual model with a clearly documented license. Keep high-detail and mobile LOD versions separate.
2. **Environment:** open field, industrial buildings, forest vegetation, roads, rocks and ground materials.
3. **Characters:** generic non-combat NPC rigs with idle, walk and run animations for background activity only.
4. **Effects and audio:** ambient wind, motor ambience, UI sounds, dust, harmless collision particles and signal-noise effects. Check each sound's license separately.
5. **Thermal-view presentation:** use a post-process shader and generic heat-map colors for environmental objects; do not use it as a targeting aid.

## Asset integration rules

- Store imported resources under `assets/models/`, `assets/animations/`, `assets/textures/`, and `assets/sounds/`.
- Add a `LICENSE.txt` or source URL beside every third-party asset pack.
- Do not commit assets whose license is missing, non-commercial, or unclear.
- Prefer GLB and compressed textures; generate LODs and keep mobile texture sizes reasonable.
- Do not use Git LFS unless a pack genuinely requires it.

## Current status

This document records vetted source libraries. It does **not** mean their binary model files have already been downloaded into this repository. Actual asset files must be imported from the source packs with their license notices preserved.
