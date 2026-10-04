using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Scripting.APIUpdating;

namespace UnityEditor.Rendering.Universal.ShaderGUI
{
    public class ZammySmith_LitProperty : ZammySmith_BaseProperty
    {
        public enum SmoothnessMapChannel
        {
            SpecularMetallicAlpha,
            AlbedoAlpha,
        }

        public static class Styles
        {
            public static readonly GUIContent workflowModeText = new GUIContent("Workflow Mode", "Select a workflow that fits your textures. Choose between Metallic or Specular.");
            public static readonly GUIContent specularMapText = new GUIContent("Specular Map", "Sets and configures the map and color for the Specular workflow.");
            public static readonly GUIContent metallicMapText = new GUIContent("Metallic Map", "Sets and configures the map for the Metallic workflow.");
            public static readonly GUIContent smoothnessText = new GUIContent("Smoothness", "Controls the spread of highlights and reflections on the surface.");
            public static readonly GUIContent smoothnessMapChannelText = new GUIContent("Source", "Specifies where to sample a smoothness map from. By default, uses the alpha channel for your map.");
            public static readonly GUIContent highlightsText = new GUIContent("Specular Highlights", "When enabled, the Material reflects the shine from direct lighting.");
            public static readonly GUIContent reflectionsText = new GUIContent("Environment Reflections", "When enabled, the Material samples reflections from the nearest Reflection Probes or Lighting Probe.");
            public static readonly GUIContent heightMapText = new GUIContent("Height Map", "Specifies the Height Map (G) for this Material.");
            public static readonly GUIContent occlusionText = new GUIContent("Occlusion Map", "Sets an occlusion map to simulate shadowing from ambient lighting.");
            public static readonly string[] metallicSmoothnessChannelNames = { "Metallic Alpha", "Albedo Alpha" };
            public static readonly string[] specularSmoothnessChannelNames = { "Specular Alpha", "Albedo Alpha" };
        }

        protected MaterialProperty _specGlossMapProp;
        protected MaterialProperty _smoothnessMapChannelProp;
        protected MaterialProperty _parallaxMapProp;
        protected MaterialProperty _parallaxScaleProp;
        protected MaterialProperty _occlusionStrengthProp;
        protected MaterialProperty _occlusionMapProp;

        public override void FindProperties(MaterialProperty[] properties)
        {
            base.FindProperties(properties);

            _specGlossMapProp = BaseShaderGUI.FindProperty("_SpecGlossMap", properties, false);
            _smoothnessMapChannelProp = BaseShaderGUI.FindProperty("_SmoothnessTextureChannel", properties, false);
            _parallaxMapProp = BaseShaderGUI.FindProperty("_ParallaxMap", properties, false);
            _parallaxScaleProp = BaseShaderGUI.FindProperty("_Parallax", properties, false);
            _occlusionStrengthProp = BaseShaderGUI.FindProperty("_OcclusionStrength", properties, false);
            _occlusionMapProp = BaseShaderGUI.FindProperty("_OcclusionMap", properties, false);
        }

        public override int CalculateShaderCost(Material material)
        {
            var cost = base.CalculateShaderCost(material);
            cost += CalculateForwardLightingCost(material);

            return cost;

            static int CalculateForwardLightingCost(Material targetMaterial)
            {
                const int baseForwardCost = 18;
                const int globalIlluminationCost = 8;
                const int metallicBaseCost = 4;
                const int specularWorkflowExtraCost = 8;
                const int additionalLightLoopReserve = 6;
                const int transparentCost = 6;
                const int premultiplyExtraCost = 2;

                var lightingCost = baseForwardCost + globalIlluminationCost + metallicBaseCost + additionalLightLoopReserve;
                if (GetWorkflowMode(targetMaterial) == WorkflowMode.Specular)
                    lightingCost += specularWorkflowExtraCost;

                if (!IsTransparentSurface(targetMaterial))
                    return lightingCost;

                lightingCost += transparentCost;
                if (GetBlendMode(targetMaterial) == BaseShaderGUI.BlendMode.Premultiply)
                    lightingCost += premultiplyExtraCost;

                return lightingCost;

                static WorkflowMode GetWorkflowMode(Material sourceMaterial)
                {
                    if (sourceMaterial.HasProperty("_WorkflowMode"))
                        return (WorkflowMode)sourceMaterial.GetFloat("_WorkflowMode");

                    return sourceMaterial.IsKeywordEnabled("_SPECULAR_SETUP")
                        ? WorkflowMode.Specular
                        : WorkflowMode.Metallic;
                }

                static bool IsTransparentSurface(Material sourceMaterial)
                {
                    if (!sourceMaterial.HasProperty("_Surface"))
                        return false;

                    return (BaseShaderGUI.SurfaceType)sourceMaterial.GetFloat("_Surface") == BaseShaderGUI.SurfaceType.Transparent;
                }

                static BaseShaderGUI.BlendMode GetBlendMode(Material sourceMaterial)
                {
                    if (!sourceMaterial.HasProperty("_Blend"))
                        return BaseShaderGUI.BlendMode.Alpha;

                    return (BaseShaderGUI.BlendMode)sourceMaterial.GetFloat("_Blend");
                }
            }
        }

        public bool DrawAdvancedOptions(MaterialEditor materialEditor)
        {
            //if (_highlightsProp == null)
            //    return false;

            EditorGUI.BeginChangeCheck();
            //materialEditor.ShaderProperty(_highlightsProp, Styles.highlightsText);
            return EditorGUI.EndChangeCheck();
        }
    }
}
