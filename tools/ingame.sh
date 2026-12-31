#!/usr/bin/env bash
# ingame.sh <pid>: wait until the game scene is loaded and the player exists (max 60 s).
cd "$(dirname "$0")"
for i in $(seq 1 60); do
  ./nm.sh "$1" state | grep -q 'scene=Nun scene.*player=(' && { sleep 3; exit 0; }
  sleep 1
done
echo "game scene not reached ($1)" >&2; exit 1
