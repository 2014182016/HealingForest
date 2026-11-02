using System;
using System.IO;
using UnityEditor;
using UnityEngine;

namespace HealingForest.Editor
{
    // Saves the Game view to output/screens/ during Test Play so it can be compared with the concept art.
    // Captures run automatically 10 s and 20 s after entering Play (scene load and opening cue settle first).
    internal static class GameViewCapture
    {
        private static readonly double[] Delays = { 10, 20 };
        private static double enteredAt;
        private static int next;

        [InitializeOnLoadMethod]
        private static void Initialize()
        {
            EditorApplication.playModeStateChanged -= OnStateChanged;
            EditorApplication.playModeStateChanged += OnStateChanged;
        }

        private static void OnStateChanged(PlayModeStateChange state)
        {
            EditorApplication.update -= Tick;
            if (state != PlayModeStateChange.EnteredPlayMode)
                return;
            enteredAt = EditorApplication.timeSinceStartup;
            next = 0;
            EditorApplication.update += Tick;
        }

        private static void Tick()
        {
            if (!EditorApplication.isPlaying || next >= Delays.Length)
            {
                EditorApplication.update -= Tick;
                return;
            }
            if (EditorApplication.timeSinceStartup - enteredAt < Delays[next])
                return;
            next++;
            Capture();
        }

        [MenuItem("HealingForest/Capture Game View")]
        private static void Capture()
        {
            var folder = Path.GetFullPath(Path.Combine(Application.dataPath, "../output/screens"));
            Directory.CreateDirectory(folder);
            var path = Path.Combine(folder, "play_" + DateTime.Now.ToString("yyyyMMdd_HHmmss") + ".png");
            // Written at the end of the next rendered frame, so the file appears a moment later.
            ScreenCapture.CaptureScreenshot(path, 1);
            Debug.Log("[HF_CAPTURE] " + path);
        }
    }
}
