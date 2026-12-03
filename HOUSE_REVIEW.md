<!--
Copyright (c) 2026 Jurjen Stellingwerff
SPDX-License-Identifier: LGPL-3.0-or-later
-->

# The house review: one house at a time, to judge the buildings

A plan, not built.  A mode of the game beside its two worlds that shows one whole house on a
piece of ground, with its inside, its people and its furniture, to be walked through and round in
3D until what is wrong with it has been seen, marked, fixed and turned into tests.  The house is
picked on the command line; the ground it sits in is a few lines of its JSON, changed while the
game runs.

Everything here that is not the owner's is **proposed** (◇), for the owner to rule.

## The owner's rulings it rests on (2026-12-03)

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
- **A fix becomes a test.**  "Fixes to the model have to become tests when we find discrepancies
  especially if current tests lock in the wrong measurements."
- **Pointing is already there.**  The game tracks the hero's actions and position, and a keystroke
  marks a spot (F4, `MARK n` in the play log).

## What there is to build on

Read in this repository on 2026-12-03 (at `a59b792`); nothing here was run.

| What | Where | What it gives the review |
|---|---|---|
| A house as operations | a place's `intent.houses` (`intent.loft`): `at`, `size`, `z`, `floors`, `basement`, `roof`, `wall`, `door`, `door_at`, `openings`, `wings`, `halls`, `court`, `top`, `turn`, `front`, `holes`, `out`, `dealt` | the JSON the owner asks for exists: Orbury's 21 houses are written this way |
| Its inside as left | `levels/templates/` (56), `deal.loft`, a seed | furniture and what lies about, by routine |
| Its people | a place's `enemies` and `talks`, `levels/people.json` | who stands in it |
| Square to hex | `hextown::port`: the intent's shapes, a house on the cell nearest its middle, turned to the nearest 30°, seated | the routine under review, run from the same JSON |
| The ground's shapes | `hex_ground` through `hexterrain.loft`: `terraces`, `hill`, `seat`, `dig`, `cliffs` | the kinds of hill; rules `HG-Terrace`, `HG-Hill`, `HG-Seat`, `HG-Dig`, `HG-Cliff` |
| A hill with twelve houses | `hextown::showcase` | the idea of this plan in small: boxes and L's only, no insides, written in code |
| The house's mesh | `render3d::house_faces`, `part_faces` (walls, floors, hipped, attic, flat, roof garden, terrace) | what is looked at |
| Walking in 3D | the first-person view (`render3d.loft`, F1), walking the town's ground | walking through |
| The fixed view | `fixedview.loft` (F5), on `scene3d` (GPU) or `raster3d` (CPU) | the game's own camera, to compare with |
| A free camera | SCENE_CONTRACT.md § The camera: offered by an implementation on a GPU | walking round and over; I found no use of it in the game yet ◇ to confirm |
| A mark | F4: `MARK n`, the place, the clock, the hero's cell and height | pointing at a spot |
| A picture without a window | `tools/fixedshot.loft`, `TW_FIXEDSHOT`, `TW_SHOT` | a mark drawn again by an agent |
| The meshes as faces | `checks/hexmesh.loft` | measuring without a window |
| The rules | `formal/hex-houses.md`, `formal/rooms-on-ground.md`, `scripts/rule_tags.py` | what a finding is judged against |

## What is missing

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

## The mode: one house, picked on the command line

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

## The definitions: operations, never values

◇ What the review draws is made by the routines the game itself uses, from files that hold
operations only.

```
levels/houses/<name>.json     one house: its intent entry, its inside, its people, its ground
levels/grounds/<name>.json    a kind of ground with a name: a list of ground operations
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
  templates to lay, or `"empty"`.
- `turn` is steps of 30°.
- `ground` is the list of operations, written out, or the name of a file in `levels/grounds/`
  (`"ground": "hillside"`).  Written out is what gets edited while looking; a ground worth keeping
  is given a name and moved to its own file.
- ◇ A house of Orbury is taken by reference, not copied: `"house": { "from": "orbury", "house": 3 }`
  reads that entry of Orbury's intent, so the review judges the house the game has and the two
  cannot drift apart.
- The shapes the tests use (a box, two L's, a T, a U: `tests/hexhouses.loft`) are houses here too,
  so what the tests assert is also seen.
- **The set grows with the work.**  A house is added when a routine gains something to show (a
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
that holds cells: `chunks`, `tiles`, `rows`, heights, or a `.hex.json` beside it.  The place and
its hex version live in memory only and are never written or committed, so a change to a routine
shows the next time the house is started.

## What the review draws

**A whole house.**  The shell from the hex cells and the inside from the square map, together, on
one floor height, with the people and the furniture in it.  This is the one piece of new drawing,
and it is expected to show the first findings by itself.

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

**Named viewpoints.**  ◇ Each house has the same set, worked out from the house and not placed by
hand: from each quarter outside, at the door, in the middle of each room, at the head of each
stair.  A key steps through them.  After a fix the same spot is one keystroke away.

## Pointing: the mark, carried further

F4 stays the mark.  In the review its line also says ◇: the house, its ground and turn as they
were at that moment (the ground's operations in full when they were written out or edited), the
camera, the eye and the point looked at in metres, and which of the ways of looking are on.

```
clock 41200  MARK 3  house wing_and_attic ground hillside turn 1  round eye (12.40,-3.10,4.20) at (8.00,0.50,2.60)  fit backs
```

`tools/reviewshot.loft MARK-LINE OUT.png` ◇ draws that picture again without a window, as
`tools/fixedshot.loft` does.  So "the third thing" is a picture an agent can make, before a fix
and after it, on the ground as it was edited when the mark was made.

## Measured beside it: what needs no eye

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

A number here is judged against a rule in `formal/`.  Where there is no rule to judge it against,
that is the finding: a rule is missing, and the owner rules it.

## From a finding to a test

A mark or a row of the report becomes a finding, and each finding gets one verdict ◇:

| Verdict | What follows |
|---|---|
| the routine is wrong | fixed where the routine lives (mostly `loft-libs-world`), with a test |
| a test holds the wrong measurement | the test rewritten, saying so, with the fix |
| the rule is wrong, or missing | the owner rules; `formal/` changes first, then the code (formal/README.md: the code changes to match the rules) |
| only the drawing is wrong | fixed in `render3d.loft`; the routines stand |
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
6. **The house and ground that showed it stay**: the ground as it was edited is given a name and
   kept in `levels/grounds/`, and the house in the set, so the measured report keeps watching it.

**Two standing rules this meets.**  HEX_LIBRARIES.md § What must hold throughout says every
library change is an addition and no routine changes what it answers, and that the game's output
(`levels/orbury.hex.json`) does not change unless a phase says so and shows the difference.  A
routine found wrong must change what it answers, and Orbury's hex version with it.  ◇ Proposed: a
correction from a review finding is the stated exception to the first, and for the second the fix
shows the difference in Orbury as that rule already asks.

## Steps, each worth having on its own

- **R0. One house on flat ground, from the command line.**  The house file and its reader, the
  check that refuses cells, `TW_HOUSE` and `house.sh`.  One box and one of Orbury's by reference,
  on `flat`, in the fixed view as it is.  Shows the definitions carry a house end to end with no
  new drawing.
- **R1. The ground, and changing it while looking.**  The ground operations read from JSON (`hill`
  and `seat` named; `slope` if the owner wants it), the named grounds, `TW_GROUND` and `TW_TURN`,
  the file read again when it changes.  The measured report's seat and door rows: the first
  numbers, before anything is looked at.
- **R2. The whole house.**  Shell and inside together.  The report's shell-and-inside rows.
- **R3. Who and what is in it.**  The deal by seed, the people, each on its floor; out of doors,
  on the ground's height.
- **R4. Walking and going round.**  The first-person view in the review; the free camera on a GPU;
  the ways of looking; the named viewpoints.
- **R5. The mark and its picture.**  F4's longer line; `tools/reviewshot.loft`.
- **R6. The first walks.**  The owner walks each house of the set on the grounds that matter for it, and marks.  Each mark gets its verdict
  (§ From a finding to a test).  This step is the purpose; R0 to R5 are what it needs.
- **R7. What was approved is kept.**  ◇ Once a house has been walked on a ground and found right, the pictures
  from its named viewpoints are kept and compared after each change, as `tools/fixedshot.loft`
  compares a frame with the same moment built fresh.  The owner's judgement is then asked once a
  house, not once a change.

R1's report and R2's first sight may each give findings enough to pause the later steps for; that
is the plan working, not a delay.

## Open, for the owner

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
- Whether the other hex games' buildings (dryopea's walls, moros's) come into the same review
  later, as files of the same three kinds.
