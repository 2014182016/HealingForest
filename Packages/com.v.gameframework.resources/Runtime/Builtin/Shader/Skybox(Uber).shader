Shader "ZammySmith/SpecialFX/Skybox(Uber)" 
{
    Properties 
    {
        [Header(Texture)]
        [NoScaleOffset] _TexA("Cubemap Previous", Cube) = "black" {}
        [NoScaleOffset] _TexB("Cubemap Current", Cube) = "black" {}
        _TextureBlendRatio("Texture Blend Ratio", Range(0, 1)) = 1
        
        [Header(ETC)]
        _RotationSpeed ("Rotation Speed", Range(-100, 100)) = 0

        [Heaader(Atmosphere)]
        _AtmosphereHeight ("Atmosphere Height", Range(0, 1)) = 0
        [HDR] _TopColor ("High Color", Color) = (0.0941176, 0.4588236, 0.7921569)
        [HDR] _MiddleColor ("Medium Color", Color) = (0.0941176, 0.4588236, 0.7921569)
        [HDR] _BottomColor ("Low Color", Color) = (0.0941176, 0.4588236, 0.7921569)

        [Header(Star)]
        [HDR] _StarColor ("Star Color", Color) = (1, 1, 1, 1)
        [HDR] _TwinkleSpeed ("Twinkle Speed", Range(0, 100)) = 1

        [Header(Cloud)]
        _CloudHeight ("Cloud Height", Range(-0.5, 1)) = 0
        [HDR] _CloudColor ("Cloud Color", Color) = (1, 1, 1, 1)
    }

    SubShader 
    {
        Tags { "Queue"="Background" "RenderType"="Background" "PreviewType"="Skybox" "RenderPipeline" = "UniversalPipeline" }
        Cull Off ZWrite Off

        HLSLINCLUDE
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/EntityLighting.hlsl"

            #ifndef unity_ColorSpaceDouble
                #ifdef UNITY_COLORSPACE_GAMMA
                    #define unity_ColorSpaceDouble half4(2.0, 2.0, 2.0, 2.0)
                #else
                    #define unity_ColorSpaceDouble half4(4.59479380, 4.59479380, 4.59479380, 2.0)
                #endif
            #endif

            TEXTURECUBE(_TexA); SAMPLER(sampler_TexA);
            TEXTURECUBE(_TexB); SAMPLER(sampler_TexB);

            CBUFFER_START(UnityPerMaterial)
            half4 _StarColor;
            half4 _TopColor;
            half4 _MiddleColor;
            half4 _BottomColor;
            half4 _CloudColor;
            half _TextureBlendRatio;
            half _AtmosphereHeight;
            half _CloudHeight;
            half _RotationSpeed;
            half _TwinkleSpeed;
            CBUFFER_END

            float3 RotateAroundYInDegrees (float3 vertex, float degrees)
            {
                float alpha = degrees * PI / 180.0;
                float sina, cosa;
                sincos(alpha, sina, cosa);
                float2x2 m = float2x2(cosa, -sina, sina, cosa);
                return float3(mul(m, vertex.xz), vertex.y).xzy;
            }

            float unlerp(float a, float b, float value)
            {
                return (value - a) / (b - a);
            }
        ENDHLSL

        Pass
        {
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 2.0

            #pragma shader_feature_local_fragment _CubeTexBlend

            struct appdata_t 
            {
                float4 positionOS : POSITION;
                float4 texcoord : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct v2f 
            {
                float4 positionCS : SV_POSITION;
                float4 texcoord : TEXCOORD0;
                float4 positionOS : TEXCOORD1;
                UNITY_VERTEX_OUTPUT_STEREO
            };


            v2f vert (appdata_t v)
            {
                v2f o;
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);

                o.positionOS = v.positionOS;
                o.positionCS = TransformObjectToHClip(v.positionOS.xyz);
                o.texcoord.xyz = RotateAroundYInDegrees(v.positionOS.xyz, _Time.x * _RotationSpeed);

                float seed = dot(v.positionOS.xyz, float3(12.9898, 78.233, 45.164));
                half random = frac(sin(seed) * 43758.5453); 
                half twinkle = sin((_Time.x * (_TwinkleSpeed + 1)) * random);
                twinkle = abs(twinkle);
                o.texcoord.w = twinkle;

                return o;
            }

            half4 frag(v2f i) : SV_Target
            {
                half3 texcoord = i.texcoord.xyz;
                texcoord.y = unlerp(_CloudHeight, 1 + _CloudHeight, texcoord.y);
                half4 texA = SAMPLE_TEXTURECUBE(_TexA, sampler_TexA, texcoord); 
                half4 texB = SAMPLE_TEXTURECUBE(_TexB, sampler_TexB, texcoord); 
                half3 col = saturate(lerp(texA.rgb, texB.rgb, _TextureBlendRatio));

                half cloudMask = col.r;
                half starStencil = 1 - col.g;
                half cloudStencil = col.g;
                half starMask = col.b;

                half ratio = saturate((i.texcoord.y + 1) * 0.5);
                ratio = unlerp(_AtmosphereHeight, 1, ratio);
                half3 atmosphereColor = lerp
                (
                    lerp(_BottomColor, _MiddleColor, saturate(ratio * 2.0)),        // 0.0 ~ 0.5 step
                    lerp(_MiddleColor, _TopColor, saturate((ratio - 0.5) * 2.0)),   // 0.5 ~ 1.0 step
                    step(0.5, ratio)                                                // step ratio
                ).rgb;
             
                half3 color = atmosphereColor;
                    
                half starFlikerFactor = i.texcoord.w;
                half starRatio = saturate((starMask * (1 - cloudMask)) * starFlikerFactor);
                color = lerp(color, _StarColor.rgb * starStencil, starRatio * _StarColor.a);
                
                half3 cloudColor = _CloudColor.rgb * cloudMask;
                cloudColor = lerp(atmosphereColor, cloudColor, _CloudColor.a);
                color = lerp(color, cloudColor, max(cloudMask, cloudStencil));
                return half4(color, 1);
            }
            ENDHLSL
        }
    }
    Fallback Off
}