// Shader targeted for low end devices. Single Pass Forward Rendering.
Shader "ZammySmith/SimpleLit"
{
    Properties
    {
        [MainTexture] _BaseMap("Base Map", 2D) = "white" {}
        [MainColor]   _BaseColor("Base Color", Color) = (1, 1, 1, 1)

        [Group(Triplanar Mapping, true)] [Toggle] _TRIPLANAR_MAPPING("Use Triplanar Mapping", Float) = 0.0
        [Group(Triplanar Mapping)] _TriplanarTiling("Triplanar Tiling", Float) = 1
        [Group(Triplanar Mapping)] _TriplanarSmoothness("Triplanar Smoothness", Range(0, 1)) = 0
        
        [Group(Alpha Cutoff)] [Toggle(_ALPHATEST_ON)] _AlphaClip("Use Alpha Cutoff", Float) = 0.0
        [Group(Alpha Cutoff)] _Cutoff("Alpha Clipping", Range(0.0, 1.0)) = 0.5

        [Group(Uber)] [NoScaleOffset] _UberMap("Uber", 2D) = "white" {}
        [Group(Uber)] _SpecColor("Specular Color", Color) = (0.5, 0.5, 0.5, 0.5)
        [Group(Uber)] _Smoothness("Smoothness", Range(0.0, 1.0)) = 0.5
        [Group(Uber)] _EmissionPower("Emission Power", Range(0.0, 50.0)) = 0
        
        [HideInInspector] _BumpScale("Scale", Float) = 1.0
        [HideInInspector] [NoScaleOffset] _BumpMap("Normal Map", 2D) = "bump" {}

        //Vulcanus Properties
        [HideInInspector] [EditorControl] _ReceiveSilhouette("Receive Silhouette", Float) = 1.0
        [HideInInspector] [EditorControl] _ReceiveDecal("Receive Decal", Float) = 1.0

        [Group(Rim Light)] [HDR] _RimColor("Rim Color", Color) = (1, 1, 1, 0)
        [Group(Rim Light)] _RimPower("Rim Power", Range(0.5, 10.0)) = 3.5
        [Group(Rim Light)] [HDR] _SubRimColor("Sub Rim Color", Color) = (1, 1, 1, 0)
        [Group(Rim Light)] _SubRimPower("Sub Rim Power", Range(0.5, 10.0)) = 3.5
        [Group(Rim Light)] _BdrfFersnelRatio("BDRF Fersnel Ratio", Range(0, 1)) = 1
        
        [Group(Color Dyeing, true)] [NoScaleOffset] _DyeingMaskMap("Dyeing Mask Map", 2D) = "black" {}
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

        [NoScaleOffset] _UtilityMap("Utility Map", 2D) = "white" {}
        _SSClipVariables("SSClip Variables", Vector) = (0.5, 0.5, 0, 0.5) //(screenUV.x, screenUV.y, radius(On/Off), smoothness)

        [Group(Dissolve)] [HDR] _DissolveColorThickness("Dissolve Color Thickness", Color) = (0, 5, 5, 0.2)
        [Group(Dissolve)] _Dissolve("Dissolve", Range(0.0, 1.0)) = 0

        _DitherAlpha("Dither Alpha", Range(0, 1)) = 1
        _ClippingArea("Clipping Area", Vector) = (-9999999, 9999999, -9999999, 9999999)

        [Group(Object Swap)] [IntRange] _SwapObjectSign("Object Swap Sign", Range(-1, 1)) = 0
        [Group(Object Swap)] _SwapObjectRatio("Object Swap Ratio", Range(0, 1)) = 0
        [Group(Object Swap)] _SwapThickness("Swap Thickness", Range(0.1, 100)) = 1

        // Blending state
        [HideInInspector] _Surface("__surface", Float) = 0.0
        [HideInInspector] _Blend("__blend", Float) = 0.0
        [HideInInspector] _SrcBlend("__src", Float) = 1.0
        [HideInInspector] _DstBlend("__dst", Float) = 0.0
        [HideInInspector] _ZWrite("__zw", Float) = 1.0
        [HideInInspector] _Cull("__cull", Float) = 2.0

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
    }

    SubShader 
    {
        Tags 
        { 
            "RenderType" = "Opaque"
            "RenderPipeline" = "UniversalPipeline"
            "UniversalMaterialType" = "SimpleLit"
            "IgnoreProjector" = "True"
            "ShaderModel"="2.0"
        }
        LOD 300

        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }

            // Use same blending / depth states as Standard shader
            Blend[_SrcBlend][_DstBlend]
            ZWrite[_ZWrite]
            Cull[_Cull]
            ZTest LEqual
            Stencil
            {
                ReadMask[_StencilReadMask]
                Ref[_StencilRef]
                Comp[_StencilComp]
                Pass [_PassOperation]
                Fail [_FailOperation]
                ZFail [_ZFailOperation]
            }

            HLSLPROGRAM
            #pragma target 2.0

            // -------------------------------------
            // Material Keywords
            #pragma multi_compile_local _ _NORMALMAP
            #pragma multi_compile_local_fragment _ _ALPHATEST_ON
            #pragma multi_compile_local_fragment _ _TRIPLANAR_MAPPING_ON   //(VULCANUS_CUSTOM)
            #pragma multi_compile_local_fragment _ _TEXTURE_DYEING_ON      //(VULCANUS_CUSTOM)
            
            // -------------------------------------
            // Universal Pipeline keywords
            #pragma multi_compile _ LIGHTMAP_ON
            #pragma multi_compile _ SHADOWS_SHADOWMASK
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE //_MAIN_LIGHT_SHADOWS_SCREEN 
            #pragma multi_compile _ _ADDITIONAL_LIGHTS _ADDITIONAL_LIGHTS_VERTEX
            
            #pragma multi_compile _ _ULTRA_LOW_SPEC                         //(VULCANUS_CUSTOM)
            #pragma multi_compile _ _VERTEX_LIGHTING                        //(VULCANUS_CUSTOM)
            #pragma multi_compile _ FOG_LINEAR
            #pragma multi_compile_vertex _ LOD_FADE_CROSSFADE 
            // -------------------------------------

            #pragma vertex LitPassVertexSimple
            #pragma fragment LitPassFragmentSimple
            #define BUMP_SCALE_NOT_SUPPORTED 1

            #include "ZAMMYSMITH_SimpleLitInput.hlsl"
            #include "ZAMMYSMITH_SimpleLitForwardPass.hlsl"
            ENDHLSL
        } 

        Pass
        {
            Name "ShadowCaster"
            Tags{"LightMode" = "ShadowCaster"}

            ZWrite On
            ZTest LEqual
            ColorMask 0
            Cull[_Cull]

            HLSLPROGRAM
            #pragma target 2.0

            // -------------------------------------
            // Material Keywords
            #pragma multi_compile_local_fragment _ _ALPHATEST_ON

            #pragma multi_compile _ FOG_LINEAR

            #pragma vertex ShadowPassVertex
            #pragma fragment ShadowPassFragment

            #include "ZAMMYSMITH_SimpleLitInput.hlsl"
            #include "ZAMMYSMITH_ShadowCasterPass.hlsl"
            ENDHLSL
        }
        
        Pass
        {
            Name "DepthOnly"
            Tags{"LightMode" = "DepthOnly"}

            ZWrite On
            ColorMask 0
            Cull[_Cull]

            HLSLPROGRAM
            //#pragma exclude_renderers gles gles3 glcore
            #pragma target 2.0

            #pragma vertex DepthOnlyVertex
            #pragma fragment DepthOnlyFragment

            // -------------------------------------
            // Material Keywords
            #pragma multi_compile_local_fragment _ _ALPHATEST_ON

            #pragma multi_compile _ FOG_LINEAR
            #pragma multi_compile_vertex _ LOD_FADE_CROSSFADE 

            #include "ZAMMYSMITH_SimpleLitInput.hlsl"
            #include "ZAMMYSMITH_DepthOnlyPass.hlsl"
            ENDHLSL
        }
        
        // This pass is used when drawing to a _CameraNormalsTexture texture
        Pass
        {
            Name "DepthNormals"
            Tags{"LightMode" = "DepthNormals"}

            ZWrite On
            Cull[_Cull]

            HLSLPROGRAM
            #pragma target 2.0

            #pragma vertex DepthNormalsVertex
            #pragma fragment DepthNormalsFragment

            // -------------------------------------
            // Material Keywords
            #pragma multi_compile_local _ _NORMALMAP
            #pragma multi_compile_local_fragment _ _ALPHATEST_ON

            #pragma multi_compile _ FOG_LINEAR
            #pragma multi_compile_vertex _ LOD_FADE_CROSSFADE 

            #include "ZAMMYSMITH_SimpleLitInput.hlsl"
            #include "ZAMMYSMITH_DepthNormalsPass.hlsl"

            ENDHLSL
        }

        // This pass it not used during regular rendering, only for lightmap baking.
        Pass
        {
            Name "Meta"
            Tags{ "LightMode" = "Meta" }

            Cull Off

            HLSLPROGRAM
            #pragma target 2.0

            #pragma vertex UniversalVertexMeta
            #pragma fragment UniversalFragmentMetaSimple

            #include "ZAMMYSMITH_SimpleLitInput.hlsl"
            #include "ZAMMYSMITH_SimpleLitMetaPass.hlsl"

            ENDHLSL
        }
    }

    Fallback "Hidden/Universal Render Pipeline/FallbackError"
    CustomEditor "UnityEditor.Rendering.Universal.ShaderGUI.ZammySmith_SimpleLitShader"
}


