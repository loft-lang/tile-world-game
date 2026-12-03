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
- **A growing set of approved houses, moving and played in.**  "So this will become a growing set
  of approved houses where we can store the mesh result & hex data beside of.  And we can validate
  both the character and NPC movements through it.  Even the puzzle elements as defined in the
  game can be present to validate interactions."
- **In git is approved.**  "The approval is automatic, I only want houses in git that are approved
  by me.  And when approved the data part beside it is free because that is what is used to create
  the in-engine version of it I tested."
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
| A walk played from text | `rules::play` (moves as letters), `TW_MOVES`, `TW_KEYS`; a template's `solution` (24 of the 56), played by `deal.loft` before a deal is kept | movements and puzzle elements played in a house, with no hand at the keys |
| How each person and creature acts | TEMPLATES.md, `rules.loft` | NPC movement to run in a house |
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
levels/houses/<name>.json         one house: its intent entry, its inside, its people, its ground,
                                  its walks
levels/houses/<name>.data/        what the routines made of it, written by the game as it builds
                                  the house (§ Approved): results, never read to draw the house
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
that holds cells: `chunks`, `tiles`, `rows`, heights.  A definition is operations and nothing
else.  What the routines made of it is drawn from memory, so a change to a routine shows the next
time the house is started; the data written beside the house (§ Approved) is a record to compare with and
is never the source of what is drawn.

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

## Moving and playing in it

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
- **Its walks and its puzzle elements** (§ Moving and playing in it): each walk arrives, each
  solution ends where its template gives.

A number here is judged against a rule in `formal/`.  Where there is no rule to judge it against,
that is the finding: a rule is missing, and the owner rules it.

## Approved: a house in git, with its data beside it

**There is no approving step.**  A house in git is an approved house: it is committed on the
owner's order, when he has walked it and found it right, and never otherwise.  Nothing is marked,
no command is run, no state is kept beside git's own.  "The approvals will be visible in git
because I will order the commits and changes to the libs and game will show up as git diffs on
older houses when they are verified" (owner).  So `git log -- levels/houses` is the history of
what was approved and when, and a commit there says in its first line which house on which ground.

**The data is free.**  Each time the game builds a house from its file (at start, and again after
an edit) it writes beside it what it built, the very data the scene on the screen is made from:

```
levels/houses/wing_and_attic.json
levels/houses/wing_and_attic.data/
  hex.json     the hex data: the cells, the heights, the house as the view reads it
  faces        the mesh, every face (as `checks/hexmesh.loft dump` writes them)
  walks        each walk's way, a line a step, and where each solution ended
  front.png    from outside, at the door's side
  back.png     from outside, the opposite quarter
  inside.png   in the room behind the door
```

**Few pictures** (owner: "I do not want too many pictures, one or two from the outside and perhaps
one from inside").  At most three a house, from named viewpoints, so the house can be recognised
in git without starting it.  ◇ These three by default; a house's file may name others, or fewer
(`"pictures": ["front"]`).  They are for the eye only: the check compares the hex data, the faces
and the walks, never a picture, since two machines do not draw the same bytes.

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
| committed, the data changed | a routine now makes it otherwise: `git diff` is what moved, for the owner to look at |

- **A record, not a source.**  The house is always drawn from its operations.
- **Verifying writes; git shows.**  `checks/houses.loft` builds every committed house again and
  writes its data where it lies, as starting the house does.  A change to a library or to the game
  that reaches an older house is then a `git diff` on that house's data, and nothing else is: no
  report to read beside it.  What the difference says is not read (owner: "a diff is a diff so I
  have to verify the changes and approve them later again"): it says which houses to start and
  look at again, which is quick with one house drawn at a time.  The check fails while any
  committed house differs, so a change cannot pass unseen.
- **A difference is committed on the owner's order, like a house** ◇.  An agent that fixes a
  routine runs the check, leaves the differences in the working tree, and says in its fix which
  houses moved and for which finding; it does not commit them on its own.  The owner looks at
  those houses and orders the commit, or orders the fix undone.  This is what keeps a wrong
  measurement from being stored a second time.
- **Later, if it is needed: a text of the data to diff.**  Owner: "we can create a text output
  from the binaries later to create a diff against (so we can do minimal change detection on it)
  but that is only needed after we have a big set of houses already."  Not built now.  With a big
  set, a broad change reopens many houses; a text of each house's data would then tell the houses
  a change barely touched from those it reshaped, and say which to look at first.
- **Approved houses are the stable base.**  An approved house is one whose mesh, fit, walks and
  puzzle elements have all been looked at.  A new routine is shown on a new house, and the old
  ones say whether it disturbed anything.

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
6. **The house and ground that showed it stay**, once right: the owner commits the house on that
   ground with its data (§ Approved), so the check keeps watching it.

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
- **R7. The data beside the house.**  The game writes a house's data as it builds it; the check
  makes every committed house again and compares; `./house.sh` lists each house as git has it.
  ◇ Small, and worth having early: it can follow R1, so the first houses the owner commits
  already carry their data.
- **R8. Walks.**  The walks of a house's file, the hero's and the people's, measured and seen;
  a hand-made walk kept from the play log.
- **R9. Puzzle elements.**  Templates named in `inside`, their solutions played in the house at
  every turn and on other grounds; things across a door, and onto a slope.

◇ R8 and R9 need only R0 to R3 and can come before the cameras of R4, if movement is the more
pressing question.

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
