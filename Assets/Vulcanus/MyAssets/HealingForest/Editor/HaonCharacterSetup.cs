using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEngine;
using UnityEditor.Animations;
using UnityEditor.SceneManagement;
using UnityEngine.SceneManagement;
using GameFramework.Runtime.World;

namespace HealingForest.Editor
{
    // Explicit, one-shot editor requests only. This class never enters a player build.
    [InitializeOnLoad]
    internal static class HaonCharacterSetup
    {
        internal const string Source = "Assets/Vulcanus/MyAssets/ImportAssets/Haons SD series Pack";
        internal const string Model = Source + "/Prefab/CharacterSet/prf_Set Costume01 Unity-Chan.prefab";
        internal const string Destination = "Assets/Vulcanus/MyAssets/Character/HaonUnityChan";
        internal const string Definition = "Assets/Vulcanus/__$System/ProjectDefinition/Data/Project.Character.asset";
        internal const string Settings = "Assets/Vulcanus/__$System/ProjectDefinition/Data/Project.CharacterSetting.asset";
        private const string RequestPath = "Library/HealingForest.Haon.request.json";
        private const string ResultPath = "Library/HealingForest.Haon.result.json";
        [Serializable] private class Request { public string id; public string action; }
        [Serializable] internal class Report
        {
            public string requestId;
            public string status;
            public string phase;
            public List<string> lines = new List<string>();
        }

        static HaonCharacterSetup() { EditorApplication.update += Process; }

        private static void Process()
        {
            if (EditorApplication.isCompiling || EditorApplication.isUpdating || !File.Exists(RequestPath)) return;
            Request request;
            // A request writer may still hold the file for this frame. Retry the read
            // on the next editor update; never partially execute a request.
            try { request = JsonUtility.FromJson<Request>(File.ReadAllText(RequestPath)); }
            catch (IOException) { return; }
            catch (ArgumentException) { return; }
            if (request == null || string.IsNullOrEmpty(request.id) || SessionState.GetString("HF.Haon.LastRequest", "") == request.id) return;
            if (EditorApplication.isPlayingOrWillChangePlaymode && request.action != "runtime") return;
            SessionState.SetString("HF.Haon.LastRequest", request.id);
            var report = new Report { requestId = request.id, status = "running", phase = request.action };
            File.WriteAllText(ResultPath, JsonUtility.ToJson(report, true));
            try
            {
                if (request.action == "inspect") Inspect(report);
                else if (request.action == "inspect2") InspectController(report);
                else if (request.action == "build") Build(report);
                else if (request.action == "verify") Verify(report);
                else if (request.action == "finalize") FinalizeAssets(report);
                else if (request.action == "measure-scale") MeasureScale(report);
                else if (request.action == "fit-scale") FitScale(report);
                else if (request.action == "preview-scale") PreviewScaleComparison(report);
                else if (request.action == "runtime") Runtime(report);
                else if (request.action == "refresh") AssetDatabase.Refresh(ImportAssetOptions.ForceUpdate);
                else throw new InvalidOperationException("Unsupported explicit action: " + request.action);
                report.status = "success";
            }
            catch (Exception ex) { report.status = "failed"; report.lines.Add(ex.ToString()); }
            File.WriteAllText(ResultPath, JsonUtility.ToJson(report, true));
        }

        private static void Inspect(Report report)
        {
            foreach (var path in new[] { Definition, Settings })
                Describe(AssetDatabase.LoadMainAssetAtPath(path), report);
            var model = AssetDatabase.LoadAssetAtPath<GameObject>(Model);
            if (!model) throw new InvalidOperationException("Missing chosen model: " + Model);
            foreach (var component in model.GetComponentsInChildren<Component>(true))
            {
                if (!component) { report.lines.Add("MISSING COMPONENT"); continue; }
                if (component is Transform) continue;
                report.lines.Add("COMPONENT " + AnimationUtility.CalculateTransformPath(component.transform, model.transform) + " " + component.GetType().FullName);
                if (component is Animator animator)
                    report.lines.Add("ANIMATOR avatar=" + AssetDatabase.GetAssetPath(animator.avatar) + " human=" + (animator.avatar && animator.avatar.isHuman) + " controller=" + AssetDatabase.GetAssetPath(animator.runtimeAnimatorController));
                if (component is SkinnedMeshRenderer skin)
                    report.lines.Add("SKIN " + skin.name + " mesh=" + (skin.sharedMesh ? skin.sharedMesh.name : "MISSING") + " bones=" + skin.bones.Length + " missing=" + skin.bones.Count(b => !b) + " root=" + (skin.rootBone ? skin.rootBone.name : "MISSING") + " bounds=" + skin.localBounds);
                if (component is Renderer renderer)
                    foreach (var material in renderer.sharedMaterials)
                        report.lines.Add("MATERIAL " + AssetDatabase.GetAssetPath(material) + " shader=" + (material && material.shader ? material.shader.name : "MISSING"));
            }
            foreach (var guid in AssetDatabase.FindAssets("t:AnimationClip", new[] { Source + "/Animation/Common", Source + "/Animation/Action Adventure(Adv)" }))
            {
                var path = AssetDatabase.GUIDToAssetPath(guid);
                foreach (var clip in AssetDatabase.LoadAllAssetsAtPath(path).OfType<AnimationClip>().Where(c => !c.name.StartsWith("__preview__")))
                    report.lines.Add("CLIP " + path + " | " + clip.name + " | " + clip.length + "s human=" + clip.isHumanMotion + " loop=" + clip.isLooping);
            }
            var penguin = AssetDatabase.LoadAssetAtPath<GameObject>("Packages/com.v.gameframework.resources/Runtime/Resources/Network/PenguinCharacter.prefab");
            foreach (var component in penguin.GetComponentsInChildren<Component>(true))
                if (component && (component.GetType().Name == "CharacterVo" || component.GetType().Name == "PenguinFigureVo" || component is Animator || component is CapsuleCollider)) Describe(component, report);
        }

        private static void InspectController(Report report)
        {
            var penguin = AssetDatabase.LoadAssetAtPath<GameObject>("Packages/com.v.gameframework.resources/Runtime/Resources/Network/PenguinCharacter.prefab");
            RuntimeAnimatorController source = penguin.GetComponentInChildren<Animator>(true).runtimeAnimatorController;
            while (source is AnimatorOverrideController over) source = over.runtimeAnimatorController;
            var controller = (AnimatorController)source;
            report.lines.Add("BASE " + AssetDatabase.GetAssetPath(source));
            foreach (var p in controller.parameters) report.lines.Add("PARAM " + p.name + " " + p.type + " hash=" + p.nameHash);
            foreach (var layer in controller.layers) InspectStateMachine(layer.stateMachine, layer.name, report);
            foreach (var clip in source.animationClips.Distinct()) report.lines.Add("BASECLIP " + clip.name + " @ " + AssetDatabase.GetAssetPath(clip));
            var model = AssetDatabase.LoadAssetAtPath<GameObject>(Model);
            report.lines.Add("PIPELINE " + UnityEngine.Rendering.GraphicsSettings.currentRenderPipeline);
            foreach (var r in model.GetComponentsInChildren<Renderer>(true))
                if (!r.name.StartsWith("GuideDummy")) report.lines.Add("BOUNDS " + r.name + " " + r.bounds + " supported=" + r.sharedMaterial.shader.isSupported);
        }

        private static void InspectStateMachine(AnimatorStateMachine machine, string path, Report report)
        {
            foreach (var state in machine.states)
                report.lines.Add("STATE " + path + "/" + state.state.name + " motion=" + state.state.motion + " speed=" + state.state.speed + " transitions=" + string.Join(";", state.state.transitions.Select(t => (t.destinationState ? t.destinationState.name : "exit") + ":" + string.Join(",", t.conditions.Select(c => c.parameter + c.mode + c.threshold)))));
            foreach (var child in machine.stateMachines) InspectStateMachine(child.stateMachine, path + "/" + child.stateMachine.name, report);
        }

        private const string Penguin = "Packages/com.v.gameframework.resources/Runtime/Resources/Network/PenguinCharacter.prefab";
        private const string PrefabPath = Destination + "/HaonUnityChanCharacter.prefab";
        // Stage01 counter is 1.2 units tall: treating it as a 0.90 m worktop
        // makes the 2.29-unit hair crown approximately 1.72 m. Ribbon is visual only.
        private const float FigureScale = 2.25f;
        private const float BodyHeight = 2.30f;
        private const float BodyRadius = .40f;

        private static AnimationClip Clip(string relativePath, string name = null)
        {
            var clips = AssetDatabase.LoadAllAssetsAtPath(Source + "/Animation/" + relativePath).OfType<AnimationClip>().Where(c => !c.name.StartsWith("__preview__")).ToArray();
            return name == null ? clips.Single() : clips.Single(c => c.name == name);
        }

        private static void Folder(string path)
        {
            if (AssetDatabase.IsValidFolder(path)) return;
            Folder(Path.GetDirectoryName(path).Replace('\\', '/'));
            AssetDatabase.CreateFolder(Path.GetDirectoryName(path).Replace('\\', '/'), Path.GetFileName(path));
        }

        private static void SetReference(UnityEngine.Object target, string field, UnityEngine.Object value)
        {
            var so = new SerializedObject(target);
            var p = so.FindProperty(field) ?? throw new InvalidOperationException("Missing verified field: " + field);
            p.objectReferenceValue = value;
            so.ApplyModifiedPropertiesWithoutUndo();
        }

        private static void Build(Report report)
        {
            if (AssetDatabase.LoadMainAssetAtPath(PrefabPath)) throw new InvalidOperationException("Character already exists; inspect it instead of rebuilding.");
            Folder(Destination);
            var idle = Clip("Common/StandA.FBX");
            var walk = Clip("Common/WalkA_Front.FBX");
            var run = Clip("Common/RunA_Front.FBX");
            var jump = Clip("Action Adventure(Adv)/Jump_One-cycle-Type(root).FBX", "Jump_Small root");
            var landing = Clip("Action Adventure(Adv)/Jump_One-cycle-Type(root).FBX", "Jump_ToStandC");
            var original = AssetDatabase.LoadAssetAtPath<GameObject>(Penguin);
            RuntimeAnimatorController sourceController = original.GetComponentInChildren<Animator>(true).runtimeAnimatorController;
            while (sourceController is AnimatorOverrideController over) sourceController = over.runtimeAnimatorController;
            var controllerPath = Destination + "/HaonUnityChan.controller";
            if (!AssetDatabase.LoadMainAssetAtPath(controllerPath) && !AssetDatabase.CopyAsset(AssetDatabase.GetAssetPath(sourceController), controllerPath)) throw new InvalidOperationException("Controller copy failed");
            var controller = AssetDatabase.LoadAssetAtPath<AnimatorController>(controllerPath);
            var layers = controller.layers;
            var upperMask = AssetDatabase.LoadAssetAtPath<AvatarMask>(Destination + "/HaonUpperBody.mask");
            if (!upperMask)
            {
                upperMask = new AvatarMask { name = "HaonUpperBody" };
                AssetDatabase.CreateAsset(upperMask, Destination + "/HaonUpperBody.mask");
            }
            for (int i = 0; i < (int)AvatarMaskBodyPart.LastBodyPart; i++)
                upperMask.SetHumanoidBodyPartActive((AvatarMaskBodyPart)i, i != (int)AvatarMaskBodyPart.Root && i != (int)AvatarMaskBodyPart.LeftLeg && i != (int)AvatarMaskBodyPart.RightLeg);
            for (int i = 1; i < layers.Length; i++) layers[i].avatarMask = upperMask;
            controller.layers = layers;
            var overrideController = AssetDatabase.LoadAssetAtPath<AnimatorOverrideController>(Destination + "/HaonUnityChan.overrideController");
            if (!overrideController)
            {
                overrideController = new AnimatorOverrideController(controller) { name = "HaonUnityChan" };
                AssetDatabase.CreateAsset(overrideController, Destination + "/HaonUnityChan.overrideController");
            }
            var overrides = new List<KeyValuePair<AnimationClip, AnimationClip>>();
            overrideController.GetOverrides(overrides);
            for (int i = 0; i < overrides.Count; i++)
            {
                var key = overrides[i].Key;
                var replacement = key.name.StartsWith("Walk") ? walk : key.name.StartsWith("Run") ? run : key.name == "Jump_Landing" ? landing : key.name.StartsWith("Jump") ? jump : idle;
                overrides[i] = new KeyValuePair<AnimationClip, AnimationClip>(key, replacement);
            }
            overrideController.ApplyOverrides(overrides);

            // Work on isolated prefab contents, preserving the scene and both source prefabs.
            var root = PrefabUtility.LoadPrefabContents(Penguin);
            try
            {
                root.name = "HaonUnityChanCharacter";
                var character = root.GetComponent<CharacterVo>();
                if (!character || !character.MainPiece) throw new InvalidOperationException("Missing source Character/MainPiece");
                var oldFigure = character.MainPiece.gameObject;
                var model = (GameObject)PrefabUtility.InstantiatePrefab(AssetDatabase.LoadAssetAtPath<GameObject>(Model), root.scene);
                PrefabUtility.UnpackPrefabInstance(model, PrefabUnpackMode.Completely, InteractionMode.AutomatedAction);
                model.name = "UnityChanFigure";
                model.transform.SetParent(root.transform, false);
                model.transform.localScale = Vector3.one * FigureScale;
                foreach (var guide in model.GetComponentsInChildren<Transform>(true).Where(t => t.name.StartsWith("GuideDummy")).ToArray())
                    if (guide) UnityEngine.Object.DestroyImmediate(guide.gameObject);
                var figure = model.AddComponent<GenericFigureVo>();
                var animator = model.GetComponent<Animator>();
                animator.avatar = AssetDatabase.LoadAssetAtPath<GameObject>(Model).GetComponent<Animator>().avatar;
                animator.runtimeAnimatorController = overrideController;
                animator.applyRootMotion = false;
                animator.cullingMode = AnimatorCullingMode.AlwaysAnimate;
                animator.updateMode = AnimatorUpdateMode.Normal;
                var skeleton = model.transform.Find("Root");
                if (!skeleton) throw new InvalidOperationException("Chosen model's skeleton Root is missing");
                SetReference(figure, "_generatedSkeletonRoot", skeleton);

                // Body meshes are the FullBody content. Face, eyes and spring-bone hair stay
                // attached to the original skeleton, so no bone names or humanoid paths change.
                var partObject = new GameObject("FullBody");
                partObject.transform.SetParent(model.transform, false);
                var part = partObject.AddComponent<FigurePartVo>();
                var partData = new SerializedObject(part);
                partData.FindProperty("_slotId").stringValue = "FullBody";
                partData.ApplyModifiedPropertiesWithoutUndo();
                var body = new GameObject("UnityChanBody");
                body.transform.SetParent(partObject.transform, false);
                foreach (var meshName in new[] { "Mesh_Costume_01", "Mesh_Costume_01_Skin" })
                    model.transform.Find(meshName).SetParent(body.transform, false);
                part.InvalidateContentCache();
                figure.RebuildBoneMap();
                if (!figure.BindExistingPartToSkeleton(body)) throw new InvalidOperationException("Body skeleton binding failed");
                foreach (var oldCollider in oldFigure.GetComponents<Collider>())
                {
                    if (!(oldCollider is CapsuleCollider oldCapsule)) throw new InvalidOperationException("Unexpected source collider");
                    var capsule = model.AddComponent<CapsuleCollider>();
                    EditorUtility.CopySerialized(oldCapsule, capsule);
                    capsule.height = BodyHeight / FigureScale;
                    capsule.radius = BodyRadius / FigureScale;
                    capsule.center = new Vector3(0, BodyHeight * .5f / FigureScale, 0);
                }
                if (oldFigure.TryGetComponent<Rigidbody>(out var oldBody))
                    EditorUtility.CopySerialized(oldBody, model.AddComponent<Rigidbody>());
                character.MainPiece = figure;
                UnityEngine.Object.DestroyImmediate(oldFigure);
                RemoveEmptyPieces(character);
                ValidateCharacter(root, report);
                if (!PrefabUtility.SaveAsPrefabAsset(root, PrefabPath)) throw new InvalidOperationException("Character prefab save failed");
            }
            finally { PrefabUtility.UnloadPrefabContents(root); }

            var savedCharacter = AssetDatabase.LoadAssetAtPath<GameObject>(PrefabPath).GetComponent<CharacterVo>();
            var definition = AssetDatabase.LoadMainAssetAtPath(Definition);
            var definitionData = new SerializedObject(definition);
            var characters = definitionData.FindProperty("_characters");
            int index = characters.arraySize;
            characters.InsertArrayElementAtIndex(index);
            var entry = characters.GetArrayElementAtIndex(index);
            entry.FindPropertyRelative("_characterId").stringValue = Guid.NewGuid().ToString("N");
            entry.FindPropertyRelative("_character").objectReferenceValue = savedCharacter;
            entry.FindPropertyRelative("_operation").enumValueIndex = 0;
            definitionData.ApplyModifiedPropertiesWithoutUndo();
            var setting = AssetDatabase.LoadMainAssetAtPath(Settings);
            var settingData = new SerializedObject(setting);
            settingData.FindProperty("_useDefaultCharacter").boolValue = false;
            settingData.FindProperty("_startCharacterIndex").intValue = index;
            settingData.ApplyModifiedPropertiesWithoutUndo();
            AssetDatabase.SaveAssetIfDirty(controller);
            EditorUtility.SetDirty(overrideController);
            EditorUtility.SetDirty(upperMask);
            AssetDatabase.SaveAssetIfDirty(overrideController);
            AssetDatabase.SaveAssetIfDirty(upperMask);
            AssetDatabase.SaveAssetIfDirty(definition);
            AssetDatabase.SaveAssetIfDirty(setting);
            report.lines.Add("REGISTERED " + PrefabPath + " index=" + index);
            Verify(report);
        }

        private static void ValidateCharacter(GameObject root, Report report)
        {
            var character = root.GetComponent<CharacterVo>();
            if (!character || !(character.MainPiece is GenericFigureVo figure)) throw new InvalidOperationException("Character main piece is not GenericFigure");
            var animator = figure.gameObject.GetComponent<Animator>();
            report.lines.Add("ANIMATOR CHECK exists=" + (bool)animator + " avatar=" + (animator ? animator.avatar : null) + " valid=" + (animator && animator.avatar && animator.avatar.isValid) + " human=" + (animator && animator.avatar && animator.avatar.isHuman) + " controller=" + (animator ? animator.runtimeAnimatorController : null));
            if (!animator || !animator.avatar || !animator.avatar.isHuman || !animator.avatar.isValid || !animator.runtimeAnimatorController) throw new InvalidOperationException("Invalid humanoid Animator");
            foreach (var c in root.GetComponentsInChildren<Component>(true)) if (!c) throw new InvalidOperationException("Missing script");
            foreach (var skin in root.GetComponentsInChildren<SkinnedMeshRenderer>(true))
                if (!skin.sharedMesh || skin.bones.Any(b => !b)) throw new InvalidOperationException("Broken skin: " + skin.name);
            if (root.GetComponentsInChildren<Transform>(true).Any(t => t.name.StartsWith("GuideDummy"))) throw new InvalidOperationException("Guide object remains");
            int renderers = root.GetComponentsInChildren<Renderer>(true).Length;
            figure.OnFigureInitialize();
            if (renderers != root.GetComponentsInChildren<Renderer>(true).Length) throw new InvalidOperationException("Figure initialization removed appearance");
            report.lines.Add("VALID character=" + root.name + " renderers=" + renderers + " parts=" + figure.Parts.Count + " avatar=" + animator.avatar.name + " colliders=" + root.GetComponentsInChildren<Collider>(true).Length);
        }

        private static void Verify(Report report)
        {
            Describe(AssetDatabase.LoadMainAssetAtPath(Definition), report);
            Describe(AssetDatabase.LoadMainAssetAtPath(Settings), report);
            var root = PrefabUtility.LoadPrefabContents(PrefabPath);
            try
            {
                ValidateCharacter(root, report);
                var animator = root.GetComponentInChildren<Animator>();
                animator.Rebind();
                foreach (var state in new[] { "Wait", "Walk", "Run", "JumpStart", "JumpLanding" })
                {
                    animator.SetBool("isRun", state == "Run" || state == "Walk");
                    animator.SetBool("isJump", state == "JumpStart");
                    animator.SetFloat("vertical", state == "Run" ? 1 : state == "Walk" ? .5f : 0);
                    animator.Play("Base Layer." + (state == "Walk" ? "Run" : state), 0, .25f);
                    animator.Update(.01f);
                    report.lines.Add("ANIM " + state + " human=" + animator.isHuman + " clips=" + string.Join(",", animator.GetCurrentAnimatorClipInfo(0).Select(c => c.clip.name)) + " head=" + animator.GetBoneTransform(HumanBodyBones.Head).position);
                }
                var pieces = new SerializedObject(root.GetComponent<CharacterVo>()).FindProperty("_pieces");
                report.lines.Add("SAVED secondaryPieces=" + pieces.arraySize);
            }
            finally { PrefabUtility.UnloadPrefabContents(root); }
            Preview(report);
        }

        private static bool RemoveEmptyPieces(CharacterVo character)
        {
            var data = new SerializedObject(character);
            var pieces = data.FindProperty("_pieces");
            for (int i = pieces.arraySize - 1; i >= 0; i--)
                if (!pieces.GetArrayElementAtIndex(i).objectReferenceValue) pieces.DeleteArrayElementAtIndex(i);
            return data.ApplyModifiedPropertiesWithoutUndo();
        }

        private static void FinalizeAssets(Report report)
        {
            var root = PrefabUtility.LoadPrefabContents(PrefabPath);
            try
            {
                if (RemoveEmptyPieces(root.GetComponent<CharacterVo>()))
                {
                    PrefabUtility.SaveAsPrefabAsset(root, PrefabPath);
                    report.lines.Add("Removed empty secondary-piece reference from cloned penguin.");
                }
            }
            finally { PrefabUtility.UnloadPrefabContents(root); }
            Verify(report);
        }

        private static void Preview(Report report)
        {
            var preview = new PreviewRenderUtility();
            try
            {
                var model = UnityEngine.Object.Instantiate(AssetDatabase.LoadAssetAtPath<GameObject>(PrefabPath));
                preview.AddSingleGO(model);
                model.transform.position = Vector3.zero;
                var animator = model.GetComponentInChildren<Animator>();
                animator.Rebind();
                animator.Play("Base Layer.Wait", 0, .1f);
                animator.Update(.01f);
                preview.camera.transform.position = new Vector3(3.4f, 2.0f, 5.4f);
                preview.camera.transform.LookAt(new Vector3(0, 1.35f, 0));
                preview.camera.fieldOfView = 30;
                preview.camera.nearClipPlane = .01f;
                preview.camera.farClipPlane = 30;
                preview.camera.clearFlags = CameraClearFlags.Color;
                preview.camera.backgroundColor = new Color(.13f, .17f, .19f);
                preview.lights[0].intensity = 1.3f;
                preview.lights[0].transform.rotation = Quaternion.Euler(35, -30, 0);
                preview.lights[1].intensity = .8f;
                preview.ambientColor = new Color(.6f, .6f, .6f);
                preview.BeginStaticPreview(new Rect(0, 0, 768, 768));
                preview.Render(true);
                var texture = preview.EndStaticPreview();
                File.WriteAllBytes("Library/HealingForestHaon-preview.png", texture.EncodeToPNG());
                UnityEngine.Object.DestroyImmediate(texture);
                report.lines.Add("PREVIEW Library/HealingForestHaon-preview.png");
            }
            finally { preview.Cleanup(); }
        }

        private static void Runtime(Report report)
        {
            if (!EditorApplication.isPlaying) throw new InvalidOperationException("Runtime verification requires Test Play");
            foreach (var character in UnityEngine.Object.FindObjectsByType<CharacterVo>(FindObjectsInactive.Include, FindObjectsSortMode.None))
            {
                report.lines.Add("RUNTIME " + character.name + " scene=" + character.gameObject.scene.name + " position=" + character.transform.position + " main=" + character.MainPiece);
                var animator = character.GetComponentInChildren<Animator>(true);
                if (animator) report.lines.Add("RUNTIME ANIMATOR " + animator.isHuman + " enabled=" + animator.enabled + " controller=" + animator.runtimeAnimatorController + " clips=" + string.Join(",", animator.GetCurrentAnimatorClipInfo(0).Select(c => c.clip.name)));
            }
        }

        private static void MeasureScale(Report report)
        {
            var scene = SceneManager.GetActiveScene();
            if (scene.path != "Assets/Vulcanus/MyAssets/Scenes/Base.unity") throw new InvalidOperationException("Unexpected active level");
            foreach (var go in scene.GetRootGameObjects())
                foreach (var t in go.GetComponentsInChildren<Transform>(true))
                    if (t.gameObject.activeInHierarchy && (t.name.StartsWith("kitchencounter") || t.name == "stove_multi" || t.name == "Table_1_A" || t.name == "Wall_A_1" || t.name.StartsWith("chair_") || t.name.IndexOf("door", StringComparison.OrdinalIgnoreCase) >= 0))
                    {
                        var renderers = t.GetComponentsInChildren<Renderer>().Where(r => r.enabled).ToArray();
                        if (renderers.Length == 0) continue;
                        var b = renderers[0].bounds;
                        foreach (var r in renderers.Skip(1)) b.Encapsulate(r.bounds);
                        report.lines.Add("LEVEL " + AnimationUtility.CalculateTransformPath(t, null) + " min=" + b.min.ToString("F4") + " max=" + b.max.ToString("F4") + " size=" + b.size.ToString("F4"));
                    }
            var root = PrefabUtility.LoadPrefabContents(PrefabPath);
            try
            {
                var figure = root.GetComponentInChildren<GenericFigureVo>(true);
                report.lines.Add("CHARACTER rootScale=" + root.transform.localScale + " figureScale=" + figure.transform.localScale);
                var animator = root.GetComponentInChildren<Animator>();
                animator.Rebind();
                ReportCharacterGeometry(root, "Reference", report);
                animator.Play("Base Layer.Wait", 0, .1f);
                animator.Update(.01f);
                ReportCharacterGeometry(root, "Idle", report);
                foreach (var bone in new[] {HumanBodyBones.Hips, HumanBodyBones.Chest, HumanBodyBones.Head, HumanBodyBones.LeftHand, HumanBodyBones.LeftFoot})
                    report.lines.Add("BONE " + bone + " " + root.transform.InverseTransformPoint(animator.GetBoneTransform(bone).position).ToString("F4"));
                foreach (var c in root.GetComponentsInChildren<CapsuleCollider>(true)) report.lines.Add("CAPSULE scale=" + c.transform.lossyScale + " height=" + c.height + " radius=" + c.radius + " center=" + c.center);
            }
            finally { PrefabUtility.UnloadPrefabContents(root); }
        }

        private static void FitScale(Report report)
        {
            var scene = SceneManager.GetActiveScene();
            if (scene.path != "Assets/Vulcanus/MyAssets/Scenes/Base.unity" || scene.isDirty) throw new InvalidOperationException("Scale fitting requires the confirmed, clean Base scene");
            var root = PrefabUtility.LoadPrefabContents(PrefabPath);
            try
            {
                var figure = root.GetComponentInChildren<GenericFigureVo>(true);
                var capsule = figure.gameObject.GetComponent<CapsuleCollider>();
                if (!figure || !capsule || root.transform.localScale != Vector3.one) throw new InvalidOperationException("Unexpected character structure");
                report.lines.Add("SCALE BEFORE " + figure.transform.localScale);
                figure.transform.localScale = Vector3.one * FigureScale;
                capsule.height = BodyHeight / FigureScale;
                capsule.radius = BodyRadius / FigureScale;
                capsule.center = new Vector3(0, BodyHeight * .5f / FigureScale, 0);
                ValidateCharacter(root, report);
                if (!PrefabUtility.SaveAsPrefabAsset(root, PrefabPath)) throw new InvalidOperationException("Scaled prefab save failed");
                report.lines.Add("SCALE AFTER " + figure.transform.localScale + " collisionHeight=" + BodyHeight + " collisionDiameter=" + BodyRadius * 2);
            }
            finally { PrefabUtility.UnloadPrefabContents(root); }
            MeasureScale(report);
            Verify(report);
            PreviewScaleComparison(report);
        }

        private static void PreviewScaleComparison(Report report)
        {
            var scene = SceneManager.GetActiveScene();
            var counter = scene.GetRootGameObjects().SelectMany(go => go.GetComponentsInChildren<Transform>(true)).First(t => t.name == "kitchencounter_straight_A" && t.gameObject.activeInHierarchy);
            var preview = new PreviewRenderUtility();
            try
            {
                var comparison = new GameObject("ScaleComparison");
                preview.AddSingleGO(comparison);
                for (int i = 0; i < 2; i++)
                {
                    float x = i == 0 ? 2.3f : -2.3f;
                    var model = UnityEngine.Object.Instantiate(AssetDatabase.LoadAssetAtPath<GameObject>(PrefabPath));
                    model.transform.SetParent(comparison.transform, false);
                    model.transform.localPosition = new Vector3(x, 0, .1f);
                    model.GetComponentInChildren<GenericFigureVo>().transform.localScale = Vector3.one * (i == 0 ? 1.45f : FigureScale);
                    var animator = model.GetComponentInChildren<Animator>();
                    animator.Rebind();
                    animator.Play("Base Layer.Wait", 0, .1f);
                    animator.Update(.01f);
                    var visual = new GameObject("CounterVisual");
                    visual.transform.SetParent(comparison.transform, false);
                    visual.transform.localPosition = new Vector3(x, 0, -1.7f);
                    visual.transform.localScale = counter.lossyScale;
                    visual.AddComponent<MeshFilter>().sharedMesh = counter.GetComponent<MeshFilter>().sharedMesh;
                    visual.AddComponent<MeshRenderer>().sharedMaterials = counter.GetComponent<MeshRenderer>().sharedMaterials;
                }
                preview.camera.transform.position = new Vector3(0, 2.2f, 10);
                preview.camera.transform.LookAt(new Vector3(0, 1.5f, -1));
                preview.camera.orthographic = true;
                preview.camera.orthographicSize = 2.2f;
                preview.camera.nearClipPlane = .01f;
                preview.camera.farClipPlane = 40;
                preview.camera.clearFlags = CameraClearFlags.Color;
                preview.camera.backgroundColor = new Color(.13f, .17f, .19f);
                preview.lights[0].intensity = 1.3f;
                preview.lights[0].transform.rotation = Quaternion.Euler(35, -30, 0);
                preview.lights[1].intensity = .8f;
                preview.ambientColor = new Color(.6f, .6f, .6f);
                preview.BeginStaticPreview(new Rect(0, 0, 1280, 720));
                preview.Render(true);
                var texture = preview.EndStaticPreview();
                File.WriteAllBytes("Library/HealingForestHaon-scale-comparison.png", texture.EncodeToPNG());
                UnityEngine.Object.DestroyImmediate(texture);
                report.lines.Add("COMPARISON left=before right=after, counters at identical original scene scale");
            }
            finally { preview.Cleanup(); }
        }

        private static void ReportCharacterGeometry(GameObject root, string pose, Report report)
        {
            foreach (var r in root.GetComponentsInChildren<Renderer>(true).Where(r => r.enabled && r.gameObject.activeInHierarchy))
            {
                Mesh mesh = null;
                SkinnedMeshRenderer weightedSkin = null;
                if (r is SkinnedMeshRenderer skin)
                {
                    mesh = skin.sharedMesh;
                    if (skin.bones.Length > 0) weightedSkin = skin;
                }
                else if (r.TryGetComponent<MeshFilter>(out var filter)) mesh = filter.sharedMesh;
                if (!mesh || mesh.vertexCount == 0) continue;
                var matrix = root.transform.worldToLocalMatrix * r.transform.localToWorldMatrix;
                var vertices = mesh.vertices;
                // Compute bone-weighted world vertices directly. BakeMesh can include
                // ancestor scale, which would count the figure scale twice here.
                if (weightedSkin)
                {
                    var weights = mesh.boneWeights;
                    var bindposes = mesh.bindposes;
                    var bones = weightedSkin.bones;
                    if (weights.Length != vertices.Length) throw new InvalidOperationException("Unexpected skin weights: " + r.name);
                    var matrices = bones.Select((bone, i) => root.transform.worldToLocalMatrix * bone.localToWorldMatrix * bindposes[i]).ToArray();
                    for (int i = 0; i < vertices.Length; i++)
                    {
                        var w = weights[i];
                        var v = vertices[i];
                        vertices[i] = matrices[w.boneIndex0].MultiplyPoint3x4(v) * w.weight0 + matrices[w.boneIndex1].MultiplyPoint3x4(v) * w.weight1 + matrices[w.boneIndex2].MultiplyPoint3x4(v) * w.weight2 + matrices[w.boneIndex3].MultiplyPoint3x4(v) * w.weight3;
                    }
                    matrix = Matrix4x4.identity;
                }
                var b = new Bounds(matrix.MultiplyPoint3x4(vertices[0]), Vector3.zero);
                foreach (var v in vertices) b.Encapsulate(matrix.MultiplyPoint3x4(v));
                report.lines.Add("GEOMETRY " + pose + " " + r.name + " min=" + b.min.ToString("F4") + " max=" + b.max.ToString("F4") + " size=" + b.size.ToString("F4"));
            }
        }

        internal static void Describe(UnityEngine.Object target, Report report)
        {
            if (!target) throw new InvalidOperationException("Cannot inspect null object");
            report.lines.Add("OBJECT " + target.name + " " + target.GetType().FullName + " path=" + AssetDatabase.GetAssetPath(target));
            var serialized = new SerializedObject(target);
            var prop = serialized.GetIterator();
            while (prop.NextVisible(true))
            {
                if (prop.propertyPath == "m_Script") continue;
                string value;
                switch (prop.propertyType)
                {
                    case SerializedPropertyType.ObjectReference:
                        value = prop.objectReferenceValue ? prop.objectReferenceValue.name + " @ " + AssetDatabase.GetAssetPath(prop.objectReferenceValue) : "null"; break;
                    case SerializedPropertyType.String: value = prop.stringValue; break;
                    case SerializedPropertyType.Boolean: value = prop.boolValue.ToString(); break;
                    case SerializedPropertyType.Integer: value = prop.intValue.ToString(); break;
                    case SerializedPropertyType.Float: value = prop.floatValue.ToString(); break;
                    case SerializedPropertyType.Enum: value = string.Join(",", prop.enumNames) + " selected=" + prop.enumValueIndex; break;
                    case SerializedPropertyType.Vector3: value = prop.vector3Value.ToString(); break;
                    default: value = ""; break;
                }
                report.lines.Add(prop.propertyPath + " (" + prop.propertyType + ")=" + value);
            }
        }
    }
}
