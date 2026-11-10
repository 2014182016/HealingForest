// CR_Outlined_ZammySmithLit: the ZammySmith/Lit shader's own passes (UsePass, unchanged) plus a screen-space outline pass for the nearest
// interaction target (user request 2026-11-08, flat outline by screen pixels). Generated from Packages/com.v.gameframework.resources/Runtime/Builtin/Shader/GF/ZammySmith_Lit.shader.
Shader "HealingForest/CR_Outlined_ZammySmithLit"
{
    Properties
    {
        // [Enum(Red, 0, Green, 1, Blue, 2)] _ColorModeValue ("Color Mode (Value)", Float) = 0
		// [KeywordEnum(AAA, BBB)]	_Test("Test", Float) = 0

        // [KeywordEnum(Specular, Metallic)] 
        // [EnumToggle(0, _SPECULAR_SETUP, true)] 
        // [EnumToggle(1, _SPECULAR_SETUP, false)] 

        [MainTexture] _BaseMap("Base Map", 2D) = "white" {}
        [MainColor] _BaseColor("Color", Color) = (1,1,1,1)

        [Group(Triplanar Mapping, true)] [Toggle] _TRIPLANAR_MAPPING("Use Triplanar Mapping", Float) = 0.0
        [Group(Triplanar Mapping)] _TriplanarTiling("Triplanar Tilling", Float) = 1
        [Group(Triplanar Mapping)] _TriplanarSmoothness("Triplanar Smoothness", Range(0, 1)) = 0 
        [Group(Alpha Cutoff)] [Toggle(_ALPHATEST_ON)] _AlphaClip("Use Alpha Cutoff", Float) = 0.0
        [Group(Alpha Cutoff)] _Cutoff("Alpha Clipping", Range(0.0, 1.0)) = 0.5
        
        // Specular vs Metallic workflow
        [Enum(Specular, 0, Metallic, 1)] 
        [EnumToggle(0, _SPECULAR_SETUP, true)] 
        [EnumToggle(1, _SPECULAR_SETUP, false)] 
        [Group(Material)] _WorkflowMode("WorkflowMode", Float) = 1.0
        [Group(Material)] [NoScaleOffset] _UberMap("Uber", 2D) = "white" {}
        [Group(Material)] _SpecColor("Specular", Color) = (0.2, 0.2, 0.2)
        [Group(Material)] _Metallic("Metallic", Range(0.0, 1.0)) = 0.0
        [Group(Material)] _Smoothness("Smoothness", Range(0.0, 1.0)) = 0.5
        [Group(Material)] _EmissionPower("Emission Power", Range(0.0, 50.0)) = 0

        [HideInInspector] _BumpScale("Scale", Float) = 1.0
        [HideInInspector] [NoScaleOffset] _BumpMap("Normal Map", 2D) = "bump" {}

        //Vulcanus Properties
        [HideInInspector] [EditorControl]  _ReceiveSilhouette("Receive Silhouette", Float) = 1.0
        [HideInInspector] [EditorControl]  _ReceiveDecal("Receive Decal", Float) = 1.0
        
        [Group(Rim Light)] [HDR] _RimColor("Rim Color", Color) = (1, 1, 1, 0)
        [Group(Rim Light)] _RimPower("Rim Power", Range(0.5, 10.0)) = 3.5
        [Group(Rim Light)] [HDR] _SubRimColor("Sub Rim Color", Color) = (1, 1, 1, 0)
        [Group(Rim Light)] _SubRimPower("Sub Rim Power", Range(0.5, 10.0)) = 3.5
        [Group(Rim Light)] _BdrfFersnelRatio("BDRF Fersnel Ratio", Range(0, 1)) = 1

        [Group(Color Dyeing, true)] _DyeingMaskMap("Dyeing Mask Map", 2D) = "black" {}
        [Group(Color Dyeing)] [HDR] _Dyeing_Color_R("Dyeing Channel R", Color) = (1,1,1,1)
        [Group(Color Dyeing)] [HDR] _Dyeing_Color_G("Dyeing Channel G", Color) = (1,1,1,1)
        [Group(Color Dyeing)] [HDR] _Dyeing_Color_B("Dyeing Channel B", Color) = (1,1,1,1)
        [Group(Color Dyeing)] [HDR] _Dyeing_Color_A("Dyeing Channel A", Color) = (1,1,1,1)
        [Group(Color Dyeing)] [Toggle] _TEXTURE_DYEING("Use Texture Dyeing", Float) = 0.0
        [Group(Color Dyeing)] [VectorLabels(R Channel, G Channel, B Channel, A Channel)] _Dyeing_Texture_Tiling("Dyeing Texture Tilling", Vector) = (1, 1, 1, 1)
        [Group(Color Dyeing)] [NoScaleOffset] _Dyeing_Texture_R("Dyeing Channel R(Texture)", 2D) = "black" {}
        [Group(Color Dyeing)] [NoScaleOffset] _Dyeing_Texture_G("Dyeing Channel G(Texture)", 2D) = "black" {}
        [Group(Color Dyeing)] [NoScaleOffset] _Dyeing_Texture_B("Dyeing Channel B(Texture)", 2D) = "black" {}
        [Group(Color Dyeing)] [NoScaleOffset] _Dyeing_Texture_A("Dyeing Channel A(Texture)", 2D) = "black" {}

        [HideInInspector] [NoScaleOffset] _UtilityMap("Utility Map", 2D) = "white" {}

        [Group(Dissolve)] [HDR] _DissolveColorThickness("Dissolve Color Thickness", Color) = (0, 5, 5, 0.2)
        [Group(Dissolve)] _Dissolve("Dissolve", Range(0.0, 1.0)) = 0
        
        [Group(Clipping Effect)] _SSClipVariables("SSClip Variables", Vector) = (0.5, 0.5, 0, 0.5) //(screenUV.x, screenUV.y, radius(On/Off), smoothness)
        [Group(Clipping Effect)] _DitherAlpha("Dither Alpha", Range(0, 1)) = 1
        [Group(Clipping Effect)] _ClippingArea("Clipping Area", Vector) = (-9999999, 9999999, -9999999, 9999999)
        
        [Group(Object Swap)] [IntRange] _SwapObjectSign("Object Swap Sign", Range(-1, 1)) = 0
        [Group(Object Swap)] _SwapObjectRatio("Object Swap Ratio", Range(0, 1)) = 0
        [Group(Object Swap)] _SwapThickness("Swap Thickness", Range(0.1, 100)) = 1

        // Blending state
        [Group(Render State)] _Surface("__surface", Float) = 0.0
        [Group(Render State)] _Blend("__blend", Float) = 0.0
        [Group(Render State)] _SrcBlend("__src", Float) = 1.0
        [Group(Render State)] _DstBlend("__dst", Float) = 0.0
        [Group(Render State)] _ZWrite("__zw", Float) = 1.0
        [Group(Render State)] _Cull("__cull", Float) = 2.0

        // Editmode props
        [HideInInspector] [NoScaleOffset]unity_Lightmaps("unity_Lightmaps", 2DArray) = "" {}
        [HideInInspector] [NoScaleOffset]unity_LightmapsInd("unity_LightmapsInd", 2DArray) = "" {}
        [HideInInspector] [NoScaleOffset]unity_ShadowMasks("unity_ShadowMasks", 2DArray) = "" {}

        // Stencil Properties
        [HideInInspector] _StencilReadMask("_StencilReadMask", Float) = 255
        [HideInInspector] _StencilRef("StencilRef", Float) = 0
        [HideInInspector] [Enum(UnityEngine.Rendering.CompareFunction)]_StencilComp("StencilComp (default = Disable)", Float) = 0 //0 = disable
        [HideInInspector] [Enum(UnityEngine.Rendering.StencilOp)]_PassOperation("PassOperation (default = Keep)", Float) = 0    //0 = keep
        [HideInInspector] [Enum(UnityEngine.Rendering.StencilOp)]_FailOperation("FailOperation (default = Keep)", Float) = 0    //0 = keep
        [HideInInspector] [Enum(UnityEngine.Rendering.StencilOp)]_ZFailOperation("ZFailOperation (default = Keep)", Float) = 0 //0 = keep
        _OutlineColor ("Outline Color", Color) = (1, 1, 1, 1)
        _OutlinePixels ("Outline Width (pixels)", Float) = 0
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline" "UniversalMaterialType" = "Lit" "IgnoreProjector" = "True" }
        UsePass "ZammySmith/Lit/FORWARDLIT"
        UsePass "ZammySmith/Lit/SHADOWCASTER"
        UsePass "ZammySmith/Lit/DEPTHONLY"
        UsePass "ZammySmith/Lit/DEPTHNORMALS"
        UsePass "ZammySmith/Lit/META"
        // Screen-space outline pass (see CR_ScreenOutline.shader): back faces pushed out along the screen-projected
        // normal by _OutlinePixels pixels; nothing is drawn while _OutlinePixels <= 0.
        Pass
        {
            Name "CR_ScreenOutline"
            Tags { "LightMode" = "SRPDefaultUnlit" }
            Cull Front
            ZWrite On
            ZTest LEqual

            HLSLPROGRAM
            #pragma vertex CROutlineVert
            #pragma fragment CROutlineFrag
            #pragma multi_compile_instancing
            #pragma shader_feature_local CR_SCREEN_OUTLINE
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            // Outside UnityPerMaterial on purpose: the reused passes own that buffer.
            half4 _OutlineColor;
            float _OutlinePixels;

            struct CROutlineAttributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct CROutlineVaryings
            {
                float4 positionCS : SV_POSITION;
                UNITY_VERTEX_OUTPUT_STEREO
            };

            CROutlineVaryings CROutlineVert(CROutlineAttributes input)
            {
                CROutlineVaryings output;
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);
                if (_OutlinePixels <= 0.0)
                {
                    output.positionCS = float4(2.0, 2.0, 2.0, 1.0);
                    return output;
                }
                float4 positionCS = TransformObjectToHClip(input.positionOS.xyz);
                float3 normalWS = TransformObjectToWorldNormal(input.normalOS);
                float2 normalCS = mul((float3x3)GetWorldToHClipMatrix(), normalWS).xy;
                float len = length(normalCS);
                float2 dir = len > 1e-5 ? normalCS / len : float2(0.0, 0.0);
                positionCS.xy += dir * _OutlinePixels * 2.0 / _ScreenParams.xy * positionCS.w;
                output.positionCS = positionCS;
                return output;
            }

            half4 CROutlineFrag(CROutlineVaryings input) : SV_Target
            {
                return _OutlineColor;
            }
            ENDHLSL
        }
    }
    FallBack "Hidden/Universal Render Pipeline/FallbackError"
}
