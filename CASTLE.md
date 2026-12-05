<!--
Copyright (c) 2026 Jurjen Stellingwerff
SPDX-License-Identifier: LGPL-3.0-or-later
-->

# The castle: the house review's third house

`./house.sh castle` (LIBRARY_MOVE.md § The house review).  A castle with curtain walls, round
towers, a traditional keep and a gatehouse, after Conwy's plan (owner, 2026-12-04, with a photo of
Conwy Castle).  What it must be:

- **Whole, not a ruin.**  Its battlements stand, its towers have floors and roofs.  A ruin is a
  state laid on a castle later, never what a castle is drawn as by default (owner, 2026-12-04).
- **Not a 90° block.**  Its walls run at any multiple of 30° (the lattice's freedom), and its
  front, the outer ward with the gatehouse, is wider than the inner ward behind it (owner,
  2026-12-04).
- **Data, not code** (loft-libs-world COMPOSITION.md § Where a shape comes from): the castle is a
  file, `levels/houses/castle.json`; the code lays out what the file names, with the libraries'
  routines.  The libraries' own coded shapes (a door's frame, a window's bars) stay until enough
  forms are locked in to replace them (owner, 2026-12-04).

## The castle as a graph

As crawler's STENCILS.md § Composition has it: **nodes** are towers, the gatehouse and the keep;
**runs** are the curtain walls between two nodes.

| Field | What it is |
|---|---|
| `towers` | each `name`, `at` (x east, y north, metres: the tower stands on the centre of the hex cell this falls in), `radius` (outer), `door` (the heading, degrees anticlockwise from east, of its door at the ward's level), `turret` (a watch turret's radius on top, 0 none) |
| `gatehouse` | its passage's `at`, `facing` (the way out, degrees), `width` and `depth` (outside), the two drum towers it stands between (`drums`, tower names), the gate's width and height |
| `keep` | `at` (its middle), `size`, `storeys`, its `door` side, a `turret` on every corner |
| `curtain` | the runs: pairs of node names; the castle's inside is the side the towers' middle lies on |
| `cross` | runs inside the castle (the wall between the wards), each with a `gate` and the side its battlements face |
| `measures` | the curtain's thickness and wall-walk height, the towers' wall and storeys, the battlements (parapet thickness and height, merlon and crenel width, the crenel's sill over the walk), a tower's stair (its steps' reach, the newel, the well's wall, a doorway's width and height) |
| `tiles` | the tiles ("sheet:tile", theme.json's sheets) for the stone's faces (`wall`, town:126 brick) and for every top walked on (`top`, town:109 flagstone) |

**The rules** checked when the file is read, each named and the castle not built when broken:

- a run's heading between its two nodes is a multiple of 30°, decided exactly on their cells
  (§ On the hex lattice);
- the wall-walk is at one of the towers' floors (a whole number of storeys up), as it enters them;
- a doorway onto a wall-walk opens into its tower, not into the tower's stair well;
- on the ground's plan, every way out of a tower's middle meets a wall, and one within half a cell
  of its door meets a doorway.

## On the hex lattice

The castle stands on the game's hex lattice (cells 1.5 m apart), as a house does on its cells:

- **Each tower on a cell's centre.**  On the lattice a centre is (k √3/2, m/2), so the heading
  between two towers is atan2(dm, dk √3): a multiple of 30° exactly when dk or dm is 0, or dm is ±dk
  or ±3 dk — whole numbers, no tolerance.  A run along 0° is a whole number of cells (1.5 m), one
  along 30° a whole number of 2.598 m steps.  The keep's corner turrets stand where the keep puts
  them; they are no node of the graph.
- **The ground's plan on the edges.**  Every wall standing on the ground — a tower's ring, a stair's
  well, a curtain, the gatehouse's and the keep's walls — puts its surface on the lattice's edges
  (`hex_edge::edges_surface`): a ring is its circle, never a polygon of cells, and where two walls
  reach one edge the nearer surface owns it.  The doors at the ground open their edges
  (`apply_features` with the plan's open material; a doorway a storey up opens nothing there).
  This is the castle as the hex game reads it — movement, sight and sound on the cells — and the
  castle checks it as it is built (the last rule above).
- **The walk meets a round wall round.**  Each face `wall_quads` draws on an arc says which circle
  it stands for (`hex_edge::quad_bend`), and the walk meets that circle, not the 48 flat pieces it
  is drawn in (`hex_walk` arc stretches): along a tower's inside the body keeps exactly 0.2 from
  the wall.

## What draws each part

Operators only (COMPOSITION.md § operators); no castle shape is a constant in code.

| Part | Drawn by |
|---|---|
| a curtain wall | `hex_draw::ring_run` + `hex_edge::wall_quads`: a straight wall on the lattice heading between its two towers' centres, each face running on along it into the tower's wall to where it meets the tower's middle circle; its parapet the same, thinner |
| battlements | a parapet: `wall_quads` again, thinner, on the outer edge of the wall-walk or a tower's top, its crenels openings that reach its top (the top is left open over them) |
| a round tower | `wall_quads` on `hex_edge::surf_arc` (@FR-HE-Wall-Arc): a ring, its door an arched opening, each face knowing its circle (@FR-HE-Bend) |
| a tower's floors and roof | `hex_draw::slab_quads` over the ring's middle circle (48 corners, `ring_corners`) |
| the gatehouse | a block (`hex_draw::shell_of`) between two drum towers, its passage arched through the front and back walls (`feature_set_arch`), a chamber over it |
| the keep | a block of `storeys`, its floors slabs, battlements on top, a round turret at every corner |
| a tower's stair | `hex_draw::spiral_add` in a well (`wall_quads` on an arc) against the tower's wall opposite its door, from the ground to the roof at half a storey a turn, so every landing faces the tower's middle; a doorway at each floor and the roof; every floor opened over the well (`spiral_well`); the well rising over the roof under a cap, or as the watch turret with battlements where the tower has one |
| a doorway onto the walk | an arched opening in the tower's ring where the middle of each wall-walk reaching it meets the ring |
| a ring's seam | where its measure along the arc starts and ends: in the middle of the widest gap between its doorways, so none crosses it (`hex_draw::ring_seam`) |

**The walk stands on what is drawn** (`hex_walk::walk_floors`): every face facing up is a floor —
the ground, a tower's floor less its well, a sill, a tread, the wall-walk — and the stairs' slopes
(`spiral_height_at`) are climbed as a straight stair's are.  No level is declared beside the drawing.

**The stair view** (owner, 2026-12-04: a tight spiral at the walk's pace makes a player motion
sick).  While the body climbs or turns on a stair, the eye moves to a point fixed for that stair, in
its tower's room, looking at the newel square on and rising with the feet.  The well's front half
and the floors in front of the stair are cut away: they are a group of their own, scene3d's cut-away
for the actor never hidden.  The body is the hero's figure on the treads.  Standing still, the view is
the body's own again.

## Owed

1. **A door with its leaf in a round wall**: `hex_edge::feature_quads` and `feature_leaf` frame
   and hang a door on a straight wall only; a tower's door is an open arch for now.
2. **The stair view's cut**: it follows whole faces, so a floor's cut edge is ragged; a straight
   cut wants the faces split along the plane.  The figure's card is cut by the newel where it
   passes behind it.
3. **Loopholes** in the towers' and the curtain's faces, with the splay inside (a loophole on a
   straight wall exists: `FEAT_LOOPHOLE`).
4. **Buildings in the wards**: the great hall along the south curtain, the chapel, their roofs.
5. **The keep's inside**: its door a storey up, reached by a stair outside (a forebuilding), its
   floors' stairs.
6. **Pictures**: more of the tile sets' castle tiles — arrow slits (town:125) as real openings,
   the portcullis (dungeon:76–78) and arches (town:111–114), banners (dungeon:29), torches
   (world:1–11); timber for the towers' floors.

## Order of work

1. The plan walked at the ward's level: curtain walls with battlements, round towers with floors
   and battlements, the gatehouse, the keep.
2. The wall-walk reached and walked: stairs, doorways, the walk on what is drawn, the stair view
   (this slice).
3. Doors with leaves in round walls; loopholes.
4. The halls in the wards; the keep's inside.
5. Pictures.
