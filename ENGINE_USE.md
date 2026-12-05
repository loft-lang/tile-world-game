<!--
Copyright (c) 2026 Jurjen Stellingwerff
SPDX-License-Identifier: LGPL-3.0-or-later
-->

# What the libraries give, and what the game uses of it

The game is there for the engine and the libraries behind it (owner): does it run on any
device, does it run well there, does it show what they can do.  This page keeps the two lists
side by side for the drawing libraries, so that a feature already there is used and not built
again, and a thing the game builds itself is seen as a candidate for a library.  Add to it with
every change that touches a library call; each library's own API is in loft's
`doc/claude/LIBRARIES.md`.

## The GPU side (loft-libs-graphics)

| Library | What it gives | Used by the game | There, not used yet |
|---|---|---|---|
| `gpu` | A window or the whole screen, its keys, pointer, typed text and events; buffers, index lists, textures (put in place, RGB565, nearest, smaller copies), depth textures, targets to draw into; pipelines (triangles, lines, points; depth, blend, cull); a uniform block; passes that clear or keep; viewport and scissor; drawing plain, indexed and in copies; a frame captured or shown | The first-person view (`render3d.loft`): the whole-screen window and its keys, buffers replaced each frame, an atlas put in place and read nearest, two pipelines, one block, capture (`TW_FIRSTSHOT`).  The fixed view through `scene3d` | Index lists, copies (one card drawn many times), targets, smaller copies of a texture, scissor, lines and points, the pointer and typed text (the editor's panel needs both) |
| `gpu_metal`, `gpu_gl` | The backend: Metal on a Mac; OpenGL on Linux, a Mac, Android and in a page | Both (`TW_GPU=gl` asks for OpenGL on a Mac); a program's shaders carry a source for each | — |
| `gpu_host` | Opens a device on the backend the machine has, so a game names none | Not used: `main.loft` and the review pick the backend themselves | All of it, once it opens the whole screen on a named backend (`TW_GPU=gl`) and the views take a device rather than a backend's table |
| `gpu_paint` | Rectangles, images and sprites at pixel positions, blended; sprite sheets, also in a scene with depth | The first-person view's overlay: one image over the frame | Rectangles, sprites, sheets |
| `gpu_record` | A backend that draws nothing and writes down every call: a view's drawing tested with no display | Not used | A test of `render3d`'s frame on every machine |
| `scene3d` | A scene given once — tiles of faces by key, the cells' light, torches lit smoothly, actors as cards, an overlay with see-through pixels — drawn by the fixed camera or a free one, cut away in front of the hero, fitted into any window; pictures of any size in full colour (`add_image`, 0.7.0) or 16 x 16 RGB565 (`add_picture`) | The fixed view (`fixedview.loft`): tiles, light, torches, actors, the cut-away, the overlay, the fit.  The house review (`house.loft`): `add_picture` for the tile sets' tiles, `add_image` for a PNG stood as a solid (`TW_TILES`) | The free camera |

## The world side (loft-libs-world)

The full list of primitives is in [LIBRARY_MOVE.md § In the libraries](LIBRARY_MOVE.md).  Against
the game:

| Library | Used by the game | There, not used yet |
|---|---|---|
| `hex_field`, `hex_form`, `hex_shape`, `hex_ground`, `hex_place` | The hex town: cells, plans, boxes, the ground, turning and templates; a heading's direction (`box_cos`, `box_sin`); a point in an outline, paving and the hill a house faces (`sides_inside`, `ground_lay`, `ground_height_at`); the ground's cells drawn corner by corner (`ground_cell_corner`); a hex template's middle cell (`cells_middle`) | `hex_place`'s `Pose` (a posed body against the world) |
| `hex_draw` | Walls from cells, rooms and inner walls, openings, outlines; round walls (0.1.13): the castle's curtains run into its towers on the lattice headings (`ring_run`), its rings' corners and seams (`ring_corners`, `ring_seam`), the hoverbike's rim a shell round its rotors (`shell_of_rings`, `shell_outline`); the castle's stairs, a spiral round a newel in each tower (`spiral_add`, the walk on its slope `spiral_height_at`, a doorway at each landing `spiral_landing`, the floors opened `spiral_well`) | The building drawn in one call (`housedraw`) |
| `hex_roof` | The village's block houses: a `RoofFit` ridge, `roof_eval` for every height of the roof, the door's gable and the chimney's foot (`faces3d.loft` `lib_house`); the house review's flat roofs (`house.loft`); the hoverbike's deck and underside, each less a hole round every duct, cut side by side and at any scale (`roof_plane_faces`, 0.1.13) | The hex town's and the walk-in houses' roofs, still by hand; cone, dome, hip |
| `hex_edge` | The village's block houses: a surface a wall, a material's height, a door and windows as features; the house review (`house.loft`): every wall, door and window as quads (`wall_quads`, `feature_quads`, 0.2.10); a tile or a PNG stood as a solid from its alpha, a soft edge a slope (`tile_add`, `TW_TILES`); the castle (`castle.loft`, CASTLE.md): round towers and turrets as walls on an arc (`surf_arc` + `wall_quads`), battlements as parapets whose crenels reach their top; the castle (`castle.loft`) on the lattice: its towers on cells' centres, its ground walls on the edges (`edges_surface`, `apply_features` with a unit and a foot), each round wall's faces knowing their circle (`quad_bend`); the hoverbike (`vehicle.loft`, VEHICLE.md): its ducts as rings, hubs, blades and struts from `prism_add` and `run_add`, its cap from `face_add` bands, all drawn and composed at any scale (@FR-HE-Scale, 0.2.13), and parked in front of a house by `quads_place`; the field's and the marble hill's fences, a surface each (`edges_surface`); a block house's chimney (`prism_add`) | Junctions, collision on arcs; the hex town's walls |
| `tile_world` | The square world: its cells, edges, stacks and layers; a template laid a cell at a time from the shape the deal lists (`lay_cell`, `lay_stack`, 0.14.4), turned and mirrored (`stamp_spot`, `turned_side`, `turned_slant`); a level's box (`stamp_box`) | — |
| `hex_walk` | The house review's walk: walls, doorway ease, door leaves, ladders, the head; the castle stood on what is drawn (`walk_floors` + `walk_floor`: every face facing up — a floor, a wall's top, a sill, a tread); a round wall met round (arc stretches from `quad_bend`); every face that stands is a wall, the walker saying which stop it (@FR-HW-Stand, 0.1.2); the hoverbike's deck, cockpit and seat, its floors with a seam and cells at its scale | The houses still read their storeys (`feet_at`) |
| `hex_body` | The house review's door leaves, each on a joint; the hoverbike's cap on its hinge, posed through `rig_world_frame3` + `frame_point` (`vehicle.loft`, VEHICLE.md) | Wheels; the lift and the raft (owner) |
| `hex_fit`, `hex_recover`, `hex_terrain`, `hex_world` | Not fetched | Authoring checks, a model rebuilt from the field, the overland, chunks saved |

## The asset side (loft-libs-assets)

| Library | Used by the game | There, not used yet |
|---|---|---|
| `glb` | The hoverbike's driver (`vehicle.loft` `driver_add`, VEHICLE.md § The driver): a skinned figure read with its joints (`load_rig_glb`), posed by the file's turns (`pose_glb`, 0.1.10), its triangles drawn as `hex_edge` quads | A scene with its parts apart (`load_scene_glb`), `joint_glb` (where a joint stands), the writers (`save_glb`, `save_scene_glb`: a level's faces out to Blender) |
| `mesh3d` | The posed figure's vertices and triangles, and the turns' axes | Its scene, materials, cameras and lights |

## What the game builds itself, that a library could hold

| In the game | Where | What a library would need |
|---|---|---|
| A tile world's cells as 3D faces: floors, walls, stairs, slanted cells, pitched roofs, the village's block houses with their roofs, fences as panels, cards two tiles tall | `faces3d.loft` | Owner: houses and fences belong on the library side.  The faces are the world's (`tile_world`), so the builder's home is beside it; the pictures come from the game's theme |
| An overlay picture with see-through pixels put into a texture | `render3d.loft` `overlay_picture` | `gpu`'s `put_rgb565` takes every pixel as opaque; `scene3d` already keeps a see-through value for its own overlay |
| A frame written to a file from any spot (`TW_HERO`, `TW_YAW`, `TW_FIRSTSHOT`, `TW_FIXEDSHOT`) | `main.loft` | A game's "look at a frame without a screen" as one call |
| The window's keys as the game's input in each view | `main.loft` | One input contract from the host, whichever window is the game's |

## Where it was run

| Machine | First-person view | Fixed view |
|---|---|---|
| A Mac, Metal | Run: the demo village and Orbury, compared with OpenGL (1 pixel of 1.9 million differs) | Run |
| A Mac, OpenGL | Run | Run |
| A browser page | Not run since the view moved to `gpu` | Not shown in a page |
| Linux, Android | Not run | Not run |
| The Tanmatsu (the CPU's `raster3d`) | Not its view | Not run since the houses, trees and fences changed |
