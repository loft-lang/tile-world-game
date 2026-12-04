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
| `towers` | each `name`, `at` (x east, y north, metres), `radius` (outer), `door` (the heading, degrees anticlockwise from east, of its door at the ward's level), `turret` (a watch turret's radius on top, 0 none) |
| `gatehouse` | its passage's `at`, `facing` (the way out, degrees), `width` and `depth` (outside), the two drum towers it stands between (`drums`, tower names), the gate's width and height |
| `keep` | `at` (its middle), `size`, `storeys`, its `door` side, a `turret` on every corner |
| `curtain` | the runs: pairs of node names; the castle's inside is the side the towers' middle lies on |
| `cross` | runs inside the castle (the wall between the wards), each with a `gate` and the side its battlements face |
| `measures` | the curtain's thickness and wall-walk height, the towers' wall and storeys, the battlements (parapet thickness and height, merlon and crenel width, the crenel's sill over the walk) |

**The 30° rule** is checked when the file is read: a run whose heading between its two nodes is
not a multiple of 30° (within 0.05°) is named and the castle is not built.

## What draws each part

Operators only (COMPOSITION.md § operators); no castle shape is a constant in code.

| Part | Drawn by |
|---|---|
| a curtain wall | `hex_edge::wall_quads` on a straight surface between its two towers' centres, each side running into the tower's wall to where it meets the tower's middle circle |
| battlements | a parapet: `wall_quads` again, thinner, on the outer edge of the wall-walk or a tower's top, its crenels openings that reach its top (the top is left open over them) |
| a round tower | `wall_quads` on `hex_edge::surf_arc` (@FR-HE-Wall-Arc): a ring, its door an arched opening |
| a tower's floors and roof | `hex_draw::slab_quads` over the ring's middle circle (48 corners) |
| the gatehouse | a block (`hex_draw::shell_of`) between two drum towers, its passage arched through the front and back walls (`feature_set_arch`), a chamber over it |
| the keep | a block of `storeys`, its floors slabs, battlements on top, a round turret at every corner |

## Owed

1. **A door with its leaf in a round wall**: `hex_edge::feature_quads` and `feature_leaf` frame
   and hang a door on a straight wall only; a tower's door is an open arch for now.
2. **The wall-walk walked**: a stair up a tower (a spiral, `hex_draw::stair_kind` along an arc),
   a door from the tower onto the walk, and the walk's levels where the body stands
   (`feet_at` reads one house's storeys).
3. **Loopholes** in the towers' and the curtain's faces, with the splay inside (a loophole on a
   straight wall exists: `FEAT_LOOPHOLE`).
4. **Buildings in the wards**: the great hall along the south curtain, the chapel, their roofs.
5. **The keep's inside**: its door a storey up, reached by a stair outside (a forebuilding), its
   floors' stairs.
6. **Pictures**: stone as standard PNGs, a material each (wall, battlement, floor).

## Order of work

1. The plan walked at the ward's level: curtain walls with battlements, round towers with floors
   and battlements, the gatehouse, the keep (this slice).
2. Doors in round walls; loopholes.
3. The wall-walk reached and walked.
4. The halls in the wards; the keep's inside.
5. Pictures.
