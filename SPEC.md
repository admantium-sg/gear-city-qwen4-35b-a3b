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

Twenty additions on top of the base city. Each one is a small, self-contained
system; every box is ticked when the feature is built and merged. The whole
set keeps the constraints of section 2: one file, no assets, no build step.

- [x] **F1 · Weather cycle** — the sky cycles through clear, rain, fog and
  snow every few sim hours; rain and snow fall as instanced particles, fog
  pulls the horizon in.
- [x] **F2 · Wet streets** — while it rains the road surfaces and the gear
  metal darken and turn mirror-smooth, then dry out again.
- [x] **F3 · Clockwork dirigible** — a brass airship crosses the sky above
  the Crown on a slow circular course, propellers turning, running lights
  blinking.
- [x] **F4 · Hover traffic** — small hover cars drift in lanes between the
  strata, bobbing on their rotors, headlights on after dark.
- [x] **F5 · Pigeons** — a flock of birds wheels over the plaza, flapping.
- [x] **F6 · Fireflies** — glowing points drift over the streets after dusk
  and vanish at dawn.
- [x] **F7 · Procedural audio** — a WebAudio score: the hum of the machine,
  the clank of meshing gears, the bell of the tower. Silent until the user
  asks for sound.
- [x] **F8 · Click to inspect** — clicking a shop, a landmark or a vehicle
  names it in an info panel.
- [x] **F9 · Camera presets** — HUD buttons fly the camera to the plaza, the
  Crown, the undercroft and the barge.
- [x] **F10 · Photo mode** — one button hides the HUD and writes the canvas
  out as a PNG.
- [ ] **F11 · Stats readout** — frames per second and the draw-call count in
  the HUD.
- [ ] **F12 · Searchlights** — at night the Crown sweeps two searchlight
  cones over the streets.
- [ ] **F13 · Flickering neon** — every sign and neon tube flickers on its
  own rhythm instead of burning flat.
- [ ] **F14 · Clock tower** — a tower on the plaza with a working clock face
  that shows the city clock.
- [ ] **F15 · The hour chimes** — the tower swings its bell and rings on the
  hour.
- [ ] **F16 · Night train** — a steam locomotive and its coaches run the
  outer ring road of the plaza.
- [ ] **F17 · Market lanterns** — the barge stalls hang lanterns that light
  up at dusk.
- [ ] **F18 · Sparks** — the meshing teeth throw sparks where the metal
  grinds.
- [ ] **F19 · Help overlay** — a help panel with the keyboard shortcuts.
- [ ] **F20 · Time scrubber** — a slider sets the hour of the day by hand.
