#!/bin/sh
# The house review (LIBRARY_MOVE.md § The house review): one house of a place's hex version on flat
# ground, built by the libraries alone (hex_edge's walls, doors and windows; hex_roof's heights),
# walked through in first person.
#
#   ./house.sh              # house 8 of Orbury: two rooms, a door, four windows, a flat roof
#   ./house.sh 4            # another of Orbury's houses (0 .. 20)
#   ./house.sh 8 orbury     # a house of a place's hex version (levels/<place>.hex.json)
#   ./house.sh 8 orbury flat   # on flat ground; the default is a hill rising behind the house
#   ./house.sh vehicle      # house 8 with dryopea's hoverbike parked in front (VEHICLE.md), walked round;
#                           # `vehicle 4 orbury flat` parks it at that house; TW_SCALE=0.25 draws it a quarter the size,
#                           # TW_CANOPY=0.3 starts its cap open (Q on it opens and shuts it)
#   TW_GPU=gl ./house.sh    # through OpenGL on a Mac (Metal otherwise); TW_FULL=1 the whole screen
#   TW_EYE="70 -57 4.2 100" ./house.sh   # stand there (x y eye-height yaw), as a mark gives it
#   TW_PATH="2.9,2.9 1,1" ./house.sh castle   # walk to those points in turn with no hand: the feet
#                                       # at each, or where it stuck (a climb checked)
#   TW_HOLD="w 1500" ./house.sh   # hold ONE key that many ms, say where the body ended, and close;
#                                 # any other form is no hold: the window stays until closed
#   TW_RECORD=walk.tape ./house.sh   # every frame's keys, pointer and time written to walk.tape (libs/replay)
#   TW_REPLAY=walk.tape ./house.sh   # played back exactly, frame times and all, then the hand again;
#                                    # TW_REPLAY_END=quit says where the body ended and closes, as TW_HOLD does
#
# The game's first-person keys: W/up walk forward, S/down back, A/left and D/right turn; the mouse
# looks round, turning the body too once the head is turned as far as a neck goes.  Walking into
# a door pushes it open; Q with the eye on it close by pulls it.  Space
# flies (Q/E up and down, through walls), Esc ends.  F4 marks the place under the cross in the
# middle: a red pin there, and a MARK line saying what it is, in the play log
# (logs/house-<date>.log) and house-marks.txt; F9 echoes the log on the terminal.
# libs/ (not committed) holds the libraries newer than the registry's: hex_draw, hex_edge, hex_roof,
# hex_ground, hex_way, hex_body and tile_world from loft-libs-world's main (replay from loft-libs-game's), e.g.
#   git -C ../loft-libs-world archive origin/main hex_draw hex_edge hex_roof hex_ground hex_way hex_body tile_world | tar -x -C libs
set -eu
cd "$(dirname "$0")"
LOFT=${LOFT:-loft}
# the play log, as ./play-log.sh keeps the game's: every key, and each F4 mark with what it points at
mkdir -p logs
TW_LOG=${TW_LOG:-logs/house-$(date +%Y%m%d-%H%M%S).log}
export TW_LOG
echo "play log: $TW_LOG"
exec "$LOFT" --native --lib libs house.loft "$@"
