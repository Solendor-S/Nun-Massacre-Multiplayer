#if !NM116
using System.IO;
using GrannyClone;
using HarmonyLib;
using NunMP.Net;
using UnityEngine;

namespace NunMP
{
    // Everything that differs between game builds. This file = Definitive Edition 2022.06.08.
    // The 1.1.6 twin is src116/Compat116.cs; both expose the same members, the rest of src/ is shared.
    public static class Variant
    {
        public const string Tag = "";                                     // shown in the F2 panel title
        public const string SteamDll = "steam_api64.dll";
        public const string PuzzleRoot = "Scripted Main Game OFF";        // scene root holding the real items
        public const string VhsCam = "Global/Video_Cameras/Vhs Damage Cam Fsm";
        public const string LocalOnly = "Video_Cameras|Ending";                  // extra path patterns that are never replicated
        public static readonly string[] MenuPath = { "Main/GoToPlaySettings", "Holder (1)/Skip" }; // last one starts the game
        public static readonly (byte id, string label)[] NunSkins = { ((byte)SkinID.DefaultNun, "Nun"), ((byte)SkinID.Clown, "Clown"), ((byte)SkinID.Backrooms, "Backrooms"), ((byte)SkinID.PDM, "Driller") };

        public static void Init() { }

        // so DllImport("steam_api64") resolves from our folder
        public static void LoadSteamDll(string path) => LoadLibrary(path);
        [System.Runtime.InteropServices.DllImport("kernel32", CharSet = System.Runtime.InteropServices.CharSet.Unicode)] static extern System.IntPtr LoadLibrary(string path);

        // Host's menu choices, sent with Msg.Start.
        public static void WriteSettings(BinaryWriter w)
        {
            w.Write((int)DifficultyController.CurrentDifficulty);
            w.Write(RandomizeItemLocationsMode.RandomModeEnabled);
            w.Write((int)TextureSwapper.CurrentID);
            w.Write((int)SkinSwapper.CurrentID);
        }
        public static void ReadSettings(BinaryReader r)
        {
            DifficultyController.CurrentDifficulty = (DifficultyLevel)r.ReadInt32();
            RandomizeItemLocationsMode.RandomModeEnabled = r.ReadBoolean();
            TextureSwapper.CurrentID = (TextureSwapID)r.ReadInt32();
            SkinSwapper.CurrentID = (SkinID)r.ReadInt32();
        }
        public static string Settings => $"diff={DifficultyController.CurrentDifficulty} scenario={TextureSwapper.CurrentID} skin={SkinSwapper.CurrentID} random={RandomizeItemLocationsMode.RandomModeEnabled}";
        public static void SetNunSkin(byte id) => SkinSwapper.CurrentID = (SkinID)id;
        public static string SkinName => SkinSwapper.CurrentID.ToString();

        public static void HookFlashlight(System.Action<bool> h) => MessagesGranny.FlashlightToggleEvent += h;

        public static fpsHealth Health(this pReferences r) => r ? r.health : null;
        public static bool IsMoving(this MoveInteractable m) => m.ismoving;
        public static bool CanTake(this ItemInteractable i) => !i.CantPickUp;

        public static void PlayOutro() => Object.FindObjectOfType<IntroOutroController>()?.PlayOutro();

        // Same seed before the scene's random item/arrangement setup runs => same layout everywhere.
        [HarmonyPatch(typeof(ArrangementModeController), "Awake")]
        static class SeedPatch { static void Prefix() => Sync.GameFlow.ApplySeed(); }

        // Someone reached a real ending (the game's outro scroll): everyone gets it.
        [HarmonyPatch(typeof(IntroOutroController), nameof(IntroOutroController.StartScroll))]
        static class OutroHook { static void Prefix(bool isIntro) { if (!isIntro) Sync.LivesSync.IEscaped(); } }
    }
}
#endif
