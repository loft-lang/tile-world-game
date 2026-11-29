# Handoff from the loft stream — what changed for the game, and what is the game's to do

Written 2026-11-15 by the agent that builds loft and its libraries, for the agent that builds
this game.  It was read against this repo at `0a3829a` and changes no other file here.  The
loft side's own record is `doc/claude/plans/209-platform-agnostic-games/` in the loft repo
(`GPU_LAYER.md` the plan, `API_GPU.md` the GPU boundary).

## The short of it

> **2026-12 update:** All four items below are now landed in this repository.  All 26 upstream
> libraries are published in the registry and declared in `loft.toml` (`fetch-libs.sh` is retired),
> all November `loft#` defects (`#2507`–`#2510`, `#2492`) are closed on `main` with their
> workarounds unwound, and `render3d.loft` + `fixedview.loft` draw through `gpu` and `gpu_host`
> (step L8, verified headlessly on `gpu_record` in `checks/view3d.loft`).

1. **The libraries the game pins are on `main` (and now published to the registry).**  `loft.toml`
   declares them directly (`loft install`).
2. **The game plays on a Mac** as a shipped native program, in 2D, and its first-person view
   draws there in a window of its own.  Two lines in `render3d.loft` turn that on (below).
3. **The four loft defects this game met are fixed and closed on `main`.**
   Their workarounds have been unwound.
4. **The GPU layer (`gpu`, `gpu_host`, `gpu_gl`, `gpu_metal`, `gpu_vulkan`, `gpu_record`, `scene3d`) is published and adopted.**
   Both `fixedview.loft` and `render3d.loft` draw through it.

## 1. The libraries on `main`

| Library | Repo | What `main` now has | Pull request |
|---|---|---|---|
| `screen` 0.2.1 | loft-libs-game | The branch `tuxedo-screen-esp-present`, a window on macOS, and `screen::program_keys()` | #32, #33 |
| `audio` | loft-libs-game | The branch `tuxedo-screen-esp-present` | #32 |
| `tiles` 0.7.0 | loft-libs-graphics | The branch `tuxedo-native-pixels`: the camera and the display surfaces | #81 |

The two branches still exist and GitHub shows them "ahead" of `main`; that is the squash
merge, their content is in `main`.

**For the game to do:** in `fetch-libs.sh`, name `main` for `audio`, `screen` and `tiles`,
then run the tests.  Measured on the loft side with this game at `dc27cf0` and the merged
libraries: 480 tests in 52 files pass on the interpreter and on the C backend.  It was not
measured again at `0a3829a`.

None of these versions is published to the registry yet.  The game fetches by branch, so that
does not hold it up.

## 2. The game on a Mac

Measured on an M3 Max with the game at `dc27cf0`, built `--native-c --ship`:

| What | Result |
|---|---|
| The 2D game in `screen`'s window, 832 x 640 | plays; draw 2.4 ms, copy 0.1 ms, show 3.0 ms a frame |
| The first-person view in its own 960 x 720 window | draws the same picture from a `--native-c` and a `--ship` build; 6.3 to 6.9 ms a frame |
| 25 seconds standing still, each | no slow frame (over 50 ms) in the play log |

**For the game to do**, to have the first-person view on a desktop until the GPU layer gives
it one window with the frame (the owner's choice, 2026-11-15):

- **`render3d::toggle`** (the line `if !v.on && !tiles::on_display(g.surface) { return false; }`):
  let the view come on where the frame is a page's **or** where `screen::program_keys()` is
  true.  That call answers true where `keys()` reads the program's keys whichever of its
  windows is in front (macOS) and false where each window has its own (X11).  On X11 the gate
  stays shut: the view's window would take the keys.
- **`render3d::draw`**: after the view is drawn, call `gl.win.swap()` where the frame is not a
  page's (`!tiles::on_display(g.surface)`).  In a page `swap` hands the browser a frame, which
  `screen::poll` already does.

In this form the hearts and the note (`overlay`) show in the 2D window, not over the view.

**Two more things a shipped build needs:**

- A shipped program reads its files beside the executable, not in the working directory.
  Build with `--out` into the game's folder, or copy the executable there.
- It needs `libloft_net.dylib` (the `web` library's component, `make components` in loft)
  beside it.

**Still open, and the game's:** a scripted run in a window.  `TW_MOVES` plays only into a
picture (`TW_SHOT`).  The loft plan times the game with a scripted run (its steps P5 and M4),
so a `TW_MOVES` that replays into the open window, with the play log on, is what lets the Mac's
GL and Metal be compared on the same walk.

## 3. The loft defects this game met (all closed on `main`)

All five issues below are merged and closed on `main`, and the game's workarounds are unwound:

| Issue | What it was | Resolution in this repo |
|---|---|---|
| loft#2507 | On the interpreter, a library's function reached another loaded library's of the same name | Closed on `main`; `raster3d` keeps `new_scene` as its API |
| loft#2510 | The same cause seen from natives: `tiles::clear` ran `tile_world`'s `clear`, and `checks/game.loft` aborted with `--interpret` | Closed on `main`; `tiles::clear` restored in `tools/scene3d.loft` and `fixedview.loft` |
| loft#2509 | A name bound in an inner loop and bound again after it was "Unknown variable 'd#b0'" | Closed on `main`; inner loop names restored in `render3d.loft` |
| loft#2508 | Narrow C arguments past the eighth arrived scrambled under the interpreter on Apple silicon (met through `tl_draw_ground`) | Closed on `main` |
| loft#2492 | A capturing lambda stored in a collection gave a wrong answer | Closed on `main` |

## 4. The GPU layer (`gpu` + `gpu_host`, step L8 complete)

The owner ruled (2026-11-15) that games and `stage` build against one GPU library that depends
on no graphics stack, with each stack a library beneath it: OpenGL and WebGL2, Metal, Vulkan,
later a console's.  A game never names a backend; a host package asks each in turn.

`gpu`, `gpu_gl`, `gpu_metal`, `gpu_vulkan`, `gpu_record`, `gpu_host`, and `scene3d` are now
published in `loft-lang/registry`, and `render3d.loft`, `fixedview.loft`, and `main.loft` are
ported onto `gpu` + `gpu_host` (step L8):

- **The shader pair is one `gpu::ShaderProgram` declaration**: the three inputs (position, shade,
  texture coordinate), one uniform block, one texture slot, and the shader text per backend
  (`"glsl-330"`, `"msl"`, `"spirv"`, `"record"`).
- **Uniforms are set as one block, not by name.**  The block holds `[MAT4, F4, F1, F4]` (`eye`
  and `fogc` padded to four floats).
- **Render state belongs to two pipelines** (`DEPTH_TEST_WRITE` for the world and `DEPTH_OFF` for
  the hand).
- **The atlas texture is passed by slot** in each pass (`[gl.atlas]`).
- **`gpu_record` verifies the view headlessly** in `checks/view3d.loft` with no window and no GPU.

## 5. `lib/raster3d`

The fixed camera's engine is C in this repo, with loft bindings, which fits the owner's rule
that the engine side is C and loft describes the scene.  Proving it here first is the right
order.  Libraries are the loft stream's to build and publish, so when its API has settled,
say so in HANDOFF.md: it then moves to a library repo with its tests, and the game fetches it
like the others.

Two things from the loft side that bear on it:

- The frame tier (`tiles`, the CPU) is the floor every game is held to, and the plan's
  recommendation is that the Tanmatsu's renderer stays there and does not go under `gpu`.
  The owner has not ruled on that yet.
- A wasm build's C library formats no floating-point number in `printf` (`%g` prints as
  itself).  Met in `gpu_record`; it applies to any C that logs a float and is built for a
  page.

## How to report a gap

A loft or library defect is a GitHub issue on `loft-lang/loft` with the smallest program that
shows it, run on the interpreter and on the C backend, and the loft version it was measured
on.  There is no `hit-by:` label for this game yet, so say "found in tile-world-game" in the
body.  This stream builds and fixes; the game reports, and keeps its workaround until the fix
is in a loft it runs.
