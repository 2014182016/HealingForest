#ifndef UNIVERSAL_LIT_INPUT_INCLUDED
#define UNIVERSAL_LIT_INPUT_INCLUDED

#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/SurfaceInput.hlsl"
#include "Vulcanus_Common.hlsl"
#include "Vulcanus_SurfaceData.hlsl"

#if defined(_DETAIL_MULX2) || defined(_DETAIL_SCALED)
#define _DETAIL
#endif

// NOTE: Do not ifdef the properties here as SRP batcher can not handle different layouts.
CBUFFER_START(UnityPerMaterial)
    half4 _BaseMap_ST;
    half4 _UberMap_TexelSize;
    half4 _DyeingMaskMap_TexelSize;
    half4 _BaseColor;
    half4 _SpecColor;
    half4 _MaskColor;
    half4 _RimColor;
    half4 _SubRimColor;
    half4 _Dyeing_Color_R;
    half4 _Dyeing_Color_G;
    half4 _Dyeing_Color_B;
    half4 _Dyeing_Color_A;
    half4 _Dyeing_Texture_Tiling;
    half4 _DissolveColorThickness;
    half4 _SSClipVariables;
    half4 _ClippingArea;
    half _TriplanarTiling;
    half _TriplanarSmoothness; 
    half _SwapObjectRatio;
    half _SwapObjectSign;
    half _SwapThickness;
    half _Cutoff;
    half _Smoothness;
    half _Metallic;
    half _EmissionPower;
    half _BumpScale;
    half _Surface;
    half _BdrfFersnelRatio;
    half _RimPower;
    half _SubRimPower;
    half _Dissolve;
    half _DitherAlpha;
CBUFFER_END

TEXTURE2D(_UberMap);            SAMPLER(sampler_UberMap);
TEXTURE2D(_DyeingMaskMap);      SAMPLER(sampler_DyeingMaskMap);
#if _TEXTURE_DYEING_ON
    TEXTURE2D(_Dyeing_Texture_R);   SAMPLER(sampler_Dyeing_Texture_R);
    TEXTURE2D(_Dyeing_Texture_G);   SAMPLER(sampler_Dyeing_Texture_G);
    TEXTURE2D(_Dyeing_Texture_B);   SAMPLER(sampler_Dyeing_Texture_B);
    TEXTURE2D(_Dyeing_Texture_A);   SAMPLER(sampler_Dyeing_Texture_A);
#endif

TEXTURE2D(_UtilityMap);         SAMPLER(sampler_UtilityMap);

inline void InitializeStandardLitSurfaceData(VulcanusInitData initData, out VulcanusSurfaceData outSurfaceData)
{   
#if _TRIPLANAR_MAPPING_ON
    half4 albedoAlpha = SampleTriplanar(TEXTURE2D_ARGS(_BaseMap, sampler_BaseMap), initData.positionOS, initData.normalOS, _TriplanarTiling, _TriplanarSmoothness);
#else
    half4 albedoAlpha = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, initData.uv);
#endif
    albedoAlpha *= _BaseColor;
    AlphaDiscard(albedoAlpha.a, _Cutoff);    
    
    //Vulcanus Uber Map
    half3 specularOrMetalic = _SpecColor.rgb;
    half smoothness = _Smoothness;
    half emissionPower = 0;

#if !defined(_ULTRA_LOW_SPEC)
    if (all(1.5 < _UberMap_TexelSize.z) == true)
    {
        #if _TRIPLANAR_MAPPING_ON
            half4 uberData = SampleTriplanar(TEXTURE2D_ARGS(_UberMap, sampler_UberMap), initData.positionOS, initData.normalOS, _TriplanarTiling, _TriplanarSmoothness);
        #else
            half4 uberData = SAMPLE_TEXTURE2D(_UberMap, sampler_UberMap, initData.uv);
        #endif

        #if _SPECULAR_SETUP
            specularOrMetalic = _SpecColor.rgb * uberData.r;
        #else
            specularOrMetalic = _Metallic.rrr * uberData.r;
        #endif
        smoothness = _Smoothness * uberData.g;
        emissionPower = _EmissionPower * uberData.b;
    }
    else
    {
        #if _SPECULAR_SETUP
            specularOrMetalic = _SpecColor.rgb;
        #else
            specularOrMetalic = _Metallic.rrr;
        #endif
        smoothness = _Smoothness;
        emissionPower = _EmissionPower;
    }
#endif

//#if !defined(_TRIPLANAR_MAPPING_ON)
    //Dyeing Mask
    if (all(1.5 < _DyeingMaskMap_TexelSize.z) == true)
    {
        #if _TRIPLANAR_MAPPING_ON
            half4 dyeingMask = SampleTriplanar(TEXTURE2D_ARGS(_DyeingMaskMap, sampler_DyeingMaskMap), initData.positionOS, initData.normalOS, _TriplanarTiling, _TriplanarSmoothness);
        #else
            half4 dyeingMask = SAMPLE_TEXTURE2D(_DyeingMaskMap, sampler_DyeingMaskMap, initData.uv);
        #endif

        half validDyeingMask = any(dyeingMask);
        half3 noTintColor = saturate(1 - validDyeingMask);
        half4 colorMaskWeight = dyeingMask * max(float4(_Dyeing_Color_R.a, _Dyeing_Color_G.a, _Dyeing_Color_B.a, _Dyeing_Color_A.a), 0.01); // 0.01 for Safty 
        float maskWeightSum = max(dot(colorMaskWeight, 1), 0.000001);
        half4 colorWeightRatio = saturate(colorMaskWeight / maskWeightSum);
        
        half3 dyeingColor = 0;
        #if _TEXTURE_DYEING_ON
            #if _TRIPLANAR_MAPPING_ON
                if (0 < _Dyeing_Texture_Tiling.x)
                    dyeingColor += SampleTriplanar(TEXTURE2D_ARGS(_Dyeing_Texture_R, sampler_Dyeing_Texture_R), initData.positionOS, initData.normalOS, _TriplanarTiling * _Dyeing_Texture_Tiling.x, _TriplanarSmoothness).rgb * _Dyeing_Color_R.rgb * colorWeightRatio.r;
                if (0 < _Dyeing_Texture_Tiling.y)
                    dyeingColor += SampleTriplanar(TEXTURE2D_ARGS(_Dyeing_Texture_G, sampler_Dyeing_Texture_G), initData.positionOS, initData.normalOS, _TriplanarTiling * _Dyeing_Texture_Tiling.y, _TriplanarSmoothness).rgb * _Dyeing_Color_G.rgb * colorWeightRatio.g;
                if (0 < _Dyeing_Texture_Tiling.z)
                    dyeingColor += SampleTriplanar(TEXTURE2D_ARGS(_Dyeing_Texture_B, sampler_Dyeing_Texture_B), initData.positionOS, initData.normalOS, _TriplanarTiling * _Dyeing_Texture_Tiling.z, _TriplanarSmoothness).rgb * _Dyeing_Color_B.rgb * colorWeightRatio.b;
                if (0 < _Dyeing_Texture_Tiling.w)
                    dyeingColor += SampleTriplanar(TEXTURE2D_ARGS(_Dyeing_Texture_A, sampler_Dyeing_Texture_A), initData.positionOS, initData.normalOS, _TriplanarTiling * _Dyeing_Texture_Tiling.w, _TriplanarSmoothness).rgb * _Dyeing_Color_A.rgb * colorWeightRatio.a;
            #else
                if (0 < _Dyeing_Texture_Tiling.x)
                    dyeingColor += SAMPLE_TEXTURE2D(_Dyeing_Texture_R, sampler_Dyeing_Texture_R, initData.uv * _Dyeing_Texture_Tiling.x).rgb * _Dyeing_Color_R.rgb * colorWeightRatio.r;
                if (0 < _Dyeing_Texture_Tiling.y)
                    dyeingColor += SAMPLE_TEXTURE2D(_Dyeing_Texture_G, sampler_Dyeing_Texture_G, initData.uv * _Dyeing_Texture_Tiling.y).rgb * _Dyeing_Color_G.rgb * colorWeightRatio.g;
                if (0 < _Dyeing_Texture_Tiling.z)
                    dyeingColor += SAMPLE_TEXTURE2D(_Dyeing_Texture_B, sampler_Dyeing_Texture_B, initData.uv * _Dyeing_Texture_Tiling.z).rgb * _Dyeing_Color_B.rgb * colorWeightRatio.b;
                if (0 < _Dyeing_Texture_Tiling.w)
                    dyeingColor += SAMPLE_TEXTURE2D(_Dyeing_Texture_A, sampler_Dyeing_Texture_A, initData.uv * _Dyeing_Texture_Tiling.w).rgb * _Dyeing_Color_A.rgb * colorWeightRatio.a;
            #endif
        #else
            dyeingColor += _Dyeing_Color_R.rgb * colorWeightRatio.r;
            dyeingColor += _Dyeing_Color_G.rgb * colorWeightRatio.g;
            dyeingColor += _Dyeing_Color_B.rgb * colorWeightRatio.b;
            dyeingColor += _Dyeing_Color_A.rgb * colorWeightRatio.a;
        #endif
        albedoAlpha.rgb *= (dyeingColor + noTintColor);
    }
//#endif

    //Mask Coloring
#if _ALBEDO_ALPHA_MASKCOLOR
    half albedoAlphaMaskColorRatio = albedoAlpha.a * _MaskColor.a;
    albedoAlpha.rgb = lerp(albedoAlpha.rgb, _MaskColor.rgb, albedoAlphaMaskColorRatio);
    albedoAlpha.a = _BaseColor.a;
#else
    #ifdef _ALPHAPREMULTIPLY_ON
    albedoAlpha.rgb *= albedoAlpha.a;
    #endif
#endif

#if defined(_ULTRA_LOW_SPEC)
    half3 normalTS = half3(0, 0, 1);
#else
    half3 normalTS = SampleNormal(initData.uv, TEXTURE2D_ARGS(_BumpMap, sampler_BumpMap), _BumpScale);
#endif

    outSurfaceData = (VulcanusSurfaceData)0;
    outSurfaceData.albedo = albedoAlpha.rgb;
#if _SPECULAR_SETUP
    outSurfaceData.specular = specularOrMetalic;
    outSurfaceData.metallic = 1.0h;
#else
    outSurfaceData.specular = half3(0.0, 0.0, 0.0);
    outSurfaceData.metallic = specularOrMetalic.r;
#endif
    outSurfaceData.smoothness = smoothness;
    outSurfaceData.normalTS = normalTS;
    outSurfaceData.emission = albedoAlpha.rgb * emissionPower;
    outSurfaceData.occlusion = 1; // unused
    outSurfaceData.alpha = albedoAlpha.a;
}

#endif // UNIVERSAL_LIT_INPUT_INCLUDED