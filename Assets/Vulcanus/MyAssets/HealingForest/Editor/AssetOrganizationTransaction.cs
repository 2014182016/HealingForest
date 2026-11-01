// Temporary, explicit one-shot asset organization for the user-approved plan.
// Editor only. Does not author Lua source, enter Play mode, or change scene objects.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Security.Cryptography;
using UnityEditor;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace HealingForest.Editor
{
    [InitializeOnLoad]
    internal static class AssetOrganizationTransaction
    {
        const string Root = "Assets/Vulcanus/MyAssets/";
        const string NewRoot = Root + "HealingForest/";
        const string Out = "output/healingforest-asset-organization/";
        const string PlanPath = Out + "plan.json";
        const string RequestPath = "Library/HealingForest.AssetOrganization.request.json";
        const string Packing = "Packages/com.vulcanus.gameframework/GameFrameworkPackingConfig.asset";

        [Serializable] class Move { public string source; public string destination; }
        [Serializable] class Candidate { public string assetPath; public string guid; }
        [Serializable] class Plan { public Move[] moves; public Candidate[] deleteCandidates; }
        [Serializable] class Request { public string id; public string action; }
        [Serializable] class AssetRecord { public string source; public string destination; public string guid; public string hash; }
        [Serializable] class Report
        {
            public string requestId; public string action; public string status; public string planHash;
            public string error; public string backup; public int rootsChecked;
            public List<string> approvedDeletes = new List<string>();
            public List<string> protectedCandidates = new List<string>();
            public List<AssetRecord> assets = new List<AssetRecord>();
            public List<string> deleted = new List<string>();
            public List<string> moved = new List<string>();
            public List<string> removedFolders = new List<string>();
            public List<string> updatedRegistries = new List<string>();
        }

        static AssetOrganizationTransaction() { EditorApplication.update += Process; }

        static string Hash(string path)
        {
            using (var hash = SHA256.Create())
            using (var input = File.OpenRead(path))
                return BitConverter.ToString(hash.ComputeHash(input)).Replace("-", "").ToLowerInvariant();
        }

        static void SafePath(string assetPath, bool destination)
        {
            var allowed = destination ? NewRoot : Root;
            if (string.IsNullOrEmpty(assetPath) || !assetPath.StartsWith(allowed, StringComparison.Ordinal)
                || assetPath.StartsWith(Root + "ImportAssets/", StringComparison.Ordinal)
                || assetPath.Contains("..") || assetPath.Contains("\\"))
                throw new InvalidOperationException("Out-of-scope asset path: " + assetPath);
            var absolute = Path.GetFullPath(assetPath);
            var absoluteRoot = Path.GetFullPath(allowed).TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar;
            if (!absolute.StartsWith(absoluteRoot, StringComparison.OrdinalIgnoreCase))
                throw new InvalidOperationException("Resolved path outside scope: " + assetPath);
        }

        static void Stable()
        {
            if (EditorApplication.isPlayingOrWillChangePlaymode || EditorApplication.isCompiling || EditorApplication.isUpdating)
                throw new InvalidOperationException("Editor must be idle in edit mode.");
            for (int i = 0; i < SceneManager.sceneCount; i++)
                if (SceneManager.GetSceneAt(i).isDirty)
                    throw new InvalidOperationException("Unsaved scene; no assets changed.");
        }

        static void Write(Report report)
        {
            File.WriteAllText(Out + report.requestId + ".json", JsonUtility.ToJson(report, true));
        }

        static void Process()
        {
            if (!File.Exists(RequestPath) || EditorApplication.isCompiling || EditorApplication.isUpdating) return;
            Request request;
            try { request = JsonUtility.FromJson<Request>(File.ReadAllText(RequestPath)); }
            catch (IOException) { return; }
            if (request == null || (request.action != "inspect" && request.action != "apply" && request.action != "verify")) return;
            if (!System.Text.RegularExpressions.Regex.IsMatch(request.id ?? "", @"^[A-Za-z0-9_-]{1,80}$")) return;
            // A durable record prevents an interrupted request from running again after domain reload.
            if (File.Exists(Out + request.id + ".json")) return;
            var report = new Report { requestId = request.id, action = request.action, status = "running", planHash = Hash(PlanPath) };
            Directory.CreateDirectory(Out);
            Write(report);
            try
            {
                Stable();
                var plan = JsonUtility.FromJson<Plan>(File.ReadAllText(PlanPath));
                if (request.action == "inspect") Inspect(plan, report);
                else if (request.action == "apply") Apply(plan, report);
                else Verify(plan, report);
                report.status = "success";
            }
            catch (Exception e) { report.status = "failed"; report.error = e.ToString(); }
            Write(report);
        }

        static void Inspect(Plan plan, Report report)
        {
            var destinations = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            var candidates = new HashSet<string>(plan.deleteCandidates.Select(c => c.assetPath), StringComparer.Ordinal);
            foreach (var move in plan.moves)
            {
                SafePath(move.source, false); SafePath(move.destination, true);
                if (!destinations.Add(move.destination) || File.Exists(move.destination))
                    throw new InvalidOperationException("Destination collision: " + move.destination);
                if (!File.Exists(move.source)) throw new FileNotFoundException("Source missing", move.source);
                if (move.source.EndsWith("/.gitkeep", StringComparison.Ordinal)) continue;
                var guid = AssetDatabase.AssetPathToGUID(move.source);
                if (string.IsNullOrEmpty(guid)) throw new InvalidOperationException("Asset is not indexed: " + move.source);
                report.assets.Add(new AssetRecord { source = move.source, destination = move.destination, guid = guid, hash = Hash(move.source) });
            }
            foreach (var candidate in plan.deleteCandidates)
            {
                SafePath(candidate.assetPath, false);
                if (candidate.assetPath.EndsWith(".lua", StringComparison.OrdinalIgnoreCase) || candidate.assetPath.EndsWith(".cs", StringComparison.OrdinalIgnoreCase))
                    throw new InvalidOperationException("Source deletion is outside this transaction.");
                if (AssetDatabase.AssetPathToGUID(candidate.assetPath) != candidate.guid)
                    throw new InvalidOperationException("Candidate GUID changed: " + candidate.assetPath);
            }
            var roots = AssetDatabase.GetAllAssetPaths()
                .Where(p => (p.StartsWith("Assets/") || p.StartsWith("Packages/")) && !AssetDatabase.IsValidFolder(p) && !candidates.Contains(p))
                .ToArray();
            report.rootsChecked = roots.Length;
            var required = new HashSet<string>(AssetDatabase.GetDependencies(roots, true), StringComparer.Ordinal);
            foreach (var candidate in plan.deleteCandidates)
                (required.Contains(candidate.assetPath) ? report.protectedCandidates : report.approvedDeletes).Add(candidate.assetPath);
        }

        static void Folder(string path)
        {
            if (AssetDatabase.IsValidFolder(path)) return;
            if (path == Root.TrimEnd('/')) throw new InvalidOperationException("Custom asset root missing.");
            if (!path.StartsWith(NewRoot.TrimEnd('/'), StringComparison.Ordinal)) throw new InvalidOperationException("Folder outside destination.");
            var parent = Path.GetDirectoryName(path).Replace('\\', '/');
            Folder(parent);
            if (string.IsNullOrEmpty(AssetDatabase.CreateFolder(parent, Path.GetFileName(path))))
                throw new InvalidOperationException("CreateFolder failed: " + path);
        }

        static void Backup(string source, string backupRoot)
        {
            if (!File.Exists(source)) return;
            var destination = Path.Combine(backupRoot, source);
            Directory.CreateDirectory(Path.GetDirectoryName(destination));
            File.Copy(source, destination, false);
        }

        static void Apply(Plan plan, Report report)
        {
            var preflight = JsonUtility.FromJson<Report>(File.ReadAllText(Out + "preflight.json"));
            if (preflight.status != "success" || preflight.planHash != report.planHash)
                throw new InvalidOperationException("Preflight does not match the approved plan.");
            Inspect(plan, report);
            if (!new HashSet<string>(preflight.approvedDeletes).SetEquals(report.approvedDeletes))
                throw new InvalidOperationException("Dependency state changed after preflight.");
            foreach (var asset in report.assets)
            {
                var before = preflight.assets.Single(a => a.source == asset.source);
                if (before.guid != asset.guid || before.hash != asset.hash)
                    throw new InvalidOperationException("Asset changed after preflight: " + asset.source);
            }
            report.backup = "Library/HealingForestAssetOrganizationBackup/" + report.requestId;
            if (Directory.Exists(report.backup)) throw new InvalidOperationException("Backup already exists; reconcile previous execution.");
            foreach (var move in plan.moves) { Backup(move.source, report.backup); Backup(move.source + ".meta", report.backup); }
            foreach (var meta in Directory.GetFiles(Root, "*.meta", SearchOption.AllDirectories))
                if (!meta.Replace('\\','/').StartsWith(Root + "ImportAssets/") && !File.Exists(Path.Combine(report.backup, meta))) Backup(meta, report.backup);
            Backup(Packing, report.backup);
            foreach (var path in Directory.GetFiles("Assets/AddressableAssetsData", "*.asset", SearchOption.AllDirectories)) Backup(path, report.backup);
            var deleted = new HashSet<string>(report.approvedDeletes);
            foreach (var directory in plan.moves.Where(m => !deleted.Contains(m.source) && !m.source.EndsWith("/.gitkeep"))
                .Select(m => Path.GetDirectoryName(m.destination).Replace('\\','/')).Distinct().OrderBy(p => p.Length))
                Folder(directory);
            Write(report);

            AssetDatabase.StartAssetEditing();
            try
            {
                foreach (var path in report.approvedDeletes)
                {
                    if (!AssetDatabase.DeleteAsset(path)) throw new InvalidOperationException("Delete failed: " + path);
                    report.deleted.Add(path); Write(report);
                }
                foreach (var move in plan.moves.Where(m => !deleted.Contains(m.source) && !m.source.EndsWith("/.gitkeep")))
                {
                    var error = AssetDatabase.MoveAsset(move.source, move.destination);
                    if (!string.IsNullOrEmpty(error)) throw new InvalidOperationException(move.source + ": " + error);
                    report.moved.Add(move.source); Write(report);
                }
                var folderError = AssetDatabase.MoveAsset(Root + "LuaCallAssets", NewRoot + "LuaCallAssets");
                if (!string.IsNullOrEmpty(folderError)) throw new InvalidOperationException(folderError);
                report.moved.Add(Root + "LuaCallAssets/.gitkeep"); Write(report);
            }
            finally { AssetDatabase.StopAssetEditing(); }

            var paths = plan.moves.ToDictionary(m => m.source, m => m.destination);
            var deletedGuids = new HashSet<string>(plan.deleteCandidates.Where(c => deleted.Contains(c.assetPath)).Select(c => c.guid));
            UpdateRegistry(Packing, paths, deletedGuids, report);
            foreach (var path in Directory.GetFiles("Assets/AddressableAssetsData", "*.asset", SearchOption.AllDirectories))
                UpdateRegistry(path.Replace('\\','/'), paths, deletedGuids, report);

            // Only remove now-empty original folders; never recurse-delete populated folders.
            foreach (var directory in Directory.GetDirectories(Root, "*", SearchOption.AllDirectories)
                .Select(p => p.Replace('\\','/')).Where(p => !p.StartsWith(NewRoot.TrimEnd('/') + "/") && p != NewRoot.TrimEnd('/')
                    && !p.StartsWith(Root + "ImportAssets/") && p != Root + "ImportAssets").OrderByDescending(p => p.Length))
            {
                SafePath(directory, false);
                if (Directory.EnumerateFileSystemEntries(directory).Any()) continue;
                if (!AssetDatabase.DeleteAsset(directory)) throw new InvalidOperationException("Empty folder cleanup failed: " + directory);
                report.removedFolders.Add(directory);
            }
            Write(report);
            Verify(plan, report);
        }

        static void UpdateRegistry(string path, Dictionary<string,string> moves, HashSet<string> deletedGuids, Report report)
        {
            var asset = AssetDatabase.LoadMainAssetAtPath(path);
            if (!asset) return;
            var so = new SerializedObject(asset);
            bool changed = false;
            var entries = so.FindProperty("m_SerializeEntries");
            if (entries != null && entries.isArray)
            {
                for (int i = entries.arraySize - 1; i >= 0; i--)
                {
                    var guid = entries.GetArrayElementAtIndex(i).FindPropertyRelative("m_GUID");
                    if (guid != null && deletedGuids.Contains(guid.stringValue))
                    { entries.DeleteArrayElementAtIndex(i); changed = true; }
                }
            }
            var iterator = so.GetIterator();
            while (iterator.Next(true))
            {
                if (iterator.propertyType != SerializedPropertyType.String) continue;
                string next;
                if (moves.TryGetValue(iterator.stringValue, out next))
                { iterator.stringValue = next; changed = true; }
            }
            if (changed)
            {
                so.ApplyModifiedPropertiesWithoutUndo();
                AssetDatabase.SaveAssetIfDirty(asset);
                report.updatedRegistries.Add(path);
            }
        }

        static void Verify(Plan plan, Report report)
        {
            var applied = report.action == "apply" ? report : JsonUtility.FromJson<Report>(File.ReadAllText(Out + "apply.json"));
            var deleted = new HashSet<string>(applied.deleted);
            var preflight = JsonUtility.FromJson<Report>(File.ReadAllText(Out + "preflight.json"));
            foreach (var asset in preflight.assets)
            {
                if (deleted.Contains(asset.source))
                {
                    if (File.Exists(asset.source) || File.Exists(asset.source + ".meta") || File.Exists(asset.destination))
                        throw new InvalidOperationException("Deletion verification failed: " + asset.source);
                    continue;
                }
                if (AssetDatabase.AssetPathToGUID(asset.destination) != asset.guid)
                    throw new InvalidOperationException("GUID mismatch: " + asset.destination);
                if (Hash(asset.destination) != asset.hash)
                    throw new InvalidOperationException("Content changed while moving: " + asset.destination);
                if (File.Exists(asset.source)) throw new InvalidOperationException("Old source remains: " + asset.source);
            }
        }
    }
}

