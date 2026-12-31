#!/usr/bin/env bash
# package.sh: build the friend zip -> NunMassacreMP/dist/NunMP-<ver>.zip (no game files, no UnityExplorer, no PDM export)
# NM=116 package.sh -> dist/NunMP-<ver>-for-1.1.6.zip (32-bit BepInEx, net35 libs)
set -e
cd "$(dirname "$0")/.."
VER=$(grep -o 'Version = "[0-9.]*"' src/Net/Session.cs | grep -o '[0-9.]*')
if [ "$NM" = 116 ]; then
  NAME=NunMP-$VER-for-1.1.6; SRC=src116; TFM=net35; ARCH=x86; STEAM=steam_api.dll; README=README116.txt
else
  NAME=NunMP-$VER; SRC=src; TFM=net48; ARCH=x64; STEAM=steam_api64.dll; README=README.txt
fi
B=$(cd $SRC && "/c/Program Files/dotnet/dotnet.exe" build -c Release 2>&1 | grep -E ' error |Build succeeded' | sort -u); echo "$B"; echo "$B" | grep -q 'Build succeeded'
OUT=dist/$NAME; rm -rf "$OUT"; mkdir -p "$OUT/game/BepInEx/plugins/NunMP" "$OUT/game/BepInEx/core"
BEP="${BEPINEX_DIR:-.cache/bepinex$NM}"   # BepInEx 5.4.23.6, downloaded once
[ -d "$BEP" ] || { mkdir -p "$BEP" && curl -sfL -o "$BEP.zip" https://github.com/BepInEx/BepInEx/releases/download/v5.4.23.6/BepInEx_win_${ARCH}_5.4.23.6.zip && unzip -q "$BEP.zip" -d "$BEP"; }
cp -r "$BEP/." "$OUT/game/"
cp $SRC/bin/Release/$TFM/NunMP.dll $SRC/lib/Steamworks.NET.dll $SRC/lib/Concentus.dll $SRC/lib/$STEAM "$OUT/game/BepInEx/plugins/NunMP/"
cp tools/concentus/LICENSE "$OUT/game/BepInEx/plugins/NunMP/Concentus-LICENSE.txt"
cp dist-src/install.bat dist-src/install.ps1 tools/pdm_export.py "$OUT/"; cp dist-src/$README "$OUT/README.txt"
if [ "$NM" = 116 ]; then   # this Unity finds native dlls only in Data/Mono, and only if they were there at startup
  mkdir -p "$OUT/game/Nun Massacre_Data/Mono"; cp $SRC/lib/$STEAM "$OUT/game/Nun Massacre_Data/Mono/"
  sed -i -E 's/^\$expected = .*/$expected = "9D47A41C1A8680A093A098A0BB459AF67007D73F"; $build = "Nun Massacre 1.1.6"/' "$OUT/install.ps1"
  grep -q 9D47A41C "$OUT/install.ps1"
fi
# python zipfile: PS 5.1 Compress-Archive writes backslash paths that non-Explorer unzippers mangle
(cd dist && rm -f "$NAME.zip" && python -I -c "import shutil,sys; shutil.make_archive(sys.argv[1], 'zip', sys.argv[1])" "$NAME")
ls -la "dist/$NAME.zip"; find "$OUT" -type f | sed "s#$OUT/##"
