#!/usr/bin/env bash
# build_libs116.sh: .NET 3.5 / 32-bit builds of Steamworks.NET + Concentus for the 1.1.6 port -> src116/lib
# (Nun Massacre 1.1.6 = Unity 2017.3 x86 on the old Mono 2.0 runtime, so the net48/x64 libs of the Definitive build can't load.)
set -e
cd "$(dirname "$0")/.."; OUT="$PWD/src116/lib"; W="${WORK:-$PWD/.cache/libs116}"; mkdir -p "$W" "$OUT"; cd "$W"
DOTNET="/c/Program Files/dotnet/dotnet.exe"
rm -rf sw co
git clone -q -c advice.detachedHead=false --depth 1 -b 2025.164.1 https://github.com/rlabrecque/Steamworks.NET sw &
git clone -q -c advice.detachedHead=false --depth 1 -b "v1.2-c#" https://github.com/lostromb/concentus co & wait
# generic Marshal helpers are .NET 4.5.1+
R=sw/com.rlabrecque.steamworks.net/Runtime
grep -rlE 'Marshal\.(SizeOf|PtrToStructure)<' $R | xargs sed -i -E \
  -e 's/Marshal\.SizeOf<([A-Za-z_]+)>\(\)/Marshal.SizeOf(typeof(\1))/g' \
  -e 's/m_Func\(Marshal\.PtrToStructure<T>\(pvParam\)/m_Func((T)Marshal.PtrToStructure(pvParam, typeof(T))/' \
  -e 's/Marshal\.PtrToStructure<([A-Za-z_]+)>\((.*)\);$/(\1)Marshal.PtrToStructure(\2, typeof(\1));/' \
  -e 's/Marshal\.PtrToStructure<([A-Za-z_]+)>\((.*)\);(\s*)$/(\1)Marshal.PtrToStructure(\2, typeof(\1));\3/'
# this Mono probes <Game>_Data/Mono for the literal name and never appends .dll
sed -i 's/NativeLibraryName = "steam_api"/NativeLibraryName = "steam_api.dll"/' $R/autogen/NativeMethods.cs
# no Tasks / AggressiveInlining / ThreadLocal in 3.5
find co/CSharp/Concentus -name '*.cs' | xargs sed -i -E \
  -e 's/Debug\.WriteLine\(("[^"]*[{][^;]*)\);/Debug.WriteLine(string.Format(\1));/' -e '/using System\.Threading\.Tasks;/d' -e 's/\[MethodImpl\(MethodImplOptions\.AggressiveInlining\)\]//' \
  -e 's/private static ThreadLocal<int\[\]> fstrides = .*/[System.ThreadStatic] private static int[] fstridesTls;/' \
  -e 's/int\[\] fstride = fstrides\.Value;/int[] fstride = fstridesTls ?? (fstridesTls = new int[MAXFACTORS]);/'
mk() { mkdir -p "$1"; cat > "$1/$2.csproj" <<X
<Project Sdk="Microsoft.NET.Sdk"><PropertyGroup><TargetFramework>net35</TargetFramework><AssemblyName>$2</AssemblyName><LangVersion>latest</LangVersion><AllowUnsafeBlocks>true</AllowUnsafeBlocks><EnableDefaultCompileItems>false</EnableDefaultCompileItems><GenerateAssemblyInfo>false</GenerateAssemblyInfo><DebugType>none</DebugType><Deterministic>true</Deterministic><NoWarn>\$(NoWarn);CS1591;CS0162;CS0168;CS0219;CS0414</NoWarn><DefineConstants>$4</DefineConstants></PropertyGroup>
<ItemGroup><Compile Include="$3/**/*.cs" Exclude="$3/**/obj/**;$3/**/bin/**"/><PackageReference Include="Microsoft.NETFramework.ReferenceAssemblies" Version="1.0.3" PrivateAssets="all"/></ItemGroup></Project>
X
}
mk b_sw Steamworks.NET "../$R" "STEAMWORKS_WIN;STEAMWORKS_X86"
mk b_co Concentus "../co/CSharp/Concentus" "PARITY"
for b in b_sw b_co; do (cd $b; "$DOTNET" build -c Release 2>&1 </dev/null | grep -E ' error |Build succeeded' | sort -u | head -8) & done; wait
cp b_sw/bin/Release/net35/Steamworks.NET.dll b_co/bin/Release/net35/Concentus.dll sw/com.rlabrecque.steamworks.net/Plugins/steam_api.dll "$OUT/"
ls -la "$OUT"
