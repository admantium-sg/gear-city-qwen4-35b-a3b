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
## 4. The city — layers of gears

**Gear geometry.** One procedural gear builder: a `THREE.Shape` traced around
`N` teeth (trapezoid profile with tip/root radii, addendum/dedendum), extruded
with a bevel for a machined rim, plus a hub cylinder, spokes and an axle hole.
Geometries are cached per (teeth, radius, thickness) so the city can hold
hundreds of gears cheaply.

**The layers.** The city is five strata, stacked like a clock movement:

| Layer | Height | Role |
|-------|--------|------|
| Bedplate | y ≈ 0 | the dark foundation disc; oil canals, steam vents |
| Undercroft | y ≈ 6–14 | slow great wheels (r 30–60), the master drive |
| Street level | y ≈ 18–26 | the inhabited ring: shops, roads, people |
| Midtown | y ≈ 40–70 | apartment gears, transfer stations, elevators |
| Crown | y ≈ 90–120 | the governor tower, the great bell gear, beacons |

Each stratum is a field of gears of mixed sizes (12–60 teeth) placed so that
rim-to-rim neighbours actually mesh: centre distance = r₁ + r₂ (pitch radii),
phase offsets chosen so a tooth of one falls into a gap of the other.

**Meshing maths.** A gear system is a graph. One master angular velocity ω₀
drives the bedplate ring; every meshed pair obeys
`ω₂ = −ω₁ · (N₁/N₂)` and its phase is locked to the driver so teeth interleave
at every frame — no slip, no clipping. Rotation is accumulated per gear per
frame; the whole city is one deterministic clockwork.

**Lateral motion.** Two districts ride on **rack & pinion**: a gear platform
translates along a toothed rack rail, driven by a pinion whose rotation is
converted to travel (`x = ω·r·t`). One is a moving market barge that slides
across the street ring; one is a transfer station that shuttles between the
street ring and midtown. Gears on a moving platform keep turning relative to
it, so the platform reads as a machine, not a set piece.

**Vertical motion.** **Gear elevators**: vertical columns carry a cabin between
strata; a tall scroll gear turns and a chain of counter-rotating cog pairs
lifts the cabin on guides. Two cabins run on opposite counterweights, so the
motion is visibly balanced. A third vertical wonder: the Crown's great wheel
stands vertical like a waterwheel, its rim carriage carrying a viewing pod
around the arc.

## 5. Life in the city

- **People.** Instanced low-poly figures (capsule body, head, swinging legs)
  walk closed loops along the streets of each inhabited gear; a few ride the
  moving barge and the elevators. Walkers keep their own speed and lane offset;
  at night fewer walk, and the windows glow instead.
- **Vehicles.** Cog-cars and a tram run ring roads etched on the big gear
  faces (road texture with lane markings baked into the gear material).
  Vehicles follow the ring path, bank into curves, and carry head/tail lights
  that switch on at dusk. The tram is a multi-car string that rides the
  lateral transfer station.
- **Shops.** Boxes with canvas-texture signage (GEAR & GRUB, THE COG &
  ANVIL, OIL & SONS, NIGHT SHIFT…), awnings, stall canopies and display
  windows. Signage is emissive; shop windows brighten at night.
- **Nightlife.** The night district clusters neon signs, lampposts, a music
  hall with a pulsing facade, and steam plumes lit from below. Bloom makes the
  neon read as light, not paint.

## 6. Day/night cycle and rendering

**The clock.** One simulation time `t` (hours, 0–24) advances by
`dt · timeScale`; HUD buttons offer pause / ×60 / ×600 / ×3600 so a full day
takes from a minute to a few seconds. The HUD shows the clock and the phase
(dawn/day/dusk/night).

**Sky and sun.** A sun `DirectionalLight` and a moon light arc across the sky
on tilted circular paths; their intensity, colour and shadow settings follow
the sun elevation. The sky is a large inverted sphere with a vertex-coloured
gradient shader driven by sun elevation (deep night navy → amber horizon →
noon blue), plus a Points starfield that fades in at night and a moon disc.
Fog colour tracks the sky so the city dissolves into the horizon at dusk.

**Ignition.** A single `nightFactor` (0 by day, 1 deep night, smooth at
dawn/dusk) drives everything artificial: window emissive intensity, neon
signs, lamppost glow, vehicle headlights, steam plume lighting, and the
bloom strength itself (higher at night). By day the city is metal and
shadow; by night it is light.

**Pipeline.** `EffectComposer`: RenderPass → UnrealBloomPass (threshold
~0.85, strength animated with nightFactor) → OutputPass. Renderer: ACES
filmic tone mapping, `PCFSoftShadowMap`, sRGB output. Environment: a small
procedural scene (gradient sky + a few bright panels) baked once with
`PMREMGenerator` for metal reflections.

## 7. Interaction, HUD, performance

- Camera: `OrbitControls` — orbit, pan, zoom, damping; starts on a slow
  cinematic orbit that yields to the user on first input.
- HUD: title, clock, time-speed buttons, hint line; WebGL context-loss
  fallback message.
- Budget: < 400 draw calls via instancing and merged static geometry;
  shadow map 2048 covering the city core only; pixel ratio capped at 2;
  no per-frame allocation in the hot loop (pre-allocated vectors, cached
  geometries/materials).

## 8. File structure (inside index.html)

1. `<head>`: meta, title, CSS (HUD, hint, fallback).
2. `<body>`: HUD markup, `#nogl` fallback, import map, one `<script
   type="module">`.
3. Module order: config/constants → procedural textures → gear builder →
   gear-system solver → city layout (layers, racks, elevators) → shops and
   props → people and vehicles → sky/day-night → environment and composer →
   input/HUD → main loop.

Each section is written to be independently readable; the whole file remains
one `<script type="module">` so the CI gate's parse check covers all of it.
