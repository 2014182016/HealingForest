using System;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Scripting.APIUpdating;

namespace UnityEditor.Rendering.Universal.ShaderGUI
{
    public class ZammySmith_SimpleLitProperty : ZammySmith_BaseProperty
    {
        public enum SpecularSource
        {
            SpecularTextureAndColor,
            NoSpecular
        }

        public enum SmoothnessMapChannel
        {
            SpecularAlpha,
            AlbedoAlpha,
        }

        public static class Styles
        {
            public static readonly GUIContent specularMapText = new GUIContent("Specular Map", "Sets and configures a Specular map and color for your Material.");
            public static readonly GUIContent smoothnessText = new GUIContent("Smoothness", "Controls the spread of highlights and reflections on the surface.");
            public static readonly GUIContent smoothnessMapChannelText = new GUIContent("Source", "Specifies where to sample a smoothness map from. By default, uses the alpha channel for your map.");
            public static readonly GUIContent highlightsText = new GUIContent("Specular Highlights", "When enabled, the Material reflects the shine from direct lighting.");
        }

        protected MaterialProperty _specGlossMapProp;
        protected MaterialProperty _specHighlightsProp;
        protected MaterialProperty _smoothnessMapChannelProp;


        public override void FindProperties(MaterialProperty[] properties)
        {
            base.FindProperties(properties);
            _specGlossMapProp = BaseShaderGUI.FindProperty("_SpecGlossMap", properties, false);
            _specHighlightsProp = BaseShaderGUI.FindProperty("_SpecularHighlights", properties, false);
            _smoothnessMapChannelProp = BaseShaderGUI.FindProperty("_SmoothnessSource", properties, false);
        }

        public override int CalculateShaderCost(Material material)
        {
            var cost = base.CalculateShaderCost(material);
            cost += CalculateForwardLightingCost(material);

            return cost;

            static int CalculateForwardLightingCost(Material targetMaterial)
            {
                const int baseForwardCost = 10;
                const int specularLightingCost = 5;
                const int fresnelEmissionCost = 3;
                const int additionalLightLoopReserve = 4;
                const int transparentCost = 5;
                const int premultiplyExtraCost = 2;

                var lightingCost = baseForwardCost + specularLightingCost + fresnelEmissionCost + additionalLightLoopReserve;
                if (!IsTransparentSurface(targetMaterial))
                    return lightingCost;

                lightingCost += transparentCost;
                if (GetBlendMode(targetMaterial) == BaseShaderGUI.BlendMode.Premultiply)
                    lightingCost += premultiplyExtraCost;

                return lightingCost;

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

        public static void SetMaterialKeywords(Material material)
        {
            //UpdateMaterialSpecularSource(material);
        }
    }
}
