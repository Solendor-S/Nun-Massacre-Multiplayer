using System;
using System.IO;
using System.Linq;
using GrannyClone;
using NunMP.Net;
using UnityEngine;

// C# 7 tuples on the .NET 3.5 runtime: the compiler only needs these types to exist.
namespace System
{
    public struct ValueTuple<T1, T2> { public T1 Item1; public T2 Item2; public ValueTuple(T1 a, T2 b) { Item1 = a; Item2 = b; } }
    public struct ValueTuple<T1, T2, T3> { public T1 Item1; public T2 Item2; public T3 Item3; public ValueTuple(T1 a, T2 b, T3 c) { Item1 = a; Item2 = b; Item3 = c; } }
}
namespace System.Runtime.CompilerServices
{
    [AttributeUsage(AttributeTargets.All)]
    public sealed class TupleElementNamesAttribute : Attribute { public TupleElementNamesAttribute(string[] names) { } }
}

namespace NunMP
{
    // Nun Massacre 1.1.6 (Oct 2018, Unity 2017.3 x86): twin of src/Compat.cs. No difficulty, scenarios, skins or
    // item randomiser in this build; lives are ours (LivesSystem.cs).
    public static class Variant
    {
        public const string Tag = " (for 1.1.6)";
        public const string SteamDll = "steam_api.dll";
        public const string PuzzleRoot = "Scripted Stuff new";
        public const string VhsCam = "Global/Cameras/Vhs Damage Cam Fsm";
        public const string LocalOnly = "Global/\\d+Cameras|Cutscenes|Ending [Tt]rigger|END Lid";
        public static readonly string[] MenuPath = { "Main/Skip" };
        public static readonly (byte id, string label)[] NunSkins = { };

        public static void Init() => LivesSystem.Init();

        // This Unity's Mono resolves DllImport only from <Game>_Data/Mono (a preloaded module is not enough).
        public static void LoadSteamDll(string path)
        {
            var dst = Path.Combine(Path.Combine(Application.dataPath, "Mono"), SteamDll);
            if (!File.Exists(dst) || new FileInfo(dst).Length != new FileInfo(path).Length) File.Copy(path, dst, true);
        }

        public static void WriteSettings(BinaryWriter w) { }
        public static void ReadSettings(BinaryReader r) { }
        public static string Settings => "1.1.6";
        public static void SetNunSkin(byte id) { }
        public static string SkinName => "Nun";

        public static void HookFlashlight(Action<bool> h) { } // no flashlight item in this build

        public static fpsHealth Health(this pReferences r) => r ? ((Component)r).GetComponent<fpsHealth>() : null;
        public static bool isAlive(this fpsHealth h) => h.HealthMeter > 0f;
        public static void GameOver(this fpsHealth h) => LivesSystem.VanillaDeath(h);
        public static bool CheckIfPlayerCrouching(this FirstPersonController f) => f.IsCrouching;
        public static bool IsMoving(this MoveInteractable m) => m.InteractionString == m.movingStr;
        public static bool CanTake(this ItemInteractable i) => true;
        public static void ChangeStamina(this pStamina s, float v) => s.Meter = v;

        public static void PlayOutro() { if (LivesSystem.instance) LivesSystem.instance.Outro(); }
    }
}
