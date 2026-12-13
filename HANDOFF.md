# Handoff — the tile_world game, its libraries, and the loft work around them

## State on 2026-12-05 (the hoverbike, with its driver)

**Start here:** `./house.sh vehicle` shows house 8 of Orbury with dryopea's hoverbike parked in
front.  The owner alternates the GPU per start; the next owner start is **OpenGL** (`TW_GPU=gl`; the
driver's start was Metal).  VEHICLE.md describes the vehicle: its parts, the 30° system, its scale, the
walk round and onto it, and what is still owed.

**Where the work is:**
- **The game:** branch `house-review`, pushed to the owner's local clone and to GitHub.
- **The libraries:** `~/workspace/loft-libs-world-house`, branch `vehicle`.  The branch is pushed
  at 8fbf9c1 (hex_edge 0.2.12, hex_walk 0.1.2).  On top of it, UNCOMMITTED because the owner said
  to wait before committing library changes:
  - hex_roof 0.1.13: `roof_plane_faces` subtracts holes side by side; a non-convex outline is cut
    into convex pieces; ROOF_FLAT/NONE/NEAR are relative; `roof_level(z)` and `roof_faces_none()`,
    the constructors the game, hex_draw and hex_ground each wrote out (both floor hex_roof 0.1.13);
    `roof_ridge_faces` takes a convex outline whole, so a slope nothing crosses is one face (it was
    cut into ear triangles first).
  - hex_ground 0.1.6: uses those constructors; `ground_cell_corner` and `ground_cell_triangles`,
    a cell's corner and its six triangles, which `ground_triangles` and Orbury's ground draw from;
    `sides_inside` (and `outline_sides`, now public) and `ground_lay`, a surface laid on the cells
    inside an outline — the hex town's paving and its points in an outline, the review's too.
  - tile_world 0.14.4: `lay_cell` and `lay_stack`, `lay`'s rule a cell at a time, which `lay` is
    now built on and the game's templates are laid by (`stamp::apply_shape`).
  - hex_edge 0.2.13: `quads_compose` free of float noise; `quads_place` (tests/12-place.loft is
    new).
  - hex_walk 0.1.3: `floor_heights` seams.
  - hex_draw 0.1.13: round walls (`src/rings.loft`, tests/11-rings.loft is new; @FR-HD-Rings):
    `Ring`, `ring_corners`, `ring_seam`, `ring_run` — a straight wall on a lattice heading (30°, or
    15° asked for) run on along it into a ring — and `shell_of_rings`, a `Shell` with arc walls, so
    walls between rings take openings and materials as any shell wall; `shell_outline`.  The castle
    and the hoverbike draw through them (faces identical to before, all 33,121 compared).  Owed:
    the hex library's other walls (cells, outlines) run on into a round structure the same way.
    `shell_of_middle`, a shell whose outline runs down its walls' middle (Orbury's houses); a corner
    where two walls run on in one line keeps its sides (it lay half a wall out).

  All eight libraries pass the four modes.  The game's `libs/` is git-ignored and holds copies
  identical to that worktree.  **A fresh clone of the game does not build the hoverbike** until
  those versions are committed, or copied into its `libs/`.  Commit them only on the owner's word.
- **The replay library** (new, loft-libs-game `replay/`, branch `replay`): a session's input on a
  tape with each frame's time, played back exactly.  The game and the house review read their
  input through it (`TW_RECORD`, `TW_REPLAY`, `TW_REPLAY_END=quit`; `TW_HOLD` is a tape now).  Not
  published yet: `libs/replay` holds a copy, as it does the other unpublished libraries.
- **Open library PRs** (loft-libs-world, no auto-merge, waiting for the owner): #71
  `roof-thickness`, #72 `details-at-scale`.  The branches `castle` and `vehicle` have no PR yet.

**The hoverbike, as it stands:**
- the sides between the rotors are straight and set in, so the rotor shields stand out;
- a hull the cap stands on, a bevelled rim, a dark skirt, duct lips, white headlights and red tail
  lights;
- the cap rises from 0.24 m at the nose (about 20°) to 0.92 m just behind the seat, where the
  driver's head is.

Owner: "when it moves right it could already be part of the game"; on the flatter cap, "now it
looks much more like a vehicle that can go fast".

**The driver sits in the cockpit** (owner: "add a person in it"); VEHICLE.md § The driver.
- **How:** `glb` reads the skinned `RiggedFigure.glb` (`assets/figures/`, Cesium, CC BY 4.0, its
  licence beside it: credit it if the game ships it) with its joints and poses it by the turns in
  `vehicle.json`'s `driver`; `vehicle.loft` `driver_add` sits it on the seat against its back, at
  any scale.
- **glb 0.1.10** carries `load_rig_glb`, `pose_glb` and `joint_glb` (loft-libs-assets PR #26,
  merged as 2446d20; the four targets agree).  It is NOT published: the registry signing is the
  owner's (`scripts/registry_maintain.sh --only glb` in loft).  Until it is published and the game's `loft.lock` moves to it, the game's
  `libs/` holds copies of `glb` and `mesh3d`, which the installed loft does NOT see: the pinned glb
  0.1.9 hides them (loft#2755, fixed on loft's `firewall02-work`, not on main yet).  So run
  the review with that loft, e.g. `LOFT=~/workspace/loft/target/release/loft ./house.sh vehicle`.
- **Size:** the figure sits 0.9 m tall at its own size, as an adult does (long body, short legs),
  and its crown comes within millimetres of the cap's glass.  At the walker's height it would pass
  0.2 m through the cap.

**loft defects met** (each fixed on loft's `firewall02-work`, with a suite cell; not on main
until that branch is joined):
- loft#2757 (silent wrong answer): a `vector<u16>` read from a file answered 0 from 32768 up.
- loft#2758: a JSON lookup that missed inside a library's hosted C unit left a store at exit.
- loft#2759 (interpreter only): a variable filled by a file read in two sibling branches was freed
  at exit.
- loft#2768: a bare variant written to a local of another enum, or to `f#format`, was refused in a
  function returning an enum (`glb` qualifies `Format.LittleEndian` for the released loft).
- loft#2754's new error (`coalesce-of-a-test`) found two `??` defaults that never ran in the game
  (`house.loft` `inside`, `deal.loft`); both are parenthesised, with no change in what they answer.
- Earlier this week: loft#2749, #2755, #2756 (LIBRARY_MOVE.md and CASTLE.md say where each is
  worked around).

**Working rules that bit this week:**
- Load `aside.dylib` for test windows, so they open on the monitor the owner is not using.
- Run at most 4 jobs at once.
- Run width-32 checks with `LOFT_DENY_WARNINGS=1`.
- Never run two library test runs at once in one package: the `glb` tests write fixed temp paths
  and fail each other.
- Check scale-freeness at 0.1, not 0.5 (a power of two is exact in float and hides noise).
- `origin` in this clone is the owner's local clone; GitHub is
  `git@github.com:loft-lang/tile-world-game.git`.  Push `house-review` to both.

## State on 2026-11-29 (loft 2026-12 upgrade)

- **Root `loft.toml` and `loft.lock` replace `fetch-libs.sh`:** all upstream libraries (`tile_world 0.14.1`, `gpu 0.4.3`, `gpu_gl 0.3.6`, `gpu_metal 0.2.3`, `gpu_vulkan 0.2.4`, `gpu_record 0.3.1`, `gpu_host 0.1.1`, `scene3d 0.6.2`, `screen 0.2.2`, `tiles 0.7.2`, `audio 0.2.8`, `input 0.3.1`, `graphics 0.14.4`, `imaging 0.5.6`, `gridmesh 0.2.8`, `mesh3d 0.1.5`, `glb 0.1.8`, `web 0.5.0`, `server 0.8.0`, and the `hex_*` suite) resolve from the loft registry via `loft install`; `lib/raster3d` lives under `lib/` where `loft` discovers project-local packages automatically.  `play-log.sh`, `play-web.sh`, `checks/playlog.sh`, and `bench/run.sh` default `LOFT` to `loft` and drop `--lib libs` and redundant `--native-c` flags.
- **Closed November `loft#` blockers unwound:**
  - `loft#2507` & `loft#2510` (interpreter library symbol collision): resolved on `main`; `tiles::clear` is restored in `tools/scene3d.loft` and `fixedview.loft`.
  - `loft#2509` (renamed inner loop locals): resolved on `main`; `render3d.loft` restores `l`.
  - `loft#2508` (ARM64 >8th narrow C argument), `loft#2489` (7 `*_doc = json_parse(..)` locals), `loft#2494` (`intent.loft` `hall_rooms` side-as-int tuple workaround), `loft#2492`, `loft#2404`, `loft#2265`, `loft#2234`, `loft#2222`, and `loft#2219`: all closed on `main`; workarounds and `repro/` directories removed.
- **Step L8 (`HANDOFF_FROM_LOFT.md` § 4):** `render3d.loft` is ported from `graphics::Window`/`Shader`/`GpuMesh` onto `gpu` + `gpu_host` (with `"glsl-330"`, `"msl"`, `"spirv"`, and `"record"` sources, two pipelines, one uniform block, device-window key merging on desktop/X11, and a headless `gpu_record` check in `checks/view3d.loft`), and `main.loft` / `fixedview.loft` open GPU devices through `gpu_host` instead of naming `gpu_gl` directly.

## State on 2026-11-15

**The fixed camera on a CPU, its movements checked** (owner, the same day: develop @PLN218's
landscape-and-actors split here, with occasional updates of the 3D landscape and the actors as
sprites over it; start with the fixed camera and validate its movements).  BUILD.md Phase E, E0:
- `tools/scene3d.loft` writes a place's landscape as `render3d` builds it (faces and cards, on the
  layers the fixed camera shows, and their pictures); `bench/fixedcam.c` draws it on the CPU at
  800 × 480 into B (colour and depth) and checks every camera movement made by shifting B and
  drawing the new strips against the picture drawn whole.  `bench/run.sh fixedcam [PLACE]` runs
  it on this machine and under `qemu-riscv32`.  `render3d::faces_of` / `cards_of` take the
  layers to build.
- **Found:** with a parallel projection every movement is exact (0 pixels differ, over a walk of
  ten steps and a 32-frame smooth slide; a shift a pixel short, the control, differs); with the
  25° perspective of RENDER_3D.md's defaults a step leaves 10–20 % wrong.  **The owner ruled the
  fixed camera parallel** the same day (RENDER_3D.md § The camera and what is seen).
- **Then the engine and the game's view** (owner, the same day: "continue building the parallel
  camera game with full performance"): `local/raster3d/` (C, libc only, loft bindings; copied into
  `libs/` by `fetch-libs.sh`) keeps the landscape as a picture, cuts away the walls in front of the
  hero itself, and draws the actors over it; `bench/frame3d.c` checks 600 frames of a scripted walk
  against the scene drawn from scratch — 0 differ, in the demo and Orbury's town, on this machine
  and under the emulator — at 33–51 µs a frame here.  `fixedview.loft` is the game's view on it:
  **F5** (or `TW_VIEW=fixed`); `tools/fixedshot.loft` takes its picture without a window.
- **Then full performance** (owner, the same day: "optimize engine", "inspect how the hex-mesh library
  does it", then each step below by name).  Natively, walking into Orbury, a frame averages
  **2.08 ms** (22 ms in the morning), the slowest 70 ms (a new scene at a layer change, 52 ms);
  every walk's last frame equals the same moment built fresh, pixel for pixel
  (`tools/fixedshot.loft PLACE OUT MOVES change`, which also moves a thing, raises a wall and puts
  a burning torch in the hero's hand).  BUILD.md Phase E, raster3d and the fixed view, has each:
  - **Tiles** (as moros's hex_mesh): raster3d keeps the landscape in tiles given and dropped by key,
    drawn again only where one was and is; the view builds tiles of 8 x 8 cells as they come near,
    together when several come into view, and drops them behind.
  - **The world counts its changes** (E1, loft-libs-world#44, tile_world 0.10.0: `changes`,
    `changed_since` by blocks of 8 x 8): a tile whose cells changed is built again at once, one
    within 12 cells looked at (built and compared), every tile slowly in turn for what the rules
    hold and the world does not.
  - **The light is data**: a face names the cell it is lit from; raster3d keeps the cells' light,
    lights again the triangles a change reaches, and forgets the light of dropped tiles.  A torch
    carried or flickering builds no tile.  Flames are actors.
  - **Cheaper builds**: `render3d::Cells` (a halo grid read once), `tile_world::block` and shades
    read through their window (tile_world 0.11.0, loft-libs-world#45): a tile 9.6 → 3.9 ms.
  - **Fixed on the way**: the faces seen only from below (ceilings, undersides) are left out of the
    fixed view — under rock they lay over the room as a lid and hid the hero (the torch room); an
    empty tile at the world's origin crashed raster3d (`meets` never asked if a box was empty).
  - **Drawn now**: the figures turned, leaned and mirrored as the 2D poses them, what they hold at
    the hand turned by the swing; the status line and the talk bubbles, the 2D's own drawing
    (`game::draw_status_on`, `talking`, `draw_bubble`) laid over the frame by raster3d.
  - Every face and light of 38 places, written out whole, was byte for byte the same before and
    after each change to render3d; each check named was falsified (a break that must fail did).
- **Merged in**: the arena branch (`ccr-0cdce633-v9vy6v`: a human swordsman, the fight's moves on
  whole cells, `tests/arena.loft`) and the loft stream's handoff (`HANDOFF_FROM_LOFT.md`): `audio`,
  `screen` and `tiles` are fetched from `main`; the first-person view opens where
  `screen::program_keys()` (a Mac), asked by `main.loft` — render3d does not use `screen`, whose
  natives collide with tile_world's on the interpreter (loft#2510).
- **Owner's rulings for what comes next** (2026-11-15; RENDER_3D.md): the games — this one,
  dryopea, moros, crawler — get a free camera on a full GPU and a limited one on the Tanmatsu (the
  fixed camera with the cut-away); the engine must not hinder a game on a full GPU.  Proposed, not
  started: one scene contract (written: SCENE_CONTRACT.md) carrying a free camera, each implementation saying what it offers —
  raster3d (CPU, Tanmatsu) the fixed camera, its CPU limits kept inside it (pictures any size, the
  screen and camera from the host, actors a card or a model); one on loft-libs-graphics' `gpu`
  (`gpu`, `gpu_gl`, `gpu_paint`, `gpu_record`, merged today) the free one; then a dryopea spike (one
  map through its chunk mesher into raster3d, timed here and under the emulator).
- **No doubles, 32-bit loft** (owner, the same day): raster3d's C is single precision only
  (checked on the device's ISA: no double instruction, no software-double call); its binding,
  fixedview and the faces (now `faces3d.loft`, split from render3d) are `#width 32`; tile_world
  0.12.0 is 32-bit clean.  The 32-bit view draws the same pixels as the 64-bit one.  The span loop
  divides nothing any more (each edge's bound carried by additions; checked against dividing on
  every column): under qemu-riscv32 a frame 456 → 323 µs.  Still 64-bit: the game logic (narrowed
  where it enters the view).
- **Not yet**: `screen` showing raster3d's two framebuffers on the Tanmatsu; a run on the device;
  raster3d moved to loft-libs-graphics (the loft stream's, once its API settles).

**loft.**  `../loft` is on `main` (39701d652); the game now builds with the installed
`~/.local/bin/loft` (2026.11.20261115).  `~/workspace/loft/target/release/loft` (11-13) no longer
starts: it reads its default library from the updated tree.  What today's loft asked of the game:
- **A local bound in a block ends with the block** (`local-out-of-scope`, loft's
  `formal/binding.md` (B-Scope)): `glb` broke on it, fixed upstream in glb 0.1.8, so `libs/` was
  fetched again (`./fetch-libs.sh`); with it `graphics::Canvas` holds `vector<u32>`
  (`render3d::slot_of`).
- **loft#2509:** a name bound inside an inner loop, its value copied out, and bound again after
  the loop from `sqrt` of it is "Unknown variable 'd#b0'" (one line:
  `for r in 0..2 { near = 9.0; for f in [1.0] { d = f; near = d; } d = sqrt(near); }`).  The game
  renames the inner one (`hexterrain.loft` `fd`; `render3d.loft`'s house walls `il`, `rl`, `pl`,
  `cl`); once fixed they may go back, or stay.
- **loft#2510:** on the interpreter, a library's native reached by a name another
  library's native also has goes to the wrong one: `tiles::clear` runs `tile_world`'s `clear`
  (both export `loft_shared_n_clear`), and `checks/game.loft` aborts with `--interpret`.  Native
  builds are not hit; `tools/scene3d.loft` fills with `tiles::rect` instead.
- raster3d's functions have names no other library uses (`new_scene`, not `scene`): on the
  interpreter a library's function can reach another loaded library's of the same name
  (loft#2507).  The game itself (`main.loft`) aborts on the interpreter for that reason, before
  and after today; it runs natively, as it is run.
- A program's relative file paths are read from its own directory: `tools/scene3d.loft` takes a
  full path for what it writes.

**Checked:** 500 tests on the interpreter and native, 37 game checks (native), 8 view checks;
`bench/frame3d.c` 0 of 600 frames differing, both cameras, with 56 landscape, light and overlay
changes, here and under `qemu-riscv32` (controls: 600 and 594 of 600 differ); the fixed view's
walks in the demo, the torch room and Orbury equal to a fresh build; tile_world's 43 tests on both
backends.

## State on 2026-11-14

**The owner's rulings today** (DESIGN.md § The world and § What the player sees, LOCATIONS.md § 1):
- **Hedges and low walls run along the tiles**, as edges, not a tile wide.  A low wall (2 high) is
  climbed from just a chair and walked across; a low hedge (2 high) is seen across and jumped from
  a table; a full hedge (a layer high, not seen through) is crossed only with extra height — along
  a hill, a table with a chair — and then it gets dangerous, for the drop is a fall.
- **This is the end of the 2D view**, because of its limitations: the point where the old
  presentation with the basic tiles breaks.  It also allows doors and windows at the side and back
  of buildings.
- The changes should make the town **from a blocky town into one where people lived and wanted to
  live**; the templates use the new shapes for puzzles.

**Built:**
- **The edges** `low_wall`, `low_hedge`, `hedge` (kinds.json; an edge's `over`: how high the hero
  stands to get over it; `rules::crosses_from`); the far side's drop of a layer or more a fall.
  A hedge at a cliff's foot is stepped over from the terrace above.  `tests/moves.loft`.
- **The drawing kit** (`intent.loft`): `yards` (an edge of a kind along a rectangle's sides, an
  `open` side against its house, `gates`, a `floor`), `over` (ground laid after the houses), a
  house's `court` (a cloister: pillars, open to the sky) and `turn` (its angle in the hex town).
  New materials `pillar`, `paving`, `hedge` (theme.json).
- **Orbury** (`tools/orbury_gen.py`, LOCATIONS.md § 1's list): the lord's cloister and hedged
  garden, the inn's terrace, the market's gazebo, a roof garden, bay windows, gardens with plots
  and seats, fenced fields, side windows, five houses at an angle in the hex town.
- **Three ways in** (`levels/templates/`, HOUSES.md § 1): `way_back_door_walled`,
  `way_back_door_hedged`, `way_bay_broken`; a way in is no longer laid onto the neighbour's house.
- **The hex town** (`hextown.loft` `dress`, formal/hex-houses.md § Yards, courts, bays and roof
  gardens): the yards' sides, the court, the roof garden, the bays, the gazebo, in `hextown.html`
  and in the game's 3D view (`hexscene.loft`, `render3d.loft`).  The port now covers the whole
  88 cells (Thornfield was cut off at 64).

- **More kinds of houses** (owner, the same day: attic, flat roof, lower roof terrace, wings,
  out-houses; not sloped windows in the sloped roofs): a house's `wings` (a `top` of "terrace"
  for a lower roof terrace), its `top` ("flat", "attic" — with dormers), `out` for an out-house
  (`intent.loft`); the hex town draws a house in parts, each with its eaves and roof
  (formal/hex-houses.md HY-Parts, HY-Kinds, HY-Out).  In Orbury: the second well-off house (attic,
  wing), Hollis's (terrace wing), the farmhouse (attic), the smithy (flat), two out-houses.
- **The deal handles wings and attics** (owner, the same day; HOUSES.md § The deal): an attic
  counts with a house's floors, a wing's walls are outer walls and its room is inside; a template
  may be drawn for an attic (`attic`), the first `way_dormer`.  Three of Orbury's ordinary houses
  are of these kinds: houses 5 and 14 an attic, house 16 a wing.  The wings were first laid into
  the gaps the layout had (rooms of two cells) and re-laid at the owner's word: a wing's room is
  three by three or more, and the layout makes room for it.

- **Corridors planned before the rooms** (owner, the same day): a house's `halls`
  (`intent.loft` `hall_plan`, `hall_rooms`); the rooms are laid out from them, each with its door
  onto the corridor.  In Orbury: the inn's upper floor, Hollis's ground floor, the second
  well-off house.  The hex town and the game's 3D view draw every house's inner walls and
  doorways (HY-Inner) — the seed's rooms too, which were not drawn before.  Corridors that do not
  touch are not joined by the planner — rooms between two of them connect only where the layout
  makes the corridors meet; the owner ruled that limit fine (2026-11-14).
- **Always push** (owner, the same day: "always push as a safety measurement"): green work is
  committed and pushed every time, unasked.

**Checked, and not.**  480 tests (`loft --lib libs --tests tests`), 37 game checks, 8 view checks
(`loft --native --lib libs checks/view3d.loft`) and the sheet check pass.  **Not seen**: the game's 3D view of any of this (it draws only
in a browser; no headless browser was run), nor `hextown.html` in a browser — the hex town was
checked on a plan drawn from the port's data, the square town on `tools/map.loft`'s picture.

**loft.**  The game is built with `~/workspace/loft/target/release/loft` (2026.11.20261113); the
builds of 2026-11-13/14 free a store twice where a local is bound from a field read straight off
`json_parse(..)` — 49 tests failed on it before a line of today's work.  Reported as loft#2489;
the game binds the parsed value first at its seven such lines (`*_doc = json_parse(..)`).  Fixed on loft
branch `tuxedo-pr2482-next` (6e119a287, word from the loft session, 2026-11-14), not on `main` yet;
once that build is installed the seven lines may go back to the short form, or stay.  A second
one, loft#2494 (open): native code for a tuple with a text member read off another tuple, passed
to `contains`, does not compile; `hall_rooms` keeps its door's side as a number for it.  A script
run without a flag compiles natively, so such a defect stops `tools/fill.loft` and leaves a place
unfilled: after `orbury_gen.py`, check fill's last line says "filled in".

**The documentation and Orbury checked against it** (owner, 2026-11-14: are our goals clear,
does the city adhere to them).  Stale statements with one true answer were corrected the same day
(RENDER_3D.md's "an experiment", the README's and WORLD.md's view lines, the editor's key,
HOUSES.md's "new" rows and its table, the hex chapter's counts).  What is left is the owner's:
- **Orbury against its own goals** (LOCATIONS.md § 1):
  - *never unsolvable*: over seeds 7–22, 40 of the 176 houses dealt (one of them Sibil's) have no
    way in but one that needs a pick (32), an axe (6) or both (2), and Orbury holds neither tool;
    the deal plays those ways with the tool put in the hands.  "There are axes in the closed
    houses" (owner, 2026-11-04) has no axe placed yet; picks are the mine's.
  - *the people matter most here*: of the households of "Who lives where" only the Dunns, Lark,
    the horse and the ghost are in the town — no Agnes, Hollis, Garth or Wick, so nobody watches
    the market and nobody is grumpy about snooping.
  - *the world's mechanics on a small scale*: built — stones, the chest, the carts on rails, the
    inn's pull; not in the town — the rails' switch, the well's pump and its small crystal, a
    torch or tar, the cemetery's grey rat by day (the one in the inn's cellar is there).
  - *this side of the stream no lair but the grey rats'* (◇) against the templates that deal a
    rat's nest, bats and a spider into the houses (◇): two proposals that cannot both hold.
  - *more buildings at an angle*: only in the hex town, five of the seven asked for; on the
    squares the rules play, every house is square.
- **Goals that are unclear or clash** (the docs' own):
  - the 3D view's camera (RENDER_3D.md § Decided fixes one that does not turn; the first-person
    view is what is built; BUILD.md Phase E leaves it open) and the Tanmatsu's place now the 2D
    view has ended;
  - where the town is modelled: "in hex after the import" and "no hex area before E6" against a
    hex town regenerated from the square intent every time, with angles in it;
  - what comes next: BUILD.md's phases, WORLD.md § Order of work and PUZZLES.md's P1–P7 are three
    orders, and BUILD.md's D1d/D1e carry no built mark though the deal is built;
  - "the town's layout is fixed" means "not dealt by the seed" and is nowhere said so;
  - stated nowhere: who the game is for, how long it is, what makes Orbury done, what the 3D view
    must do before 2D stops getting looks, a first playable.

**Open next** ◇: a find's spot in an attic or a wing; a wing's own rooms and stairs (it is
one room a floor); a yard as hex cells once a place is modelled in hex; the Tanmatsu, which draws 2D
only (BUILD.md phase E) and so shows the new shapes as plain lines; the cemetery's fence still
cells (`garden_fence`), not an edge; the urn's route where Sibil's house is dealt a chair's way.


## State on 2026-11-10 (night)

Everything is committed and pushed (`main` @ the commit adding this section); the tests, the game
checks and the native deal run pass (the counts are in that commit's message).  Still unseen: the
3D view of the new east end, and nothing played in the browser.  Builds on the evening section
below.

**Built since the evening, in the owner's order** (all in HOUSES.md):
- **Tunnels** (§ 4): a cellar with a gap (`exit`) gets a tunnel laid from it through earth to the
  town, its `stretch` row repeated to fit, its mouth opened where it meets the town, played from
  outside (the walk goes as if figures step aside).  `cellar_tunnel_only`, `cellar_under_fall`,
  `cellar_outside_door` with `tunnel_drain`, `tunnel_trial_digging`, `tunnel_cellar_steps`.
- **The neighbours' passage**, as the owner ruled it: having a cellar depends on the template, and
  the connecting `cellar_neighbours` creates the neighbour's cellar (`other`:
  `cellar_neighbours_end`) and the passage (`tunnel_neighbours`) between the gaps.  The earlier
  after-the-deal joining is gone.
- **Two-floor houses**: houses 6 and 9 (middle terrace, set against the market's front) and 10 (the
  widest of the miners' rows) have an upper floor; `way_window_step` and `way_upper_door` (`side:
  "N"`, onto the market) are dealt there, and the upper-floor insides; a house draws only from what
  is drawn for its floors.
- **Finds as part of the templates** (§ 2): templates offer `finds` spots; the `find_*` templates
  are one thing each, laid `at: "spot"` on one of the house's spots, one time in three.

**The deal made faster (2026-11-11)**, the same seed dealing the same town byte for byte (seeds
7–22 checked): each template's shape — box, cells, edges, things, figures — is listed once per deal
(`stamp::shape_of`) instead of from its 32×32 chunks at every place tried; a tunnel's length is
tried on its shape (`stretched_shape`), and given up as soon as a cell above its stretch row does
not fit; the deal holds templates by their index, not by copies.  16 seeds on the interpreter:
26 s → 4.4 s.  Code outside the deal keeps `stamp::cells`, `apply`, `walkable_cells` (now thin
wrappers).  Also seen: the installed loft runs tile_world's library interpreted (its cdylib names
`?16383`; `make rebuild-native-cdylibs` in loft), and the release loft fails to build it (no `sha2`
crate) — the cell readers would be faster compiled.

**Template fields now** (all editable JSON): `kind`, `turns`, `flips`, `about`, `at` (`door`,
`wall`, `inside`, `under`, `exit`, `spot`), `wall`, `closes`, `gives`, `weight`, `needs`,
`solution` (with the file's `start`), `floors`, `side`, `exit`, `tunnel`, `entry`, `stretch`,
`finds`, `other`.  52 files under `levels/templates/`.

**Open next**: the inn's vault running on (the inn keeps its own design); finds laid behind the
hardest step on purpose (today: any spot of the house); the walled-up door (a directed blast in its
solution); windows to shutter.


## State on 2026-11-10 (evening)

Everything is committed and pushed (`main` @ the commit adding this section).  455+ tests
(`loft --lib libs --tests tests`), 37 game checks (`checks/game.loft`) and the sheet check
(`cd tools && loft --lib ../libs sheet.loft check`) pass.  Not run today: `checks/view3d.loft`
(the 3D view of Orbury's new east end and Thornfield is unseen), and nothing was played in the
browser.

**Built today, in the owner's order:**
- **The founder's urn quest** (STORY.md @ST-Urn; `urn.loft`, `tests/urn.loft`).  The ghost in
  Orbury's cemetery by night gives the urn (a held thing, tile 132 of our sheet; floats on deep
  water, Q takes it out again); brought into Sibil's cellar he comes to it and rests there, says
  where his good pick lies (`pick_told`).  Sibil's house is dealt (any ordinary house).  The
  haunting: the urn left anywhere but his hands, his graveyard or at rest, he follows the hero by
  night; a night slept heals to the day's top health, a haunted one leaves it 1 lower for a day and
  shows the dream (dark, the ghost, one of his haunting barks).
- **House templates as files** (HOUSES.md § Templates as files): 45 under `levels/templates/`,
  each a place file with a `template` block (kind, turns, flips, at, wall, closes, gives, weight,
  needs, solution, floors) — the owner edits them in the editor (OPEN `templates/<name>`) or as
  JSON; `stamp.loft` lays one turned and mirrored.
- **The deal** (HOUSES.md § The deal; `deal.loft`, `tests/deal.loft`): Orbury's eleven ordinary
  houses (`"dealt": true`) dealt by the game's seed (`TW_SEED`, else the clock), each PLAYED by the
  rules before it is kept — in by its way, down to its cellar, and for Sibil's the urn walked in
  too; a failing draw is drawn again.  The deal goes to the play log; `TW_SEED=7 loft --lib libs
  tools/map.loft orbury OUT.png` pictures it.
- **The font's comma and question mark** (tiles 144, 145; ART.md row 12): Tiny Ski has neither.
- **Thornfield** (LOCATIONS.md § 1): Orbury widened to 88 cells, the stream swinging south past
  the cemetery; the farmhouse, the red barn with the hero's bed, the fields; Dunn, Lark, the horse
  at the dock and the bargain (the barn's door a `gate` of the map, shut until `bargain`).

**The owner's rulings today** (in STORY.md, PUZZLES.md, HOUSES.md, DESIGN.md): a puzzle is unfair
only when it is unsolvable, and the game has none — hard, hidden, not straightforward are fine; the
urn quest is a side quest; not every house has a cellar (none marks a wrong house) and a cellar can
be hidden; each house an opportunity, with non-critical finds dealt in some; the urn takes the
hands, cannot break, floats; the ghost haunts every night while it is left behind; a haunted dream
lowers the top health by 1 for a day; sleep heals, a night awake neither costs nor heals; the hero
may keep a beam; blasts in town sparingly.  How to work with the owner (Claude's memory, which does
not travel): design choices go in prose in the reply, never the option picker; never push "fair"
or signposting on puzzles — guard solvability.

**Drafts the owner is to rewrite**: the ghost's lines and Lark's (`tools/orbury_gen.py`,
TALKS.md); Dunn's are the demo farm's.  ◇ readings to confirm: a nap by day heals nothing; the
ghost follows within 32 steps on his own layer only.

**Open next**: tunnels and the cellars that need a second way (under the fall, outside door, tunnel
only); two-floor templates (upper window, upper door); the walled-up door (a directed blast in its
solution); finds laid in the cellar; where in the mine the pick lies (the mine's layout); Lark's
hidden path; the green barn roof (Tiny Farm's pieces as an autotile).


## State on 2026-11-09 (morning) — the owner switches machines

Everything is committed and pushed (`main` @ the commit adding this section).  394 tests
(`loft --lib libs --tests tests`), 34 game checks (`checks/game.loft`), 8 view checks
(`loft --native --lib libs checks/view3d.loft`) and the sheet check
(`cd tools && loft --lib ../libs sheet.loft check`) pass.

**On the new machine.**  Clone, `loft install`, copy the newer libraries into `libs/` (§ Where the work is), build loft (`~/workspace/loft`, `make components`
for the play server's `net`), then `./play-web.sh` and play at http://localhost:8080/orbury.  The
session's own notes (Claude's memory) live on the old machine under `~/.claude/projects/` and do
not come along; what they held is here.  **Push** with gh's credentials (plain `git push` has none):
`git -c credential.helper= -c credential.helper='!gh auth git-credential' -c credential.username=jjstwerff push https://github.com/loft-lang/tile-world-game.git main`
— the owner wants green work committed and pushed promptly, as a safety measure.  Last machine:
the release loft (`~/workspace/loft/target/release/loft`) built the page, but its web cdylib did
not link for the play server, so the server ran with the PATH loft
(`cd tools && TW_LOG=$PWD/../logs/web-<date>.log loft --lib ../libs playserver.loft`).

**How the work goes now (BUILD.md D1, Orbury).**  The owner plays Orbury in the browser and
presses F4 where something feels off; each press is a numbered `MARK n` line in the newest
`logs/web-*.log` with the place, the clock and the hero's cell ("the second thing" is MARK 2).
Read the log, reproduce (`TW_WORLD=orbury TW_SHOT=… TW_MOVES="w ~300 d ~300"` — the `~ms` waits
are needed, or moves are swallowed), fix, test, push, rebuild the page.  The 3D view (F1) draws
only in a browser: `tools/cdp.py` drives a headless Chrome (swiftshader) and takes screenshots.

**Orbury's layout is code**: `tools/orbury_gen.py` writes the intent of `levels/orbury.json`, then
`loft --lib libs tools/fill.loft orbury` fills it in (`tests/worlds.loft` checks the file is as its
intent says).  `tools/map.loft orbury OUT.png 2` pictures it whole.  Its parts: the terraces'
bending fronts as profiles (`HILL`, `TOP`, `MARKET`, `MIDDLE`: the first row of the terrace below,
run by run), the stream's `COURSE` (the bed's north row), lines kept at an offset from a profile
(the streets, the lane, the rails), `placed()` houses between the line behind and the line in
front, a `clear` set foliage keeps off, and the foliage by clumped noise.

**Built 2026-11-08/09** (owner's rulings in LOCATIONS.md § 1 and RENDER_3D.md):
- the stream: a bed a layer down that winds; ramps out on both banks; no pocket to be stuck in;
  in the bed the view keeps to the bed (`game::in_trench` — a bank is plain earth, a house's wall
  is not); shallow water (walk through, the 16th and last terrain kind) and deep water (darker,
  the game sheet's tiles 108–120);
- one menu: the world is picked on the server's page (`/orbury`, `/demo`), handed to the game as
  `host_input` ("world orbury");
- 3D: thin walls, doors and windows on their edges, stairs as steps, ceilings, pitched roofs
  (ridge a layer up, gables, the inn's hole open);
- no straight lines (owner: offset houses, move them up and down the hill, foliage finishes the
  job): bending terrace fronts and streets, each house at its own depth with a path to its door,
  the rails and the lane following the stream's bends, bushes and trees (new materials `bush`,
  `poplar`, `autumn_oak`, `autumn_poplar` of the tree kind); a walk over every layer reaches every
  front door from the dock (`tests/worlds.loft`).

**Rulings to keep in mind.**  Square maps into hex, never back (RENDER_3D.md § Later): the square
Orbury is the draft that plays now; a more realistic town is modelled in hex after an import.
The owner rules the design; proposals are marked ◇ in the docs and kept apart from the owner's
words.

**Open, not asked for yet.**  House interiors are dark in 3D (daylight through windows); the demo
village's roofs (wall cells) stay boxes in 3D; the streets jog where the terraces bend — the
owner may find them too nervous in play.  The D1 items: household templates, neglect states,
`TW_SEED` dealing, the lord's house in the hilltop, the heart key and the dream (BUILD.md D1).

## State on 2026-11-07 (evening)

Paths are on the owner's machine (`~/workspace`).

**2026-11-07, in short.**  The fight designed again (DESIGN.md @GM-Combat, TEMPLATES.md, BUILD.md
B1c) and its first steps built: the new keys (Q takes and puts down before the hero, E uses, Tab
aims, Esc quits, F2 the editor, F3 free roaming); enemy templates, the bat's swoop first; the
hero's facing seen (a lean, its back facing north); looking down through an opening; the play log
(`playlog.loft`) — to a file on a desktop, and from a browser over a WebSocket to the loft play
server (`./play-web.sh`, `tools/playserver.loft`) that writes it to `logs/`.  Open next: Tab's lock
for any enemy in front of the hero (owner: within the arc it faces, the bow able to hit it),
then the rat's leap.  Tests: `loft --lib libs --tests tests`, `checks/game.loft`,
`checks/playlog.sh`, all with `~/workspace/loft/target/release/loft`.

## Where things are

| What | Where | State |
|---|---|---|
| The game | `~/workspace/tile-world-game`, hosted at [loft-lang/tile-world-game](https://github.com/loft-lang/tile-world-game) (public, `origin`) | `main` is the game; push there |
| Game libraries | `loft.toml` / `loft.lock` → the registry (`loft install`); `libs/` (git-ignored) the copies newer than it, read with `--lib libs` | the registry's releases, `libs/` as listed under § Where the work is |
| loft branch | `~/workspace/loft2`, branch `tuxedo-pln204-int32` @ `72602f4b6` | = `main` (ec098768e) + one commit, the loft#2222 fix; force-pushed, no PR yet.  Use its RELEASE build (`target/release/loft`) for the game: an older loft stalls in `parse` on `input` → `graphics` → `mesh3d` |

**2026-11-07: the toolchain moved.**  `~/workspace/loft2` is gone; the game builds with
`~/workspace/loft/target/release/loft` (2026.11.20261107, `main`), and every test, `checks/game.loft`
and `checks/view3d.loft` pass with it.  The `loft` on the PATH (`~/.local/bin`, 2026-10-31) does
not build the checks (its native code generator emits one function twice).  That loft scopes a
local to its whole function: a loop variable may not reuse a local's name, and a local reusing an
earlier loop's name read back wrong once (the raft's drift: its beams placed nowhere).  Every such
pair was renamed (`each_*`, `loop_*` and the like) — keep new loop names unique in a function.

**2026-11-07: the play log over a WebSocket** (`playlog.loft`, `tools/playserver.loft`,
`./play-web.sh`, `checks/playlog.sh`) uses `web` and `server` from loft-libs-net `main` (0.5.0,
0.7.6).  Their natives are loft's `net` component: run `make components` in `~/workspace/loft`
first (it writes `target/components/libloft_net.dylib`), and remove a
`libs/web/native-auto` from before that if one is left — a stale one fails to link the WebSocket client.
Found on the way: a WebSocket server and a `web` client in ONE process never connect (the server
sees the client connect, the client never sees it open, and retries) — across two processes they
do at once; so the check runs the server and the client as two.  The `Server` side of `run` has no
responder that takes headers; the play server answers through `Request::respond_with_headers`
(it acts on the connection the event loop parked) to send `Cache-Control: no-store`.

## Library PRs

| PR | What |
|---|---|
| loft-libs-world#43 (merged) | tile_world 0.9.0: `set_ceiling` / `ceiling` — how far a cell's ceiling hangs below the layer above, for the 3D renderer (RENDER_3D.md § Ceilings) |
| loft-libs-world#42 (merged) | tile_world 0.8.0: `set_slant` / `slant` — a cell drawn at 45 degrees, a picture only (DESIGN.md § Slanted rock) |
| loft-libs-graphics#66 (merged) | tiles 0.4.0: `draw_ground` — a tile bent to its four corner lifts and lit by four corner shades, dithered |
| loft-libs-graphics#68 (merged) | tiles 0.5.0: `draw_turned` — a tile turned about a pixel, every pixel kept (the figures' lean and swing) |
| loft-libs-graphics#69 (merged) | tiles 0.5.1: `categories`, which the registry requires of a new package.  **Published** 2026-10-30 (registry 53cdc19, signed with the local key on the owner's go); the GitHub release `tiles-v0.5.0` exists but never reached the index |
| loft-libs-world#40 (merged) | tile_world 0.6.0: `shades` takes a start shade per light |
| loft-libs-graphics#61 | imaging 0.5.0 (lodepng, a `[c]` shim) |
| loft-libs-graphics#62, #63 | tiles 0.1.0, tiles 0.2.0 (8 shades) |
| loft-libs-world#37, #38 | tile_world 0.4.0 (edges, ground, rise), 0.4.1 (`ground_layers`) |
| loft-libs-graphics#65 | tiles 0.3.0 (`rect`, `frame`: the editor's cursor, goal and palette frames) |

`drawing`'s red (which blocked #61–#63) was loft#2215: a library compiled for `--interpret`
linked a remapped `#native` to the wrong function, so graphics' `save_png` answered `false`.
Another session fixed it on loft `main` (#2218); a rerun of the CI went green.

The "unreleased work" check stays red on loft-libs-graphics until imaging 0.5.0 and tiles are
published.  It is not a required check.  Publishing waits for the owner's go.

## Closed loft issues of this work (resolved on `main` for 2026-12)

- **loft#2507**, **loft#2508**, **loft#2509**, **loft#2510**, **loft#2489**, **loft#2492**, **loft#2494**, **loft#2404**, **loft#2265**, **loft#2234**, **loft#2222**, **loft#2219**, **loft#2215**, and **loft#2216**: all merged and closed on `main`; workarounds unwound in the 2026-12 upgrade above.

## The game, as it stands

- **The split.** `tile_world` (library) holds the world and answers questions: paths, sight,
  light.  Everything a piece *does* is the game's: `rules.loft` reads only the properties in
  `kinds.json`, never a kind's name.  The look is `theme.json` through `theme.loft`.  Levels are
  `levels/*.json` through `levels.loft`, played in `levels/order.json`'s order.
- **Runs** on a desktop window (`screen`, X11) with Kenney credits first, sound through `audio`,
  keys through `screen`/`input`.  128 tests, on the interpreter and `--native`:
  `loft --lib libs --tests tests` (the runner takes one target: a file or the directory).
- **Figures** (`motion.loft`, DESIGN.md § Figures): the hero is a cut-out that hobbles, holds
  what it carries the way it moves, swings (J) and staggers; drawn in depth order over the
  ground.  Verified: `tests/motion.loft` (every number by hand) and the facing and swing tests in
  `tests/moves.loft` on both backends; eight mutations (hop, trailing, sweep, knock, chaining,
  rock, facing, swinging without a weapon) each fail their test.  `tools/anim.loft OUT_DIR`
  films a scene through the game's own drawing; `... OUT_DIR guard` the block, the parry and the
  riposte with their poses and sparks (DESIGN.md @GM-Combat, *How it is seen*).  Pictures:
  `TW_SHOT=f.png [TW_LEVEL=1] [TW_MOVES="..."] [TW_CREDITS=1] loft --native --lib libs main.loft`.
- **Design docs:** `DESIGN.md` (the game: principle, rules agreed, slices) and `EDITOR.md` (the
  in-game editor: model, file format, places, keys, checks, platforms, order of work).

## State 2026-11-05

350 tests (`loft --lib libs --tests tests`) and 30 checks (`loft --lib libs checks/game.loft`),
on the interpreter and `--native`.  Every mechanic of BUILD.md's phases A–C is built, each with a
house in the demo village; still open there: WORLD.md step 3's regions, bands and coverage table,
and a tribe acting across places (C3, C4).  The next phase is D, the story's places.

- **Places and doors** (WORLD.md step 1): the game starts in the demo village
  (`levels/demo.json`), a house per mechanic room, doors both ways, every place kept as left,
  floor text (`labels`), R = the place as entered.  `TW_WORLD` picks the start place; the demo
  stays its own world beside the story game to come (owner).  What follows the hero goes through a
  door with it: a person led, a pulled thing, an enemy on its heels (C3c).  A door can `need` a
  fact (SHUT until it holds) or `end` the game (the epilogue, C7).  Doors, text and the tags a
  place serves are set in the editor's panel (A2, A3).
- **What is known and people's days** (C1, C2, C3): one clock for the world; facts carried
  through doors, lines that set and clear them, barks on conditions, goodwill; a person's points
  by the clock (`routes`), and the world's people (`levels/people.json`) going from place to
  place through the door straight to the next.  Not yet: WORLD.md step 3's regions, bands and coverage table.
- **Saves** (C6): a well or fountain writes the game to `saves/`; `main.loft` reads it back
  unless `TW_NEW` is set.
- **A loft defect worked around:** loft#2404 (a struct held in a vector field, declared BELOW
  its holder, turns an `x[i]!.f` temporary into an owner that frees the holder).  Reading a save
  crashed on it; `Visited`, `Mover` and the other element structs of `Game` are declared above
  `Game` in `game.loft`.  Keep new element structs above their holder until the fix
  (fixed-pending-merge) reaches loft main.
- **The engine's limits met:** tile_world keeps sixteen terrain kinds (four bits) — the door held
  shut is one kind, its beam's side kept in the level's `bars`; the last id (15) is the shallows
  (`shallow`, 2026-11-08), so a new kind now needs the engine widened.
- **Talk** (`talk.loft`, WORLD.md § Talking is moving): beside = talk, passing = bark; stay /
  bump / walk away while a line is said; gifts, take/give, `then`.
- **Combat** (DESIGN.md @GM-Combat, BUILD.md B1b): built — wind-ups, dodge, block, parry and
  riposte, heavy, lunge, side blow, poise, the light chain, the early-swing back-off; ties follow
  the place against the hero (`rules::acts_before`), never a level's list order.  Keys: J/K/L/I
  with WASD, Space/Shift/X/T with the arrows.
  Open: every number is proposed, to tune in play (owner); the hunter's hall is not played by the
  scripted players (the hunter keeps its distance and shoots); the dodger's first blow is no later
  than the attacker's (both open with a lunge on an enemy not yet winding up) — only the
  parrier's is.
- **Seven new houses** in the demo village's east end (BUILD.md A0b, B2, B2b, B2c, B7b, C2b, C3b,
  C6b; the open questions answered as proposals there), each to try by hand:
  - FOUNTAIN: walk into the green basin — SAVED; the rats beyond bite to nothing — BACK AT FOUNTAIN.
  - CAVE-IN: take the pick, strike the rock with the cart behind; push the full cart to the niche
    and bump it from above (BUMP); the two full carts are too heavy until one is tipped; take the
    standing beam out; take the barricade apart, or light the barrel with the far torch and push it.
  - HERBS: wear the sack, forage (SACK n/6), bump the alchemist — 2 herbs and a mushroom, a
    potion; the rope stays lying; the rat there leaves meat when ended, the farmer takes it.
  - NIGHT: in the dark street go into the house — nothing; with the torch — the neighbour saw it.
  - SABLE: his day (dig, then home, a 60 s demo day), his two rocks in the short way, and the cart
    held by a rock on the terrace — push the rock off and step away at once, or be run down.
  - FIRST-PERSON VIEW (2026-11-06, RENDER_3D.md § The first-person view): `render3d.loft`, F1 in a
    browser page; the game's code unchanged but a few lines in main.loft.  CAVES' tunnel has a sword
    two steps in.  `checks/view3d.loft`.  Open: talk bubbles, the screen library's tap latch.
  - CEILINGS (2026-11-06, RENDER_3D.md § Ceilings): modelled per cell (tile_world 0.9.0), set in
    the editor with Shift+`[` / Shift+`]`, saved in `ceilings`; drawn by nothing yet.  RENDER_3D.md
    now carries the pure 3D scope: slants as prisms, sloped tops, ceilings, and the later steps (a
    camera that looks up — to decide —, the hex import tool, the Tanmatsu's early-phone 3D).
  - ONE SIGHT LINE (2026-11-06, DESIGN.md § What the player sees): enemies, people, a well's
    clear area and guards see the hero only along the hero's own line (`rules::hero_line`); an
    enemy that spots the hero is drawn.  Tuning the line itself (both ways) is left to play.
  - CAVES (2026-11-06, DESIGN.md § Slanted rock): a winding tunnel into a round cave, a second
    tunnel into a dome climbing three layers with a crag joined below — every rock face cut at 45
    degrees where it turns.  `tools/stable.loft the_caves` says it holds.  The dome, the lake, the
    workings and the flooded hall were filled in again and got their slants; places drawn by hand
    (no intent) have none until slanted with `/` in the editor.
  - DOME: a wide dome (31 by 23, raised to 5 layers) with a crag's gallery joined to its south-east,
    one cave; stairs up beside the way in, two layers, and a plank bridge across to a chest.
    `tools/stable.loft the_dome` says it holds.  (After an intent change that removes cells, draw a
    place again from empty: the fill tool never clears a cell.)
  - BLASTING: lift the beam of the way in; in the chamber put a bomb down, push five stones round
    it (behind and beside, open ahead), take the torch and walk into the back stone: the north wall
    cracks into a covered tunnel (a chest); three cracks side by side and its middle caves in, again
    and again; a dyke facing the east door blows it open (a chest).
  - PUMP: take the spent crystal out of the pump, put the spare in — four cells drain, the rail
    beneath comes up; the spent crystal on the rod is charged at the next strike (a 20 s storm),
    and drains twelve more; the alchemist fills the small crystal for the well pump (a large one
    there goes off like a bomb).
  - THE LIFT (rebuilt with a shaft): pull the cart up the spur onto the platform, stand on it,
    throw the lever beside it — up a layer together; the gallery's lever sends it back down.
  - THE LAKE: three beams from the shore into the water north of the jetty, the rope on the
    shoulders, walk into them — fastened; stand on the raft, walk to its east end and on into the
    water — it drifts to the island, the chest there.
  - THE CLOCK: the time on the status line; the bed beside the village's start (SLEEP) sleeps till
    20:00 — night: the street dark but for flames — and again till 07:00.  The game needs
    tile_world 0.7.0 (loft-libs-world#41): `./fetch-libs.sh` once it is merged.
  - CREATURES: the grey rat going for the herbs and carrying them to its nest; the crab along the
    pool's edge; the slime swallowing what it meets; bigfoot inside his moat; sleep (the bed) till
    night and the ghost is there.
  - SMITHY: take the burning torch from its socket, light the forge; the blunt sword struck at the
    anvil (J) is a sword; open the four old chests (PIECES 4), talk to the alchemist (the lore),
    take the lake's essence to the anvil: the artefact.
  - WORDS: Urgha's line in part; the scholar (east) teaches their words, then Urgha is heard whole;
    bump a wall three times, and the keeper's talk starts with a hint.  The night street's
    neighbour barks HMPF. SNOOPER. once the hero is disliked (seen snooping).
  - FOLLOW: talk to the wanderer — it follows; pull the chair to the east door and go through:
    the chair, the wanderer (and the rat, if it is on your heels) come along; talk again there —
    it stays.
  - WORK: the worker in the street by the work house (half a minute), then off to work through its
    door (the other half), found there inside; Lark inside guides the hero to the chest, waiting
    when it falls behind.
  - FARM: the barn (east) SHUT; talk to the horse — it follows; Dunn's offer: bump him while he
    makes it — struck, the horse stays and the barn opens (a bed); walk away — asked again.
  - RAID: a villager with an axe closes the gap with the pile's beams (a cell every 6 s); lead
    the other one there and it goes twice as fast.  The Kharn (west) eat a prey every 20 s; at one
    left one scouts, at none (80 s) all come — the barricade turns them back and they leave.  End
    a rat on their side and they come sooner.
  - Saves: drink at a well or fountain (SAVED), quit, start again — play goes on from there;
    `TW_NEW=1` starts afresh.
  - LEAVE (the gap in the village's east edge): walk out and the epilogue's stills follow from
    what is known — the bargain, snooping, being liked, Lark's path — then THE END.
  - The editor (E): figures after the things in the palette; the panel's DOOR TO, TEXT and
    SERVES (EDITOR.md § 4).
  Screenshots: `TW_WORLD=<place> TW_SHOT=out.png TW_MOVES="w ~300 a ~300"` — `~N` lets the glide
  of each step finish (without it the hero is drawn where the moves began).
  `tests/places.loft` plays each; `checks/game.loft` through the game.
- **Potions** (owner): picked up empty-handed, drunk walked over with full hands or with J; heal
  over time, a point every 1500 ms (health to 6, spirit above), carried through doors; strength
  stays instant.  A health potion by the cyclops den's door.  `tests/potions.loft`,
  `tests/fights.loft`, `checks/game.loft` (the keys, a door).
- loft defect met: an unwrapped vector element freeing its owner (`repro/loft-element-frees-owner`),
  worked around; not yet reduced without the game's libraries, not filed.
- The story game: DESIGN FIRST, no implementation yet.  The story is the OWNER's: STORY.md holds
  only what the owner said (§ 1–4), facts about what exists (§ 5) and engine notes kept apart and
  not leading (§ 6).  It is an outline (a game first, the world its backdrop; details follow from
  what the player does).  Outlined 2026-11-04: the decrepit mining town and its mine, the decree
  that stopped the mining, the hero (a sergeant who failed as an officer, lying low), villagers as
  hints for a stuck player, no fixed order, the monsters as residents, the hunter (cast out,
  befriendable, never the village's side), the cyclopes and the village's debate, the climax (an
  invasion, which a well-defended village turns back) and the best ending (they leave); then the
  farm, the decree's form (the lord fallen, a weak ownership dispute, neutral federal guards), the
  stealth puzzles, the other adventurers in a low-magic world, the alchemist.  Owner: the outline
  is enough; what stays open (the other endings, the hero's
  outcome, the adventurers' aims) is answered by building.  Nothing waiting on the owner in the
  outline itself.
  Later the same day (some of it from the owner's cloud session, branch ccr-0cdce633-v9vy6v,
  joined into main as aaa55be): the court — the young local lord (fell from grace over a princess;
  the hero served in his army), Lady Brigid the witch (far forest lands), the elderly lord of the
  mountains next door (sent the wizard, his adviser) — the magical materials deep in the mine, three
  ownership endings, the hero riding on at the end (a hidden ending where he settles), the younger
  villager's hidden path.  Names chosen (owner): Bram Holt (the hero), King Theobald of Aldmere,
  the region Sunmarch, the village Orbury, Lord Edric of Sunmarch, Princess Isolde, Lady Brigid of
  Greywood, Lord Garrick of Highcrag, Master Odran (the wizard), Hollis (the alchemist), Rennick
  (the hunter), Lark, the Fenns (fled), the Kharn (the cyclopes), the King's Wardens, the Old Seam
  (its flooded lower tunnels have no name), the Still Lake, Stormcap, the High Diggings.
  Then the people of Orbury (the Dunns of Thornfield with Lark, Garth the old foreman, Wick the
  blaster, Agnes, Sergeant Voss), Sable the rival, the Kharn's language and Urgha, the monsters'
  homes (slimes, crabs, bigfoot on Stormcap, the founder's ghost), the places validated (the
  Wardens on the main path; everyone else has a way in of their own; the hidden path to the cave-in;
  three tunnel levels; the lift to all of them; the pick, the cart and the unloading places).
  Then: TALKS.md (what people talk about); the court reaches the hero through Agnes and Voss;
  Tamsin; the artefact (pieces in chests, a key; crafted by the hero, taught by Hollis, at the
  smithy); the foreign mage behind the rumours; the attack when the Kharn's prey runs out; well
  defended = capable people behind a built barricade; the ending given after the player walks
  away, with stills of what follows; nothing withheld, only not delivered in a cutscene.
  Then LOCATIONS.md (ten places: unique, found, learned, look out for; proposals marked ◇), the
  bombs' meaning and places, the villagers' view on sneaking into houses, and the village as the
  unannounced tutorial (stones, a chest, a cart on the rails through the Wardens' camp, a switch,
  the slope back to town, a well pump with small crystals, climbing and pulling into houses, axes,
  trees, grey rats, a torch that gives the hero away).
  Then the fountains as the save points, aid to the village (the farm, foraging; more picked ◇),
  ore as the village's wealth, Rennick's woodland, the bow in the inn, the pick a worse weapon, the
  blunt sword in the smithy, the fallen adventurer's body in the mine.
  Then the weapons (the axe as strong as the sword but slower to ready, the torch 2 against bats
  and 1 otherwise, any held item reaching 3 tiles against the one of bare hands), the Kharn's
  nervous scouting before the attack, the walk from the cave-in to their tunnels, and every place
  having several paths, partly out of sight: sneaking past nearly everything, harder near a group.
  Then the barricade: beams at the village entrance, built by the town itself with time and an axe,
  the hands more than doubled once the Wardens understand their danger; the ◇ picks in
  LOCATIONS.md stand as the logical defaults (owner's leave); with little aid the hero defends the
  town himself, with potions from ingredients he gathers (Tiny Farm's plants).
  Then BUILD.md (the build in small safe steps: A tools, B mechanics each in a test room, C the
  world's systems, D the places); LOCATIONS.md's puzzles, traps and chests in sight but hard to
  reach; the item rulings (the open shaft, the sack in the rope's slot, rubble as touching rocks,
  crystal sizes that do not mix, no fire spreading but a tar barrel and the accidental barricade
  that a pick turns into 2 beams, standing beams that collapse a tunnel).
  Built since (BUILD.md A0): the drawing kit (intent.loft shapes: ground, trails, blobs, rooms,
  corridors, houses, slopes, items; editor refill paints materials and rises), tools/fill.loft and
  tools/map.loft; the test world's seven new rooms drawn with it and a street for them in the demo
  village (12 houses).  Kit bugs found by drawing them and fixed: rails split a room's free floor
  (no rubble placed), a door drawn into a wall was not kept clear, trails before rooms walled a
  tunnel's mouth.
  Then B1, the weapons (owner took the proposed numbers, to tune in play): sword and axe 2, the
  axe 600 ms to ready, a torch swings and costs a flier 2, a held thing reaches 3 cells; five fight
  rooms (rat run, bat cave, spider hall, cyclops den, hunter's hall: a weapon by the door, the enemy
  at the far end) in the demo street (17 houses).  Combat designed (DESIGN.md @GM-Combat, proposed,
  owner: as in Dark Souls — tells, light and heavy, lunge, stance and dodge, parry and riposte);
  BUILD.md B1b is its steps — then built: wind-ups aimed at cells (dodge by leaving them), block,
  parry and riposte, heavy swing, lunge, side blow, poise, the light chain, the early-swing back-off;
  a parry turns to the soonest blow; ties follow the place against the hero, never the list's order.
  The rat run has three rats and a cyclops 8 health, so an attacker is hurt (`tests/fights.loft`).
  Keys by hand (owner): WASD is the left hand, so the right acts — J swing (held: heavy), K guard
  (alone: parry/block; with a way: pull), L put down, I aim; with the arrows, Space, Shift, X, T.
  The floor labels name the right-hand keys; `checks/game.loft` presses both sets.
  Story discussion edits STORY.md locally and commits once a part settles, never per sentence;
  the owner may also work from a cloud session (a `ccr-*` branch): check `git ls-remote` first.

## Next steps, in the order agreed

**State 2026-10-31** (200 tests on both backends; levels: first_climb, the_cellar, the_torch_room,
the_old_mine, the_cyclops_hall).  Built since the list below: bombs, rats/bats/spiders/guards,
the bow and aiming, potions and money, the editor's slopes and junctions, cyclopes (sight by
light, shout, calls, search, blasts draw them; axe / bombs / unarmed pull), the hunter, and a
world clock that steps from one due time to the next (`tests/clock.loft`).  The hero's blows take
400 ms to recover from (owner ruling, `tests/blows.loft`).  A bested enemy leaves what it
held in sight (owner).
Built since: spiders fleeing to another layer through an opening, pulling a cart over a layer's
edge, a wall in front of the hero left out of the picture and nothing drawn past a wall from
the hero (owner; the ghost tried first was dropped — tiles 0.6.0's ghost option is unused).

1. ~~`fetch-libs.sh` refs to `main`~~ — done; 32 tests pass on both backends.
2. ~~**Editor step 2**~~ — done (EDITOR.md § 8): `editor.loft` (tested in `tests/editor.loft`),
   drawn and keyed in `game.loft`, the play camera (`follow` / `rooms`) in `camera.loft`.  Checked
   by pictures driven through the real keys (`TW_KEYS`, README), and the play frames are
   byte-identical to before.  Ctrl+O opens the next level of `order.json` until `input` reads
   typed text (EDITOR.md step 7).
3. **Rules still to build** (DESIGN.md slice 2).  Built: 4-step layers and slopes, ceilings,
   fence (cell and edge), tree, doors that open, stairs, the held item (full hands — ANY held
   item blocks push/pull/lift, the owner's rule — drop on X, the axe), chests (never moved,
   the owner's rule; walked into they open, a point; from a chair walked on like a table) and
   the signpost.  Built since: health and falls (1/3/6 for 1/2/3 layers), wells and safe points.  Open: enemies, guards, wells and safe points, the
   sword's fighting, a chest's money.
   Follow-ups: `checks/game.loft` reports `1 stores not freed at program exit: Theme×3` on the
   interpreter (the theme `new_game` loads; not yet looked at); game checks live in `checks/`
   until loft#2234 lets `--tests` open a `--lib` library's C core.
4. **Editor step 3**: materials and autotiling (EDITOR.md § 8) — built: grass, path, lake, castle wall, palette categories; fences as an autotile line set open.
   Step 5 brushes built (fill, rectangle, eyedropper, copy/paste) on tile_world 0.5.0 (loft-libs-world#39, merged); stamp files open.
   Step 6 checks built (K: path to a cell goal, chests cut off / hidden).  Next: step 7 platforms (typed text in `input` → names, Ctrl+O by name, stamp files, signs).

5. **Torches and light** (DESIGN.md § Torches and light, ART.md) — built: the game's own sheet
   (`tile-world.png`, `tools/sheet.loft`), the stick, the tar barrel, lighting both ways,
   sockets only (the staff too), burning out after 10 minutes wherever a torch is, the low
   flame and the flicker, and `the torch room` (third in `order.json`).  Open: light in the
   enemies' moves (with the enemies).
6. **The fading light** — built: a torch's light fades 4 shades over its ten minutes (the
   warning).  It needs **tile_world 0.6.0** (`shades(..., lights, start)`, loft-libs-world#40,
   merged): `./fetch-libs.sh` fetches it.  Owner
   2026-10-30: light is a bonus, never a wall (the semi-dark is always playable; no permanent
   flame needed); cyclopes later make darkness worth seeking (stealth).
7. **One item a cell** (DESIGN.md § Moving things) — built: items are pushed out of the way,
   a string of two sends the far one aside, no room blocks, no drop onto an item.  83 tests on
   both backends.  Still open from the 2026-10-30 evaluation (owner to decide): a permanent
   flame (a lit tar barrel?) so light is never a dead end; a floor flame lighting a torch like
   a socket's does; items on a table out of reach; sockets only on walls (editor); torches
   burning in real time while the player thinks; whether darkness hides enemies (the well's
   clear area, a hidden chest); the axe felling a tree leaving a stick.

## Elsewhere (all landed or handed over)

- @PLN204 32-bit regime: on loft `main`; the library 32-bit versions (text2d, input, audio_bus
  under `#width 32`) wait for it in a release.
- audio 0.2.0 (output), audio_bus 0.2.0, input 0.3.0 (device keys), screen 0.1.0: merged in
  loft-libs-game.  random 0.5.0: merged in loft-libs-core.  imaging 0.5.0, tiles 0.2.0,
  tile_world 0.4.1: merged.  None published to the registry yet — publishing waits for the
  owner's go.
- loft docs: `doc/claude/TANMATSU.md`, `doc/claude/HARDWARE_BACKENDS.md`.
