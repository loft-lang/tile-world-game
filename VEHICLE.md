<!--
Copyright (c) 2026 Jurjen Stellingwerff
SPDX-License-Identifier: LGPL-3.0-or-later
-->

# The hoverbike: the house review's validation of the drawing routines

`./house.sh vehicle` (LIBRARY_MOVE.md § The house review): a house, 8 of Orbury unless the arguments after
`vehicle` name another as `./house.sh` takes them, with dryopea's main vehicle parked in front of it, a
hoverbike about 3 m long, ridden like a motorcycle with four engines on it (owner, 2026-12-04).  Its
four rotors turn in round ducts, the back two bigger than the front two, which sit close together
ahead of the driver: the body is narrow at the nose and wide at the back.  Between a front rotor and
the back one on its side the body's side is straight, parallel to the cap's sides, and set in, so
the four rotors' shields stand out past it and the body holds no plastic no rotor's air needs (owner).
Round the cockpit the body rises into a hull the cap stands on, so the cap grows out of the body; the
rim's top edge is bevelled, its lower part a dark skirt, as the underside is; each duct has a lip
standing over the deck; headlights at the nose and tail lights at the back say which way it faces.  Their body is light plastic
in the game; a real quadcopter of this kind has foam there, holding the rotors' air down.  The driver
sits low in a cockpit sunk into the body — the feet reaching to the front rotors, the seat's back
between the back two — under a cap that swings open to climb in and out.  The cap is low
over the feet and high over the head, falling to a tail behind the seat: a streamlined form, straight
from over the head down to the nose, the feet needing little room (owner).  It is highest just behind
the seat, where the driver's head is, 0.92 m over the deck, and rises to there from 0.24 m at the nose:
a windscreen of about 20° (owner).
What it must be:

- **Drawn with the hex routines as they are**: the circles of a round wall for the body's rim round
  the rotors and for the insides where the rotors turn; the 30° system connecting everything (owner).
- **Drawn at any scale**: dryopea draws it much smaller than the review does, and the routines
  must draw it there as they draw it here, scaled (owner).  § Drawn at any scale.
- **Data, not code**: the vehicle is a file, `levels/houses/vehicle.json`, metres at full size;
  `vehicle.loft` lays out what it names with the libraries' routines alone.

## The 30° system

Every heading in the file is a multiple of 30°, degrees anticlockwise from +x (forward is +y):

- an **outline** (the cockpit, the cap) is a start and its sides, each `[heading, length]`; it must
  close (to a millionth of its length).  An inset outline (the cap's rings) keeps every side parallel,
  so the system holds inside it too;
- the **rotors** go round anticlockwise, each a centre and a radius.  The body's rim is each rotor's
  circle, `rim` wider, and between two of them the walls of the rotor's `side`, on headings too — a
  wall between two rings never runs at the angle the circles alone give, so a door, a window or a
  material can be placed on it as on any wall of the lattice (owner, 2026-12-05).  One heading
  (`[180]`, across the front) is the line touching the nearer rim, the other standing out past it;
  two (`[270, 240]`: back along the cap, then out along its front corners' line) are the line at the
  first touching this rim and the line at the second touching the next's, to where they cross.  Its
  `in` sets those lines that far in from touching, so they meet each rim at a corner and the rotor
  stands out past them — a length of the file, scaled with it.  The whole rim is a shell round the
  rotors' circles (`hex_draw::shell_of_rings`);
- the **struts** stand every `every` degrees from `from`, both multiples of 30°.

A heading off the system, an outline that does not close, a rim that does not go once round the body,
a side's two lines that do not meet between their rotors, an `in` past a rotor's rim, a bevel that
ends inside the wall, a hull without a height at each of the cap's profile points, a cap ring not over
the hull, or a light not on its rotor's arc is named and the vehicle not built.  The lattice's own cells are not used: they are 1.5 m apart, a
length, and the vehicle must draw at any scale; headings and lengths do.

## What draws each part

| Part | Routine |
|---|---|
| body's rim | `hex_draw::shell_of_rings`: an arc on each rotor's circle and straight walls on the headings between, mitred where two meet and where a set-in line meets its rim; each wall `shell_wall_quads` (skirt, then body), its openings and its inside's material as any shell wall's; its outline and inside from `shell_outline` |
| deck, underside | `hex_draw::slab_quads` inside the rim's wall, less a circle round each duct and, the deck, the cockpit (`hex_roof::roof_plane_faces` cuts the outline, which turns in at each side's corner, into convex pieces, then takes each hole side by side) |
| bevel | a band, a triangle pair a side, from the outline at the wall's top (`bevel` down) to the deck's edge (`bevel` in); on each arc the edge's corners share out the outline's, so the two have as many |
| skirt, underside | the rim's wall from its foot to `skirt` up drawn apart in `trim`; the underside's bottom in `trim` |
| cockpit | a hole through the deck; its floor the underside's top, its wall a band from the floor to the deck's underside, facing in |
| hull | `hull`: a band from the cap's outline `out` wider on the deck (`outset`) up to the cap's outline at its heights (the cap's profile points, as a ring's); inside, the cockpit's wall on up to it; on top, between the cap's foot and the cockpit, `roof_plane_faces` flat between each two profile points.  The cap's foot and hinge stand on it |
| duct lips | `wall_quads` round the whole circle from the deck up `lip`, from where the rotor turns `lip` wide |
| lights | `prism_add`, a lamp on a rotor's rim at a 30° heading round it, `wide` along it and `out` past it; it must lie on that rotor's arc |
| ducts | `wall_quads` round the whole circle: the circle the rotor turns in |
| hub | `hex_edge::prism_add` on the circle's corners (`ARC_PIECES`) |
| struts, skids | `hex_edge::run_add` (a section along a path; the skids' tips turned up) |
| blades | `prism_add`, a plate whose foot and top are planes pitched along its width |
| seat, its back, console | `prism_add` from the file's plans, in the cockpit (the console a bridge over the feet) |
| driver | `glb::load_rig_glb` + `pose_glb` (§ The driver), each triangle a `hex_edge::quad_add` with its last corner twice |
| cap | rings of glass between inset outlines, each ring bent along the vehicle by its profile (its heights at its back, at the cap's `at`, at its front; flat between); the bands as triangles, the pane in flat pieces between the profile's points, `run_add` frames round its sill and top |
| cap's hinge | a `hex_body` rig: a root, and a bone on the cap's back edge turning about +x; `canopy_quads` poses the faces through `rig_world_frame3` + `frame_point` |
| parked | drawn round the origin, stood in its frame by `hex_edge::quads_place` (faces, laid pictures, circles; the cap as it is posed); its ground levelled at its own mean height by `hex_ground::ground_seat` |

## Drawn at any scale

`vehicle_add(q, sf, text, mats, scale)` multiplies every length of the file by `scale`; the review
reads `TW_SCALE` (1 unset).  The scale check draws the vehicle at 1 and at 0.5, 0.1, 0.02 and 0.005
and compares each routine's answer with the full-size one times the scale: the faces, the cap open,
the composed faces, the faces in one place, the walk's stretches and its floors at eight points.  Every
answer is the full-size one scaled, corner for corner, to float noise (1e-15).

The routines meet it because nothing they judge is a length, and float noise chooses nothing:

- a corner on a line, a polygon of no area, two faces in one plane and what they share are each a part
  of the faces' own sizes (hex_edge @FR-HE-Scale);
- `quads_compose` takes off what a face loses in the order the faces were drawn, keeps only the
  corners of a piece that turn, and starts a piece at its least corner;
- a hole off a plane, a piece of no area and a point on an edge are parts of the plane's size
  (`hex_roof` `ROOF_FLAT`, `ROOF_NONE`, `ROOF_NEAR`);
- a face stops the walk when it stands up, however low (hex_walk @FR-HW-Stand), and a floor's edge is
  none only when it is no length against the face's size (hex_walk `floor_heights`, 0.1.3).

A point checked exactly one seam off a floor's edge is decided by float noise at every scale alike,
so the eight points lie off those boundaries.

The walk's own measures — the body's width, step and height, the floors' seam and cells — are the
walker's: a world drawn at scale s is walked by a walker s times as big, and `walk_floors` takes the
seam and the cells it is given (`build` passes both scaled for the parked vehicle).

## Parked and walked

It stands 5.5 m out from the door and 3.5 m to the side no tree takes, its nose towards where the walk
starts, 12 m out from the door, so the house and it are both in view (`PARK_OUT`, `PARK_SIDE`, `PARK_VIEW`
in `house.loft`).  Its ground is levelled for it at the height the ground has there on average, the
blend round it clear of the house's seat; it stands on its skids.  `TW_DETAILS=1` says where.

It stops the walk as everything drawn does, so the walk goes round it; outside the house the feet
take the ground or what the vehicle draws facing up, whichever a step reaches.  The deck stands 0.44
over its levelled ground, a centimetre under the walk's step (0.45): where the ground beside the patch
falls by more, the deck is a climb, and the walk stops at it.  At house 8 of Orbury
`TW_PATH="73.6,-65.6 71.2,-65.6 70.43,-66.4"` steps onto the deck from the side (0.53) and down into
the cockpit (0.32).  Q with the
eye on the cap close by sends it open (`open` turns) or shut; it swings at the walk's leaf pace on a
tile of its own.  `TW_CANOPY=0.3` starts it open.

## The driver

A low-detail figure sits in the cockpit: `RiggedFigure.glb` (Cesium, CC BY 4.0, in
`assets/figures/` with its licence), read with its skin and posed by the file's `driver`.  Each
turn is a joint, an axis of the figure's own (x its left, y up, z ahead) and degrees by the
right-hand rule: the back reclined 25° against the seat's back, the head bent 20° forward, the
thighs 95° forward, the knees 30° and the ankles 30° bent, the arms in and bent towards the thighs.
`driver_add` turns the posed figure into the vehicle's axes, scales it with the vehicle (`size`, and
`TW_SCALE`), and sits it with nothing fixed in code: its middle on the axis, its rearmost point under
the top of `back` against that item's front, and its lowest point over `seat` on that seat's top,
the two contacts taken in turn until they settle.

At its own size the figure stands 1.45 m but sits 0.9 m from seat to crown, as an adult does: it has
a long body and short legs.  So it is drawn at its own size (`size` 1.0), and seated the crown comes
to within a few millimetres of the cap's glass, where VEHICLE.md places the driver's head.  Drawn as
tall as the walker (an eye at 1.6 m, `size` about 1.18) it would sit 1.06 m tall, and the head would
pass 0.2 m through the cap even reclined 45°.

The figure is drawn as part of the vehicle, so the walk meets it as it meets the seat; the walk
onto the deck and down into the cockpit ahead of its feet is unchanged.

## Owed

- **The cap in the walk**: shut, it stops no head (its glass passes, its frames are low); a moving
  piece's stretches, as a leaf's, would.
- **A seat for the walker**: the walk stands on what is drawn; sitting is a pose the walk does not
  have, and the driver drawn in the seat is a figure of the vehicle's, not the walker.
- **Rotors that turn**: the blades stand still; a spin is a pose per frame, as the cap's.
- **Helpers that belong in the libraries**, written in `vehicle.loft` for now:
  - an outline from a 30° chain (`chain`);
  - the bevel's edge spread along each arc beside the outline's corners (`arc_turns`, from two
    `shell_of_rings`, the rim's and one `bevel` smaller);
  - an outline bent along a profile (`with_knots`, `profile_at`);
  - an outline inset (`inset`, through a scratch `shell_of`);
  - a band between two outlines (`band_add`);
  - faces posed through a `hex_body` frame (`canopy_quads`; `hex_walk::leaves_quads` turns leaves alike).
