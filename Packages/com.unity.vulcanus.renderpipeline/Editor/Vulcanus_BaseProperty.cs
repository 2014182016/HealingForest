using System;
using UnityEngine;
using UnityEngine.Rendering;

namespace UnityEditor.Rendering.Universal.ShaderGUI
{
    public class Vulcanus_BaseProperty
    {
        public enum WorkflowMode
        {
            Specular = 0,
            Metallic
        }

        protected static class CommonStyles
        {
            public static readonly GUIContent SimpleLitUberMapText = new GUIContent("Uber Map", "(1, 1, 1, 1) On Empty\n[R]: Specular\n[G]: Smoothness\n[B]: Emission\n[A]: Empty");
            public static readonly GUIContent LitUberMapText = new GUIContent("Uber Map", "(1, 1, 1, 1) On Empty\n[R]: Metallic Or Specular\n[G]: Smoothness\n[B]: Emission\n[A]: Empty");
            public static readonly GUIContent SpecularColorTextA = new GUIContent("└─[R] Specular Color");
            public static readonly GUIContent SpecularColorTextB = new GUIContent("Specular Color");
            public static readonly GUIContent SmoothnessTextA = new GUIContent("└─[G] Smoothness");
            public static readonly GUIContent SmoothnessTextB = new GUIContent("Smoothness");
            public static readonly GUIContent EmissionPowerTextA = new GUIContent("└─[B] Emission Power");
            public static readonly GUIContent EmissionPowerTextB = new GUIContent("Emission Power");
            public static readonly GUIContent EmptyText = new GUIContent("└─[A] Empty");
            public static readonly GUIContent MetallicTextA = new GUIContent("└─[R] Metallic");
            public static readonly GUIContent MetallicTextB = new GUIContent("Metallic");
            public static readonly GUIContent TriplanarTiling = new GUIContent("└─Triplanar Tiling");
            public static readonly GUIContent TriplanarSmoothness = new GUIContent("└─Triplanar Smoothness");

            public static readonly GUIContent DyeingMaskText = new GUIContent("Dyeing Mask");
            public static readonly GUIContent DyeingMaskTextureModeText = new GUIContent("└─Texture Dyeing(On/Off)");
            public static readonly GUIContent DyeingColorRText = new GUIContent("└─R Channel Color");
            public static readonly GUIContent DyeingColorGText = new GUIContent("└─G Channel Color");
            public static readonly GUIContent DyeingColorBText = new GUIContent("└─B Channel Color");
            public static readonly GUIContent DyeingColorAText = new GUIContent("└─A Channel Color");

            public static readonly GUIContent ReceiveSilhouetteText = new GUIContent("Receive Silhouette", "When Enabled, Silhouette can affect on to this GameOject");
            public static readonly GUIContent ReceiveDecalText = new GUIContent("Receive Decal", "When Enabled, Decal can affect on to this GameOject");

            public static readonly GUIContent BdrfFersnelRatioText = new GUIContent("Bdrf Fersnel Ratio");
            public static readonly GUIContent RimLightLabelText = new GUIContent("Rim Light", "");
            public static readonly GUIContent RimLightColorText = new GUIContent("└─Color");
            public static readonly GUIContent RimLightPowerText = new GUIContent("└─Power");

            public static readonly GUIContent SubRimLightLabelText = new GUIContent("Sub Rim Light", "Used On Programming Level");
            public static readonly GUIContent SubRimLightColorText = new GUIContent("└─Color");
            public static readonly GUIContent SubRimLightPowerText = new GUIContent("└─Power");

            public static readonly GUIContent UtilityMapText = new GUIContent("Utility Map");
            public static readonly GUIContent DissolveColorThicknessText = new GUIContent("└─Dissolve Color & Thickness");
            public static readonly GUIContent DissolveText = new GUIContent("└─Dissolve");
            public static readonly GUIContent DitherAlphaText = new GUIContent("└─Dither Alpha");
            public static readonly GUIContent AreaClippingText = new GUIContent("└─Clipping Area");
            public static readonly GUIContent SSClipVariablesText = new GUIContent("SS Clip Variables");
            public static readonly GUIContent SwapObjectRatioText = new GUIContent("└─Swap Object Ratio");
            public static readonly GUIContent SwapObjectSignText = new GUIContent("└─Swap Object Sign");
            public static readonly GUIContent SwapThicknessText = new GUIContent("└─Swap Thickness");
            public static readonly GUIContent _AreaClippingText = new GUIContent("Clipping Area");

            public static readonly GUIContent StencilStateText = new GUIContent("Stencil State");
            public static readonly GUIContent StencilReadMaskText = new GUIContent("└─Stencil Read Mask");
            public static readonly GUIContent StencilRefText = new GUIContent("└─Stencil Ref");
            public static readonly GUIContent StencilCompText = new GUIContent("└─Stencil Comp");
            public static readonly GUIContent PassOperationText = new GUIContent("└─Pass Operation");
            public static readonly GUIContent FailOperationText = new GUIContent("└─Fail Operation");
            public static readonly GUIContent ZFailOperationText = new GUIContent("└─ZFail Operation");
        }

        protected MaterialProperty _workflowModeProp;
        protected MaterialProperty _triplanarMappingProp;
        protected MaterialProperty _textureDyeingProp;
        protected MaterialProperty _uberMapProp;
        protected MaterialProperty _matallicProp;
        protected MaterialProperty _smoothnessProp;
        protected MaterialProperty _specColorProp;
        protected MaterialProperty _emissionPowerProp;
        protected MaterialProperty _TriplanarTilingProp;
        protected MaterialProperty _triplanarSmoothnessProp;
        protected MaterialProperty _dyeingMaskProp;
        protected MaterialProperty _dyeing_Color_RProp;
        protected MaterialProperty _dyeing_Color_GProp;
        protected MaterialProperty _dyeing_Color_BProp;
        protected MaterialProperty _dyeing_Color_AProp;
        protected MaterialProperty _dyeing_Texture_RProp;
        protected MaterialProperty _dyeing_Texture_GProp;
        protected MaterialProperty _dyeing_Texture_BProp;
        protected MaterialProperty _dyeing_Texture_AProp;
        protected MaterialProperty _dyeing_Texture_tilingProp;
        protected MaterialProperty _receiveSilhouetteProp;
        protected MaterialProperty _receiveDecalProp;
        protected MaterialProperty _bdrfFersnelRatioProp;
        protected MaterialProperty _rimLightColorProp;
        protected MaterialProperty _rimLightPowerProp;
        protected MaterialProperty _subRimLightColorProp;
        protected MaterialProperty _subRimLightPowerProp;
        protected MaterialProperty _utilityMapProp;
        protected MaterialProperty _dissolveColorThicknessProp;
        protected MaterialProperty _dissolveProp;
        protected MaterialProperty _ditherAlphaProp;
        protected MaterialProperty _sSClipVariablesProp;
        protected MaterialProperty _SwapObjectRatioProp;
        protected MaterialProperty _SwapObjectSignProp;
        protected MaterialProperty _swapThicknessProp;
        protected MaterialProperty _ClippingAreaProp;
        protected MaterialProperty _StencilReadMaskProp;
        protected MaterialProperty _StencilRefProp;
        protected MaterialProperty _StencilCompProp;
        protected MaterialProperty _PassOperationProp;
        protected MaterialProperty _FailOperationProp;
        protected MaterialProperty _ZFailOperationProp;
        protected MaterialProperty _bumpMapProp;
        protected MaterialProperty _bumpScaleProp;

        private bool _stencilStateToggle;

        public MaterialProperty WorkflowModeProp => _workflowModeProp;
        public MaterialProperty TriplanarMappingProp => _triplanarMappingProp;
        public MaterialProperty BumpMapProp => _bumpMapProp;
        public MaterialProperty BumpScaleProp => _bumpScaleProp;

        public virtual void FindProperties(MaterialProperty[] properties)
        {
            _workflowModeProp = BaseShaderGUI.FindProperty("_WorkflowMode", properties, false);
            _triplanarMappingProp = BaseShaderGUI.FindProperty("_TRIPLANAR_MAPPING", properties, false);
            _TriplanarTilingProp = BaseShaderGUI.FindProperty("_TriplanarTiling", properties, false);
            _triplanarSmoothnessProp = BaseShaderGUI.FindProperty("_TriplanarSmoothness", properties, false);

            _uberMapProp = BaseShaderGUI.FindProperty("_UberMap", properties, false);
            _matallicProp = BaseShaderGUI.FindProperty("_Metallic", properties, false);
            _specColorProp = BaseShaderGUI.FindProperty("_SpecColor", properties, false);
            _smoothnessProp = BaseShaderGUI.FindProperty("_Smoothness", properties, false);
            _emissionPowerProp = BaseShaderGUI.FindProperty("_EmissionPower", properties, false);
            _bumpMapProp = BaseShaderGUI.FindProperty("_BumpMap", properties, false);
            _bumpScaleProp = BaseShaderGUI.FindProperty("_BumpScale", properties, false);

            _dyeingMaskProp = BaseShaderGUI.FindProperty("_DyeingMaskMap", properties, false);
            _textureDyeingProp = BaseShaderGUI.FindProperty("_TEXTURE_DYEING", properties, false);
            _dyeing_Color_RProp = BaseShaderGUI.FindProperty("_Dyeing_Color_R", properties, false);
            _dyeing_Color_GProp = BaseShaderGUI.FindProperty("_Dyeing_Color_G", properties, false);
            _dyeing_Color_BProp = BaseShaderGUI.FindProperty("_Dyeing_Color_B", properties, false);
            _dyeing_Color_AProp = BaseShaderGUI.FindProperty("_Dyeing_Color_A", properties, false);
            _dyeing_Texture_RProp = BaseShaderGUI.FindProperty("_Dyeing_Texture_R", properties, false);
            _dyeing_Texture_GProp = BaseShaderGUI.FindProperty("_Dyeing_Texture_G", properties, false);
            _dyeing_Texture_BProp = BaseShaderGUI.FindProperty("_Dyeing_Texture_B", properties, false);
            _dyeing_Texture_AProp = BaseShaderGUI.FindProperty("_Dyeing_Texture_A", properties, false);
            _dyeing_Texture_tilingProp = BaseShaderGUI.FindProperty("_Dyeing_Texture_Tiling", properties, false);

            _receiveSilhouetteProp = BaseShaderGUI.FindProperty("_ReceiveSilhouette", properties, false);
            _receiveDecalProp = BaseShaderGUI.FindProperty("_ReceiveDecal", properties, false);
            _bdrfFersnelRatioProp = BaseShaderGUI.FindProperty("_BdrfFersnelRatio", properties, false);
            _rimLightColorProp = BaseShaderGUI.FindProperty("_RimColor", properties, false);
            _rimLightPowerProp = BaseShaderGUI.FindProperty("_RimPower", properties, false);
            _subRimLightColorProp = BaseShaderGUI.FindProperty("_SubRimColor", properties, false);
            _subRimLightPowerProp = BaseShaderGUI.FindProperty("_SubRimPower", properties, false);
            _utilityMapProp = BaseShaderGUI.FindProperty("_UtilityMap", properties, false);
            _dissolveColorThicknessProp = BaseShaderGUI.FindProperty("_DissolveColorThickness", properties, false);
            _dissolveProp = BaseShaderGUI.FindProperty("_Dissolve", properties, false);
            _ditherAlphaProp = BaseShaderGUI.FindProperty("_DitherAlpha", properties, false);
            _sSClipVariablesProp = BaseShaderGUI.FindProperty("_SSClipVariables", properties, false);
            _SwapObjectRatioProp = BaseShaderGUI.FindProperty("_SwapObjectRatio", properties, false);
            _SwapObjectSignProp = BaseShaderGUI.FindProperty("_SwapObjectSign", properties, false);
            _swapThicknessProp = BaseShaderGUI.FindProperty("_SwapThickness", properties, false);
            _ClippingAreaProp = BaseShaderGUI.FindProperty("_ClippingArea", properties, false);

            _StencilReadMaskProp = BaseShaderGUI.FindProperty("_StencilReadMask", properties, true);
            _StencilRefProp = BaseShaderGUI.FindProperty("_StencilRef", properties, true);
            _StencilCompProp = BaseShaderGUI.FindProperty("_StencilComp", properties, true);
            _PassOperationProp = BaseShaderGUI.FindProperty("_PassOperation", properties, true);
            _FailOperationProp = BaseShaderGUI.FindProperty("_FailOperation", properties, true);
            _ZFailOperationProp = BaseShaderGUI.FindProperty("_ZFailOperation", properties, true);
        }


        public virtual int CalculateShaderCost(Material material)
        {
            if (material == null)
                throw new ArgumentNullException(nameof(material));

            var isTextureDyeing = material.IsKeywordEnabled("_TEXTURE_DYEING_ON");
            var isTriplanar = material.IsKeywordEnabled("_TRIPLANAR_MAPPING_ON");

            var hasUberMap = HasMeaningfulTexture(material, "_UberMap");
            var hasDyeingMaskMap = HasMeaningfulTexture(material, "_DyeingMaskMap");
            var hasBumpMap = HasMeaningfulTexture(material, "_BumpMap");

            // Approximate cycle-like weights for inspector guidance.
            // These are relative points, not hardware-specific GPU cycles.
            const int sample2DCost = 8;
            const int triplanarMathOverhead = 14;
            const int uberDecodeCost = 3;
            const int dyeMaskWeightCost = 12;
            const int dyeingColorBlendCost = 4;
            const int textureDyeingAccumulationCost = 20;
            const int normalUnpackCost = 2;

            var sampleCost = isTriplanar
                ? (sample2DCost * 3) + triplanarMathOverhead
                : sample2DCost;

            var cost = sampleCost; // _BaseMap

            if (hasUberMap == true)
                cost += sampleCost + uberDecodeCost;

            if (hasDyeingMaskMap)
            {
                cost += sampleCost + dyeMaskWeightCost + dyeingColorBlendCost;

                if (isTextureDyeing)
                    cost += (sampleCost * 4) + textureDyeingAccumulationCost;
            }

            if (hasBumpMap == true)
                cost += sample2DCost + normalUnpackCost;

            return cost;

            static bool HasMeaningfulTexture(Material material, string propertyName)
            {
                if (!material.HasProperty(propertyName))
                    return false;

                var texture = material.GetTexture(propertyName);
                if (texture == null)
                    return false;

                return texture.width > 1 && texture.height > 1;
            }
        }

        public static void DrawCost(int cost)
        {
            const int maxVisualCost = 320;
            const float gaugeHeight = 24f;

            cost = Mathf.Max(0, cost);

            var fillRatio = Mathf.Clamp01(cost / (float)maxVisualCost);
            var statusText = GetCostStatus(cost);
            var gaugeColor = GetCostColor(cost);
            var gaugeBackgroundColor = EditorGUIUtility.isProSkin
                ? new Color(0.18f, 0.18f, 0.18f, 1f)
                : new Color(0.78f, 0.78f, 0.78f, 1f);

            using (new EditorGUILayout.VerticalScope("HelpBox"))
            {
                using (new EditorGUILayout.HorizontalScope())
                {
                    EditorGUILayout.LabelField("Shader Cost", EditorStyles.boldLabel);
                    GUILayout.FlexibleSpace();
                    EditorGUILayout.LabelField($"{cost} ({statusText})", GUILayout.Width(110f));
                }

                var gaugeRect = EditorGUILayout.GetControlRect(false, gaugeHeight);
                EditorGUI.DrawRect(gaugeRect, gaugeBackgroundColor);

                var fillRect = new Rect(gaugeRect.x + 1f, gaugeRect.y + 1f, 0f, Mathf.Max(0f, gaugeRect.height - 2f));
                fillRect.width = Mathf.Max(0f, (gaugeRect.width - 2f) * fillRatio);
                EditorGUI.DrawRect(fillRect, gaugeColor);
            }

            static string GetCostStatus(int shaderCost)
            {
                if (shaderCost >= 140)
                    return "Very High";
                if (shaderCost >= 80)
                    return "High";
                if (shaderCost >= 40)
                    return "Moderate";
                return "Low";
            }

            static Color GetCostColor(int shaderCost)
            {
                if (shaderCost >= 140)
                    return new Color(0.86f, 0.23f, 0.18f, 1f);
                if (shaderCost >= 80)
                    return new Color(0.95f, 0.55f, 0.16f, 1f);
                if (shaderCost >= 40)
                    return new Color(0.95f, 0.8f, 0.2f, 1f);
                return new Color(0.27f, 0.7f, 0.29f, 1f);
            }
        }


        public bool DrawTriplanarMap(MaterialEditor materialEditor)
        {
            if (_triplanarMappingProp != null)
            {
                EditorGUI.showMixedValue = _triplanarMappingProp.hasMixedValue;
                materialEditor.ShaderProperty(_triplanarMappingProp, "Triplanar Mapping(On/Off)");
            }
            EditorGUI.showMixedValue = false;

            if (0.5f < _triplanarMappingProp.floatValue)
            {
                using (var scope = new EditorGUI.ChangeCheckScope())
                {
                    materialEditor.ShaderProperty(_TriplanarTilingProp, CommonStyles.TriplanarTiling);
                    if (scope.changed == true)
                        _TriplanarTilingProp.floatValue = Mathf.Max(0, _TriplanarTilingProp.floatValue);
                }
                materialEditor.ShaderProperty(_triplanarSmoothnessProp, CommonStyles.TriplanarSmoothness);
                return true;
            }

            return false;
        }

        public void DrawUberMapSimpleLit(Material material, MaterialEditor materialEditor)
        {
            var hasValidUberMap = false;
            if (material.HasProperty("_UberMap"))
                hasValidUberMap = material.GetTexture("_UberMap") != null;

            materialEditor.TexturePropertySingleLine(CommonStyles.SimpleLitUberMapText, _uberMapProp);
            materialEditor.ShaderProperty(_specColorProp, hasValidUberMap ? CommonStyles.SpecularColorTextA : CommonStyles.SpecularColorTextB);
            materialEditor.ShaderProperty(_smoothnessProp, hasValidUberMap ? CommonStyles.SmoothnessTextA : CommonStyles.SmoothnessTextB);
            materialEditor.ShaderProperty(_emissionPowerProp, hasValidUberMap ? CommonStyles.EmissionPowerTextA : CommonStyles.EmissionPowerTextB);

            if (hasValidUberMap)
                EditorGUILayout.LabelField(CommonStyles.EmptyText);
        }

        public void DrawUberMapLit(Material material, MaterialEditor materialEditor)
        {
            var hasValidUberMap = _uberMapProp.textureValue != null;

            materialEditor.TexturePropertySingleLine(CommonStyles.LitUberMapText, _uberMapProp);
            switch ((WorkflowMode)_workflowModeProp.floatValue)
            {
                case WorkflowMode.Metallic:
                    materialEditor.ShaderProperty(_matallicProp, hasValidUberMap ? CommonStyles.MetallicTextA : CommonStyles.MetallicTextB);
                    break;
                case WorkflowMode.Specular:
                    materialEditor.ShaderProperty(_specColorProp, hasValidUberMap ? CommonStyles.SpecularColorTextA : CommonStyles.SpecularColorTextB);
                    break;
            }

            materialEditor.ShaderProperty(_smoothnessProp, hasValidUberMap ? CommonStyles.SmoothnessTextA : CommonStyles.SmoothnessTextB);
            materialEditor.ShaderProperty(_emissionPowerProp, hasValidUberMap ? CommonStyles.EmissionPowerTextA : CommonStyles.EmissionPowerTextB);

            if (hasValidUberMap)
                EditorGUILayout.LabelField(CommonStyles.EmptyText);
        }

        public void DrawDyeingMask(Material material, MaterialEditor materialEditor)
        {
            if (!material.HasProperty("_DyeingMaskMap"))
                return;

            materialEditor.TexturePropertySingleLine(CommonStyles.DyeingMaskText, _dyeingMaskProp);
            var hasDyeingMaskMap = material.GetTexture("_DyeingMaskMap") != null;
            if (!hasDyeingMaskMap)
                return;

            if (_textureDyeingProp == null)
                return;
            {
                EditorGUI.showMixedValue = _textureDyeingProp.hasMixedValue;
                materialEditor.ShaderProperty(_textureDyeingProp, CommonStyles.DyeingMaskTextureModeText);
                EditorGUI.showMixedValue = false;
            }

            if (_textureDyeingProp.floatValue == 0)
            {
                materialEditor.ShaderProperty(_dyeing_Color_RProp, CommonStyles.DyeingColorRText);
                materialEditor.ShaderProperty(_dyeing_Color_GProp, CommonStyles.DyeingColorGText);
                materialEditor.ShaderProperty(_dyeing_Color_BProp, CommonStyles.DyeingColorBText);
                materialEditor.ShaderProperty(_dyeing_Color_AProp, CommonStyles.DyeingColorAText);
            }
            else
            {
                var vectorValue = _dyeing_Texture_tilingProp.vectorValue;

                using (var changeCheckScope = new EditorGUI.ChangeCheckScope())
                {
                    using (new GUILayout.HorizontalScope())
                    {
                        materialEditor.ShaderProperty(_dyeing_Color_RProp, CommonStyles.DyeingColorRText);
                        if (_dyeing_Texture_RProp.textureValue != null)
                            using (new LabelWidthScope_ZammySmith(5))
                                vectorValue.x = Mathf.Max(0.01f, EditorGUILayout.FloatField(" ", vectorValue.x, GUILayout.Width(50)));
                        var thumbSize = EditorGUIUtility.singleLineHeight;
                        var rect = EditorGUILayout.GetControlRect(false, thumbSize, GUILayout.Width(thumbSize + 10));
                        using (var scope = new EditorGUI.ChangeCheckScope())
                        {
                            materialEditor.TexturePropertyMiniThumbnail(rect, _dyeing_Texture_RProp, string.Empty, string.Empty);
                            if (scope.changed == true)
                            {
                                vectorValue.x = (_dyeing_Texture_RProp.textureValue == null) ? 0 : 1;
                            }
                        }
                    }
                    using (new GUILayout.HorizontalScope())
                    {
                        materialEditor.ShaderProperty(_dyeing_Color_GProp, CommonStyles.DyeingColorGText);
                        if (_dyeing_Texture_GProp.textureValue != null)
                            using (new LabelWidthScope_ZammySmith(5))
                                vectorValue.y = Mathf.Max(0.01f, EditorGUILayout.FloatField(" ", vectorValue.y, GUILayout.Width(50)));
                        var thumbSize = EditorGUIUtility.singleLineHeight;
                        var rect = EditorGUILayout.GetControlRect(false, thumbSize, GUILayout.Width(thumbSize + 10));
                        using (var scope = new EditorGUI.ChangeCheckScope())
                        {
                            materialEditor.TexturePropertyMiniThumbnail(rect, _dyeing_Texture_GProp, string.Empty, string.Empty);
                            if (scope.changed == true)
                            {
                                vectorValue.y = (_dyeing_Texture_GProp.textureValue == null) ? 0 : 1;
                            }
                        }
                    }
                    using (new GUILayout.HorizontalScope())
                    {
                        materialEditor.ShaderProperty(_dyeing_Color_BProp, CommonStyles.DyeingColorBText);
                        if (_dyeing_Texture_BProp.textureValue != null)
                            using (new LabelWidthScope_ZammySmith(5))
                                vectorValue.z = Mathf.Max(0.01f, EditorGUILayout.FloatField(" ", vectorValue.z, GUILayout.Width(50)));
                        var thumbSize = EditorGUIUtility.singleLineHeight;
                        var rect = EditorGUILayout.GetControlRect(false, thumbSize, GUILayout.Width(thumbSize + 10));
                        using (var scope = new EditorGUI.ChangeCheckScope())
                        {
                            materialEditor.TexturePropertyMiniThumbnail(rect, _dyeing_Texture_BProp, string.Empty, string.Empty);
                            if (scope.changed == true)
                            {
                                vectorValue.z = (_dyeing_Texture_BProp.textureValue == null) ? 0 : 1;
                            }
                        }
                    }
                    using (new GUILayout.HorizontalScope())
                    {
                        materialEditor.ShaderProperty(_dyeing_Color_AProp, CommonStyles.DyeingColorAText);
                        if (_dyeing_Texture_AProp.textureValue != null)
                            using (new LabelWidthScope_ZammySmith(5))
                                vectorValue.w = Mathf.Max(0.01f, EditorGUILayout.FloatField(" ", vectorValue.w, GUILayout.Width(50)));
                        var thumbSize = EditorGUIUtility.singleLineHeight;
                        var rect = EditorGUILayout.GetControlRect(false, thumbSize, GUILayout.Width(thumbSize + 10));
                        using (var scope = new EditorGUI.ChangeCheckScope())
                        {
                            materialEditor.TexturePropertyMiniThumbnail(rect, _dyeing_Texture_AProp, string.Empty, string.Empty);
                            if (scope.changed == true)
                            {
                                vectorValue.w = (_dyeing_Texture_AProp.textureValue == null) ? 0 : 1;
                            }
                        }
                    }

                    if (changeCheckScope.changed == true)
                    {
                        _dyeing_Texture_tilingProp.vectorValue = vectorValue;
                    }
                }
            }
        }

        public void DrawCommon(Material material, MaterialEditor materialEditor)
        {
            var backgroundColorBackup = GUI.backgroundColor;
            GUI.backgroundColor = Color.grey;
            using (new EditorGUILayout.VerticalScope("Helpbox"))
            {
                using (var toggleGroup = new EditorGUILayout.ToggleGroupScope(CommonStyles.StencilStateText, _stencilStateToggle))
                {
                    _stencilStateToggle = toggleGroup.enabled;
                    if (toggleGroup.enabled)
                    {
                        materialEditor.ShaderProperty(_StencilReadMaskProp, CommonStyles.StencilReadMaskText);
                        materialEditor.ShaderProperty(_StencilRefProp, CommonStyles.StencilRefText);
                        materialEditor.ShaderProperty(_StencilCompProp, CommonStyles.StencilCompText);
                        materialEditor.ShaderProperty(_PassOperationProp, CommonStyles.PassOperationText);
                        materialEditor.ShaderProperty(_FailOperationProp, CommonStyles.FailOperationText);
                        materialEditor.ShaderProperty(_ZFailOperationProp, CommonStyles.ZFailOperationText);
                    }
                }
            }

            GUI.backgroundColor = backgroundColorBackup;

            backgroundColorBackup = GUI.backgroundColor;
            GUI.backgroundColor = Color.green;
            EditorGUILayout.BeginVertical("HelpBox");
            {
                EditorGUILayout.LabelField("Vulcanus");

                EditorGUI.BeginChangeCheck();
                {
                    EditorGUI.showMixedValue = _receiveSilhouetteProp.hasMixedValue;
                    _receiveSilhouetteProp.floatValue = EditorGUILayout.Toggle(CommonStyles.ReceiveSilhouetteText, _receiveSilhouetteProp.floatValue == 1.0f) ? 1 : 0;
                    EditorGUI.showMixedValue = false;

                    EditorGUI.showMixedValue = _receiveSilhouetteProp.hasMixedValue;
                    _receiveDecalProp.floatValue = EditorGUILayout.Toggle(CommonStyles.ReceiveDecalText, _receiveDecalProp.floatValue == 1.0f) ? 1 : 0;
                    EditorGUI.showMixedValue = false;

                    EditorGUILayout.Space(10);

                    materialEditor.ShaderProperty(_bdrfFersnelRatioProp, CommonStyles.BdrfFersnelRatioText);

                    EditorGUILayout.LabelField(CommonStyles.RimLightLabelText);
                    materialEditor.ShaderProperty(_rimLightColorProp, CommonStyles.RimLightColorText);
                    materialEditor.ShaderProperty(_rimLightPowerProp, CommonStyles.RimLightPowerText);

                    EditorGUI.BeginDisabledGroup(true);
                    {
                        EditorGUILayout.LabelField(CommonStyles.SubRimLightLabelText);
                        materialEditor.ShaderProperty(_subRimLightColorProp, CommonStyles.SubRimLightColorText);
                        materialEditor.ShaderProperty(_subRimLightPowerProp, CommonStyles.SubRimLightPowerText);
                    }
                    EditorGUI.EndDisabledGroup();
                    EditorGUILayout.Space(10);


                    materialEditor.TexturePropertySingleLine(CommonStyles.UtilityMapText, _utilityMapProp);
                    materialEditor.ShaderProperty(_dissolveColorThicknessProp, CommonStyles.DissolveColorThicknessText);
                    materialEditor.ShaderProperty(_dissolveProp, CommonStyles.DissolveText);
                    materialEditor.ShaderProperty(_ditherAlphaProp, CommonStyles.DitherAlphaText);
                    EditorGUILayout.Space(10);

                    using (var scope = new EditorGUI.ChangeCheckScope())
                    {
                        var originalLabelWidth = 0f;

                        var vectorValue = _sSClipVariablesProp.vectorValue;
                        var onOff = (vectorValue.z == 0) ? "Off" : "On";
                        EditorGUILayout.LabelField($"Screen Clipping ({onOff})");
                        vectorValue.z = EditorGUILayout.Slider("└─Radius", vectorValue.z, 0, 0.5f);
                        vectorValue.w = EditorGUILayout.Slider("└─Smoothness", vectorValue.w, 0, 1);
                        using (var horizontalScope = new EditorGUILayout.HorizontalScope())
                        {
                            EditorGUILayout.PrefixLabel("└─Screen Position");

                            originalLabelWidth = EditorGUIUtility.labelWidth;
                            EditorGUIUtility.labelWidth = 15f;
                            vectorValue.x = EditorGUILayout.FloatField("X", vectorValue.x);
                            vectorValue.y = EditorGUILayout.FloatField("Y", vectorValue.y);
                            EditorGUIUtility.labelWidth = originalLabelWidth;
                        }

                        if (scope.changed == true)
                            _sSClipVariablesProp.vectorValue = vectorValue;
                    }
                    EditorGUILayout.Space(10);

                    EditorGUILayout.LabelField("Object Swap");
                    materialEditor.ShaderProperty(_SwapObjectRatioProp, CommonStyles.SwapObjectRatioText);
                    materialEditor.ShaderProperty(_SwapObjectSignProp, CommonStyles.SwapObjectSignText);
                    materialEditor.ShaderProperty(_swapThicknessProp, CommonStyles.SwapThicknessText);
                    EditorGUILayout.Space(10);

                    EditorGUILayout.LabelField("Clipping Area");
                    {
                        using (var scope = new EditorGUI.ChangeCheckScope())
                        {
                            var vectorValue = _ClippingAreaProp.vectorValue;

                            using (var horizontalScope = new EditorGUILayout.HorizontalScope())
                            {
                                EditorGUILayout.PrefixLabel("└─Min Position");

                                var originalLabelWidth = EditorGUIUtility.labelWidth;
                                EditorGUIUtility.labelWidth = 15f;

                                vectorValue.x = EditorGUILayout.FloatField("X", vectorValue.x);
                                vectorValue.z = EditorGUILayout.FloatField("Z", vectorValue.z);

                                EditorGUIUtility.labelWidth = originalLabelWidth;
                            }

                            using (var horizontalScope = new EditorGUILayout.HorizontalScope())
                            {
                                EditorGUILayout.PrefixLabel("└─Max Position");

                                var originalLabelWidth = EditorGUIUtility.labelWidth;
                                EditorGUIUtility.labelWidth = 15f;

                                vectorValue.y = EditorGUILayout.FloatField("X", vectorValue.y);
                                vectorValue.w = EditorGUILayout.FloatField("Z", vectorValue.w);

                                EditorGUIUtility.labelWidth = originalLabelWidth;
                            }

                            if (scope.changed == true)
                                _ClippingAreaProp.vectorValue = vectorValue;
                        }
                    }
                }

                if (EditorGUI.EndChangeCheck())
                    Vulcanus_ShaderValidator.Validate(material);
            }
            EditorGUILayout.EndVertical();

            GUI.backgroundColor = backgroundColorBackup;
        }
    }

    public struct GUIActiveScope : IDisposable
    {
        private bool _cachedOrigin;

        public GUIActiveScope(bool active)
        {
            _cachedOrigin = GUI.enabled;
            GUI.enabled = active;
        }

        public void Dispose()
        {
            GUI.enabled = _cachedOrigin;
        }
    }

    public class LabelWidthScope_ZammySmith : GUI.Scope
    {
        private readonly float _prevWidth;

        public LabelWidthScope_ZammySmith(float width)
        {
            _prevWidth = EditorGUIUtility.labelWidth;
            EditorGUIUtility.labelWidth = width;
        }

        protected override void CloseScope()
        {
            EditorGUIUtility.labelWidth = _prevWidth;
        }
    }
}


