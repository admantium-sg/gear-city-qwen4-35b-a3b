# Gear City — SPEC

A photorealistic, single-file, self-contained HTML Three.js app: a city built
entirely out of interlocking gears, with people, vehicles, shops, nightlife and
a day/night cycle.

## 1. Vision

Gear City is a steampunk-industrial metropolis where **the machine is the
city**. There is no soil, no asphalt poured on ground — every street, plaza,
rooftop and foundation is the toothed rim or the face of a giant gear. Layers
of gears stack at different heights; some turn in place, some walk on racks,
some rise and fall as elevators. Between the cogs live shops, workshops,
apartment blocks, a night district that never sleeps, pedestrians and
vehicles that ride the turning floors.

The mood: warm brass and darkened steel by day, neon and lamplight by night.
A clockwork world that visibly *works* — you can always tell which gear drives
which, and the whole city breathes with one master rotation.

## 2. Constraints

- **Single file.** Everything — HTML, CSS, JavaScript, procedural textures,
  geometry, signage text — lives in `index.html`. No build step, no local
  assets, no data files.
- **Self-contained apart from the library.** Three.js itself is loaded from a
  CDN through an import map (`three` + `three/addons/`), which is the one
  external dependency and the only way to keep the file reviewable.
- **Photorealism goals** within that budget:
  - PBR materials (`MeshStandardMaterial` / `MeshPhysicalMaterial`) with
    metalness/roughness, procedural canvas textures (brushed metal, rust,
    road markings, window grids, signage).
  - Image-based lighting from a procedural environment (PMREM) so metals
    reflect something believable.
  - ACES filmic tone mapping, soft shadows, fog for depth.
  - Bloom (`UnrealBloomPass`) for neon, headlights and the setting sun —
    the single biggest "photoreal" win at night.
- **Runs at interactive speed.** Instancing for repeated elements (people,
  windows, lamps, teeth are baked into gear geometry), bounded shadow maps,
  a small number of real lights; the rest is emissive + bloom.
- **Local CI gate.** `scripts/ci-tests.sh` must pass: the page parses, the
  import map maps `three`, and every local reference resolves.

## 3. Success criteria

1. Open `index.html` in a browser → a living gear city appears, no console
   errors.
2. Gears visibly interlock: neighbouring gears counter-rotate at tooth-ratio
   speeds; nothing slips or intersects.
3. At least one district moves laterally (rack & pinion) and at least one
   structure moves vertically (gear elevator).
4. People walk, vehicles drive, shops are identifiable, the night district
   lights up.
5. A day/night cycle runs: sun/moon arc, sky and fog colour shift, windows
   and neon ignite at dusk, stars appear.
6. Interactive: orbit/zoom camera, time-speed controls, HUD clock.