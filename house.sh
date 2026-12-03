#!/bin/sh
# The house review (LIBRARY_MOVE.md § The house review): one house of a place's hex version on flat
# ground, built by the libraries alone (hex_edge's walls, doors and windows; hex_roof's heights),
# walked through in first person.
#
#   ./house.sh              # house 8 of Orbury: two rooms, a door, four windows, a flat roof
#   ./house.sh 4            # another of Orbury's houses (0 .. 20)
#   ./house.sh 8 orbury     # a house of a place's hex version (levels/<place>.hex.json)
#   TW_GPU=gl ./house.sh    # through OpenGL on a Mac (Metal otherwise); TW_FULL=1 the whole screen
#   TW_EYE="70 -57 4.2 100 -5" ./house.sh   # stand there (x y eye-height yaw pitch), as a mark gives it
#
# W/S walk, A/D step aside, the arrows turn and look (or drag with the mouse), Shift hurries,
# Space flies (Q/E up and down, through walls), F4 marks into house-marks.txt, Esc ends.
set -eu
cd "$(dirname "$0")"
LOFT=${LOFT:-loft}
exec "$LOFT" --native --lib libs house.loft "$@"
