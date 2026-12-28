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
    metalness/roughness, procedural canvas textures (road markings with lane
    dashes, window grids, signage, steam puffs).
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
| Bedplate | y ≈ 0 | the dark foundation disc; steam vents, rim lamps |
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

**Lateral motion.** A market **barge** rides a **rack & pinion** drive: a
toothed rack spans the street ring and four pinions under the barge convert
their rotation to travel (`x = A·sin(ωt)`, pinion angle `−x/r`), so the
district visibly slides back and forth on its rack. Gears and stalls on the
moving platform keep their own motion relative to it, so the barge reads as a
machine, not a set piece. The vertical counterpart to the rack is the gear
elevator below.

**Vertical motion.** **Gear elevators**: vertical columns carry a cabin between
strata; a tall scroll gear turns and a chain of counter-rotating cog pairs
lifts the cabin on guides. Two cabins run on opposite counterweights, so the
motion is visibly balanced. A third vertical wonder: the Crown's great wheel
stands vertical like a waterwheel, its rim carriage carrying a viewing pod
around the arc.

## 5. Life in the city

- **People.** Instanced low-poly figures (capsule body, head) walk closed
  loops along the streets of each inhabited gear; riders circle the barge's
  stalls and ride the elevator cabins. Walkers keep their own speed and
  direction; at night the crowd thins (the instanced count shrinks) and the
  windows glow instead.
- **Vehicles.** Cog-cars run ring roads etched on the big gear faces (road
  texture with lane markings); each carries head lights that switch on at
  dusk. The tram is a three-car string on the plaza's ring road.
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
dawn/dusk) drives everything artificial: signage, neon tubes, window grids,
lamppost glow, vehicle headlights, the crown beacon's pulse, the thinned
crowd, and the bloom strength itself (higher at night). By day the city is
metal and shadow; by night it is light.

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

## 9. New Features

Twenty additions imagined on top of the built city. Each one gets its own
feature branch and its own pull request; a feature is marked `[x]` in this
list when its pull request is merged.

- [x] **Airships** — zeppelins drift over the city on slow circuits, props
  turning, gondola lights igniting at dusk.
- [x] **Clockwork pigeons** — flocks of mechanical birds wheel around the
  crown and the towers, wings beating.
- [x] **Rain & thunderstorms** — weather rolls through: rain streaks over the
  gears, lightning flashes the sky.
- [x] **Fireworks** — rockets rise over the night district after dark and
  burst into sparks.
- [x] **Shooting stars** — meteors streak across the night sky, now and then.
- [x] **Aurora** — curtains of light ripple above the crown on clear nights.
- [x] **Beacon sweep** — the crown beacon turns into a lighthouse: a beam
  sweeps the city at night.
- [x] **Tesla coil** — electric arcs crackle from a coil on the crown
  platform after dark.
- [x] **Click to inspect** — click a shop sign or a landmark to read its name
  and its story in a card.
- [x] **Cinematic tour** — a tour mode flies the camera past the landmarks,
  one after another.
- [x] **Fly mode** — take the controls: fly the camera with WASD and Q/E.
- [x] **Photo mode** — hide the HUD, add letterbox bars, save a PNG snapshot.
- [x] **Minimap** — a top-down chart of the city with the camera's position
  and heading.
- [x] **Saved settings & quality** — quality presets and the time speed,
  remembered between visits.
- [x] **The great bell** — the crown bell tolls every sim hour, with sound
  and a ripple of light.
- [ ] **City ambience** — a toggleable hum of the machine: low rumble and
  steam hiss.
- [ ] **Gear rain** — now and then a shower of golden cogs tumbles from the
  crown and bounces on the streets.
- [ ] **Animated neon** — the night district's neon chases and flickers, and
  a marquee scrolls its message.
- [ ] **Sky islands** — small gear-islands drift and bob above the city,
  trailing steam.
- [ ] **Elevator ride** — step into a gear elevator and ride it up through
  the strata.
