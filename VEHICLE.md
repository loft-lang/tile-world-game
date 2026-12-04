<!--
Copyright (c) 2026 Jurjen Stellingwerff
SPDX-License-Identifier: LGPL-3.0-or-later
-->

# The vehicle: the house review's validation of the drawing routines

`./house.sh vehicle` (LIBRARY_MOVE.md § The house review).  Not a house: dryopea's main vehicle, a
cockpit on top of a large quadcopter, its back rotors bigger than its front ones, a shell over the
cockpit that opens so the driver climbs in and out (owner, 2026-12-04).  What it must be:

- **Drawn with the hex routines as they are**: the circles of a round wall for the rims round the
  rotors and for the insides where the rotors turn; the 30° system connecting everything (owner).
- **Drawn at any scale**: dryopea draws it much smaller than the review does, and the routines
  must draw it there as they draw it here, scaled (owner).  § Drawn at any scale.
- **Data, not code**: the vehicle is a file, `levels/houses/vehicle.json`, metres at full size;
  `vehicle.loft` lays out what it names with the libraries' routines alone.

## The 30° system

Every heading in the file is a multiple of 30°, degrees anticlockwise from +x (forward is +y):

- an **outline** (the hull, the cockpit) is a start and its sides, each `[heading, length]`; it must
  close (to a millionth of its length).  An inset outline (the canopy's rings, the hull's skirt)
  keeps every side parallel, so the system holds inside it too;
- a **rotor** stands at a `heading` and a `reach` from the hull's middle; its **arm** runs along that
  heading from the hull wall's middle line to the rim's middle circle (as a curtain wall runs into a
  tower); its **struts** start back along the arm and stand every `every` degrees (a multiple of
  30°); its **blades** start on the arm's heading;
- the **skids** run at 90°, the **ladder** faces a heading (a wall of the hull must face it).

A heading off the system, an outline that does not close, a duct standing into the hull or a ladder
with no wall to hang on is named and the vehicle not built.  The lattice's own cells are not used:
they are 1.5 m apart, a length, and the vehicle must draw at any scale; headings and lengths do.

## What draws each part

| Part | Routine |
|---|---|
| hull walls | `hex_draw::shell_of` + `shell_wall_quads` over the hull outline, from over the skirt to the deck |
| hull skirt, its foot | a band of `hex_edge::face_add` faces from the inset foot outline up to the outline; the foot one face |
| deck | `hex_draw::slab_quads` inside the walls (`sh_inner`), the walls' tops the rest of it |
| ducts | `hex_edge::surf_arc` + `wall_quads` round the whole circle: the rim, its inner face the circle the rotor turns in |
| hub | `hex_edge::prism_add` on the circle's corners (`ARC_PIECES`) |
| struts, arms, skids, rungs | `hex_edge::run_add` (a section along a path; the skids' tips turned up) |
| blades | `hex_edge::prism_add`, a plate whose foot and top are planes pitched along its width |
| cockpit tub, seat, console | `shell_of` + `shell_wall_quads` (the sill a step over, 0.42); `prism_add` from the file's plans |
| canopy | rings of glass `face_add` bands between inset outlines, a pane on top, `run_add` frames round sill and top |
| canopy's hinge | a `hex_body` rig: a root, and a bone on the cockpit's back edge turning about +x; `canopy_quads` poses the faces through `rig_world_frame3` + `frame_point` |
| ladder | `prism_add` rails, `run_add` rungs spaced by `hex_edge::stations_along`; walked as a `hex_walk::Ladder` |

## Drawn at any scale

`vehicle_add(q, sf, text, mats, scale)` multiplies every length of the file by `scale`; the review
reads `TW_SCALE` (1 unset).  The scale check draws the vehicle at 1 and at 0.5, 0.1, 0.02 and 0.005
and compares each routine's answer with the full-size one times the scale: the faces, the canopy
open, the composed faces, the faces in one place, the walk's stretches and its floors at eight
points.  Every answer is the full-size one scaled, to float noise (1e-16).

The routines meet it because nothing they judge is a length: a corner on a line, a polygon of no
area, two faces in one plane and what they share are each a part of the faces' own sizes
(hex_edge @FR-HE-Scale); a face stops the walk when it stands up, however low (hex_walk
@FR-HW-Stand).  The walk's own measures — the body's width, step and height, the floors' seam and
cells — are the walker's: a world drawn at scale s is walked by a walker s times as big, and
`walk_floors` takes the seam and the cells it is given (`build_vehicle` passes both scaled).

## Walked

`TW_PATH="2.6,-0.18 1.75,-0.18 1.2,-0.18 0.5,0.5" ./house.sh vehicle` walks to the ladder, climbs it
to the deck (feet 1.5), crosses the deck and steps over the sill into the cockpit (feet 1.5).  Q with
the eye on the canopy close by sends it open (`open` turns) or shut; it swings at the walk's leaf
pace on a tile of its own.  `TW_CANOPY=0.28` starts it open.

## Owed

- **The canopy in the walk**: shut, it stops no head (its glass passes, its frames are low); a
  moving piece's stretches, as a leaf's, would.
- **A seat**: the walk stands in the cockpit; sitting is a pose the walk does not have.
- **Rotors that turn**: the blades stand still; a spin is a pose per frame, as the canopy's.
- **Helpers that belong in the libraries**, written in `vehicle.loft` for now:
  - an outline from a 30° chain (`chain`);
  - a circle's corners at `ARC_PIECES` (`circle`, also in `castle.loft`);
  - an outline inset (`inset`, through a scratch `shell_of`);
  - a band between two outlines (`band_add`);
  - where a heading leaves an outline (`ray_out`);
  - faces posed through a `hex_body` frame (`canopy_quads`; `hex_walk::leaves_quads` turns leaves alike).
