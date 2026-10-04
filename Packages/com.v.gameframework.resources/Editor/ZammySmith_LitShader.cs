using System;
using UnityEngine;
using UnityEngine.Rendering;

namespace UnityEditor.Rendering.Universal.ShaderGUI
{
    internal class ZammySmith_LitShader : ZammySmith_BaseShader
    {
        private readonly ZammySmith_LitProperty _litGui = new ZammySmith_LitProperty();

        public override void FindProperties(MaterialProperty[] properties)
        {
            base.FindProperties(properties);
            _litGui.FindProperties(properties);
        }

        public override void ValidateMaterial(Material material)
        {
            if (material == null)
                throw new ArgumentNullException("material");

            base.ValidateMaterial(material);
            SetMaterialKeywords(material);
        }

        protected override void DrawCustomSurfaceOptions(Material material)
        {
            if (_litGui.WorkflowModeProp != null)
            {
                DoPopup(ZammySmith_LitProperty.Styles.workflowModeText, _litGui.WorkflowModeProp, Enum.GetNames(typeof(ZammySmith_BaseProperty.WorkflowMode)));
            }
        }

        public override void DrawSurfaceInputs(Material material)
        {
            var cost = _litGui.CalculateShaderCost(material);
            ZammySmith_BaseProperty.DrawCost(cost);
            GUILayout.Space(10);

            using (new GUILayout.VerticalScope("Helpbox"))
            {
                if (_litGui.DrawTriplanarMap(materialEditor) == false)
                    DrawTileOffset(materialEditor, baseMapProp);

                base.DrawSurfaceInputs(material);

                _litGui.DrawUberMapLit(material, materialEditor);
                GUILayout.Space(10);

                _litGui.DrawDyeingMask(material, materialEditor);
                GUILayout.Space(10);
                BaseShaderGUI.DrawNormalArea(materialEditor, _litGui.BumpMapProp, _litGui.BumpScaleProp);
            }

            _litGui.DrawCommon(material, materialEditor);
        }

        public override void DrawAdvancedOptions(Material material)
        {
            if (_litGui.DrawAdvancedOptions(materialEditor))
                ValidateMaterial(material);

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

            if (oldShader.name.Equals("Standard (Specular setup)"))
            {
                material.SetFloat("_WorkflowMode", (float)ZammySmith_BaseProperty.WorkflowMode.Specular);
                var texture = material.GetTexture("_SpecGlossMap");
                if (texture != null)
                    material.SetTexture("_MetallicSpecGlossMap", texture);
            }
            else
            {
                material.SetFloat("_WorkflowMode", (float)ZammySmith_BaseProperty.WorkflowMode.Metallic);
                var texture = material.GetTexture("_MetallicGlossMap");
                if (texture != null)
                    material.SetTexture("_MetallicSpecGlossMap", texture);
            }

            ValidateMaterial(material);
        }

        public static new void SetMaterialKeywords(Material material, Action<Material> shadingModelFunc = null, Action<Material> shaderFunc = null)
        {
            SetupMaterialBlendMode(material);
            SetCommonMaterialKeywords(material);

            var isSpecularWorkFlow = false;
            if (material.HasProperty("_WorkflowMode"))
                isSpecularWorkFlow = (ZammySmith_BaseProperty.WorkflowMode)material.GetFloat("_WorkflowMode") == ZammySmith_BaseProperty.WorkflowMode.Specular;

            CoreUtils.SetKeyword(material, "_SPECULAR_SETUP", isSpecularWorkFlow);

            shadingModelFunc?.Invoke(material);
            shaderFunc?.Invoke(material);
        }

        public new static void SetupMaterialBlendMode(Material material)
        {
            SetupBaseMaterialBlendMode(material, false, true);
        }
    }
}
