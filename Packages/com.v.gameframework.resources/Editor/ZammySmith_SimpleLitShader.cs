using System;

using UnityEngine;

namespace UnityEditor.Rendering.Universal.ShaderGUI
{
    internal class ZammySmith_SimpleLitShader : ZammySmith_BaseShader
    {
        private readonly ZammySmith_SimpleLitProperty _simpleLitGui = new ZammySmith_SimpleLitProperty();

        public override void FindProperties(MaterialProperty[] properties)
        {
            base.FindProperties(properties);
            _simpleLitGui.FindProperties(properties);
        }

        public override void ValidateMaterial(Material material)
        {
            if (material == null)
                throw new ArgumentNullException("material");

            SetMaterialKeywords(material, ZammySmith_SimpleLitProperty.SetMaterialKeywords);
        }

        public override void DrawSurfaceInputs(Material material)
        {
            var cost = _simpleLitGui.CalculateShaderCost(material);
            ZammySmith_BaseProperty.DrawCost(cost);
            GUILayout.Space(10);

            using (new EditorGUILayout.VerticalScope("Helpbox"))
            {
                if (_simpleLitGui.DrawTriplanarMap(materialEditor) == false)
                    DrawTileOffset(materialEditor, baseMapProp);

                base.DrawSurfaceInputs(material);

                _simpleLitGui.DrawUberMapSimpleLit(material, materialEditor);
                GUILayout.Space(10);

                _simpleLitGui.DrawDyeingMask(material, materialEditor);
                GUILayout.Space(10);

                BaseShaderGUI.DrawNormalArea(materialEditor, _simpleLitGui.BumpMapProp);
            }

            _simpleLitGui.DrawCommon(material, materialEditor);
        }

        public override void DrawAdvancedOptions(Material material)
        {
            //_simpleLitGui.Advanced();
            materialEditor.EnableInstancingField();
            materialEditor.RenderQueueField();
        }

        public override void AssignNewShaderToMaterial(Material material, Shader oldShader, Shader newShader)
        {
            if (material == null)
                throw new ArgumentNullException("material");

            if (material.HasProperty("_Emission"))
                material.SetColor("_EmissionColor", material.GetColor("_Emission"));

            base.AssignNewShaderToMaterial(material, oldShader, newShader);

            if (oldShader == null || !oldShader.name.Contains("Legacy Shaders/"))
            {
                SetupMaterialBlendMode(material);
                return;
            }

            var surfaceType = SurfaceType.Opaque;
            var blendMode = BlendMode.Alpha;
            if (oldShader.name.Contains("/Transparent/Cutout/"))
            {
                surfaceType = SurfaceType.Opaque;
                material.SetFloat("_AlphaClip", 1);
            }
            else if (oldShader.name.Contains("/Transparent/"))
            {
                surfaceType = SurfaceType.Transparent;
                blendMode = BlendMode.Alpha;
            }

            material.SetFloat("_Surface", (float)surfaceType);
            material.SetFloat("_Blend", (float)blendMode);
            ValidateMaterial(material);
        }

        public new static void SetMaterialKeywords(Material material, Action<Material> shadingModelFunc = null, Action<Material> shaderFunc = null)
        {
            SetupMaterialBlendMode(material);
            SetCommonMaterialKeywords(material);
            shadingModelFunc?.Invoke(material);
            shaderFunc?.Invoke(material);
        }

        public new static void SetupMaterialBlendMode(Material material)
        {
            SetupBaseMaterialBlendMode(material, false, false);
        }
    }
}
