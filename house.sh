#!/bin/sh
# The house review (LIBRARY_MOVE.md § The house review): one house of a place's hex version on
# its ground, its shell built by the libraries alone (hex_edge's walls, doors and windows; hex_roof's
# heights), with the game played in it: the place as a town on the new rules, this house alone,
# its inside the town's own map — what stands there, who lives there — moved by the rules.
#
#   ./house.sh              # house 8 of Orbury: two rooms, a door, four windows, a flat roof
#   ./house.sh 4            # another of Orbury's houses (0 .. 20)
#   ./house.sh 8 orbury     # a house of a place's hex version (levels/<place>.hex.json)
#   ./house.sh 8 orbury flat   # on flat ground; the default is a hill rising behind the house
#   TW_GPU=gl ./house.sh    # through OpenGL on a Mac (Metal otherwise); TW_FULL=1 the whole screen
#   TW_EYE="70 -57 4.2 100" ./house.sh   # stand there (x y eye-height yaw), as a mark gives it
#   TW_PLAIN=1 ./house.sh   # the house alone: the review's own rooms, nothing of the game in it
#
# The game's first-person keys: W/up walk forward, S/down back, A/left and D/right turn; walking
# into a thing pushes it, Q takes what is before the hero and puts it down, E swings.  F2 opens
# the game's editor on the place, seen from behind its cursor: W/A/S/D step the cursor, Q/E turn
# the eye, Tab walks the palette (1-9 its groups), Space paints, Backspace erases, a
# click sets the cursor on the tile under the pointer, Ctrl+Z undoes, Ctrl+S saves the place
# as edited to levels/<place>.json; F2 or P plays the place as edited, the hero where it stood.  Space flies (Q/E up and
# down, through walls), Esc ends.  PageDown shows the next house of the place and PageUp the one
# before, in the same window (in the editor they are its own: a layer up, a layer down); the
# place is read again from its file, so edits not saved are dropped — the first press says so,
# the second does it.  F4 marks the place under the mouse pointer (or the cross in the
# middle): a red pin there, and a MARK line saying what it is, in the play log
# (logs/house-<date>.log) and house-marks.txt; F9 echoes the log on the terminal.
#
# With no hand: TW_EDIT="choose=tar_barrel paint" makes those edits first (the words of
# game::edit, the cursor on the middle of the house; TW_EDITING=1 stays in the editor),
# TW_HOLD="w 900,d 400" holds keys one after another (152 and 151: PageDown and PageUp), TW_HOUSESHOT=<file.png> writes the frame;
# the run then says what the game holds of the house (@hero, @thing, @figure, @way, @fit).
#
# The libraries are the registry's (loft.toml).  TW_LIBS=<dir> puts a directory of newer copies
# before them, e.g. of loft-libs-world's main:
#   git -C ../loft-libs-world archive origin/main hex_draw hex_edge hex_roof hex_ground hex_way | tar -x -C <dir>
set -eu
cd "$(dirname "$0")"
LOFT=${LOFT:-loft}
# the play log, as ./play-log.sh keeps the game's: every key, and each F4 mark with what it points at
mkdir -p logs
TW_LOG=${TW_LOG:-logs/house-$(date +%Y%m%d-%H%M%S).log}
export TW_LOG
echo "play log: $TW_LOG"
if [ -n "${TW_LIBS:-}" ]; then
  exec "$LOFT" --native --lib "$TW_LIBS" house.loft "$@"
fi
exec "$LOFT" --native house.loft "$@"
