using System.Collections;
using System.Runtime.CompilerServices;
using GrannyClone;
using HarmonyLib;
using NodeCanvas.Framework;
using NunMP;
using NunMP.Net;
using NunMP.Sync;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.SceneManagement;

// 1.1.6 has one life, no respawn, and every ending quits to desktop. This stands in for the Definitive Edition's
// class of the same name, so LivesSync drives both builds through the same hooks. Solo play stays vanilla.
public class LivesSystem : MonoBehaviour
{
    public static LivesSystem instance;
    public int totalLives = 3, currentLives = 3;

    fpsHealth health;
    pReferences player;
    UnityEvent vanillaDeath;
    Vector3 spawnPos, headPos;
    Quaternion spawnRot, headRot;
    bool dying, escaped;
    GraphOwner[] endings = new GraphOwner[0];

    public static void Init() => SceneManager.sceneLoaded += (s, _) =>
    {
        instance = null;
        if (s.name == GameFlow.GameScene && Session.Active) instance = new GameObject("NunMP Lives").AddComponent<LivesSystem>();
    };

    void Start()
    {
        player = GameObject.FindGameObjectWithTag("Player").GetComponent<pReferences>();
        health = player.Health();
        spawnPos = player.transform.position; spawnRot = player.transform.rotation;
        headPos = player.head.localPosition; headRot = player.head.localRotation;
        vanillaDeath = health.OnDeathEvent;
        health.OnDeathEvent = new UnityEvent();
        health.OnDeathEvent.AddListener(Die);
        var found = new System.Collections.Generic.List<GraphOwner>();
        foreach (var o in Resources.FindObjectsOfTypeAll<GraphOwner>())
            if (o.gameObject.scene.IsValid() && (o.name == "END Lid Scenario" || Plugin.Path_(o.transform).EndsWith("Doll puzzle/Ending Trigger"))) found.Add(o);
        endings = found.ToArray();
        Plugin.Log.LogInfo($"lives ready, {endings.Length} endings");
    }

    void Update()
    {
        if (escaped) return;
        foreach (var e in endings)
            if (e && e.isRunning) { escaped = true; LivesSync.IEscaped(); return; }
    }

    // Teammate escaped: run the game's own good ending here too (its last step, Quit, brings us back to the menu).
    public void Outro()
    {
        if (escaped) return;
        escaped = true;
        foreach (var e in endings)
            if (e && e.name == "Ending Trigger") { e.gameObject.SetActive(true); e.StartBehaviour(); }
    }

    void Die()
    {
        if (!Session.Active) { vanillaDeath.Invoke(); return; }
        if (dying || escaped) return;
        dying = true;
        ChangeLives(-1);
    }

    [MethodImpl(MethodImplOptions.NoInlining)] // LivesSync hooks both of these
    public void ChangeLives(int amount)
    {
        currentLives += amount;
        CheckIfDead();
        if (amount < 0 && currentLives > 0) StartCoroutine(Respawn());
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    void CheckIfDead() { if (currentLives <= 0) VanillaDeath(health); }

    public static void VanillaDeath(fpsHealth h)
    {
        if (instance) instance.vanillaDeath.Invoke(); else h.OnDeathEvent.Invoke();
        h.enabled = false; // vanilla: dead players take no more hits
        if (instance && Session.Active) instance.Invoke("ToMenu", 15f); // the credits scroll takes 6 minutes
    }

    void ToMenu() { Time.timeScale = 1f; SceneManager.LoadScene("Nun Bootup"); }

    // fpsHealth switches itself off when it hits 0, so nothing can hurt us until it is switched on again below.
    IEnumerator Respawn()
    {
        player.playerStates.ChangeState(PlayerStates.States.Cutscene);
        for (float t = 0; t < 1f; t += Time.deltaTime * 2f)
        {   // fall over, like the game's own death scene
            player.head.localPosition = Vector3.Lerp(headPos, headPos + new Vector3(0f, -1.4f, 0.5f), t);
            player.head.localRotation = Quaternion.Slerp(headRot, Quaternion.Euler(70f, 0f, 0f), t);
            yield return null;
        }
        for (float t = 0; t < 3f; t += Time.deltaTime) { BleedBehavior.BloodAmount = 1f; yield return null; }
        var cc = player.characterController;
        cc.enabled = false;
        player.transform.position = spawnPos; player.transform.rotation = spawnRot;
        cc.enabled = true;
        player.head.localPosition = headPos; player.head.localRotation = headRot;
        BleedBehavior.BloodAmount = 0f;
        health.HealthMeter = 100f;
        var st = player.GetComponent<pStamina>(); if (st) st.ChangeStamina(1f);
        player.playerStates.ChangeState(PlayerStates.States.Normal);
        dying = false;
        Plugin.Log.LogInfo("respawned, lives " + currentLives);
        yield return new WaitForSeconds(3f); // spawn grace
        if (!dying) health.enabled = true;
    }

    [HarmonyPatch(typeof(NodeCanvas.Tasks.Actions.Quit), "OnUpdate")]
    static class QuitHook
    {
        static bool Prefix(NodeCanvas.Tasks.Actions.Quit __instance)
        {
            if (!GameFlow.InGame) return true;
            var owner = __instance.ownerSystem?.agent ? __instance.ownerSystem.agent.name : "";
            __instance.EndAction();
            if (owner == "Scare Trap Trigger") { if (instance.health.isAlive()) instance.health.Damage(500f); return false; } // the vent scare: costs a life
            Plugin.Log.LogInfo($"'{owner}' wants to quit -> back to the menu");
            instance.ToMenu();
            return false;
        }
    }
}
