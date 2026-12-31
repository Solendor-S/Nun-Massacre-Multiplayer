#!/usr/bin/env bash
# Kill running game instances, build+deploy plugin, launch N windowed instances (default 1). Prints PIDs.
# Instance 1 runs from NunMassacre-MP, instance 2 from NunMassacre-MP2: two games must not share a BepInEx folder.
cd "$(dirname "$0")/.."
# NM=116 -> the 1.1.6 port (its own project + lab copies)
LAB=/c/Games/NunMassacre$NM-MP; SRC=src$NM
n="${1:-1}"
for p in $(tools/gamepids.sh); do um win kill "$p" >/dev/null 2>&1; done
sleep 2
B=$(cd $SRC && "/c/Program Files/dotnet/dotnet.exe" build -c Release 2>&1 | grep -E " error |Build succeeded" | sort -u); echo "$B" >&2; echo "$B" | grep -q " error " && { echo "BUILD FAILED" >&2; exit 1; }
mkdir -p ${LAB}2/BepInEx/plugins/NunMP
cp -r $LAB/BepInEx/plugins/NunMP/. ${LAB}2/BepInEx/plugins/NunMP/
for i in $(seq 1 "$n"); do
  d=$LAB; [ "$i" = 2 ] && d=${LAB}2
  rm -f "$d"/BepInEx/nunmp_out_* "$d"/BepInEx/nunmp_cmd_*
  "$d/Nun Massacre.exe" -screen-fullscreen 0 -screen-width 1280 -screen-height 720 -logFile "$(cygpath -w "$d")\\player.log" >/dev/null 2>&1 &
  sleep 3
done
[ "$NM" = 116 ] && powershell -NoProfile -ExecutionPolicy Bypass -File tools/pressplay.ps1 $(tools/gamepids.sh) >&2
# ready = each instance's bridge has written its marker file
for t in $(seq 1 60); do
  [ "$(ls $LAB/BepInEx/nunmp_out_* ${LAB}2/BepInEx/nunmp_out_* 2>/dev/null | wc -l)" -ge "$n" ] && break; sleep 0.5
done
tools/gamepids.sh
