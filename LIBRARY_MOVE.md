<!--
Copyright (c) 2026 Jurjen Stellingwerff
SPDX-License-Identifier: LGPL-3.0-or-later
-->

# The game's logic into the libraries: what exists, and how it moves

The game is there for the engine and the libraries behind it (owner).  This page lists what
the game holds and what the libraries hold, and proposes how the game's own logic moves into
libraries the game then uses.  A design for the owner to steer; nothing in § The moves is built.
What the drawing libraries offer against what the game uses is kept in
[ENGINE_USE.md](ENGINE_USE.md).

## The rule the design rests on

**A library takes a description and pictures by number, and answers faces.  It never reads
the game.**

- A *description* is plain data: a house's outline, its eaves' height and its kind of roof; a
  fence's line; a cell's floor, walls and what stands on it.
- A *picture by number* is whatever the caller's atlas calls it.  The library does not know a
  theme, a material name or a tile sheet.
- A *face* is three or four corners (place, and where each lies on its picture), a picture and
  a light: the form `scene3d` already takes a tile's faces in.

A builder that needs `game::Game`, `theme` or a material's name to do its work is not yet a
library routine; the caller resolves those to numbers first.

## Where the Tanmatsu lives

**One geometry for every machine.  A small machine may restrict the camera and the movement;
it does not get a simpler world** (owner).

| | A machine with a GPU | The Tanmatsu |
|---|---|---|
| The world's geometry: the faces of every house, roof, fence, tree, wall, floor | From the same builders | **The same faces**, from the same builders |
| What draws them | `scene3d` on `gpu` (Metal, OpenGL, later Vulkan) | `raster3d`, on the CPU |
| The camera | Free: the first-person view | Fixed, from the south |
| Movement | Free, between the tiles | Steps from tile to tile |
| The window and the keys | The device's own | `screen` |

So the Tanmatsu lives in two places only: its renderer (`raster3d`) and what it restricts (the
camera, the movement).  Everything in § The moves is above that line and is its code too:

- A face builder moved into a library is the Tanmatsu's builder.  It may not ask what machine
  it runs on, and it may not depend on `gpu`.
- A shape must read from the fixed camera as well as from a free one.  A fence one face thick
  is seen from the side and is nothing seen along its own line: a shape has a thickness and a top.
- `raster3d` becomes a library beside `scene3d`, under one scene contract
  (SCENE_CONTRACT.md); what it does not offer (the free camera, smooth torchlight) it says, and
  the view asks.
- Every move's check includes the CPU's picture: the same spot drawn by `raster3d`
  (`TW_GPU=0 TW_VIEW=fixed TW_FIXEDSHOT`) and by `scene3d` with the fixed camera, compared as
  `tools/fixedshot.loft` compares them, and `bench/run.sh` under the 32-bit emulator.

## Measured, and assumed

| Claim | State |
|---|---|
| The hex houses' face builder needs almost nothing of the game | Measured: `render3d.loft` lines 1459–1810 read the house records (corners, storey, wall thickness) and ask for a picture by a material's name 10 times; nothing else of the game |
| The square cells' face builder is tied to the game | Measured: `faces3d.loft` reaches into `game` 40 times, `rules` 31, the materials 23, the theme 21, `tile_world` about 40 |
| Every block house in the levels has one shape (roof rows, then at most one wall row) | Measured: 141 of 141 columns in `levels/` |
| The hex houses, the walk-in square houses and the village's block houses are one family: wall surfaces and a roof record | **Assumed.**  The three are built from different records today; § Move 1's steps 1a and 1e are the probes |
| A roof and a wall can be handed to a library as plain numbers, with no hex cells behind them | Measured, by reading: a roof is `hex_roof::RoofFit`; a wall is a `hex_edge` surface (a normal and an offset) with a material.  `hex_draw::WallSurface` is exact on the hex lattice and is not the form to hand over |
| The hex primitives do what their descriptions say | **Assumed, and not to be assumed** (owner): derived from plans, never used by a game, none locked in.  Each is tested by the step that first uses it |
| Every roof the game draws is one `RoofFit` | **No.**  Measured, by reading: its ordinary hipped roof is not (§ Move 1, the two things missing) |
| `scene3d`'s free camera can draw the first-person view | **Assumed.**  It has no fog and no "what the hero holds"; § Move 4 |
| A library beside `tile_world` can hold the cells' face builder without the game's rules | **Assumed.**  The builder asks the rules about stairs, doors and things; § Move 3 says what would have to come with it |

## What exists

### In the libraries

The primitives a house, a roof, a fence and a moving thing are made of all exist, read from the
libraries' `main` (their bodies, not only their lists of calls).  A first form of this page said
that no library turns a house into faces; that was read off the lists and was wrong in what it
implied: what the game builds by hand is these primitives' last, small step.

| Primitive | Library | What it is |
|---|---|---|
| A structure as a form | `hex_form` | The turtle form on the lattice and its text; a `Plan`, the local frame that draws one building at 12 orientations |
| The field | `hex_field` | Sets of cells, edges with a material, heights, labels; an outline traced |
| A wall as a surface | `hex_edge` | `Surfaces`: a straight wall or an arc, with its distance and normal anywhere and a point at any way along it; `Junctions`, where two surfaces meet and whether the corner closes |
| What a wall is made of | `hex_edge` | `Materials`: solid or not, **its height**, how much it hides, sounds, bounces |
| A door, a window | `hex_edge`, `hex_draw` | `Features`: a stretch of a surface (from, to) with its own material; an opening as a kind, a point and a width, the same on every wall at every angle |
| A house from its cells | `hex_draw` | Straight walls mitred into each other from the cells alone, a wall's two ends, rooms and inner walls, the building drawn floor, walls, openings and roof |
| A wall's mesh | `hex_shape` | The rule: a marked edge is the quad standing on the segment between its two corners (`wall_mesh_segments`, and how far that strays from the straight wall) |
| Lines, boxes, arcs | `hex_shape`, `hex_way` | A wall by its heading, a box with parts, an arc; a way as an exact centreline with offsets |
| A roof | `hex_roof` | Cone, ridge, hip, dome and vaults from one rule (a distance to a point, a line or a segment); `RoofFit`, the roof as eight numbers, and `roof_eval`, its height anywhere; where it would pond, how level its eaves are |
| The ground | `hex_ground`, `hex_terrain`, `hex_world` | Terraces, a hill, a seat, a cut, cliffs; the overland layer; chunks saved and loaded |
| Putting a structure somewhere | `hex_place` | Place, seat on ground, combine, turn; `Pose`, a posed body against the world, exact inside its frame |
| Something that moves | `hex_body` | A `Rig` of bones, joints with limits, a pose computed from the joint values, a 3D frame for each bone, a wheel that rolls by construction, boxes for collision |
| Checking and recovering | `hex_fit`, `hex_recover` | Refusing at authoring what would not come back; a model rebuilt from the field, exactly |
| Meshes and chunks | `gridmesh`, `mesh3d`, `glb` | Chunks, what changed, render groups, a mesh of segments; generic meshes; export |
| A square world | `tile_world` | Layered cells, paths, sight, light, a count of changes |
| Drawing | `gpu` and its backends, `gpu_paint`, `gpu_record`, `scene3d`, `raster3d` (the game's, in `local/`) | The neutral GPU layer; a scene of faces with light, torches, actors, both cameras; the same on a CPU |
| 2D, sound, input | `tiles`, `screen`, `graphics`, `imaging`, `audio`, `input`, `web`, `server` | Tile sheets and surfaces, a frame on any screen, PNG, clips, bindings, HTTP |

**What the game uses of them today:** `hex_field`, `hex_form`, `hex_draw`, `hex_ground`,
`hex_shape` and `hex_place` by name.  Not yet: `hex_roof` (its roofs are worked out by hand),
`hex_edge`'s surfaces, materials and features, `hex_body`, `hex_fit`, `hex_recover`.
**What it will use before it is finished** (owner): the moving things — the lift, the raft —
are bodies and poses, `hex_body`'s and `hex_place`'s.

### In the game

| File | Lines | What it holds | Tied to the game by |
|---|---|---|---|
| `render3d.loft`, the hex town part | about 900 | Hex ground as fans of triangles, **houses** (walls with thickness, floors between storeys, five kinds of roof with dormers), **fences**, tree canopies, chunks and groups | The house records, pictures by material name |
| `faces3d.loft` | 1262 | Square cells as faces: floors bent to their corners, walls, slanted cells, stairs, thin walls with doors and windows, banks, ceilings, **a pitched roof**, **the village's block houses**, **fence panels**, cards and cards two tiles tall, light per cell | `tile_world`, the rules, the materials, the theme |
| `render3d.loft`, the view | about 700 | The first-person camera, its keys and free walking, the atlas, the frame, the overlay, a frame to a file | `gpu`, the game's state |
| `fixedview.loft` | 1457 | The fixed camera: which tiles to keep, when to build them again, the cut-away, actors, overlay, CPU or GPU | `scene3d`, `raster3d`, the game's state |
| `hexscene.loft`, `hextown.loft`, `hexwalls.loft`, `hexhouse.loft`, `hexturn.loft`, `hextemplate.loft`, `hexterrain.loft` | about 2600 | A place's hex version: read from its file, a square town ported to hex, walls from cells, a house's plan, turning, templates, the ground | The hex libraries; little of the game |
| `gridroom.loft`, `fieldplay.loft`, `water.loft`, `marbles.loft` | about 1700 | A tile room at an angle on hex ground, free walking between rooms, where water goes, what is unstable | The hex libraries, the rules |
| `materials.loft`, `theme.loft`, `ui.loft`, `motion.loft`, `camera.loft` | about 1600 | Materials from a file, tile sets and pictures, widgets drawn with tiles, how a figure moves as a cut-out, a 2D camera | `tiles`; nothing of this game's story |
| `rules.loft`, `game.loft`, `talk.loft`, `deal.loft`, `intent.loft`, `levels.loft`, `editor.loft`, `stamp.loft`, `urn.loft` | about 18,000 | The rules, the game, talks, the deal, a place's intent, level files, the editor, templates | This game |

**Three roofs and two fences.**  A pitched roof is built in three places (the hex houses',
`faces3d`'s for walk-in houses, and the block houses' added on 2026-11-17), a fence in two.

## The moves

Each is one step that can go red on its own, locked in and reviewed as § How a move is locked
in, and reviewed says, and checked by pictures that must not change: a
capture from fixed spots before and after (`TW_FIRSTSHOT`, `TW_FIXEDSHOT`), on Metal and on
OpenGL, and the face lists `tools/scene3d.loft` writes, compared whole.

### Move 1 — houses and fences from the primitives that exist (owner: first)

**No new library, and almost no new routine.**  A house is geometry derived from a hex grid
(owner).  The game works that geometry out by hand in `render3d.loft` (the hex town) and again
in `faces3d.loft` (the square places); the libraries already hold each piece of it.  This move
replaces the handwork with the primitives, and adds to the libraries only the two things the
reading found missing.

**The primitives are there, and not yet proven** (owner).  They were derived from plans and
have their own tests, but no game has stood on them, and the owner has locked none of them in:
"there" in the table below means written, not trusted.  So this move is also their first real
use, and each step treats a primitive as a claim:

- where a primitive does not say what the game's house needs, or says it wrongly, the primitive
  is what changes — in its library, with a test from the game's case — never a way round it
  in the game;
- a primitive is locked in only by the owner, after the game draws with it and the pictures
  hold (§ How a move is locked in, and reviewed); until then the game's own geometry stays
  beside it, switched, so the two can be compared;
- what is found goes on the list in § What the primitives needed, so the work a primitive
  still needs is seen, not discovered again.

**What the game builds by hand, and the primitive that is it:**

| The game, by hand | The primitive | State |
|---|---|---|
| A house's outline and its straight walls (`hexscene`'s corners) | `hex_draw`: walls from the cells, mitred (`cells_outlines`, `surface_meet`) | Used today, not locked in |
| A wall: from a corner to the next, run on past each by half its thickness so the corners close | `hex_edge::Surfaces`: a straight surface, a point any way along it (`surf_point`); `Junctions`: whether two surfaces close a corner | There, unproven |
| A wall's height (its part's eaves, the low wall carried past them) | `hex_edge::Materials`: a material's height | There, unproven |
| A door, a window (`hexscene::Gap`: a stretch of a wall left open) | `hex_edge::Features`: a stretch of a surface (from, to) with its own material; `hex_draw::cells_openings`: a kind, a centre, a width | Openings used; features not |
| A fence, a low wall, a hedge along a yard: from a to b, a height, a thickness, in pieces that follow the ground | The same: a surface, a material with a height; the ground under it from `hex_ground` | There, unproven |
| A fence's posts and rails | Stretches of that surface, each between two heights | The same primitive |
| A flat roof, a roof garden's grass, a terrace's paving | `hex_roof::RoofFit`, a plane | There, unproven |
| An attic's roof: a ridge the whole length, a gable at each end | `RoofFit`, a ridge whose ends reach past the walls: inside the house the distance is to the line | There, unproven |
| A dormer | A small ridge roof and three stretches of wall, on the slope | A composition; no primitive of its own |
| A gazebo's roof on pillars | `hex_roof`: a pyramid | There, unproven |
| The village's block house, a walk-in square house's pitched roof (`faces3d`) | The same wall surfaces and roof record, written down from the house's cells | There, unproven |
| The lift from a wall to something drawn | `hex_shape`: a marked edge is the quad standing on the segment between its two corners | The rule is there, per hex edge |

**The two things missing**, each small, each a library change of its own:

1. **A hipped roof as a record.**  The game's ordinary roof is hipped with flat ends: its
   height is a slope times the distance to the house's **outline**.  `hex_roof` has that as a
   field routine (`roof_hip`: rings counted in from the boundary) but not as a `RoofFit`: its
   ridge kind measures the distance to a segment, which rounds the ends as a cone does.  So
   `RoofFit` gains a hip — an outline, an eaves' height, a slope — and `roof_eval` answers it.
2. **A surface, and a roof, as quads.**  `hex_edge`: a stretch of a surface between two
   heights, as thick as its material says, answered as its quads (two sides, a top, its ends).
   `hex_roof`: a `RoofFit` over an outline answered as its flat pieces (every kind here is flat
   between its ridge, its hips and its eaves).  A quad is four corners and the material's
   number; what picture a material is, and its light, are the caller's.  Nothing here names a
   renderer: `scene3d` and `raster3d` take the same quads from the game as they take faces now.

**Not this move's:** cards and cards two tiles tall (Move 3, with the cells); a house as a model
with parts that move (later, and not waited for); the ground itself.

**Steps**, each locked in and reviewed as § How a move is locked in, and reviewed says:

- **1a — the probe, in the game, no library touched (XS).**  The hex houses' walls built
  through `hex_edge`'s surfaces, materials and features, their gabled and flat roofs through
  `RoofFit` and `roof_eval` read at their corners, in place of the handwork, where they stand.
  Goes red when: a house's face list (`checks/hexmesh.loft`) or its picture in Orbury differs.
  The hipped roof is expected to be the one that cannot be said yet; anything else that cannot
  is a finding that cuts this move again before a library changes.
- **1b — `hex_roof`: the hip, and a roof as quads (S).**  Its tests, by hand: a hip's four
  pieces on a rectangle, a gable's two and its end walls' tops, a pyramid's four, a plane's one;
  on an L.  Goes red when: a corner is not where it was worked out to be; the eaves are not level.
- **1c — `hex_edge`: a surface stretch as quads (S).**  By hand: a wall with a door (three
  stretches, the lintel over the door), a corner of two walls closed with no gap and no
  overlap, a fence's post and two rails.  Goes red when: a quad is missing, doubled or open at
  a corner.
- **1d — the hex town calls them (S).**  `house_faces`, `part_faces`, `fence_faces` and
  `canopy_faces` in `render3d.loft` become descriptions handed to 1b and 1c; their geometry goes.
  Goes red when: a capture of Orbury, or a house's face list, differs.
- **1e — the square places call them (S).**  `faces3d.loft`'s pitched roof, the village's
  block houses and the fence panels write the same descriptions from their cells; their
  geometry goes.  Goes red when: a capture of the demo village, the garden or the night street
  differs; the CPU's picture of a spot (the Tanmatsu's) no longer shows what the GPU's does.
- **Done when:** the three roofs and the two fences of § In the game are one of each, in
  `hex_roof` and `hex_edge`; a check in the game fails when wall or roof geometry is worked out
  in it again.

#### What the primitives needed

Filled as the steps run: the primitive, what the game's case showed, what was changed.

| Primitive | What the game's case shows | State |
|---|---|---|
| `hex_roof::RoofFit` | No hipped roof with flat ends: its ridge rounds them (read, not run) | To add (1b) |
| `hex_roof::roof_eval` | Takes its record as a plain parameter, so a routine that holds a roof read-only cannot ask its height | To change: `const` |
| `hex_edge`, `hex_roof` | They count in double precision; the game's faces are single (`#width 32`), the only kind the Tanmatsu's FPU has.  Every answer is narrowed where it is taken | **Open, the owner's:** a house's geometry in doubles on the device |
| `hex_edge::Features` | A feature has a sill and a head (`fe_z0`, `fe_z1`), so a window can be said.  Nothing answers "which feature holds this point of the surface": the game walks the arrays | To add: the query |
| `hex_edge::Surfaces` | A surface is a whole line; where a wall begins and ends is the caller's.  Nothing answers where two surfaces meet (`hex_draw::surface_meet` does, for its own kind of surface) | To add with 1c |
| `hex_edge::Surfaces`, `Materials` | Nothing answers a surface as something drawn | To add (1c) |
| `hex_edge::Materials` | A height, and nothing about how it looks: the picture is the game's, by the material's number | As meant |

#### The first house (2026-11-17)

The demo village's first house — the one its first door is in — is built from the primitives
(`faces3d.loft`, `lib_house`): four `hex_edge` surfaces, a wall material whose height is the
walls', the door a feature on the south surface, and one `hex_roof::RoofFit`, a ridge that runs
on past both ends, every height `roof_eval`'s.  The other block houses are still built by hand
(`block_house`); `TW_HOUSES=lib` builds them all from the primitives, `TW_HOUSES=hand` none.

- **The same faces.**  With the roof flush (`TW_OVERHANG=0`) the faces `tools/scene3d.loft`
  writes are the same as the hand-built ones, face for face: the demo village (831 faces), the
  garden (450), the night street (467), every block house from the primitives.
- **Three defects it found in the hand-built house**, fixed in both: a door's cell was no part
  of its house (it answers no material of its own), so the roof had a gap over it and the door
  was a card turning to the eye; a dark box meant for the doorway was built inside every wall
  cell whose picture is an end piece (12 hidden faces a house); the walls' pictures were chosen
  by a test that only held by accident.
- **The roof reaches out past the walls** (owner: allowed), a quarter of a cell on all four
  sides, lower there as its slope goes on (`TW_OVERHANG`).  Looked at from the front, a corner
  and on the CPU's fixed view (the Tanmatsu's).
- **Every block house, as the tile set draws its own** (owner; Kenney's Tiny Town sample
  picture): all of them are built from the primitives now (`TW_HOUSES=hand` for the plain
  hand-built ones, `TW_HOUSES=first` for the first alone), and each has
  - **a door's leaf** in its doorway, a little behind the wall's face;
  - **a window** in each cell of its front wall that is neither a door nor the wall's end: a
    `hex_edge` feature with a sill and a head, drawn with the tile set's wall-with-a-window;
  - **a small gable over each door**, standing out of the roof's front slope: its foot corners on
    the roof's own edge, its two slopes running back level to where the roof has risen as high,
    so its valleys lie on the roof;
  - **a chimney**, as something that stands ON a roof (`roof_box`): its four sides go down to the
    roof under each of its corners (`roof_eval`), so its foot follows the slope with no gap.
  The pictures are the tile set's own, named per material in `theme.json` (`window`, `leaf`,
  `chimney`, `gable`).  Looked at in first person on Metal and OpenGL and on the CPU's fixed view.
- **Not yet:** where a house's windows and chimney are is a rule of the builder (every plain
  front cell; one cell in from the roof's west end), not the place's data; a chimney is not yet
  a thing a place can put on any roof.

**Measured, by reading the libraries and the game at their `main`:** the table above; that the
game's ordinary roof is the distance to the outline (`part_faces`: the ridge shortened by half
the house's width, flat hips) and its attic's a full ridge with gables; that `roof_eval`'s ridge
is the distance to a segment.  **Not run:** any of it.  (A window can be said: § What the primitives needed.)

### Move 2 — what is not this game's leaves the game (S each)

`materials.loft`, `theme.loft`, `ui.loft`, `motion.loft`: tile sets, materials from a file,
widgets and cut-out movement.  Each to the library whose subject it is (`tiles` for the first
three, a small one for motion), unchanged, the game importing it.
Goes red when: a 2D picture (`TW_SHOT`) differs.

### Move 3 — the square world as faces, beside `tile_world` (M)

`faces3d.loft`'s cells: floors, walls, slants, stairs, banks, ceilings, light.  It asks the
game's rules what a cell is; the move gives the library a table instead — per kind: upright,
solid, pitched, its pictures, what it stands on — which the game fills from its materials.
Goes red when: a square place's face list differs.  **Open:** whether stairs, doors and
standing things can be said in that table, or stay the game's.

### Move 4 — one scene for both cameras (M)

The first-person view gives its faces to `scene3d` and asks for the free camera, as the fixed
view does for the fixed one; `render3d.loft`'s own atlas, buffers and program go.  `scene3d`
needs fog, the night's sky and "what the hero holds" first.  Then a view is written once and
drawn by a GPU or, with the fixed camera, a CPU.
Goes red when: the first-person capture differs beyond the tolerance of two backends.

### Move 5 — the views' bookkeeping (M, last)

Which tiles to keep round the hero, when to build one again, groups and chunks: `fixedview`'s
and the hex town's.  `gridmesh` holds the chunk half already.  Last, because it is the part
most shaped by this game.

## How a move is locked in, and reviewed

A move is not done when the routine exists in a library.  It is done when it cannot quietly
change or come back into the game, and the owner has seen the result (owner).

**Locked in — four things, each move:**

1. **The library's own tests hold the routine's promise**, on its testbed with no game in the
   loop: each call's faces against corners worked out by hand (a gable's ridge, a hip's ends, a
   fence's post), on the interpreter and the C backend.  Each test is shown to fail when the
   routine is broken on purpose, and says so.
2. **A picture pins the look.**  For each shape, one picture drawn through `gpu_record` (every
   machine) and one on a GPU (Metal and OpenGL), kept beside the test: a later change that
   moves a pixel fails.
3. **The game's copy is gone in the same step.**  The game calls the library; its own routine
   is deleted, not left beside it.  A guard in the game's checks fails when a face builder for
   a house, a roof or a fence appears in the game again.
4. **The API is written down once**: the library's README says each call, its units and what
   it does not do; `ENGINE_USE.md` moves the row from "the game builds itself" to "used".

**Reviewed — before a move counts:**

- The owner gets, per move: the library's API as one table, before-and-after pictures of the
  same spots from the game (the demo village, the garden, the night street, Orbury; both
  backends), the list of what was deleted from the game, and what was not checked.
- The library change is a pull request that waits for the owner's word; it does not merge
  itself.  The game's commit that switches to it follows only after.
- A move the owner sends back is changed in the library, not patched in the game.

## Order, and what stays

1. Move 1: 1a, then 1b and 1c beside each other, then 1d, then 1e.
2. Move 2, a file at a time, beside it.
3. Move 4 once `scene3d` has fog; Move 3 after Move 1 has shown the table's shape; Move 5 last.

The rules, the story, the talks, the deal, the levels and the editor stay the game.

## Open questions for the owner

1. **Where a dormer's composition lives**: the game's, as a roof and three walls it asks for,
   or `hex_draw`'s, beside the building it already draws.  (Settled: no library of its own for
   the faces, and no new primitives but the two of § Move 1.)
2. **Metres or cells**: the hex houses are in metres, the square cells in cells.  The proposal
   is metres in the library, the caller scaling.
3. **The other agent**: the game's own agent and the Vulkan port both touch these files; who
   moves what is the owner's to say before Move 1 starts.
