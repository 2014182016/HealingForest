using System;
using System.Collections.Generic;
using System.IO;
using UnityEditor;
using UnityEngine;
using UnityEngine.Rendering;

namespace HealingForest.Editor
{
    // Read-only diagnostics of the actual Editor and Test Play rendering state.
    internal static class RenderPipelineDiagnostics
    {
        [Serializable]
        private sealed class Snapshot
        {
            public bool playing;
            public string graphicsPipeline;
            public string qualityPipeline;
            public int qualityLevel;
            public string graphicsDevice;
            public int globalShaderLod;
            public string globalShaderKeywords;
            public List<string> assetShaders = new List<string>();
            public List<string> materials = new List<string>();
        }

        private static double inspectAt;

        [InitializeOnLoadMethod]
        private static void Initialize()
        {
            EditorApplication.playModeStateChanged -= OnStateChanged;
            EditorApplication.playModeStateChanged += OnStateChanged;
            Capture("edit");
        }

        private static void OnStateChanged(PlayModeStateChange state)
        {
            if (state != PlayModeStateChange.EnteredPlayMode)
                return;
            inspectAt = EditorApplication.timeSinceStartup + 8;
            EditorApplication.update -= WaitAndInspect;
            EditorApplication.update += WaitAndInspect;
        }

        private static void WaitAndInspect()
        {
            if (EditorApplication.timeSinceStartup < inspectAt)
                return;
            EditorApplication.update -= WaitAndInspect;
            if (EditorApplication.isPlaying)
                Capture("play");
        }

        private static void Capture(string phase)
        {
            var snapshot = new Snapshot
            {
                playing = EditorApplication.isPlaying,
                graphicsPipeline = GraphicsSettings.currentRenderPipeline
                    ? GraphicsSettings.currentRenderPipeline.name : "Built-in",
                qualityPipeline = QualitySettings.renderPipeline
                    ? QualitySettings.renderPipeline.name : "Default",
                qualityLevel = QualitySettings.GetQualityLevel(),
                graphicsDevice = SystemInfo.graphicsDeviceType.ToString(),
                globalShaderLod = Shader.globalMaximumLOD,
                globalShaderKeywords = string.Join(",", Array.ConvertAll(Shader.enabledGlobalKeywords, keyword => keyword.name))
            };
            var seen = new HashSet<int>();
            foreach (var shaderPath in new[] {
                "Packages/com.v.gameframework.resources/Runtime/Builtin/Shader/GF/ZammySmith_Lit.shader",
                "Packages/com.v.gameframework.resources/Runtime/Builtin/Shader/GF/ZammySmith_SimpleLit.shader" })
            {
                var shader = AssetDatabase.LoadAssetAtPath<Shader>(shaderPath);
                if (!shader) continue;
                using (var probe = new MaterialScope(shader))
                    snapshot.assetShaders.Add(shaderPath + " | supported=" + shader.isSupported +
                        " | forward=" + probe.Material.FindPass("ForwardLit") +
                        " | firstPass=" + (probe.Material.passCount > 0 ? probe.Material.GetPassName(0) : "None"));
            }
            foreach (var renderer in Resources.FindObjectsOfTypeAll<Renderer>())
            {
                if (!renderer.gameObject.scene.IsValid() || !renderer.gameObject.scene.isLoaded)
                    continue;
                foreach (var material in renderer.sharedMaterials)
                {
                    if (!material || !seen.Add(material.GetInstanceID()))
                        continue;
                    var shader = material.shader;
                    snapshot.materials.Add(material.name + " | shader=" +
                        (shader ? shader.name : "Missing") + " | supported=" +
                        (shader && shader.isSupported) + " | passes=" +
                        (shader ? shader.passCount : 0) + " | asset=" +
                        AssetDatabase.GetAssetPath(material) + " | forward=" +
                        material.FindPass("ForwardLit") + " | firstPass=" +
                        (material.passCount > 0 ? material.GetPassName(0) : "None") +
                        " | maxLod=" + (shader ? shader.maximumLOD : 0) +
                        " | keywords=" + string.Join(",", material.shaderKeywords));
                }
            }
            var path = Path.GetFullPath(Path.Combine(Application.dataPath,
                "../Library/HealingForest.Rendering." + phase + ".json"));
            File.WriteAllText(path, JsonUtility.ToJson(snapshot, true));
        }

        private sealed class MaterialScope : IDisposable
        {
            public readonly Material Material;
            public MaterialScope(Shader shader) { Material = new Material(shader); }
            public void Dispose() { UnityEngine.Object.DestroyImmediate(Material); }
        }
    }
}
