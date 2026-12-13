<!--
Copyright (c) 2026 Jurjen Stellingwerff
SPDX-License-Identifier: LGPL-3.0-or-later
-->

# The libraries, verified on whole houses, and the game moved onto them

The game is there for the engine and the libraries behind it (owner).  This plan lists what the
game holds and what the libraries hold, and moves the game's logic into libraries in three stages
for every piece: the piece in a library, the library verified on whole houses in a review mode of
the game, and only then the game on the library.  A design for the owner to steer; nothing in
§ The house review or § The moves is built, except where a step says so.  What the drawing
libraries offer against what the game uses is kept in [ENGINE_USE.md](ENGINE_USE.md).

Everything here that is not the owner's is **proposed** (◇), for the owner to rule.

## The rule the plan runs by: in a library, verified, then in the game

"This whole sub-project is to validate the libraries and we use the game engine for that to
validate them easily."  "We validate the libraries and use those primitives too in the game, but
only after verification."  (owner, 2026-12-03)

Every piece (a primitive, a routine, a builder) passes three stages, and skips none:

1. **In a library**, with its own tests on the library's testbed: values worked out by hand, on
   the interpreter and the C backend, no game in the loop (§ How a move is locked in, and
   reviewed).
2. **Verified by the owner, on whole houses.**  The house review (§ The house review) draws a
   house with the libraries' code only ("It is fine to use only the library mesh code", owner),
   and the owner walks it.  A house committed in git is a verified house, and a piece is verified
   for what the verified houses ask of it.
3. **In the game.**  The game calls the library and its own copy is deleted in the same step,
   with a guard against its return.  Never before stage 2.

Until stage 3 the game keeps its own code and draws as it does.  What the review finds wrong is
changed in the library, with a test from the house that showed it, never in the game.  The end is
the whole game on the libraries' versions, with what the libraries lack ported to them: "the end
result should be too that the whole game will use the library version and port the missing
architecture towards the libraries" (owner).

A piece that makes no house (Move 2's tile sets and widgets, Move 4's scene) is verified by the
owner's review of its pictures and face lists (§ How a move is locked in, and reviewed), and goes
through the same three stages.

**In the game before this rule.**  The village's block houses are drawn from `hex_edge` and
`hex_roof` (§ The first house).  The game's own builder beside them (`TW_HOUSES=hand`) is gone
since 2026-12-05, on the owner's word that the game use the libraries wherever it can.

## What a library takes and answers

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

## The owner's rulings on the review (2026-12-03)

- **Tested is not correct.**  "This doesn't mean yet that the libraries are correct, just that a
  lot in it is tested."  The hex libraries have many tests; whether the meshes that come out of
  the hex patterns are right has not been judged on whole buildings.
- **Judged by walking.**  "I want to be able to walk through and around the buildings in 3d to
  evaluate if they look right.  And have them sit in different types of hills to evaluate if they
  are correctly fitted to the ground."
- **A mode of its own.**  "It needs a mode outside the current 2 (demo-world, game-world) that can
  render full houses (including NPC's in them and furniture) so we can truly find the sore spots."
- **Houses as operations, in JSON.**  "The houses have to be defined in json so the routines we
  already have are validated correctly.  Those JSON can just describe the operations that result
  in the house not the actual hex values."
- **One house at a time.**  "No I do not want a full world, I want 1 house at the time.  And an
  easy way to switch houses from the command line.  So we build a set of them during our
  development and can change the terrain they sit in on the fly due to small JSON edits."
- **A growing set of approved houses, moving and played in.**  "So this will become a growing set
  of approved houses where we can store the mesh result & hex data beside of.  And we can validate
  both the character and NPC movements through it.  Even the puzzle elements as defined in the
  game can be present to validate interactions."
- **In git is approved.**  "The approval is automatic, I only want houses in git that are approved
  by me.  And when approved the data part beside it is free because that is what is used to create
  the in-engine version of it I tested."
- **Pictures compared once approved.**  "We can compare pictures automatically too.  But only
  after the house is validated by me."  Then a picture is a third check beside the mesh and the
  hex grid.
- **A fix becomes a test.**  "Fixes to the model have to become tests when we find discrepancies
  especially if current tests lock in the wrong measurements."
- **Pointing is already there.**  The game tracks the hero's actions and position, and a keystroke
  marks a spot (F4, `MARK n` in the play log, and `last-mark.txt`).

## Measured, and assumed

| Claim | State |
|---|---|
| The hex houses' face builder needs almost nothing of the game | Measured: `render3d.loft` lines 1459–1810 read the house records (corners, storey, wall thickness) and ask for a picture by a material's name 10 times; nothing else of the game |
| The square cells' face builder is tied to the game | Measured: `faces3d.loft` reaches into `game` 40 times, `rules` 31, the materials 23, the theme 21, `tile_world` about 40 |
| Every block house in the levels has one shape (roof rows, then at most one wall row) | Measured: 141 of 141 columns in `levels/` |
| The hex houses, the walk-in square houses and the village's block houses are one family: wall surfaces and a roof record | **Assumed.**  The three are built from different records today; the review's first houses and § Move 1's step 1e are the probes |
| A roof and a wall can be handed to a library as plain numbers, with no hex cells behind them | Measured, by reading: a roof is `hex_roof::RoofFit`; a wall is a `hex_edge` surface (a normal and an offset) with a material.  `hex_draw::WallSurface` is exact on the hex lattice and is not the form to hand over |
| The hex primitives do what their descriptions say | **Assumed, and not to be assumed** (owner): derived from plans, never used by a game, none locked in.  Each is verified by the review (stage 2) before the game uses it |
| The way from a house's operations to its seated hex cells is a library's | **No.**  Measured, by reading: `hextown`, `hexhouse`, `hexterrain`, `hexwalls`, `hexturn`, `hextemplate`, `hexscene` and `gridroom` are the game's; they call the hex libraries.  § Move 6 |
| Every roof the game draws is one `RoofFit` | **No.**  Measured, by reading: its ordinary hipped roof is not (§ Move 1, the two things missing) |
| `scene3d`'s free camera can draw the first-person view | **Assumed.**  It has no fog and no "what the hero holds"; § Move 4 |
| A library beside `tile_world` can hold the cells' face builder without the game's rules | **Assumed.**  The builder asks the rules about stairs, doors and things; § Move 3 says what would have to come with it |
| `raster3d` draws the same bytes for the same house on every machine | **Assumed.**  Measured only frame against frame on one machine and under qemu-riscv32 (600 frames of a walk against the scene drawn from scratch); § Approved |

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
`hex_shape` and `hex_place` by name; `hex_edge` and `hex_roof` for the village's block houses
(§ The first house).  Not yet: `hex_roof` and `hex_edge` for the hex town (its roofs and walls
are worked out by hand), `hex_body`, `hex_fit`, `hex_recover`.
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
`faces3d`'s for walk-in houses, and the block houses'), a fence in two.

### What the review builds on

| What | Where | What it gives the review |
|---|---|---|
| A house as operations | a place's `intent.houses` (`intent.loft`): `at`, `size`, `z`, `floors`, `basement`, `roof`, `wall`, `door`, `door_at`, `openings`, `wings`, `halls`, `court`, `top`, `turn`, `front`, `holes`, `out`, `dealt` | the JSON the owner asks for exists: Orbury's 21 houses are written this way |
| Its inside as left | `levels/templates/` (56), `deal.loft`, a seed | furniture and what lies about, by routine |
| Its people | a place's `enemies` and `talks`, `levels/people.json` | who stands in it |
| Square to hex | `hextown::port`: the intent's shapes, a house on the cell nearest its middle, turned to the nearest 30°, seated | the routine under review, run from the same JSON; the game's until § Move 6 |
| The ground's shapes | `hex_ground` through `hexterrain.loft`: `terraces`, `hill`, `seat`, `dig`, `cliffs` | the kinds of hill; rules `HG-Terrace`, `HG-Hill`, `HG-Seat`, `HG-Dig`, `HG-Cliff` |
| A hill with twelve houses | `hextown::showcase` | the idea of the review in small: boxes and L's only, no insides, written in code |
| The house's mesh | `hex_edge`'s surfaces and `hex_roof`'s roofs, answered as quads (§ Move 1, 1b and 1c) | what is judged.  The game's own `render3d::house_faces` and `part_faces` are drawn beside it for comparison only |
| Walking in 3D | the first-person view (`render3d.loft`, F1), walking the town's ground | walking through |
| The fixed view | `fixedview.loft` (F5), on `scene3d` (GPU) or `raster3d` (CPU) | the game's own camera, to compare with |
| A free camera | SCENE_CONTRACT.md § The camera: offered by an implementation on a GPU | walking round and over; no use of it in the game yet ◇ to confirm |
| A mark | F4: `MARK n`, the place, the clock, the hero's cell and height; `last-mark.txt` | pointing at a spot |
| A walk played from text | `rules::play` (moves as letters), `TW_MOVES`, `TW_KEYS`; a template's `solution` (24 of the 56), played by `deal.loft` before a deal is kept | movements and puzzle elements played in a house, with no hand at the keys |
| How each person and creature acts | TEMPLATES.md, `rules.loft` | NPC movement to run in a house |
| A picture without a window | `tools/fixedshot.loft`, `TW_FIXEDSHOT`, `TW_SHOT` | a mark drawn again by an agent |
| The meshes as faces | `checks/hexmesh.loft` | measuring without a window |
| The rules | `formal/hex-houses.md`, `formal/rooms-on-ground.md`, `scripts/rule_tags.py` | what a finding is judged against |

**What is missing for it:**

1. **A house is never drawn whole.**  In the fixed view the inside of the house the hero is in is
   set "in place of its roof and walls" (`fixedview.loft`), and every other house is its shell
   only.  The shell comes from the hex cells; the inside is the town's square map set at the
   house's angle.  The two are never seen together, which is where they are most likely to
   disagree.  WORLD.md already names two such places: the hex ground showing as a stone footprint
   round the inside, and a layer indoors 1.5 m high against 2.6 m outside.
2. **Only some ground shapes can be written in JSON.**  Terraces come from a square place's
   layers, a bed and cliffs from its intent.  A round hill is called from code only
   (`showcase`).  A slope that is not a terrace's front, a hollow and a ridge have no operation.
3. **Out of doors, people and things do not stand on the ground's heights yet** (game.loft § A
   town on the new rules: "Not yet on the ground").
4. **No camera goes round a house.**  The first-person view walks; the fixed view looks from the
   south and does not turn.
5. **A mark names the hero's cell.**  Looking from a free camera, the eye and what it looks at are
   not the hero's cell.

## The house review: one house at a time

The instrument of stage 2.  A mode of the game beside its two worlds that shows one whole house
on a piece of ground, with its inside, its people and its furniture, drawn by the libraries'
code, to be walked through and round in 3D until what is wrong with it has been seen, marked,
fixed in the library and turned into tests.

### The mode, picked on the command line

◇ Not a world: no entry in `order.json`, no save, no goal, no other place to walk to.  One house
on one piece of ground, and nothing else in the scene.

```sh
./house.sh                      # lists the houses there are, a line each with its `about`
./house.sh wing_and_attic       # that house, on the ground its file names
./house.sh wing_and_attic hollow    # the same house on another ground, this run only
./house.sh wing_and_attic hollow 2  # and turned two steps of 30°
```

`house.sh` is a line round the game, as `play-log.sh` is: `TW_HOUSE=<name> [TW_GROUND=<name>]
[TW_TURN=<n>] loft --native main.loft`.  With `TW_HOUSE` set the game starts in this mode and in
no world.  In a page: `/house/<name>`.

The rules play in it as everywhere (a door opens, a person talks, a thing is pushed), because a
house that looks right and cannot be walked into is a finding too.

### The definitions: operations, never values

◇ What the review draws is made by library routines from files that hold operations only.

```
levels/houses/<name>.json         one house: its intent entry, its inside, its people, its ground,
                                  its walks
levels/houses/<name>.data/        what the routines made of it, written as the house is built
                                  (§ Approved): results, never read to draw the house
levels/grounds/<name>.json        a kind of ground with a name: a list of ground operations
```

**A house file** is one entry of `intent.houses` at the origin, what goes into it, and the ground
it sits in:

```json
{ "name": "wing_and_attic",
  "about": "two floors, a wing with a terrace on it, an attic with dormers, a cellar",
  "house": { "size": [8, 7], "floors": 2, "basement": true, "roof": "house_slate",
             "wall": "stone_wall", "door": "stone_door", "door_at": 4, "top": "attic",
             "wings": [{ "at": [8, 1], "size": [5, 5], "floors": 1, "top": "terrace" }],
             "halls": [{ "at": [4, 1], "size": [1, 5] }],
             "openings": [{ "at": [0, 3, 0], "side": "W", "edge": "window" }] },
  "inside": { "deal": 7 },
  "people": [{ "kind": "villager", "room": 0 }, { "kind": "villager", "floor": 1 }],
  "turn": 1,
  "ground": [{ "hill": { "at": [-18.0, 0.0], "radius": 40.0, "height": 10.0 } }] }
```

- `inside` is a seed for `deal.loft` (the deal is then under review as well), or the names of
  templates to lay (`"inside": ["way_window_step", "inside_stacked", "cellar_hidden_hatch"]`: the
  game's own puzzle elements, § Moving and playing in it), or `"empty"`.
- `turn` is steps of 30°.
- `ground` is the list of operations, written out, or the name of a file in `levels/grounds/`
  (`"ground": "hillside"`).  Written out is what gets edited while looking; a ground worth keeping
  is given a name and moved to its own file.
- ◇ A house of Orbury is taken by reference, not copied: `"house": { "from": "orbury", "house": 3 }`
  reads that entry of Orbury's intent, so the review judges the house the game has and the two
  cannot drift apart.
- ◇ A village's block house is an operation too: `"block": { "outline": …, "roof_rows": …,
  "wall_row": … }`, the one shape all 141 block-house columns of the levels have, so the houses
  already on the primitives are verified before anything else is.
- The shapes the tests use (a box, two L's, a T, a U: `tests/hexhouses.loft`) are houses here too,
  so what the tests assert is also seen.
- **The set grows with the work.**  A house is added when a library gains something to show (a
  bay, a court, a new roof) or when a finding needs a house of its own to stay watched.

**A ground operation** is a call of a routine that exists:

| Operation | Routine | Rule | As JSON today |
|---|---|---|---|
| `terraces` (levels, as a square place's layers) | `hexterrain::terraces` | HG-Terrace | yes, through a place's `grounds` |
| `hill` | `hexterrain::hill` | HG-Hill | no: new, a thin reader |
| `dig` | `hexterrain::dig` | HG-Dig | yes, the stream's bed |
| `cliffs` | `hexterrain::cliffs` | HG-Cliff | yes, the intent's `cliffs` |
| `seat` | `hexterrain::seat` | HG-Seat | not written: `port` does it for the house |
| `slope` (an even fall, any heading) | none | none | ◇ new routine and rule, in `hex_ground` |

The `hexterrain` routines are the game's until § Move 6; where `hex_ground` already answers the
same, the review calls `hex_ground`.

◇ The named grounds to begin with, each chosen for what it asks of the seat:

| Ground | Asks |
|---|---|
| `flat` | the control: nothing to fit |
| `slope_along`, `slope_across` | a fall along and across the house's long side |
| `slope_diagonal` | a fall 15° off every axis of the grid: no wall lines up with it |
| `hilltop` | the ground falls away on every side |
| `hillside` | `showcase`'s case, with a whole house |
| `hollow` | the ground rises on every side: does it come in over the floor? |
| `ridge` | the footprint wider than the level ground |
| `terrace_edge` | a house half a hillside from a terrace's front |
| `cliff_front` | a wall on a cliff's edge (Orbury's big house) |
| `stream_bank` | a house whose blend meets a dug bed's bank |

**Changed on the fly.**  ◇ While the game runs it reads the house's file (and the ground's, when
named) again a few times a second; when the text has changed, the place and its hex version are
made again and the scene with them.  The camera stays where it was and the hero where it stood (or
at the door, when that spot is now inside a wall), so a hill made 2 m higher is seen rising under
the same view.  A file that does not read keeps the last scene and says why on the status line,
with the line of the file.  A key does the same by hand.

**What keeps the files honest.**  A check (`checks/houses.loft` ◇) refuses a house or ground file
that holds cells: `chunks`, `tiles`, `rows`, heights.  A definition is operations and nothing
else.  What the routines made of it is drawn from memory, so a change to a library shows the next
time the house is started; the data written beside the house (§ Approved) is a record to compare
with and is never the source of what is drawn.

### What the review draws

**A whole house, from the libraries.**  The shell's walls, floors and roofs answered by `hex_edge`
and `hex_roof` (§ Move 1, 1b and 1c), the inside from the square map, together, on one floor
height, with the people and the furniture in it.  This is the one piece of new drawing, and it is
expected to show the first findings by itself.  ◇ The game's own faces for the same house
(`render3d::house_faces`) are a way of looking, never what is judged: where the two differ, the
difference is a finding with a verdict (§ From a finding to a test).

◇ The inside is the game's `faces3d` until § Move 3 puts the square cells in a library.  Until
then it is part of the instrument: judged only where it meets the shell (RG-Opening, the storey's
height), and Move 3 comes forward if the findings are in the inside itself.

**Ways of looking**, each a key:

| Key ◇ | Does |
|---|---|
| walk | the first-person view, through the door and up the stairs |
| round | a free camera: about the house at any height, over it, under its eaves |
| as the game | the fixed view, to see what a player will see of the same thing |
| roof off, a storey at a time | the inside from above |
| backs | every face seen from behind in one loud colour: a hole or a face wound the wrong way shows at once |
| fit | where the ground lies over a floor, or a wall's foot ends above the ground, coloured |
| lines | the hex cells and the square tiles drawn over the house, so a wall can be read against both |
| the game's own | the game's hand-built faces for the house in place of the libraries', to compare |

**Named viewpoints.**  ◇ Each house has the same set, worked out from the house and not placed by
hand: from each quarter outside, at the door, in the middle of each room, at the head of each
stair.  A key steps through them.  After a fix the same spot is one keystroke away.

### Pointing: the mark, carried further

F4 stays the mark.  In the review its line also says ◇: the house, its ground and turn as they
were at that moment (the ground's operations in full when they were written out or edited), the
camera, the eye and the point looked at in metres, and which of the ways of looking are on.

```
clock 41200  MARK 3  house wing_and_attic ground hillside turn 1  round eye (12.40,-3.10,4.20) at (8.00,0.50,2.60)  fit backs
```

`tools/reviewshot.loft MARK-LINE OUT.png` ◇ draws that picture again without a window, as
`tools/fixedshot.loft` does.  So "the third thing" is a picture an agent can make, before a fix
and after it, on the ground as it was edited when the mark was made.

### Moving and playing in it

A house that looks right must also be walked and used right, by the hero and by the people in it.
The house is small enough to check every way through it, which a town is not.

**Walks**, written in the house's file by the names of its parts, never by cells, so they stay
true at every turn and after a correction ◇:

```json
"walks": [
  { "who": "hero", "from": "outside", "to": "room 2 upstairs" },
  { "who": "hero", "from": "room 0", "to": "outside", "by": "back door" },
  { "who": "villager 0", "runs": "its templates", "for": 120000 } ]
```

- The hero's walk is found and played by the routines the game has (the deal's walk from the town
  to a way in is one such); an NPC's is its own templates (TEMPLATES.md) run for that long on the
  clock.
- A walk the owner made by hand can be kept too: the play log already holds every key with its
  time, so `./house.sh <name> keep-walk` ◇ turns the last log into a walk of the file.

**What is measured of a walk**, a sample every step, in metres:

- the body is never inside a wall, of the shell or of the inside, and never passes one;
- its height is the floor's, a stair's, or the ground's where it stands out of doors;
- through a door, the tile inside and the hex before it are the pair the room was placed with,
  both ways (formal/rooms-on-ground.md, RG-Opening), at every turn;
- on the ground, each of the twelve headings is taken as the rules say;
- the picture faces the way the body goes.  (WORLD.md: "in a turned house the hero's picture still
  faces by the house's own ways" — known, and this would show it.)
- an NPC ends each template where the template says, and is never left with no way on.

**Puzzle elements.**  The game's own, as `inside` names them: the 56 templates of
`levels/templates/` (a way in, the inside as left, a cellar, a find, a tunnel's mouth), laid by
`stamp.loft` as the deal lays them.  24 carry their `solution`; the review plays it as the deal
does (`rules::play`, the moves turned as the template lies) and the hero must end where the
template gives: inside, or in the cellar.

What the review adds to the deal's own check is the house round the puzzle:

- the same element in the house at each turn and mirrored, seen in 3D while it is played;
- a thing pushed or pulled across a door, from tiles onto hexes and back
  (`gridroom::push_on_ground`);
- the same on a ground that is not flat: a thing pushed out of a door onto a slope meets
  formal/rolling-and-water.md.  ◇ Likely the richest corner: the deal checks its houses on
  Orbury's terraces only;
- an element against a person or a creature standing in the room (INTERACTIONS.md).

Seen in the window, a walk and a solution are played at the game's pace with a key to step them;
in the measured report they run without one.

### Measured beside it: what needs no eye

The walk finds what looks wrong.  Some things are wrong whatever they look like, and are measured
without a window (`checks/houses.loft` ◇, on `checks/hexmesh.loft`'s faces): every house of the
set, on its own ground and on every named ground, at all twelve turns.  The report is a table, a
row a house on a ground.  One house at a time is for the eye; the report takes the whole set at
once, so a fix made while looking at one house is checked against all of them.

- **The mesh.**  Every edge of a house's shell is shared by two faces; every face is wound the
  same way out; no face has no area; no two faces lie in the same plane over each other.  (BUILD.md
  Phase E already measured that "The faces are not all wound the same way".)
- **The seat** (HG-Seat).  The footprint is at the floor's height, exactly.  No ground stands above
  the floor within the outer walls.  Every wall's foot is at or below the lowest ground along it.
  Beyond the blend's width the ground is as it was.  The most that was cut and the most that was
  filled, in metres.
- **The door.**  The step from the hex before the door to the floor behind it.  ◇ A bound for the
  owner to set; on a slope this is the number most likely to be wrong.
- **Shell and inside.**  Every tile of the inside lies within the shell's inner faces.  Each door
  and window of the inside lies in an opening of the shell, and how far off, in metres.  A storey
  indoors is as high as a storey outside.
- **Who and what is in it.**  Each person and thing stands on a floor, inside the walls, clear of
  them.
- **Its walks and its puzzle elements** (§ Moving and playing in it): each walk arrives, each
  solution ends where its template gives.

A number here is judged against a rule in `formal/`.  Where there is no rule to judge it against,
that is the finding: a rule is missing, and the owner rules it.

### Approved: a house in git, with its data beside it

**There is no approving step.**  A house in git is an approved house: it is committed on the
owner's order, when he has walked it and found it right, and never otherwise.  Nothing is marked,
no command is run, no state is kept beside git's own.  "The approvals will be visible in git
because I will order the commits and changes to the libs and game will show up as git diffs on
older houses when they are verified" (owner).  So `git log -- levels/houses` is the history of
what was approved and when, and a commit there says in its first line which house on which ground.
An approved house is also what verifies the library pieces it is drawn with (§ The rule the plan
runs by, stage 2).

**The data is free.**  Each time the game builds a house from its file (at start, and again after
an edit) it writes beside it what it built, the very data the scene on the screen is made from:

```
levels/houses/wing_and_attic.json
levels/houses/wing_and_attic.data/
  hex.json     the hex data: the cells, the heights, the house as the view reads it
  faces        the mesh, every face (as `checks/hexmesh.loft dump` writes them)
  walks        each walk's way, a line a step, and where each solution ended
  front.png    the fixed view, from the door's side
  back.png     the fixed view, the house turned half round
  inside.png   the fixed view, the roof off over the door's storey
```

**Few pictures, compared once approved.**  "I do not want too many pictures, one or two from the
outside and perhaps one from inside" (owner): at most three a house, so the house can be
recognised in git without starting it.  "We can compare pictures automatically too.  But only
after the house is validated by me" (owner): once the house is committed its pictures are checked
beside the hex data and the faces.  ◇ So the three are drawn on the CPU (`raster3d`, the fixed
camera, as the Tanmatsu sees the house), which is the one renderer that can give the same bytes
on every machine; a GPU's picture (Metal, OpenGL) is for the eye, and is never compared, since
two GPUs do not draw the same bytes (`tools/fixedshot.loft` counts by how much one differs from
the CPU's).  That `raster3d` gives the same bytes everywhere is still to be measured (§ Measured,
and assumed): the same house by the interpreter and by `--native`, and on a second machine,
before the first house is committed.  A house's file may name fewer pictures
(`"pictures": ["front"]`).

So what is committed with the house is exactly the in-engine version the owner looked at, with no
step between seeing and storing in which it could differ.  A ground or a turn given on the command
line for one run writes nothing: the data is that of the file as it stands.  ◇ A house worth
keeping on a second ground is a second file (`wing_and_attic_hollow.json`, its `house` taken
`from` the first), so one file is one approved thing.

**Git says where a house stands**, and `./house.sh` lists it so:

| In git | Means |
|---|---|
| not there (untracked) | in work: being built, or not yet walked |
| committed, the data unchanged | approved |
| committed, the data changed | a library or the game now makes it otherwise: `git diff` is what moved, for the owner to look at |

- **A record, not a source.**  The house is always drawn from its operations.
- **Verifying writes; git shows.**  `checks/houses.loft` builds every committed house again and
  writes its data where it lies, as starting the house does.  A change to a library or to the game
  that reaches an older house is then a `git diff` on that house's data, and nothing else is: no
  report to read beside it.  What the difference says is not read (owner: "a diff is a diff so I
  have to verify the changes and approve them later again"): it says which houses to start and
  look at again, which is quick with one house drawn at a time.  The check fails while any
  committed house differs, so a change cannot pass unseen.
- **A difference is committed on the owner's order, like a house** ◇.  An agent that fixes a
  library runs the check, leaves the differences in the working tree, and says in its fix which
  houses moved and for which finding; it does not commit them on its own.  The owner looks at
  those houses and orders the commit, or orders the fix undone.  This is what keeps a wrong
  measurement from being stored a second time.
- **Later, if it is needed: a text of the data to diff.**  Owner: "we can create a text output
  from the binaries later to create a diff against (so we can do minimal change detection on it)
  but that is only needed after we have a big set of houses already."  Not built now.  With a big
  set, a broad change reopens many houses; a text of each house's data would then tell the houses
  a change barely touched from those it reshaped, and say which to look at first.
- **Approved houses are the stable base.**  An approved house is one whose mesh, fit, walks and
  puzzle elements have all been looked at.  A new library routine is shown on a new house, and the
  old ones say whether it disturbed anything.
- ◇ **The library's own check, later.**  Once § Move 6 has put the way from operations to cells in
  the libraries, the approved houses' hex data and faces need no game to be made again, and can
  run on the library's own testbed too, so a library change sees the houses before it is
  released, not after.

### From a finding to a test

A mark or a row of the report becomes a finding, and each finding gets one verdict ◇:

| Verdict | What follows |
|---|---|
| a library routine is wrong | fixed in its library (mostly `loft-libs-world`), with a test from the house that showed it |
| a game routine on the house's way is wrong | moved into its library (§ Move 6) and fixed there, with the test; never patched in the game |
| a test holds the wrong measurement | the test rewritten, saying so, with the fix |
| the rule is wrong, or missing | the owner rules; `formal/` changes first, then the code (formal/README.md: the code changes to match the rules) |
| only the review's drawing is wrong | fixed in the review's viewer; the routines stand |
| the game's own faces differ and the library's are right | noted with the mark; the game is mended by moving onto the library (stage 3), not by hand |
| it is as meant | written down with the mark, so it is not found again |

The rules of the work:

1. **An expected value comes with how it was worked out**, from the geometry, beside it in the
   test.  Never copied from what the code prints.
2. **The new test is seen to fail first**, on the code as it was (this repository's habit:
   "Each was seen to fail").
3. **Every test the fix turns red gets a verdict, written in the commit**: it held the wrong
   measurement, or the fix broke something.  None is changed to pass without one.
4. **The test says what was seen, in the world's terms**: "no ground stands above the floor inside
   the walls", not a count of faces.
5. **One wrong figure is looked for everywhere.**  A corner's height or an offset misread once is
   probably in the worked values of other tests, in other `hex_*` packages.  Each finding ends
   with that search and what it found.
6. **The house and ground that showed it stay**, once right: the owner commits the house on that
   ground with its data (§ Approved), so the check keeps watching it.

**Two standing rules this meets.**  HEX_LIBRARIES.md § What must hold throughout says every
library change is an addition and no routine changes what it answers, and that the game's output
(`levels/orbury.hex.json`) does not change unless a phase says so and shows the difference.  A
routine found wrong must change what it answers, and Orbury's hex version with it.  ◇ Proposed: a
correction from a review finding is the stated exception to the first, and for the second the fix
shows the difference in Orbury as that rule already asks.

## The moves

Each is one step that can go red on its own, and goes through the three stages of § The rule the
plan runs by: the library step with its tests, verified on the review's houses (or, for a move
that makes no house, by the owner's review of its pictures and face lists), and only then the
game's step, which deletes the game's copy.  A game step is checked by pictures that must not
change: a capture from fixed spots before and after (`TW_FIRSTSHOT`, `TW_FIXEDSHOT`), on Metal and
on OpenGL for the eye and on the CPU compared, and the face lists `tools/scene3d.loft` writes,
compared whole.

### Move 1 — houses and fences from the primitives that exist (owner: first)

**No new library, and almost no new routine.**  A house is geometry derived from a hex grid
(owner).  The game works that geometry out by hand in `render3d.loft` (the hex town) and again
in `faces3d.loft` (the square places); the libraries already hold each piece of it.  This move
replaces the handwork with the primitives, and adds to the libraries only the two things the
reading found missing.

**The primitives are there, and not yet proven** (owner).  They were derived from plans and
have their own tests, but no game has stood on them, and the owner has locked none of them in:
"there" in the table below means written, not trusted.  So each primitive is a claim until the
review's houses verify it:

- where a primitive does not say what a house needs, or says it wrongly, the primitive is what
  changes — in its library, with a test from the house's case — never a way round it in the game;
- a primitive is locked in only by the owner, after the review draws houses with it and he has
  committed them (§ How a move is locked in, and reviewed); until then the game's own geometry
  stays, and the review shows the two side by side;
- what is found goes on the list in § What the primitives needed, so the work a primitive
  still needs is seen, not discovered again.

**What the game builds by hand, and the primitive that is it:**

| The game, by hand | The primitive | State |
|---|---|---|
| A house's outline and its straight walls (`hexscene`'s corners) | `hex_draw`: walls from the cells, mitred (`cells_outlines`, `surface_meet`) | Used today, not locked in |
| A wall: from a corner to the next, run on past each by half its thickness so the corners close | `hex_edge::Surfaces`: a straight surface, a point any way along it (`surf_point`); `Junctions`: whether two surfaces close a corner | Used by the block houses, not verified |
| A wall's height (its part's eaves, the low wall carried past them) | `hex_edge::Materials`: a material's height | Used by the block houses, not verified |
| A door, a window (`hexscene::Gap`: a stretch of a wall left open) | `hex_edge::Features`: a stretch of a surface (from, to) with its own material; `hex_draw::cells_openings`: a kind, a centre, a width | Openings used; features used by the block houses, not verified |
| A fence, a low wall, a hedge along a yard: from a to b, a height, a thickness, in pieces that follow the ground | The same: a surface, a material with a height; the ground under it from `hex_ground` | There, unproven |
| A fence's posts and rails | Stretches of that surface, each between two heights | The same primitive |
| A flat roof, a roof garden's grass, a terrace's paving | `hex_roof::RoofFit`, a plane | There, unproven |
| An attic's roof: a ridge the whole length, a gable at each end | `RoofFit`, a ridge whose ends reach past the walls: inside the house the distance is to the line | Used by the block houses, not verified |
| A dormer | A small ridge roof and three stretches of wall, on the slope | A composition; no primitive of its own |
| A gazebo's roof on pillars | `hex_roof`: a pyramid | There, unproven |
| The village's block house, a walk-in square house's pitched roof (`faces3d`) | The same wall surfaces and roof record, written down from the house's cells | Block houses on it (§ The first house), not verified |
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
with parts that move (later, and not waited for); the ground itself (Move 6).

**Steps:**

- **1a — the review draws the hex houses with the primitives (S, stage 2's first use).**  In
  place of the earlier probe in the game: the review's R0 builds a house's walls through
  `hex_edge`'s surfaces, materials and features and its gabled and flat roofs through `RoofFit`
  and `roof_eval`, with the game's own faces for the same house beside them.  The game is not
  touched.  Goes red when: a house's library faces differ from the game's (`checks/hexmesh.loft`);
  each difference is a finding with a verdict.  The hipped roof is expected to be the one that
  cannot be said yet; anything else that cannot is a finding that cuts this move again before a
  library changes.
- **1b — `hex_roof`: the hip, and a roof as quads (S, stage 1).**  Its tests, by hand: a hip's
  four pieces on a rectangle, a gable's two and its end walls' tops, a pyramid's four, a plane's
  one; on an L.  Goes red when: a corner is not where it was worked out to be; the eaves are not
  level.
- **1c — `hex_edge`: a surface stretch as quads (S, stage 1).**  By hand: a wall with a door
  (three stretches, the lintel over the door), a corner of two walls closed with no gap and no
  overlap, a fence's post and two rails.  Goes red when: a quad is missing, doubled or open at
  a corner.
- **1d — the hex town calls them (S, stage 3).**  Only once the owner has committed review houses
  with every kind of roof and wall the town has (Orbury's houses by reference, § The definitions):
  `house_faces`, `part_faces`, `fence_faces` and `canopy_faces` in `render3d.loft` become
  descriptions handed to 1b and 1c; their geometry goes.  Done of it: the hipped roofs, a part's
  roofs and the canopies are `hex_roof::roof_hip_faces` (`hip_patches`); a house's outer walls are
  `hex_draw`'s shell on its outline, which Orbury draws down the walls' middle (`shell_of_middle`),
  its doors and windows `hex_edge` features cut from them (`quads_patches` lays the pictures).
  The inner walls (a doorway a door feature), the walls over a lower wing, the roof garden's and
  the court's low walls and the bay windows' boxes are `hex_edge::wall_quads` too, on the line
  each runs along (`line_wall`), and so are the fences' pieces and the canopies' beams: the game's
  own wall box (`wall_piece`) is gone.  The floors, a roof garden's lawn and a flat roof are
  `hex_roof::roof_plane_faces` at their height (`plane_patches`), a court a hole in its floors.
  A part's floors and flat tops are planes too, an attic's roof `hex_roof::roof_ridge_faces` on its
  ridge, its gables the end walls carried up (`wall_quads`' tops).  Left: the court's ring roof, the
  attics' dormers (flat-lidded; the libraries' gable detail is another dormer).  The hex ground's
  cells stand on `hex_ground::ground_cell_corner`; their cuts along roads and cliffs, pictures and
  light stay the game's.  Goes red when: a capture of Orbury, or a
  house's face list, differs.
- **1e — the square places call them (S, stage 3).**  Only once the owner has committed the block
  houses and a walk-in house in the review: `faces3d.loft`'s pitched roof, the village's block
  houses and the fence panels write the same descriptions from their cells; their geometry goes.
  Done of it: `TW_HOUSES=hand` is gone, and the walk-in roof and the block houses' roof are one
  routine over a `hex_roof` ridge (`ridge_fit`, `ridge_cell`); a block house's chimney is
  `hex_edge::prism_add`'s prism on that roof (the faces, round every house of the demo, the garden
  and the night street, byte for byte).  Left, and the owner's to call: the thin walls, the fence
  panels and the door's gable are the tile set's pictures on flat faces — the window and the door
  painted in, the gable over a roof drawn cell by cell — where the libraries' walls are thick with
  their openings cut and their gable cuts its gap in a `hex_roof` roof; moving them changes the
  village's look and what the Tanmatsu's view draws.  Goes red when: a capture of the demo village, the garden or the
  night street differs; the CPU's picture of a spot (the Tanmatsu's) no longer shows what the
  GPU's does.
- **Done when:** the three roofs and the two fences of § In the game are one of each, in
  `hex_roof` and `hex_edge`, verified on committed houses; a check in the game fails when wall or
  roof geometry is worked out in it again.

#### A building read from its hex data (owner, 2026-12-03)

"Figure out how we can make this part of the hex libraries itself so they draw the correct meshes
via their inspections of the hexes" (owner).  The review's first house drew its walls through
`hex_edge` but laid out its roof, its gable over the door, the gap in the eaves and the chimney in
its own code: it judged the review, not the libraries.  This takes that code into them.

**The invariant.**  A building's every face is a function of its hex data: the libraries read the
building from its cells, its marked edges and its labels and answer the faces; the review and the
game lay pictures on them and walk among them, and draw no geometry of their own.

**What the hex data stores, and what reads it back:**

| Part | Stored | Read back by | State |
|---|---|---|---|
| Footprint, walls | cells; edges marked with a wall's material | `hex_draw::cells_outlines`: straight walls, mitred | There |
| Doors, windows | an edge's material | `hex_draw::cells_openings`, as `hex_edge` features | There |
| Rooms, inner walls | room labels; marked inner edges | `hex_draw::cells_inner_walls` | There |
| A roof | heights per cell, a label per roof part | `hex_roof::roof_match` on each part's cells: one exact surface | There, once parts are labelled |
| A gable over a door, a chimney | **a roof feature**: on the door's outline edges, or on a roof cell, as a door is a feature on wall edges | read as features | **To add** |

Measured, by a probe on the libraries' `main` (10 x 7 cells): a gable roof drawn into the cells'
heights (`roof_ridge`) comes back from `roof_match` as a ridge, exactly (residual 0, the height and
slope it was drawn with); with a cross gable a cell wide over its front the cells read as no one
surface (`ROOF_UNKNOWN`, residual 0.83); and the cross gable's own cells, fitted alone, are two —
which "fit" a cone exactly, as two points fit anything.  A feature a cell wide is below what a
height field on a 1.5 m step holds: it is stored as a feature, not as heights.

**Two rules make every face:**

1. **A wall rises to the roof over it.**  Its top follows the roof at its outer face: along the
   eaves that is the eaves' height; at the ends it is the roof's line — the gable ends; over a door
   with a gable it is the gable's roof — one smooth wall from the door to the peak (owner).  One
   rule, no case of its own.
2. **A roof is the highest of its parts, but where a feature owns its footprint.**  Behind the walls
   the higher of the main roof and a gable's gives the valleys exactly.  In front of the wall a
   gable's footprint is its own: the gap in the main roof's eaves, as wide as the gable's roof
   (owner).  The exception is measured, not assumed: by the highest alone, 0.1 m in front of the
   wall and 1.0 m beside the door's middle, the main roof stands 0.2 m over the gable's overhang —
   the piece of roof the owner saw sticking out.

**Walls follow the outside of the hexes** (owner, 2026-12-03).  A building's outline — the
boundary of its cells — is its outer walls' outer face; a wall's thickness lies inside it.  Outer
walls about a third of the town's 0.75 m: **0.25 m**; inner walls half that: **0.125 m**.  The
review takes these now; the game's `hexsizes.json` takes them when the game moves onto the
libraries (stage 3).

**Steps:**

- **1f — `hex_roof`: a building's roof as faces (M, stage 1).**  A gable roof (a ridge running
  past both ends) as faces, beside the hip; roof features — a gable on an outline's edge span, a
  box (a chimney) on a cell; one call answering a building's roof faces from its parts and
  features: the slopes, the gable ends' lines, a gable's roof and its valleys, the gap, a
  chimney.  By hand: a box house's two slopes and their eaves; a cross gable's ridge, its two
  valleys meeting the main roof at its back point and the wall's top at its sides; the gap's
  width; a chimney's foot on the slope.  Goes red when: a face's corner is not on its surface; the
  gap is wider or narrower than the gable's roof; a valley's ends are not where worked out.
- **1g — `hex_edge`: a wall under a roof (S, stage 1).**  `wall_quads` takes a top that follows a
  profile along the surface instead of one height; the profile is the caller's (the roof's), so
  `hex_edge` stays free of `hex_roof`.  By hand: a gable end's top through the ridge; a front wall
  rising over a door to a gable's peak.
- **1h — `hex_draw`: a building's faces from its hex data (M, stage 1).**  One call reads the cells,
  edges, labels and roof features and answers every face through 1f and 1g, walls on the outside
  of the hexes.  `hex_draw` depends on `hex_roof` already; `hex_edge` adds no cycle.  By hand: a box
  house round trip — drawn into the field, read back, its faces: the corners closed, the door's
  opening, the gable ends at the ridge, the gap in the eaves.
- **1i — the review on 1h (stage 2).**  The review builds its house as hex data — the cells inside
  its outline, its wall and door edges, its room labels, a gable feature over each door — and draws
  what 1h answers; its own roof, gable, gap and chimney code goes.  Assumed, and 1i's first check:
  the review can make a house's cells and edges from its outline in `levels/<place>.hex.json` (the
  port has the cells, and does not write them).
- **1j — the game on 1h (stage 3)**, once the owner has committed the review's houses.

#### A building read from its hex data, on the routines the libraries have (owner, 2026-12-03)

"Figure out how we can make this part of the hex libraries itself so they draw the correct meshes
via their inspections of the hexes … but stick to the routines that are already inside the
libraries as close as possible" (owner).  The review's first house drew its walls through
`hex_edge` but laid out its roof, its gable over the door, the gap in the eaves and the chimney in
its own code: it judged the review, not the libraries.

**The invariant.**  A building's every face is a function of its hex data, read by the routines the
libraries already have; the review and the game lay pictures on the faces and walk among them, and
draw no geometry of their own.

**What already reads it** (measured on the libraries' `main`):

| Part | Read by (there) |
|---|---|
| Walls: straight, mitred, along the boundary of the cells — the outside of the hexes | `hex_draw::cells_outlines` |
| Doors, windows: an edge's material | `hex_draw::cells_openings`, as `hex_edge` features |
| Rooms, inner walls | `hex_draw::cells_inner_walls` |
| A wall and its openings as faces | `hex_edge::wall_quads`, `feature_quads` (1c) |
| A roof: `peak - slope x` the distance to a track of ridges | `hex_roof::roof_ridge`, as `hex_draw::draw_roof` uses it: a ridge running past both ends is a gable |
| **A gable over a door**: one more segment of that track, from the main ridge out past the door's wall | `hex_roof::roof_ridge`: `track_distance` is the nearest of a track's segments, so the two ridges meet in valleys and in front of the wall the gable's roof is the roof — the gap in the eaves, with nothing cut |

The gable over a door is the probe's finding: with a main ridge and a branch over the door in one
track, `peak - slope x track_distance` read at five points answers the values worked out by hand
(3.0, 5.0, 4.5, the valley's 3.5, and 5.0 in front of the wall), and the cells `roof_ridge` writes
are that surface exactly.  Its consequence: one track has one peak, so the gable's ridge is as high
as the main ridge — a cross gable as wide as the house is deep, not the demo's small one.  A small
gable needs a segment with a peak of its own: an extension of `roof_ridge`, the owner's call, not
taken here.  (The review's own small gable, its gap cut by hand, goes with 1i.)

**A roof's architectural details** (owner, 2026-12-03: "create a specific type of roof that results in a
gable the size of that tile.  We will in time create a set of custom architectural details and this is
the first one.  More or less how the doors and windows are already deducted from the surrounding
structures, this should do the same thing in a roof"; "the chimney is a similar structure that is an
item on the roof tile that adheres to the roof shape under it").  `hex_roof::RoofDetails`, as
`hex_edge::Features` are a wall's: a detail is placed, and its shape follows from the roof and the wall
round it.  Any number, anywhere on the roof:

- `DETAIL_GABLE` — the gable over a door at the tile's size (a tile wide, half a tile high), its own
  peak: its front in the wall's plane, its ridge back to where the main roof stands as high, its
  valleys on the main roof, and the gap in the main roof's eaves as wide as its roof.  This answers the
  open question below of a segment with a peak of its own: the full-height cross gable stays what one
  track draws, the small one is a detail.
- `DETAIL_CHIMNEY` — an item on the roof, its sides down to the roof under each corner, its top a
  height over the highest roof under it.

`roof_ridge_faces` takes the details with the roof; `roof_ridge_profile` gives a wall's top under the
roof, details included.  Worked by hand in `hex_roof/tests/05-details.loft`; the review draws house 8's
whole roof from them.

**What is new — only what the libraries do not have:**

- **1f — `hex_roof`: `roof_ridge`'s surface as faces (S, stage 1).**  The faces of
  `peak - slope x track_distance` over an outline (grown by the overhang): for straight segments the
  surface is the highest of each segment's two side planes, so its faces are those planes clipped to
  the outline and to each other — exact, as `roof_hip_faces` is for the hip.  By hand: a gable's two
  slopes and their eaves; a T-shaped track's valleys meeting at the main ridge; the gap's edges in
  front of the branch's wall.  Goes red when: a corner is not on the surface; a valley is not where
  the two distances are equal.
- **1g — `hex_edge`: a wall under a roof (S, stage 1).**  `wall_quads` takes a top that follows a
  profile along its surface instead of one height; the caller gives the roof's heights, so
  `hex_edge` stays free of `hex_roof`.  A wall rises to the roof over it: along the eaves that is the
  eaves; at the ends the roof's line (the gable ends); over a door with a gable, the gable's roof —
  one smooth wall from the door to the peak (owner).  By hand: a gable end's top through the ridge.
- **1h — `hex_draw`: a building's faces (S, stage 1) — built as routines (loft-libs-world#71, `hex_draw/src/shell.loft`).**
  `shell_of_cells` stands the outer walls on the cells' outline, `shell_wall_quads` / `shell_roof_tops`
  draw them up to the roof with the details' openings, `slab_quads` lays the floors less their holes;
  the rooms stay the caller's lines (the review keeps its 2.0 m hall, which hex edges would not give).
  As planned: one call composing what is there:
  `cells_outlines`, `cells_openings` and `cells_inner_walls` read the building; `wall_quads` (with
  1g) and 1f answer its faces; the walls' outer faces on the outline, their thickness inside it.
  `hex_draw` depends on `hex_roof` already; `hex_edge` adds no cycle.  By hand: a box house drawn
  into the field (`draw_walls`, `place_opening`, `draw_roof`), read back, its faces: the corners
  closed, the door's opening, the gable ends at the ridge.
- **1i — the review on 1h (stage 2) — built (house-review 8301a5f).**  Its first check held: for
  Orbury's houses 0–8 the outline of the cells whose middles lie inside the port's outline is that
  outline, corner for corner; the review builds its house from those cells and draws the same views
  byte for byte.  Its doors, windows and rooms still come from the port's gaps and its own plan.
  As planned: the review builds its house as hex data — the cells inside its
  outline, wall and door edges, room labels, a track with a branch over each door — and draws what 1h
  answers; its own roof, gable, gap and chimney code goes.  Assumed, and 1i's first check: a house's
  cells and edges can be made from its outline in `levels/<place>.hex.json` (the port has the cells,
  and does not write them).  The chimney waits: no library routine places a thing on a roof.
- **1j — the game on 1h (stage 3)**, once the owner has committed the review's houses.

**Walls follow the outside of the hexes** (owner, 2026-12-03): a building's outline is its outer
walls' outer face, their thickness inside it — outer walls about a third of the town's 0.75 m,
**0.25 m**, inner walls half that, **0.125 m**.  The review takes them now; the game's
`hexsizes.json` takes them at 1j.

#### Architectural details: routines a game writes, fitted by what is round them (owner, 2026-12-04)

"Allow individual games to create custom scripts (possibly with library defined functions in them)
that handle the exact needed geometry.  So we can create doors with arches above them, pillars that
link to beams above them, stairs with guard rails beside them" (owner).  "The chimney is an item that
adheres to the roof under it.  And a tree is an item that adheres to the hill under it."  "This should
work both as interpret code but it will eventually become part of the compiled game that should be
able to render huge worlds efficiently with many of these details."

**The invariant.**  A detail is a routine that reads what is round it through the library and answers
what it cuts from the meshes there and what it adds; the composition applies every detail's cuts to
the meshes they host on, then adds every detail's faces.  No detail edits another's mesh: the rule
that keeps this exact geometry, not a general mesh-cutting engine.

| Placed on | Cuts / adheres to | Examples |
|---|---|---|
| A wall tile (an edge of the outline) | a region of the wall's plane; adds in the opening | a door, a window, an arch over a door |
| A roof (a wall's line under it) | a region of the roof; adds its faces | a gable over a door |
| A ground tile (a cell) | a region of the ground; adds its faces | stairs down, a cellar's hatch, stairs with rails |
| An item (a point) | adheres to the surface under it — the roof, the ground, a floor — its foot fitted at each point of its footprint; cuts nothing as a rule | a chimney, a tree, a well, a pillar under a beam |

**What a detail is given and answers.**  Given: its placement (where, which way, its sizes); the wall
it stands on (its line, outward side, thickness, foot and top along it); the surface under any point
(height, normal, which host) — one call for every item, so a chimney's routine and a tree's do not
ask what they stand on; the details placed near it and the anchors they offer (a pillar finds the
beam over it, a rail the stair beside it).  Answers: the faces it adds (each a material and a part,
never a picture), the regions it cuts from each host, the anchors it offers, what stops a body.
**Order:** every detail's cuts and anchors first (from its placement and the hosts' shapes); then the
hosts drawn with their cuts; then every detail's faces, its neighbours' anchors known; ties by
placement order, so the answer is the same every time.

**Measured** (a library composing a game's routine from a table, `fn(const Ctx, const At) -> Mesh`):
the game's arch over a door answered as worked out by hand on the interpreter and `--native`; a
million details through the table, each building a result with a list of its own, take **48 ms
compiled (48 ns a detail) and 416 ms interpreted**, the same 4,000,000 faces each way.  The call is
not what limits a world; what a detail allocates, its geometry and how often it is built again are.
So, from the start:

1. **A detail writes into the composition's buffers, it does not return values**: no allocation a
   detail; a chunk's mesh grows in one place.
2. **Built once a chunk, at its load, never a frame.**  Details are part of a chunk's still mesh
   (`gridmesh`'s chunks and what changed); each kind says how far its inspection reads, so a change
   builds again only the chunks within that reach.
3. **What a detail reads is local and cheap**: the ground by its cell, a roof by its building's ridges,
   a wall by its edge — never a scan of the world.
4. **A shape shared, placed many times**: what fits the spot (a foot to the surface) apart from what
   does not (a tree's crown, a chimney's top), the latter built once a kind and size and drawn many
   times (`gpu` draws copies).  Allowed for from the first version; the first version builds each.

Interpreted and compiled answer the same faces, and in singles for the Tanmatsu (`width32`).

**Where.**  The composition in `hex_draw`, beside 1h.  `hex_ground` uses `hex_draw` and `hex_place`, so
the composition cannot call it: the surface under a point is given to the composition as a routine,
like the details — the caller's ground, roofs and floors behind it.  The cuts in the libraries that
own the hosts: `hex_edge` (a wall's), `hex_roof` (a roof's), `hex_ground` (the ground's).

**Steps:**

- **1k — `hex_draw`: the details' interface (M, stage 1) — built (loft-libs-world#70, hex_draw 0.1.12).**  The placements, the context, the output
  buffers, a kind (its name, its reach, its routine), the composition in its order.  The library's own
  kinds in it: a door and a window (cutting the wall, adding their frame and leaf or glass), a gable
  over a door (cutting the roof's eaves, adding its slopes and valleys), a chimney (an item on the
  surface under it).  By hand: each kind's faces and cuts as 1c, 1f and the roof's details have them;
  a game's routine composed beside them.
- **1l — the review on 1k (stage 2) — built (game branch `house-review`, unpushed).**  Its doors, windows, gable and chimney placed as details; and
  two of its own, as a game writes them: a tree, an item on the hill, its foot fitted to the slope;
  an arch over a window.  The review's own placing code goes.
- The game's own details (stairs with rails, a pillar under a beam, a well) follow on the interface,
  each with its test, as the game needs them.

**What building 1k and 1l found in loft** (each with its matrix in the session's probes):

- loft#2749 — a capturing closure written into a struct declared in another file loses its
  captures (native `null`, interpreter panic).  So the surface routine is an argument of the
  composition, not a field of `DetailCtx`.
- A closure's drop releases every reference it captured, a captured VIEW included: the review's
  routine capturing `roof!.xs` freed the roof's store a second time at the end of `build`
  (native; seen in the emitted C, `t_17__closure_build_0_OpDropAll`).  Small programs show the
  same drop code but do not fault; not filed until one does.  The review gives the routine
  values only it holds.
- Open, not diagnosed: the review on `--interpret` panics in `OpStaticCall` at its call of
  `hex_roof::roof_ridge_profile`; a false `view-copied` advice on `details_cut` (it says a
  `const` vector is modified); `_ = c` refused as `copy-of-droppable` when `c`'s struct holds a
  closure capturing a vector.

**Where it leads (owner, 2026-12-04):** "a full engine with neat interactions, like ladders added to
walls, cute sloped chimneys and even possibly deformations to create believable ruined versions of
houses and castles."  Each fits the one rule as a new ANSWER a kind gives, not a new mechanism: a
ladder answers what a body may climb (beside what stops it); a sloped chimney is an item whose sides
follow the surface under it as its foot already does; a ruin is a deform answer — a detail that cuts
from its hosts (a wall's broken top through `wall_quads`'s `tops`, a roof's gap through `hex_roof`'s
details) and adds the rubble — so a ruined house is the same house with ruin details placed on it.
Built when the game asks for one, each with its test.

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
| `hex_roof::roof_ridge` | Its surface (a track of ridges) is the roof, a cross gable included, but nothing answers it as faces | Added (1f): `roof_ridge_faces` |
| `hex_roof::roof_ridge_faces`, `hex_way::track_distance` | Take their track as a plain parameter, so a routine holding a roof read-only cannot pass it | To change: `const` |
| `hex_roof::roof_ridge` | One peak for a whole track: a gable over a door is as high as the main ridge | The demo's small gable is a roof detail (`DETAIL_GABLE`, owner) |
| `hex_edge::wall_quads` | A wall's top is one height; a gable end and a wall rising over a door to a gable follow the roof | Added (1g): `tops` |
| `hex_roof::roof_match` | A feature a cell wide (a gable over a door) is two cells of heights, which fit anything: it cannot be recovered from a height field on a 1.5 m step | To add (1f): roof features, stored as features |
| `hex_edge::wall_quads` | A wall's top is one height; a gable end and a wall rising over a door to a gable follow the roof | Added (1g): `tops` |

#### The first house (2026-11-17)

Built before the rule of three stages, and kept: it is the first use of the primitives, and the
review verifies it before the game's own builder goes (§ The rule the plan runs by).

The demo village's first house — the one its first door is in — is built from the primitives
(`faces3d.loft`, `lib_house`): four `hex_edge` surfaces, a wall material whose height is the
walls', the door a feature on the south surface, and one `hex_roof::RoofFit`, a ridge that runs
on past both ends, every height `roof_eval`'s.  Every block house is built so.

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
  picture): all of them are built from the primitives, and each has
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
three, a small one for motion), unchanged, the game importing it once the owner has seen its
pictures.  Goes red when: a 2D picture (`TW_SHOT`) differs.

And a routine of the game's that a library already has goes the same way, its callers kept: a
heading's direction (`gridroom::way`) is `hex_shape`'s exact table (`box_cos`, `box_sin`); a quoted
JSON string (`levels::quoted`, `talk`'s) is the standard library's `json_string`; the hex town's
point in an outline, its paving and the hill a house faces are `hex_ground`'s `sides_inside`,
`ground_lay` and `ground_height_at`; the house review's is `sides_inside` too; a level's box of
cells (`camera::bounds`) is `tile_world::stamp_box`; a hex template's middle cell is
`hex_place::cells_middle`'s; a template's cells are laid by `tile_world::lay_cell` and
`lay_stack` (new), the shape the deal lists and stretches staying the game's; a fence on the field
and on the marble hill is a surface on the edge layer (`hex_edge::edges_surface`), where a fence
whose line runs through hex centres now stands on the same side of them every time (13 of the
field's 343 edges moved over a cell; the count of each fence and the hill's 91 edges are as
they were).  Goes red when: `tools/hextown.loft level` no longer writes
`levels/orbury.hex.json` byte for byte, the town's face list differs, or Orbury dealt by a seed
is another place.

### Move 3 — the square world as faces, beside `tile_world` (M)

`faces3d.loft`'s cells: floors, walls, slants, stairs, banks, ceilings, light.  It asks the
game's rules what a cell is; the move gives the library a table instead — per kind: upright,
solid, pitched, its pictures, what it stands on — which the game fills from its materials.
Verified on the review's insides before the game switches.  Goes red when: a square place's face
list differs.  **Open:** whether stairs, doors and standing things can be said in that table, or
stay the game's.

### Move 4 — one scene for both cameras (M)

The first-person view gives its faces to `scene3d` and asks for the free camera, as the fixed
view does for the fixed one; `render3d.loft`'s own atlas, buffers and program go.  `scene3d`
needs fog, the night's sky and "what the hero holds" first.  Then a view is written once and
drawn by a GPU or, with the fixed camera, a CPU.  The review's free camera (`round`) is its first
use.  Goes red when: the first-person capture differs beyond the tolerance of two backends.

### Move 5 — the views' bookkeeping (M, last)

Which tiles to keep round the hero, when to build one again, groups and chunks: `fixedview`'s
and the hex town's.  `gridmesh` holds the chunk half already.  Last, because it is the part
most shaped by this game.

### Move 6 — from a house's operations to its seated cells (M)

The architecture the libraries miss (owner: "port the missing architecture towards the
libraries").  The way the review and the town take from a house's operations to hex cells on the
ground is the game's: `hextown::port` (a square town's house on the cell nearest its middle,
turned to the nearest 30°, seated), `hexhouse` (a house's plan), `hexturn`, `hexwalls`,
`hextemplate`, `hexterrain` (terraces, a hill, a seat, a dig, cliffs), and `gridroom` (a tile
room at an angle on hex ground, a thing pushed across a door), with their rules
(`formal/hex-houses.md`, `formal/rooms-on-ground.md`: HG-*, RG-*).

- **6a — read first (XS).**  Which of these the libraries already answer: `hex_ground` has
  terraces, a hill, a seat, a cut and cliffs; `hex_place` places, seats and turns; `hex_form`'s
  `Plan` draws one building at 12 orientations.  What is the same moves no code: the game's copy
  is the duplicate, and the review calls the library's.  What is missing is listed, as § What the
  primitives needed is for Move 1.
- **6b — the missing pieces into their libraries (S each, stage 1).**  A description in, cells
  out; it never reads the game (§ What a library takes and answers).  The rules move with the
  routines, into the library's own `formal/`, cited where they are enforced.  ◇ Which library
  each lands in is read off 6a, not decided before.
- **6c — the review on them (stage 2).**  The review builds its houses through the libraries'
  routines in place of the game's; a committed house whose hex data then differs is a finding.
- **6d — the game on them (stage 3).**  Once the owner has committed the houses that exercise
  each routine (every named ground, every turn, a court, a wing, a basement): the town ports
  through the libraries and the game's files of § In the game's hex rows go, with a guard.  Goes
  red when: Orbury's hex version (`levels/orbury.hex.json`) differs; the difference is shown, as
  HEX_LIBRARIES.md asks.
- **What stays the game's:** the intent's names, its square town and its pictures (`intent.loft`);
  only the way from a description to cells moves.

## How a move is locked in, and reviewed

A move is not done when the routine exists in a library.  It is done when it cannot quietly
change or come back into the game, and the owner has seen the result (owner).

**Locked in — five things, each move:**

1. **The library's own tests hold the routine's promise**, on its testbed with no game in the
   loop: each call's faces against corners worked out by hand (a gable's ridge, a hip's ends, a
   fence's post), on the interpreter and the C backend.  Each test is shown to fail when the
   routine is broken on purpose, and says so.
2. **Verified on whole houses.**  The review draws houses with the routine, and the owner commits
   them (§ Approved).  Their hex data, their faces and, once committed, their pictures are checked
   from then on; a later change that moves any of them fails the check until the owner orders the
   difference committed.
3. **The game's copy is gone in the same step as the game's switch.**  The game calls the
   library; its own routine is deleted, not left beside it.  A guard in the game's checks fails
   when a face builder for a house, a roof or a fence, or a way from operations to cells, appears
   in the game again.  This step waits for 2.
4. **The API is written down once**: the library's README says each call, its units and what
   it does not do; `ENGINE_USE.md` moves the row from "the game builds itself" to "used".
5. **The finding's test stays in the library.**  Every review finding the move answered left a
   test in the library (§ From a finding to a test).

**Reviewed — before a move counts:**

- The owner gets, per move: the library's API as one table, the review houses that verify it,
  before-and-after pictures of the same spots from the game (the demo village, the garden, the
  night street, Orbury; both backends), the list of what was deleted from the game, and what was
  not checked.
- The library change is a pull request that waits for the owner's word; it does not merge
  itself.  The game's commit that switches to it follows only after, and only once its houses are
  committed.
- A move the owner sends back is changed in the library, not patched in the game.

## Order

Each step is worth having on its own; R-steps are the review's, numbered as they were planned.

1. **Move 1b and 1c, in the libraries.**  The hip and the quads, with their tests.
2. **R0 — one house on flat ground, from the command line, drawn with the primitives (Move 1a).**
   The house file and its reader, the check that refuses cells, `TW_HOUSE` and `house.sh`.  One box,
   one of Orbury's by reference and one block house, on `flat`, in the fixed view, the game's own
   faces beside the libraries'.
3. **R1 — the ground, and changing it while looking.**  The ground operations read from JSON
   (`hill` and `seat` named; `slope` if the owner wants it), the named grounds, `TW_GROUND` and
   `TW_TURN`, the file read again when it changes.  The measured report's seat and door rows: the
   first numbers, before anything is looked at.
4. **R7 — the data beside the house.**  The game writes a house's data and its three CPU pictures
   as it builds it; the check makes every committed house again and compares; `./house.sh` lists
   each house as git has it.  Before it: whether `raster3d` gives the same bytes everywhere.
5. **R6 — the first walks.**  The owner walks each house of the set on the grounds that matter
   for it, and marks.  Each mark gets its verdict (§ From a finding to a test).  This step is the
   purpose; the others are what it needs.  It runs from here on, beside every later step.
6. **Move 1d and 1e — the game on the verified walls and roofs**, each when its houses are
   committed.
7. **Move 6 — the way from operations to cells into the libraries**: 6a, 6b, then the review on
   them (6c); the game follows (6d) when its houses are committed.
8. **R2 — the whole house.**  Shell and inside together.  The report's shell-and-inside rows.
9. **R3 — who and what is in it.**  The deal by seed, the people, each on its floor; out of
   doors, on the ground's height.
10. **R4, R5 — walking and going round; the mark and its picture.**  The first-person view in the
    review, the free camera on a GPU (Move 4's first use), the ways of looking, the named
    viewpoints; F4's longer line and `tools/reviewshot.loft`.
11. **R8, R9 — walks and puzzle elements.**  The walks of a house's file, the hero's and the
    people's, measured and seen, a hand-made walk kept from the play log; templates named in
    `inside`, their solutions played in the house at every turn and on other grounds, things
    across a door and onto a slope.  ◇ They need only R0 to R3 and can come before R4, if movement
    is the more pressing question.
12. **Moves 2 to 5**: Move 2 a file at a time, beside the rest; Move 3 after Move 1 has shown the
    table's shape, or sooner if the review's findings are in the inside; Move 4 once `scene3d` has
    fog; Move 5 last.  Each through its three stages.

R1's report and R2's first sight may each give findings enough to pause the later steps for; that
is the plan working, not a delay.

The rules, the story, the talks, the deal, the levels and the editor stay the game.

## Open, for the owner

- The block houses: the game draws them from the primitives already; whether its default goes back
  to its own builder until the review has verified them.
- Orbury's houses by reference, or copied so the review can ask more of a house than the town
  does.
- Whether the file is read again by itself when it changes, or only at a key.
- An even `slope` as a new ground routine and rule, or only what terraces and hills already make.
- The bound on the step at a door.
- Which storey height is right, 1.5 m or 2.6 m, where indoors and outside disagree: a ruling the
  whole house will ask for at once.
- Whether a correction may change what a library routine answers (§ Two standing rules).
- The free camera: on the GPU only, as SCENE_CONTRACT.md has it, so the review needs a GPU to go
  round a house; walking and the fixed view everywhere.
- **Metres or cells**: the hex houses are in metres, the square cells in cells.  The proposal
  is metres in the library, the caller scaling.
- A house's geometry in doubles on the device (§ What the primitives needed).
- **The other agent**: the game's own agent and the Vulkan port both touch these files; who
  moves what is the owner's to say before Move 1's game steps start.
- Whether the other hex games' buildings (dryopea's walls, moros's) come into the same review
  later, as files of the same three kinds.
- Settled: where a dormer's composition lives — no library of its own for the faces, and no new
  primitives but the two of § Move 1.
