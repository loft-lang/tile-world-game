<!--
Copyright (c) 2026 Jurjen Stellingwerff
SPDX-License-Identifier: LGPL-3.0-or-later
-->

# The hoverbike: the house review's validation of the drawing routines

`./house.sh vehicle` (LIBRARY_MOVE.md § The house review).  Not a house: dryopea's main vehicle, a
hoverbike about 3 m long, ridden like a motorcycle with four engines on it (owner, 2026-12-04).  Its
four rotors turn in round ducts, the back two bigger than the front two.  Their body is light plastic
in the game; a real quadcopter of this kind has foam there, holding the rotors' air down.  The driver
sits on a seat on a spine down the middle, under a cap that swings open to climb in and out.  What it
must be:

- **Drawn with the hex routines as they are**: the circles of a round wall for the body's rim round
  the rotors and for the insides where the rotors turn; the 30° system connecting everything (owner).
- **Drawn at any scale**: dryopea draws it much smaller than the review does, and the routines
  must draw it there as they draw it here, scaled (owner).  § Drawn at any scale.
- **Data, not code**: the vehicle is a file, `levels/houses/vehicle.json`, metres at full size;
  `vehicle.loft` lays out what it names with the libraries' routines alone.

## The 30° system

Every heading in the file is a multiple of 30°, degrees anticlockwise from +x (forward is +y):

- an **outline** (the spine, the cap) is a start and its sides, each `[heading, length]`; it must close
  (to a millionth of its length).  An inset outline (the cap's rings) keeps every side parallel, so
  the system holds inside it too;
- the **rotors** go round anticlockwise, each a centre and a radius.  The body's rim is each rotor's
  circle, `rim` wider, and between two of them the line touching both from outside.  That line must run
  at a multiple of 30°: with the back rotors 0.1 bigger, the sides stand at 90° when the front rotors
  stand 0.1 further out than the back ones (0.86 against 0.76);
- the **struts** stand every `every` degrees from `from`, both multiples of 30°.

A heading off the system, an outline that does not close or a rim that does not go once round the body
is named and the vehicle not built.  The lattice's own cells are not used: they are 1.5 m apart, a
length, and the vehicle must draw at any scale; headings and lengths do.

## What draws each part

| Part | Routine |
|---|---|
| body's rim | `hex_edge::surf_arc` + `wall_quads` on each rotor's circle, the arc between the lines touching it; `surf_straight` + `wall_quads` along each line |
| deck, underside | `hex_draw::slab_quads` inside the rim's wall, less a circle round each duct (`hex_roof::roof_plane_faces` takes each hole side by side) |
| ducts | `wall_quads` round the whole circle: the circle the rotor turns in |
| hub | `hex_edge::prism_add` on the circle's corners (`ARC_PIECES`) |
| struts, skids | `hex_edge::run_add` (a section along a path; the skids' tips turned up) |
| blades | `prism_add`, a plate whose foot and top are planes pitched along its width |
| spine, seat, its back, console | `prism_add` from the file's outline and plans |
| cap | rings of glass `face_add` bands between inset outlines, a pane on top, `run_add` frames round its sill and top |
| cap's hinge | a `hex_body` rig: a root, and a bone on the cap's back edge turning about +x; `canopy_quads` poses the faces through `rig_world_frame3` + `frame_point` |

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
- a face stops the walk when it stands up, however low (hex_walk @FR-HW-Stand).

The walk's own measures — the body's width, step and height, the floors' seam and cells — are the
walker's: a world drawn at scale s is walked by a walker s times as big, and `walk_floors` takes the
seam and the cells it is given (`build_vehicle` passes both scaled).

## Walked

The deck stands 0.44 up, under the walk's step (0.45): the walk steps onto it from the ground, onto the
spine (0.75) and the seat (0.85).  Q with the eye on the cap close by sends it open (`open` turns) or
shut; it swings at the walk's leaf pace on a tile of its own.  `TW_CANOPY=0.3` starts it open.

## Owed

- **The cap in the walk**: shut, it stops no head (its glass passes, its frames are low); a moving
  piece's stretches, as a leaf's, would.
- **A seat**: the walk stands on the seat; sitting is a pose the walk does not have.
- **Rotors that turn**: the blades stand still; a spin is a pose per frame, as the cap's.
- **Helpers that belong in the libraries**, written in `vehicle.loft` for now:
  - an outline from a 30° chain (`chain`);
  - a circle's corners at `ARC_PIECES` (`circle`, also in `castle.loft`), and an arc's (`arc_corners`);
  - the line touching two circles (`touching`);
  - an outline inset (`inset`, through a scratch `shell_of`);
  - a band between two outlines (`band_add`);
  - faces posed through a `hex_body` frame (`canopy_quads`; `hex_walk::leaves_quads` turns leaves alike).
