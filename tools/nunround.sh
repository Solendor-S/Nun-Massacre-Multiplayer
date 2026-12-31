#!/usr/bin/env bash
# nunround.sh: Play as Nun, one short round: swing, drag out of a bed, trap, gas/scream/lights, then the nun wins (survivor has 1 life).
cd "$(dirname "$0")"
set -- $(MODE=nunplayer NUNSLOT=1 RULES="1 shared spectate" ./mp2.sh 2>/dev/null | tail -1); H=$1; C=$2; sleep 6
hp(){ ./nm.sh $H lives | tail -1 | grep -o 'hp=[-0-9]*'; }
./nm.sh $H "tpraw 202 1.2 37" >/dev/null; ./nm.sh $C "nunplace 200.4 0.1 37 90 0" >/dev/null; sleep 1.2
echo "aim=$(./nm.sh $C nun | tail -1 | grep -o 'aim=[0-9]*') before $(hp)"; ./nm.sh $C "nunkey Mouse0" >/dev/null; sleep 1.5; echo "after swing $(hp)"
B="Bed (5)/Bed Offset Parent/bed interactable mesh"
./nm.sh $H "interact $B" | tail -1; sleep 4
HP=$(./nm.sh $H state | tail -1 | grep -o 'player=([^)]*)' | tr -d 'player=(),')
echo "hiding flag: $(./nm.sh $C state | tail -1 | cut -c1-60) at $HP"
./nm.sh $C "nunplace $(python -I -c "import sys; x,y,z=map(float,sys.argv[1:4]); print(x, y, z+1.6, 180, 40)" $HP)" >/dev/null; sleep 1; ./nm.sh $C "nunkey ${PULL:-Mouse1}" >/dev/null; sleep 3
for k in T G R F; do ./nm.sh $C "nunkey $k" >/dev/null; sleep 0.8; done
echo "traps on survivor's side: $(./nm.sh $H 'find NunMP Trap' | grep -vc '^>')"
./nm.sh $H die >/dev/null; sleep 2; echo "H $(./nm.sh $H lives | tail -1) | C $(./nm.sh $C lives | tail -1)"
for i in $(seq 1 40); do a=$(./nm.sh $H state); b=$(./nm.sh $C state); [[ $a == *Bootup* && $b == *Bootup* ]] && { echo "both back at the menu after ~${i}s, $(./nm.sh $C session | sed -n 2p)"; break; }; [ "$NM" = 116 ] || break; sleep 1; done
grep -ahE 'NunMP\].*(dragged|gas|scream|lights|trap|game over)|Exception' /c/Games/NunMassacre$NM-MP{,2}/BepInEx/LogOutput.log | sort | uniq -c
echo "$H $C"
