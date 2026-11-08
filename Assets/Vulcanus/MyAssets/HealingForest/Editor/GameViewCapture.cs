using System;
using System.IO;
using UnityEditor;
using UnityEngine;

namespace HealingForest.Editor
{
    // Manual only: saves the Game view to output/screens/ when the menu item is chosen.
    // Never captures automatically (user request: no screenshots generated during Test Play).
    internal static class GameViewCapture
    {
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
