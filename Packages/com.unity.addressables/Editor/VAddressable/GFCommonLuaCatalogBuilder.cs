using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using UnityEditor.AddressableAssets.Build.DataBuilders;
using UnityEngine.AddressableAssets.ResourceLocators;

namespace UnityEditor.VAddressable
{
    public static class GFCommonLuaCatalogBuilder
    {
        public const string FileName = "catalog_gfcommon_lua";
        public const string GroupName = "GF_Common_Lua";

        public static ContentCatalogData Create(AddressableAssetsBuildContext context, ContentCatalogData source)
        {
            var roots = new List<ContentCatalogDataEntry>();
            var aliases = new Dictionary<ContentCatalogDataEntry, List<object>>();
            var assets = context.assetEntries.Where(asset => asset.parentGroup != null && asset.parentGroup.Name == GroupName).ToList();
            var names = assets.Select(asset => asset.AssetPath).Distinct(StringComparer.Ordinal)
                .Where(path => path.EndsWith(".lua", StringComparison.Ordinal))
                .ToLookup(Path.GetFileName, StringComparer.Ordinal);
            foreach (var asset in assets)
            {
                if (!context.GuidToCatalogLocation.TryGetValue(new GUID(asset.guid), out var entries))
                    throw new InvalidOperationException("Missing GFCommon_Lua catalog entry: " + asset.AssetPath);
                foreach (var entry in entries)
                {
                    roots.Add(entry);
                    if (!aliases.TryGetValue(entry, out var keys)) aliases.Add(entry, keys = new List<object>());
                    keys.Add(asset.guid);
                    keys.Add(asset.AssetPath);
                    if (!asset.AssetPath.EndsWith(".lua", StringComparison.Ordinal)) continue;
                    var name = Path.GetFileName(asset.AssetPath);
                    // Existing groups contain same-named scripts; keep those addressable by path/GUID only.
                    if (names[name].Count() == 1) keys.Add(name);
                }
            }
            if (roots.Count == 0) return null;

            var selected = CollectDependencies(context.locations, roots);
            var entriesWithAliases = selected.Select(entry => new ContentCatalogDataEntry(
                entry.ResourceType, entry.InternalId, entry.Provider,
                aliases.TryGetValue(entry, out var keys) ? entry.Keys.Concat(keys).Distinct() : entry.Keys,
                entry.Dependencies, entry.Data)).ToList();
            var catalog = new ContentCatalogData("GFCommon_Lua")
            {
                BuildResultHash = source.BuildResultHash,
                InstanceProviderData = source.InstanceProviderData,
                SceneProviderData = source.SceneProviderData
            };
            catalog.ResourceProviderData.AddRange(source.ResourceProviderData);
            catalog.SetData(entriesWithAliases);
            return catalog;
        }

        public static List<ContentCatalogDataEntry> CollectDependencies(
            List<ContentCatalogDataEntry> all, IEnumerable<ContentCatalogDataEntry> roots)
        {
            var byKey = all.SelectMany(entry => entry.Keys.Select(key => new { key, entry }))
                .ToLookup(pair => pair.key, pair => pair.entry);
            var selected = new HashSet<ContentCatalogDataEntry>();
            var pending = new Queue<ContentCatalogDataEntry>(roots);
            while (pending.Count > 0)
            {
                var entry = pending.Dequeue();
                if (!selected.Add(entry)) continue;
                foreach (var dependency in entry.Dependencies)
                {
                    if (!byKey.Contains(dependency))
                        throw new InvalidOperationException("Missing GFCommon_Lua dependency: " + dependency);
                    foreach (var location in byKey[dependency]) pending.Enqueue(location);
                }
            }
            return all.Where(selected.Contains).OrderBy(entry => entry.InternalId, StringComparer.Ordinal).ToList();
        }
    }
}
