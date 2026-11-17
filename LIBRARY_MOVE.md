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
| One face builder for a house serves the hex houses, the walk-in square houses and the village's block houses | **Assumed.**  The three are built from different records today; § Move 1's first step is the probe |
| A roof and a wall can be handed to a library as plain numbers, with no hex cells behind them | Measured for the roof (`hex_roof::RoofFit`, `roof_eval`).  For a wall only as its two ends: `hex_draw::WallSurface` is exact on the hex lattice |
| `scene3d`'s free camera can draw the first-person view | **Assumed.**  It has no fog and no "what the hero holds"; § Move 4 |
| A house's faces can be cut into parts that stand on their own (a door leaf, a roof slope) | **Assumed.**  The game's builders emit one list for a whole house; walls run on past their corners to close them |
| A library beside `tile_world` can hold the cells' face builder without the game's rules | **Assumed.**  The builder asks the rules about stairs, doors and things; § Move 3 says what would have to come with it |

## What exists

### In the libraries the game fetches

| Subject | Library | What it holds |
|---|---|---|
| A square world | `tile_world` | Layered cells, paths, sight, light, a count of changes |
| Hex ground and fields | `hex_grid`, `hex_field`, `hex_ground`, `hex_way`, `hex_edge`, `hex_place`, `hex_form`, `hex_shape` | Coordinates, sets of cells, edges, heights, ground shaped into terraces and cuts, tracks, plans, boxes and walls on the lattice |
| Houses as data | `hex_draw` | A building in 12 orientations (floor, thin walls, openings, a ridge roof); straight walls, rooms and inner walls from cells alone; doors and windows as a kind, a point and a width |
| Roofs as data | `hex_roof` | Cone, ridge, hip, dome and vaults as a height per cell; fitting a roof back from heights |
| Meshes | `mesh3d`, `gridmesh`, `glb` | Generic vertices and shapes; chunks, dirty tracking and render groups; glTF export |
| Drawing on a GPU | `gpu`, `gpu_gl`, `gpu_metal`, `gpu_paint`, `gpu_record` | The neutral layer, two backends, a painter, a recorder for tests |
| A 3D scene | `scene3d`, `raster3d` (the game's own, in `local/`) | Tiles of faces, light, torches, actors, cut-away, overlay; a fixed and a free camera on a GPU, the fixed one on a CPU |
| 2D, sound, input, files | `tiles`, `screen`, `graphics`, `imaging`, `audio`, `input`, `web`, `server` | Tile sheets and surfaces, a small frame on any screen, PNG, clips and a mix, bindings, HTTP |

No library turns a house, a roof or a fence into faces.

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

### Move 1 — houses and fences as faces, in the libraries that describe them (owner: first)

**No new library.**  A first form of this move put the builders in a library of their own
(`build3d`), so that they would need neither a hex grid nor a GPU.  It is removed: the libraries
already hold the descriptions it would have invented a second time.

| What | The description that exists | The faces stage goes to |
|---|---|---|
| A roof | `hex_roof::RoofFit`: a plane, a cone, a dome, or a ridge with two ends (a gable; a hip when the ridge is shorter than the house), and `roof_eval`, its height at any point | `hex_roof`: a `RoofFit` over an outline → faces |
| A wall, a door, a window | `hex_draw`: a house solved into straight walls mitred into each other (`surface_quad`, a wall's two ends), openings as spans along a wall (`cells_openings`) | `hex_draw`: a wall's two ends, its heights and its openings → faces |
| A fence | `hex_draw`'s outlines, which the game's hex scene reads its fences from | `hex_draw`: a line and a height → faces, a post where it ends |

- **What moves:** the hex houses' builder (`house_faces`, `part_faces`) and the hex town's
  fences out of `render3d.loft`; the pitched roof, the block houses and the fence panels out of
  `faces3d.loft`.
- **The faces stage takes plain numbers**, in metres: a wall's two ends, a roof's record.  The
  hex houses get them from `hex_draw` as they do today; a square house writes them down from
  its cells.  Measured by reading the libraries at their `main`: a `RoofFit` is eight numbers
  and `roof_eval` needs no cells; a `WallSurface` is exact on the hex lattice and cannot be
  written from an outline, so the stage takes a wall's ends, not the surface.
- **A house is answered as a model, not as loose faces** (owner: the houses built here become
  dryopea's models, with animations to them).  So the faces stage answers a house in its own
  frame — its origin at its door's foot, metres, no place in the world — as named parts: each
  wall, each door and window leaf, each roof slope, each addition.  A part has its faces and the
  point and axis it turns or slides about (a door's hinge, a shutter's, a hatch's).  This game
  places a house once, parts at rest, and bakes it into its tile; dryopea places many and moves
  the parts.  What that asks of this move:
  - nothing in a part's faces depends on where the house stands or on its neighbours (its light
    is the caller's, per place);
  - a part that can move is closed behind: an open door shows the doorway's sides and the room's
    dark, not the sky;
  - the same house built twice is the same parts in the same order, so an animation made for
    one fits the other.
  **Open:** what a model is to `scene3d` — it draws tiles of faces and actors as cards today,
  and says itself that models are not drawn.  That is dryopea's first ask of the engine, and is
  not this game's to wait for.
- **What a `RoofFit` does not say:** an attic's dormers, a roof garden's low wall, a terrace.
  They are a roof plus something standing on it; the game's `part_faces` has them, and they
  move as additions over the same record.  **Open:** in `hex_roof` too, or `hex_draw`'s.
- **Cards and cards two tiles tall** stay with the cells (Move 3): they are not a house's.
- **First step, the probe (XS):** the village's block house and a walk-in square house each
  written as wall ends and a ridge `RoofFit`, drawn by the hex houses' builder where it stands
  in the game.  Goes red when: either picture differs from today's.  If it does, the three are
  not one family, and this move is cut again before any library changes.
- **Then:** the faces stage in `hex_roof` and `hex_draw`, with the hex houses' pictures as
  its guard; then `faces3d`'s roof, block houses and fence panels call it, and their own code
  goes.
- **Goes red when:** a capture of the demo village, the garden, the night street or Orbury
  differs by a pixel; a face list differs; the CPU's picture of a spot (the Tanmatsu's) no
  longer shows what the GPU's does.
- **`build3d` is gone from the plan when:** no file, test or doc names it; the three roofs and
  the two fences of § In the game are one of each, in `hex_roof` and `hex_draw`.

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

1. Move 1's probe, then Move 1.
2. Move 2, a file at a time, beside it.
3. Move 4 once `scene3d` has fog; Move 3 after Move 1 has shown the table's shape; Move 5 last.

The rules, the story, the talks, the deal, the levels and the editor stay the game.

## Open questions for the owner

1. **Where the additions over a roof go** (dormers, a garden's low wall, a terrace): `hex_roof`
   or `hex_draw`.  (Settled: no library of its own for the faces — § Move 1.)
2. **Metres or cells**: the hex houses are in metres, the square cells in cells.  The proposal
   is metres in the library, the caller scaling.
3. **The other agent**: the game's own agent and the Vulkan port both touch these files; who
   moves what is the owner's to say before Move 1 starts.
