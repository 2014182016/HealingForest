using System;
using System.Reflection;
using UnityEditor;
using UnityEditor.AddressableAssets;
using UnityEditor.AddressableAssets.Build.DataBuilders;
using UnityEngine;

namespace HealingForest.Editor
{
    // Editor only (2026-11-24, user request "C# 추가해 줘").
    // ZAMMYSMITH's editor.play (ClientAndServer, request PlayType 1) builds no bundle and keeps the load mode the last
    // Play left behind. After a play_test (PlayType 3) that is "Use Existing Build", so the next ClientAndServer run
    // loads the last built UGC bundle (Bundles/V_GFUser_StandaloneWindows64W.unity3d) instead of the Scene and scripts
    // being edited. Each time a Play ends this puts the load mode back to "Use Asset Database". play_test and the other
    // play types set their own mode when they start (observed in Editor.log: "PreLoad UseExistingBuild"/"UseAssetDatabase").
    // Uses Unity Addressables editor API and, by reflection, the framework's EditorPlayModeScript setting; if either is
    // not found it only logs and changes nothing.
    [InitializeOnLoad]
    internal static class PlayModeScriptReset
    {
        private const string Tag = "[HF_PLAYMODE] ";
        private const string AssetDatabaseMode = "UseAssetDatabase";

        static PlayModeScriptReset()
        {
            EditorApplication.playModeStateChanged -= OnPlayModeChanged;
            EditorApplication.playModeStateChanged += OnPlayModeChanged;
        }

        private static void OnPlayModeChanged(PlayModeStateChange change)
        {
            if (change != PlayModeStateChange.EnteredEditMode) return;
            try { ResetAddressables(); } catch (Exception e) { Debug.LogWarning(Tag + "addressables reset failed: " + e.Message); }
            try { ResetFrameworkMode(); } catch (Exception e) { Debug.LogWarning(Tag + "framework reset failed: " + e.Message); }
        }

        [MenuItem("HealingForest/Play Mode: Use Asset Database")]
        private static void ResetNow()
        {
            ResetAddressables();
            ResetFrameworkMode();
        }

        private static void ResetAddressables()
        {
            var settings = AddressableAssetSettingsDefaultObject.Settings;
            if (settings == null) { Debug.Log(Tag + "no Addressables settings"); return; }
            var builders = settings.DataBuilders;
            for (var i = 0; i < builders.Count; i++)
            {
                if (!(builders[i] is BuildScriptFastMode)) continue;
                var before = settings.ActivePlayModeDataBuilderIndex;
                if (before != i) settings.ActivePlayModeDataBuilderIndex = i;
                Debug.Log(Tag + "addressables play mode " + before + " -> " + i + " (" + builders[i].name + ")");
                return;
            }
            Debug.Log(Tag + "no Use Asset Database builder in Addressables settings");
        }

        // The framework keeps its own copy: an EditorPlayModeScript property (an enum with UseAssetDatabase) on a type of
        // the USG / GameFramework runtime. It may be static or belong to a singleton reached through a static member.
        private static void ResetFrameworkMode()
        {
            const BindingFlags all = BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Static | BindingFlags.Instance;
            const BindingFlags stat = BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Static;
            var done = 0;
            foreach (var asm in AppDomain.CurrentDomain.GetAssemblies())
            {
                var name = asm.GetName().Name;
                if (!name.StartsWith("USG", StringComparison.Ordinal) && !name.StartsWith("GameFramework", StringComparison.Ordinal)) continue;
                Type[] types;
                try { types = asm.GetTypes(); } catch (ReflectionTypeLoadException e) { types = e.Types; }
                foreach (var t in types)
                {
                    if (t == null) continue;
                    var p = t.GetProperty("EditorPlayModeScript", all | BindingFlags.DeclaredOnly);
                    if (p == null || !p.CanWrite || !p.PropertyType.IsEnum || !Enum.IsDefined(p.PropertyType, AssetDatabaseMode)) continue;
                    var want = Enum.Parse(p.PropertyType, AssetDatabaseMode);
                    var where = name + ":" + t.FullName;
                    if (p.GetSetMethod(true).IsStatic)
                    {
                        var before = p.GetValue(null);
                        if (!Equals(before, want)) p.SetValue(null, want);
                        Debug.Log(Tag + "framework play mode (" + where + ") " + before + " -> " + p.GetValue(null));
                        done++;
                        continue;
                    }
                    // an instance property: look for the type's own static instance (field or property)
                    object target = null;
                    foreach (var f in t.GetFields(stat)) if (t.IsAssignableFrom(f.FieldType)) { target = f.GetValue(null); if (target != null) break; }
                    if (target == null)
                        foreach (var sp in t.GetProperties(stat)) if (t.IsAssignableFrom(sp.PropertyType) && sp.GetIndexParameters().Length == 0) { try { target = sp.GetValue(null); } catch (Exception) { } if (target != null) break; }
                    // a Unity object (ScriptableObject settings): every loaded copy, then the saved asset
                    var targets = new System.Collections.Generic.List<object>();
                    if (target != null) targets.Add(target);
                    if (typeof(UnityEngine.Object).IsAssignableFrom(t))
                    {
                        foreach (var o in Resources.FindObjectsOfTypeAll(t)) if (!targets.Contains(o)) targets.Add(o);
                        foreach (var guid in AssetDatabase.FindAssets("t:" + t.Name))
                        {
                            var o = AssetDatabase.LoadAssetAtPath(AssetDatabase.GUIDToAssetPath(guid), t);
                            if (o != null && !targets.Contains(o)) targets.Add(o);
                        }
                    }
                    if (targets.Count == 0) { Debug.Log(Tag + "framework play mode on " + where + " (base " + t.BaseType + ") has no instance yet"); continue; }
                    foreach (var obj in targets)
                    {
                        var was = p.GetValue(obj);
                        if (!Equals(was, want))
                        {
                            p.SetValue(obj, want);
                            if (obj is UnityEngine.Object uo && EditorUtility.IsPersistent(uo)) { EditorUtility.SetDirty(uo); AssetDatabase.SaveAssetIfDirty(uo); }
                        }
                        var path = obj is UnityEngine.Object uo2 ? AssetDatabase.GetAssetPath(uo2) : "";
                        Debug.Log(Tag + "framework play mode (" + where + ", instance " + path + ") " + was + " -> " + p.GetValue(obj));
                        done++;
                    }
                }
            }
            if (done == 0) Debug.Log(Tag + "framework EditorPlayModeScript not found");
        }
    }
}
