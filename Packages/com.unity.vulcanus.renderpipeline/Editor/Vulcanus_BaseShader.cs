using System;
using UnityEngine;
using UnityEngine.Rendering;

namespace UnityEditor.Rendering.Universal.ShaderGUI
{
    public enum EAlphaChannelMode_Vulcanus
    {
        Transparency,
        ColorMask
    }

    internal abstract class Vulcanus_BaseShader : BaseShaderGUI
    {
        protected static readonly GUIContent _albedoChannelModeText = new GUIContent("Albedo A Channel Mode");
        protected static readonly GUIContent _maskColorText = new GUIContent("└─[A] Mask Color", "Activates on Global Shader Keyword Enabled");

        protected MaterialProperty _albedoChannelModeProp;
        protected MaterialProperty _maskColorProp;

        private static Texture _utilityMapCache;

        public override void OnOpenGUI(Material material, MaterialEditor materialEditor)
        {
            base.OnOpenGUI(material, materialEditor);

            //if (material.GetTexture("_UtilityMap") == null)
            //{
            //    if (_utilityMapCache == null)
            //        _utilityMapCache = AssetDatabase.LoadAssetAtPath<Texture>("Packages/com.vulcanus.render-pipelines.vulcanus/Textures/MaskPack_00.png");
            //    material.SetTexture("_UtilityMap", _utilityMapCache);
            //}
        }

        public override void FindProperties(MaterialProperty[] properties)
        {
            base.FindProperties(properties);
            _albedoChannelModeProp = FindProperty("_AbedoChannelMode", properties);
            _maskColorProp = FindProperty("_MaskColor", properties, false);
        }

        public override void DrawSurfaceOptions(Material material)
        {
            if (material == null)
                throw new ArgumentNullException("material");

            EditorGUIUtility.labelWidth = 0f;

            DrawCustomSurfaceOptions(material);

            DoPopup(Styles.surfaceType, surfaceTypeProp, Enum.GetNames(typeof(SurfaceType)));
            if ((SurfaceType)material.GetFloat("_Surface") == SurfaceType.Transparent)
                DoPopup(Styles.blendingMode, blendModeProp, Enum.GetNames(typeof(BlendMode)));

            EditorGUI.BeginChangeCheck();
            EditorGUI.showMixedValue = cullingProp.hasMixedValue;
            var culling = (RenderFace)cullingProp.floatValue;
            culling = (RenderFace)EditorGUILayout.EnumPopup(Styles.cullingText, culling);
            if (EditorGUI.EndChangeCheck())
            {
                materialEditor.RegisterPropertyChangeUndo(Styles.cullingText.text);
                cullingProp.floatValue = (float)culling;
                material.doubleSidedGI = (RenderFace)cullingProp.floatValue != RenderFace.Front;
            }

            EditorGUI.showMixedValue = false;

            DoPopup(_albedoChannelModeText, _albedoChannelModeProp, Enum.GetNames(typeof(EAlphaChannelMode_Vulcanus)));
            if ((EAlphaChannelMode_Vulcanus)_albedoChannelModeProp.floatValue != EAlphaChannelMode_Vulcanus.Transparency)
                return;

            EditorGUI.BeginChangeCheck();
            EditorGUI.showMixedValue = alphaClipProp.hasMixedValue;
            var alphaClipEnabled = EditorGUILayout.Toggle(Styles.alphaClipText, alphaClipProp.floatValue == 1);
            if (EditorGUI.EndChangeCheck())
                alphaClipProp.floatValue = alphaClipEnabled ? 1 : 0;

            EditorGUI.showMixedValue = false;

            if (alphaClipProp.floatValue == 1)
                materialEditor.ShaderProperty(alphaCutoffProp, Styles.alphaClipThresholdText, 1);
        }

        public override void DrawBaseProperties(Material material)
        {
            if (baseMapProp == null || baseColorProp == null)
                return;

            materialEditor.TexturePropertySingleLine(Styles.baseMap, baseMapProp, baseColorProp);
            if (material.HasProperty("_MainTex"))
            {
                material.SetTexture("_MainTex", baseMapProp.textureValue);
                var baseMapTiling = baseMapProp.textureScaleAndOffset;
                material.SetTextureScale("_MainTex", new Vector2(baseMapTiling.x, baseMapTiling.y));
                material.SetTextureOffset("_MainTex", new Vector2(baseMapTiling.z, baseMapTiling.w));
            }

            if ((EAlphaChannelMode_Vulcanus)_albedoChannelModeProp.floatValue == EAlphaChannelMode_Vulcanus.ColorMask)
                materialEditor.ShaderProperty(_maskColorProp, _maskColorText);
        }

        protected virtual void DrawCustomSurfaceOptions(Material material)
        {
        }

        protected static void SetCommonMaterialKeywords(Material material)
        {
            if (material.HasProperty("_AbedoChannelMode"))
            {
                var channelMode = (EAlphaChannelMode_Vulcanus)material.GetFloat("_AbedoChannelMode");
                switch (channelMode)
                {
                    case EAlphaChannelMode_Vulcanus.Transparency:
                        material.DisableKeyword("_ALBEDO_ALPHA_MASKCOLOR");
                        break;
                    case EAlphaChannelMode_Vulcanus.ColorMask:
                        material.EnableKeyword("_ALBEDO_ALPHA_MASKCOLOR");
                        break;
                }
            }

            if (material.HasProperty("_UberMap"))
            {
                var hasValidUberMap = material.GetTexture("_UberMap") != null;
                CoreUtils.SetKeyword(material, "_UBERMAP", hasValidUberMap);
            }

            if (material.HasProperty("_BumpMap"))
                CoreUtils.SetKeyword(material, "_NORMALMAP", material.GetTexture("_BumpMap"));

            if (material.HasProperty("_DyeingMaskMap"))
            {
                var hasValidDyeingMask = material.GetTexture("_DyeingMaskMap") != null;
                CoreUtils.SetKeyword(material, "_DYEINGMASK", hasValidDyeingMask);
            }

            if (material.HasProperty("_Fog"))
                CoreUtils.SetKeyword(material, "_FOG_OFF", material.GetFloat("_Fog") == 1);
        }

        protected static void SetupBaseMaterialBlendMode(Material material, bool useAlbedoChannelTransparencyGate, bool clearVulcanusFlagsOnTransparent)
        {
            if (material == null)
                throw new ArgumentNullException("material");

            var alphaClip = false;
            if (useAlbedoChannelTransparencyGate)
            {
                if (material.HasProperty("_AbedoChannelMode") && (EAlphaChannelMode_Vulcanus)material.GetFloat("_AbedoChannelMode") == EAlphaChannelMode_Vulcanus.Transparency)
                {
                    if (material.HasProperty("_AlphaClip"))
                        alphaClip = material.GetFloat("_AlphaClip") >= 0.5f;

                    CoreUtils.SetKeyword(material, "_ALPHATEST_ON", alphaClip);
                }
                else
                {
                    CoreUtils.SetKeyword(material, "_ALPHATEST_ON", false);
                }
            }
            else
            {
                if (material.HasProperty("_AlphaClip"))
                    alphaClip = material.GetFloat("_AlphaClip") >= 0.5f;

                CoreUtils.SetKeyword(material, "_ALPHATEST_ON", alphaClip);
            }

            if (!material.HasProperty("_Surface"))
                return;

            var surfaceType = (SurfaceType)material.GetFloat("_Surface");
            if (surfaceType == SurfaceType.Opaque)
            {
                if (alphaClip)
                {
                    if ((int)RenderQueue.Transparent <= material.renderQueue)
                        material.renderQueue = (int)RenderQueue.AlphaTest;
                    material.SetOverrideTag("RenderType", "TransparentCutout");
                }
                else
                {
                    if ((int)RenderQueue.Transparent <= material.renderQueue)
                        material.renderQueue = (int)RenderQueue.Geometry;
                    material.SetOverrideTag("RenderType", "Opaque");
                }

                material.SetInt("_SrcBlend", (int)UnityEngine.Rendering.BlendMode.One);
                material.SetInt("_DstBlend", (int)UnityEngine.Rendering.BlendMode.Zero);
                material.SetInt("_ZWrite", 1);
                material.DisableKeyword("_ALPHAPREMULTIPLY_ON");
                material.SetShaderPassEnabled("ShadowCaster", true);
                return;
            }

            var blendMode = (BlendMode)material.GetFloat("_Blend");
            switch (blendMode)
            {
                case BlendMode.Alpha:
                    material.SetInt("_SrcBlend", (int)UnityEngine.Rendering.BlendMode.SrcAlpha);
                    material.SetInt("_DstBlend", (int)UnityEngine.Rendering.BlendMode.OneMinusSrcAlpha);
                    material.DisableKeyword("_ALPHAPREMULTIPLY_ON");
                    break;
                case BlendMode.Premultiply:
                    material.SetInt("_SrcBlend", (int)UnityEngine.Rendering.BlendMode.One);
                    material.SetInt("_DstBlend", (int)UnityEngine.Rendering.BlendMode.OneMinusSrcAlpha);
                    material.EnableKeyword("_ALPHAPREMULTIPLY_ON");
                    break;
                case BlendMode.Additive:
                    material.SetInt("_SrcBlend", (int)UnityEngine.Rendering.BlendMode.SrcAlpha);
                    material.SetInt("_DstBlend", (int)UnityEngine.Rendering.BlendMode.One);
                    material.DisableKeyword("_ALPHAPREMULTIPLY_ON");
                    break;
                case BlendMode.Multiply:
                    material.SetInt("_SrcBlend", (int)UnityEngine.Rendering.BlendMode.DstColor);
                    material.SetInt("_DstBlend", (int)UnityEngine.Rendering.BlendMode.Zero);
                    material.DisableKeyword("_ALPHAPREMULTIPLY_ON");
                    material.EnableKeyword("_ALPHAMODULATE_ON");
                    break;
            }

            material.SetOverrideTag("RenderType", "Transparent");
            if (material.renderQueue < (int)RenderQueue.Transparent - 100)
                material.renderQueue = (int)RenderQueue.Transparent;

            material.SetInt("_ZWrite", 0);
            material.SetShaderPassEnabled("ShadowCaster", false);

            if (!clearVulcanusFlagsOnTransparent)
                return;

            if (material.HasProperty("_ReceiveGlitter"))
                material.SetFloat("_ReceiveGlitter", 0);
            if (material.HasProperty("_ReceiveSilhouette"))
                material.SetFloat("_ReceiveSilhouette", 0);
        }
    }
}
