Shader "HealingForest/PostProcessing/KitchenPixelArt"
{
    Properties
    {
        _PixelHeight ("Reference Pixel Height", Range(90, 540)) = 270
        _ColorLevels ("Levels Per Color Channel", Range(4, 64)) = 16
        _DitherStrength ("Ordered Dither Strength", Range(0, 1)) = 0.2
    }
    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" }
        ZWrite Off
        ZTest Always
        Cull Off
        Pass
        {
            Name "KitchenPixelArt"
            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex Vert
            #pragma fragment FragPixelArt
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.core/Runtime/Utilities/Blit.hlsl"

            CBUFFER_START(UnityPerMaterial)
                float _PixelHeight;
                float _ColorLevels;
                float _DitherStrength;
            CBUFFER_END

            float Bayer4(uint2 pixel)
            {
                const float bayerValues[16] = {
                    0, 8, 2, 10,
                    12, 4, 14, 6,
                    3, 11, 1, 9,
                    15, 7, 13, 5
                };
                return (bayerValues[(pixel.y & 3u) * 4u + (pixel.x & 3u)] + 0.5) / 16.0 - 0.5;
            }

            half4 FragPixelArt(Varyings input) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);
                float2 screenSize = max(_ScaledScreenParams.xy, 1.0);
                // Integer-sized blocks retain crisp edges at changing window sizes.
                float blockSize = max(1.0, floor(screenSize.y / max(_PixelHeight, 1.0) + 0.5));
                float2 cell = floor(input.texcoord * screenSize / blockSize);
                float2 uv = (cell + 0.5) * blockSize / screenSize;
                uv = clamp(uv, 0.5 / screenSize, 1.0 - 0.5 / screenSize);
                half4 source = SAMPLE_TEXTURE2D_X_LOD(_BlitTexture, sampler_PointClamp, uv, 0);
                float3 color = max(source.rgb, 0.0);
                #if !defined(UNITY_COLORSPACE_GAMMA)
                    color = LinearToSRGB(color);
                #endif
                float levels = max(2.0, floor(_ColorLevels + 0.5)) - 1.0;
                float dither = Bayer4((uint2)cell) * saturate(_DitherStrength);
                color = saturate(floor(saturate(color) * levels + 0.5 + dither) / levels);
                #if !defined(UNITY_COLORSPACE_GAMMA)
                    color = SRGBToLinear(color);
                #endif
                return half4(color, source.a);
            }
            ENDHLSL
        }
    }
    Fallback Off
}
