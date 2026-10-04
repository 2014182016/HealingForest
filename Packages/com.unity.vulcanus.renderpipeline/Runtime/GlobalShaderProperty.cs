using System;

using UnityEngine;
using UnityEngine.LowLevel;
using UnityEngine.PlayerLoop;
using UnityEngine.Scripting;


#if UNITY_EDITOR
    using UnityEditor;
#endif

#if UNITY_EDITOR
    [InitializeOnLoad]
#endif

[Preserve]
public static class StaticUpdateSequence
{
    private static bool _isRegistered = false;

    // Editor Enter Sequence
    [Preserve]
    static StaticUpdateSequence()
    {
        Register();
    }

    // Runtime Enter Sequence
    [Preserve]
    [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
    private static void RuntimeInitialize()
    {
        Register();
    }

    private static void Register()
    {
        if (_isRegistered)
            return;

#if UNITY_EDITOR
        EditorApplication.update -= EditorUpdateHandler; 
        EditorApplication.update += EditorUpdateHandler;
        
        EditorApplication.quitting -= Unregister;
        EditorApplication.quitting += Unregister;
#endif
        if (Application.isPlaying)
        {
            InsertToPlayerLoop();

            Application.quitting -= Unregister;
            Application.quitting += Unregister;
        }

        _isRegistered = true;
    }

    private static void Unregister()
    {
        if (!_isRegistered) 
            return;

#if UNITY_EDITOR
        EditorApplication.update -= EditorUpdateHandler;
        EditorApplication.quitting -= Unregister;
#endif
        if (Application.isPlaying)
        {
            RemoveFromPlayerLoop();
            Application.quitting -= Unregister;
        }

        _isRegistered = false;
    }

#if UNITY_EDITOR
    private static void EditorUpdateHandler()
    {
        CoreUpdate();
    }
#endif

    private static void RuntimeUpdateHandler()
    {
        CoreUpdate();
    }


    private static void CoreUpdate()
    {
        Shader.SetGlobalColor("_GlobalAmbientColor", RenderSettings.ambientLight);
    } 

    // ==========================================
    private static void InsertToPlayerLoop()
    {
        var currentLoop = PlayerLoop.GetCurrentPlayerLoop(); 

        for (var i = 0; i < currentLoop.subSystemList.Length; i++)
        {
            if (currentLoop.subSystemList[i].type == typeof(Update))
            {
                var updateLoop = currentLoop.subSystemList[i];

                if (updateLoop.subSystemList != null)
                {
                    foreach (var sub in updateLoop.subSystemList)
                    {
                        if (sub.type == typeof(StaticUpdateSequence)) return;
                    }
                }

                var customSystem = new PlayerLoopSystem()
                {
                    type = typeof(StaticUpdateSequence),
                    updateDelegate = RuntimeUpdateHandler
                };

                var length = updateLoop.subSystemList != null ? updateLoop.subSystemList.Length : 0;
                var newSubsystemList = new PlayerLoopSystem[length + 1];
                if (length > 0)
                    Array.Copy(updateLoop.subSystemList, newSubsystemList, length);

                newSubsystemList[length] = customSystem;
                updateLoop.subSystemList = newSubsystemList;

                currentLoop.subSystemList[i] = updateLoop;
                PlayerLoop.SetPlayerLoop(currentLoop);
                break;
            }
        }
    }

    private static void RemoveFromPlayerLoop()
    {
        var currentLoop = PlayerLoop.GetCurrentPlayerLoop();

        for (var i = 0; i < currentLoop.subSystemList.Length; i++)
        {
            if (currentLoop.subSystemList[i].type == typeof(Update))
            {
                var updateLoop = currentLoop.subSystemList[i];
                if (updateLoop.subSystemList == null) continue;

                var newSubsystemList = new System.Collections.Generic.List<PlayerLoopSystem>();
                bool isModified = false;

                foreach (var sub in updateLoop.subSystemList)
                {
                    if (sub.type == typeof(StaticUpdateSequence))
                        isModified = true;
                    else
                        newSubsystemList.Add(sub);
                }

                if (isModified)
                {
                    updateLoop.subSystemList = newSubsystemList.ToArray();
                    currentLoop.subSystemList[i] = updateLoop;
                    PlayerLoop.SetPlayerLoop(currentLoop);
                }
                break;
            }
        }
    }
}