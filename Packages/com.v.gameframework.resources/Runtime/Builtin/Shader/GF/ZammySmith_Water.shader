Shader "ZammySmith/SpecialFX/Water"
{
	Properties
	{
		[Header(Transform Space)]
		[KeywordEnum(Local, World)] _TransformSpaceMode("Transform Space Mode", Float) = 1

		[Header(Geometry)]
		[NoScaleOffset] _NormalMap("Base Normal", 2D) = "white" {}

		[Header(Wave)]
		//[Group(Wave, true)] [Toggle(_USE_WAVE_EFFECT)] _USE_WAVE_EFFECT("Use Wave Effect", Float) = 0.0	// Unused - commented out
		[Group(Wave)] [NoScaleOffset] _WaveNormalMap("Wave Normal", 2D) = "white" {}
		[Group(Wave)] _WaveBrightness("Wave Brightness", Range(0, 2)) = 1.5

		[VectorLabels(Base, Wave)] _BumpScale("Bump Scale", Vector) = (5, 5, 1, 1)
		
		[Header(UV)]
		[VectorLabels(Base, Wave, Caustics, Foam)] _TexTiling("Texture Tiling", Vector) = (0.05, 0.05, 0.15, 0.1)
		[VectorLabels(Base X, Base Y, Wave X, Wave Y)] _UVAnimation("UV Animation", Vector) = (0.3, 0.3, 2, 2)

		[Header(ETC)]
		_RippleSpeed("Ripple Speed", Float) = 0.01
		_Refraction("Refraction Factor", Range(0, 1)) = 0.1
		_HeightAnimation("Height", Range(0, 10)) = 0.1

		[Header(Color)]
		//[Toggle(_USE_OPAQUE_TEXTURE)] _USE_OPAQUE_TEXTURE("Use Opaque Texture", Float) = 1.0	// Unused - commented out
		[HDR] _Color("Tint Color", Color) = (0, 0.1415094, 0.1415094, 1)

		[Header(Lighting)]
		//[Group(Lighting, true)] [Toggle(_USE_LIGHTING)] _USE_LIGHTING("Use Lighting", Float) = 1.0	// Always on - commented out
		//[Group(Lighting)] [Toggle(_USE_SPECULAR_LIGHTING)] _USE_SPECULAR_LIGHTING("Use Specular Lighting", Float) = 1.0	// Always on - commented out
		[Group(Lighting)] [HDR] _SpecColor("(RGB)Specular Color, (A)Smoothness", Color) = (16,16,16,0.745098054)

		[Header(Depth of Field)]
		//[Group(Depth of Field, true)] [Toggle(_USE_DEPTH_OF_FIELD)] _USE_DEPTH_OF_FIELD("Use Depth of Field", Float) = 1.0	// Always on - commented out
		_DepthOfField("Depth Of Field", Range(0, 1)) = 0.3

		[Header(Reflective)]
		//[Group(Reflection, true)] [Toggle(_USE_REFLECTION)] _USE_REFLECTION("Use Reflection", Float) = 1.0	// Always on - commented out
		[Group(Reflection)] _Reflectness("Reflectness", Range(0, 1)) = 0.35
		[Group(Reflection)] _Smoothness("Smoothness", Range(0, 1)) = 0.8

		[Header(Caustics)]
		//[Group(Caustics)] [Toggle(_USE_SCENE_CAUSTICS)] _USE_SCENE_CAUSTICS("Use Scene Cuastics", Float) = 1.0	// Always on - commented out
		[Group(Caustics)] [NoScaleOffset] _CausticsMap("Caustics Mask", 2D) = "white" {}
		[Group(Caustics)] _CausticsBrightness("Caustics Brightness", Range(0, 10)) = 5

		[Header(Foam)]
		//[Group(Foam, true)] [Toggle(_USE_FOAM_EFFECT)] _USE_FOAM_EFFECT("Use Foam Effect", Float) = 1.0	// Always on - commented out
		[Group(Foam)] [HDR] _FoamColor("Foam Color", Color) = (1, 1, 1, 1)
		[Group(Foam)] _FoamStrength("Foam Thickness", Range(0, 10)) = 1
		[Group(Foam)] [NoScaleOffset] _FoamMask("Foam Mask", 2D) = "white" {}

		[Header(Render State)]
		[Enum(Off, 0, On, 1)]_ZWrite("ZWrite (default = Off)", Float) = 0 //0 = Off
		[Enum(UnityEngine.Rendering.CompareFunction)]_ZTest("ZTest (default = Disable)", Float) = 4 //4 = LEqual
		[Enum(UnityEngine.Rendering.CullMode)]_Cull("Cull (default = Front)", Float) = 2 //2 = Back
	}

	SubShader 
	{
		Tags {"Queue" = "Transparent" "RenderType" = "Transparent" }
		Blend SrcAlpha OneMinusSrcAlpha
		ZTest[_ZTest]
		ZWrite[_ZWrite]
		Cull[_Cull]

		HLSLINCLUDE
		#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
		#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/SurfaceInput.hlsl"
		#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareDepthTexture.hlsl"
		#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareNormalsTexture.hlsl"
		#include "ZammySmith_Lighting.hlsl"

		half3 CustomSampleNormal(float2 uv, TEXTURE2D_PARAM(bumpMap, sampler_bumpMap), half scale = 1.0h)
		{
			half4 n = SAMPLE_TEXTURE2D(bumpMap, sampler_bumpMap, uv);
			return UnpackNormalScale(n, scale);
		}

		half4 SampleSpecularSmoothness(half4 specColor)
		{
			half4 specularSmoothness = specColor;
			specularSmoothness.rgb *= specColor.a;
			specularSmoothness.a = exp2(10 * specularSmoothness.a + 1);
			return specularSmoothness;
		}

		float2 GradientNoiseDir(float2 p)
		{
			// Pseudo Random Generation
			p = p % 289;
			float x = (34 * p.x + 1) * p.x % 289 + p.y;
			x = (34 * x + 1) * x % 289;
			x = frac(x / 41) * 2 - 1;
			return normalize(float2(x - floor(x + 0.5), abs(x) - 0.5));
		}

		// 2. Calculates the actual gradient noise and returns a brightness value between 0 and 1
		float GradientNoise(float2 UV, float Scale)
		{
			float2 p = UV * Scale;
			float2 ip = floor(p); // Integer coordinates of the grid cell
			float2 fp = frac(p);  // Fractional coordinates within the grid cell

			// Calculate the dot product between the random gradient vectors at the 4 corners and the distance vectors to the pixel
			float d00 = dot(GradientNoiseDir(ip), fp);
			float d01 = dot(GradientNoiseDir(ip + float2(0, 1)), fp - float2(0, 1));
			float d10 = dot(GradientNoiseDir(ip + float2(1, 0)), fp - float2(1, 0));
			float d11 = dot(GradientNoiseDir(ip + float2(1, 1)), fp - float2(1, 1));

			// Merge with Smooth lerp(Quintic curve: 6t^5 - 15t^4 + 10t^3)
			fp = fp * fp * fp * (fp * (fp * 6 - 15) + 10);
			
			// Bilinear interpolation along the X and Y axes, then normalize to the 0~1 range
			return lerp(lerp(d00, d10, fp.x), lerp(d01, d11, fp.x), fp.y) + 0.5;
		}

		float Remap(float In, float2 InMinMax, float2 OutMinMax)
		{
			return OutMinMax.x + (In - InMinMax.x) * (OutMinMax.y - OutMinMax.x) / (InMinMax.y - InMinMax.x);
		}

		float3 CalculateScenePosition(float2 screenSpaceUV)
		{
			float sceneRawDepth = SampleSceneDepth(screenSpaceUV);

			#if UNITY_UV_STARTS_AT_TOP
				float depth = sceneRawDepth;
				float4 clipSpacePosition = float4(screenSpaceUV * 2 - 1, depth, 1);
				clipSpacePosition.y = -clipSpacePosition.y;
			#else
				float depth = sceneRawDepth * 2 - 1;
				float4 clipSpacePosition = float4(screenSpaceUV * 2 - 1, depth, 1);
			#endif
			float4 scenePositionWS = mul(UNITY_MATRIX_I_VP, clipSpacePosition);
			scenePositionWS /= scenePositionWS.w;
			return scenePositionWS.xyz;
		}

		float3 CalculateScenePosition(float2 screenSpaceUV, float sceneRawDepth)
		{
			#if UNITY_UV_STARTS_AT_TOP
				float depth = sceneRawDepth;
				float4 clipSpacePosition = float4(screenSpaceUV * 2 - 1, depth, 1);
				clipSpacePosition.y = -clipSpacePosition.y;
			#else
				float depth = sceneRawDepth * 2 - 1;
				float4 clipSpacePosition = float4(screenSpaceUV * 2 - 1, depth, 1);
			#endif
			float4 scenePositionWS = mul(UNITY_MATRIX_I_VP, clipSpacePosition);
			scenePositionWS /= scenePositionWS.w;
			return scenePositionWS.xyz;
		}

		float3 CalculateScenePosition(float3 viewDirectionWS, float4 screenPosition, float sceneEyeDepth)
		{
			 return ((-viewDirectionWS / screenPosition.w) * sceneEyeDepth) + _WorldSpaceCameraPos;
		}

		float2 CalculateScreenSpaceUV(float4 positionSS, float2 offset, float3 positionWS)
		{
			float2 screenSpaceUV = positionSS.xy / positionSS.w;
			screenSpaceUV += offset;

			float sceneRawDepth = SampleSceneDepth(screenSpaceUV + offset);
			float sceneEyeDepth = LinearEyeDepth(sceneRawDepth, _ZBufferParams);
			float depthDiff = sceneEyeDepth - positionSS.w;
			float saturatedDepthDiff = saturate(depthDiff); 

			#if UNITY_UV_STARTS_AT_TOP
				float depth = sceneRawDepth;
				float4 clipSpacePosition = float4(screenSpaceUV * 2 - 1, depth, 1);
				clipSpacePosition.y = -clipSpacePosition.y;
			#else
				float depth = sceneRawDepth * 2 - 1;
				float4 clipSpacePosition = float4(screenSpaceUV * 2 - 1, depth, 1);
			#endif
			float4 scenePositionWS = mul(UNITY_MATRIX_I_VP, clipSpacePosition);
			scenePositionWS /= scenePositionWS.w;

			screenSpaceUV = positionSS.xy / positionSS.w;
			half temp = (positionWS - scenePositionWS.xyz).g;
			if (0 <= temp)
				screenSpaceUV = screenSpaceUV + offset;
			else
				screenSpaceUV = screenSpaceUV;

			return screenSpaceUV;
		}

		static const half _VertexEffectRange = 30;
		static const half _VertexEffectRangeRcp = 1.0 / _VertexEffectRange;

		static const half _PixelEffectRange = 100;
		static const half _PixelEffectRangeRcp = 1.0 / _PixelEffectRange;

		ENDHLSL

		Pass 
		{
			Tags{"LightMode" = "UniversalForward"}

			HLSLPROGRAM

			#pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE //_MAIN_LIGHT_SHADOWS_SCREEN
			#pragma multi_compile _ _ULTRA_LOW_SPEC                         		//(VULCANUS_CUSTOM)

			// Switched shader_feature -> multi_compile. (avoids the issue where shader_feature keywords are not enabled properly in the dev environment)
			#pragma multi_compile_local _TRANSFORMSPACEMODE_LOCAL _TRANSFORMSPACEMODE_WORLD

			// These features don't need fine-grained control, so they are always applied via #define instead of keyword branching.
			// (The #undef behavior under _ULTRA_LOW_SPEC is preserved.)
			#define _USE_LIGHTING
			#define _USE_SPECULAR_LIGHTING
			#define _USE_DEPTH_OF_FIELD
			#define _USE_REFLECTION
			#define _USE_SCENE_CAUSTICS
			#define _USE_FOAM_EFFECT

			// Unused features - keyword/related code commented out
			//#pragma shader_feature_local_fragment _ _USE_WAVE_EFFECT
			//#pragma shader_feature_local_fragment _ _USE_OPAQUE_TEXTURE

			#define _SCENE_POSITION_TRIGGERD defined(_USE_SCENE_CAUSTICS) || defined(_USE_FOAM_EFFECT)
			#define _DEPTH_TRIGGERED defined(_USE_DEPTH_OF_FIELD) || defined(_USE_FOAM_EFFECT) || _SCENE_POSITION_TRIGGERD

			#if defined(_ULTRA_LOW_SPEC)
				//#undef _SCENE_POSITION_TRIGGERD
				//#undef _DEPTH_TRIGGERED
				//#undef _USE_WAVE_EFFECT		// Unused - commented out
				//#undef _USE_OPAQUE_TEXTURE	// Unused - commented out
				#undef _USE_DEPTH_OF_FIELD
				#undef _USE_LIGHTING
				#undef _USE_REFLECTION
			#endif

			#pragma vertex vert
			#pragma fragment frag
			#pragma target 3.0

			#define UNITY_PI 3.14159265359

			TEXTURE2D(_CameraOpaqueTexture);
			SAMPLER(sampler_CameraOpaqueTexture);

			TEXTURE2D(_NormalMap);
			SAMPLER(sampler_NormalMap);

			TEXTURE2D(_WaveNormalMap);
			SAMPLER(sampler_WaveNormalMap);

			TEXTURE2D(_CausticsMap);
			SAMPLER(sampler_CausticsMap);

			TEXTURE2D(_FoamMask);
			SAMPLER(sampler_FoamMask);

			CBUFFER_START(UnityPerMaterial)
				half4	_NormalMap_ST;
				half4	_CausticsMap_ST;
				half4	_FoamMask_ST;
				half4	_UVAnimation;
				half4	_Color;
				half4	_SpecColor;
				half4   _BumpScale;
				half4 	_TexTiling;
				half4 	_FoamColor;
				half 	_RippleSpeed;
				half 	_WaveBrightness;
				half	_Refraction;
				half    _Reflectness;
				half    _Smoothness;
				half 	_CausticsBrightness;
				half	_FoamStrength;
				half	_RimPower;
				half 	_DepthOfField;
				half 	_HeightAnimation;
			CBUFFER_END

			struct vertexInput
			{
				float4 positionOS	: POSITION;
				float3 normalOS		: NORMAL;
				float2 uvCoord		: TEXCOORD0;
				float2 lightmapUV   : TEXCOORD1;
			};

			struct vertexOutput
			{
				float4 positionCS				: SV_POSITION;
				float3 positionWS				: POSITION1;
				float3 normalWS					: NORMAL;
				float4 screenPosition			: TEXCOORD1;
				float3 viewDirectionWS			: TEXCOORD2;
				float4 shadowCoord				: TEXCOORD3;
				float2 uv 						: TEXCOORD4;
				half4 packedArgs0				: TEXCOORD5;	// [1]argFogCoord	| [2]wave UV
				half4 packedArgs1				: TEXCOORD6;	// [2]base UV 0		| [2]base UV 1
				DECLARE_LIGHTMAP_OR_SH(lightmapUV, vertexSH, 7);
			};

			#define argFogCoord 			packedArgs0.x
			#define argWaveUV				packedArgs0.xy
			#define argBaseUV_0				packedArgs1.xy
			#define argBaseUV_1				packedArgs1.zw

			vertexOutput vert(vertexInput v) 
			{
				vertexOutput o = (vertexOutput)0;

				o.positionWS = TransformObjectToWorld(v.positionOS.xyz);
				UNITY_BRANCH if (0 < _HeightAnimation)
				{
					half dist = distance(o.positionWS, _WorldSpaceCameraPos);
					half effectAttenuation = 1 - saturate((dist - _VertexEffectRange) / _VertexEffectRangeRcp);
					o.positionWS.y += sin(_Time.z + o.positionWS.x + o.positionWS.z) * _HeightAnimation * effectAttenuation;
				}

				o.positionCS = TransformWorldToHClip(o.positionWS);
				o.normalWS = TransformObjectToWorldNormal(v.normalOS);

				o.viewDirectionWS = GetWorldSpaceViewDir(o.positionWS);
				o.screenPosition = ComputeScreenPos(o.positionCS);
				o.argFogCoord = ComputeFogFactor(o.positionCS.z);

				// Enforce 32-bit float calculation to prevent precision loss at far world coordinates
				float2 tempTexTiling = (float2)_TexTiling.xx * 0.5;
				float inputX = o.positionWS.z * tempTexTiling.x;
				float inputY = o.positionWS.x * tempTexTiling.y;
				
				// Wrap values using frac(value / 2PI) * 2PI to safely maintain wave periods
				// 0.1591549 is 1 / (2 * PI), and 6.2831853 is 2 * PI
				float safeInputX = frac(inputX * 0.1591549) * 6.2831853; 
				float safeInputY = frac(inputY * 0.1591549) * 6.2831853;
				float2 macroPatternOffset = float2(sin(safeInputX), cos(safeInputY));

				VertexPositionInputs vertexInput = GetVertexPositionInputs(v.positionOS.xyz);
				o.shadowCoord = GetShadowCoord(vertexInput);

				float t = _Time.z * _RippleSpeed;
				float2 baseUVScroll = frac((float2)_UVAnimation.xy * (float2)_TexTiling.x * _Time.z);
				float2 waveUVScroll = frac((float2)_UVAnimation.zw * (float2)_TexTiling.y * _Time.z);

				#if defined(_TRANSFORMSPACEMODE_LOCAL)
					o.uv = v.uvCoord;
				#elif defined(_TRANSFORMSPACEMODE_WORLD)
					half topMask  = saturate(o.normalWS.y);
					half sideMask = 1 - topMask;
					float2 baseUV_top = o.positionWS.xz;
					float2 baseUV_sideX = o.positionWS.yz;
					float2 baseUV_sideZ = o.positionWS.xy;
					float2 baseUV_side  = lerp(baseUV_sideX, baseUV_sideZ, abs(o.normalWS.z));
					float2 baseUV = lerp(baseUV_side, baseUV_top, topMask);
					
					float baseTriplanarSmoothness = 0.9;
					baseTriplanarSmoothness = 1 + ((baseTriplanarSmoothness-1) * (1-baseTriplanarSmoothness));
					half baseExponent = lerp(100, 1, baseTriplanarSmoothness);
					float3 baseWeights = pow(abs(o.normalWS), baseExponent);
					baseWeights /= max(max(baseWeights.x, baseWeights.y), baseWeights.z) + HALF_MIN;
					baseWeights /= (baseWeights.x + baseWeights.y + baseWeights.z);
					o.uv = o.positionWS.yz * baseWeights.x;
					o.uv += o.positionWS.xz * baseWeights.y;
					o.uv += o.positionWS.xy * baseWeights.z;
				#endif
				float2 uvBaseNormal = (o.uv * _TexTiling.x);
				o.argBaseUV_0 = (uvBaseNormal + t + baseUVScroll);
				o.argBaseUV_1 = (uvBaseNormal - t + baseUVScroll);
				float2 uvWave = o.uv * _TexTiling.y;
				o.argWaveUV = uvWave + macroPatternOffset + waveUVScroll;

				OUTPUT_LIGHTMAP_UV(v.lightmapUV, unity_LightmapST, o.lightmapUV);
				OUTPUT_SH(o.normalWS.xyz, o.vertexSH);
				return o;
			}

			half4 frag(vertexOutput i, float face : VFACE) : SV_Target
			{
				// //float offset = GradientNoise(i.uv + (_Time.z * 0.05), 10);
				// half offset = SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, i.uv + (_Time.z * 0.1)).r;
				// offset = Remap(offset, half2(0, 1), half2(-1, 1)) * 0.0165;

				float2 screenSpaceUV = i.screenPosition.xy / i.screenPosition.w;

				half3 waterColor = _Color.rgb;
				half3 sceneColor = 0;
				half alpha = _Color.a;
				half topMask  = saturate(i.normalWS.y);
				half sideMask = 1 - topMask;

				//Calculate Depth
				float depthDiff = 0;
				float saturatedDepthDiff = 0;
				#if _DEPTH_TRIGGERED
					float sceneRawDepth = SampleSceneDepth(screenSpaceUV);
					float sceneEyeDepth = LinearEyeDepth(sceneRawDepth, _ZBufferParams);
					depthDiff = sceneEyeDepth - i.screenPosition.w;
					saturatedDepthDiff = saturate(depthDiff);
				#endif

				float3 viewDirectionWS = SafeNormalize(i.viewDirectionWS);
				float3 scenePositionWS = 0;
				#if _SCENE_POSITION_TRIGGERD
					scenePositionWS = CalculateScenePosition(i.viewDirectionWS, i.screenPosition, sceneEyeDepth);
				#endif

				half dist = distance(i.positionWS, _WorldSpaceCameraPos);
				half effectAttenuation = 1 - saturate((dist - _PixelEffectRange) * _PixelEffectRangeRcp);

				#if defined(_ULTRA_LOW_SPEC)
					half3 baseNormal1 = i.normalWS;
					half3 baseNormal2 = i.normalWS;
					alpha *= 0.95;
				#else
					float3 baseNormal1 = CustomSampleNormal(i.argBaseUV_0, TEXTURE2D_ARGS(_NormalMap, sampler_NormalMap), _BumpScale.x).xzy;
					float3 baseNormal2 = CustomSampleNormal(i.argBaseUV_1, TEXTURE2D_ARGS(_NormalMap, sampler_NormalMap), _BumpScale.x).xzy;
				#endif

				// _USE_WAVE_EFFECT unused - related code commented out (only the disabled-path behavior is kept)
				//#if defined(_USE_WAVE_EFFECT)
				//	float3 waveNormal = CustomSampleNormal(i.argWaveUV, TEXTURE2D_ARGS(_WaveNormalMap, sampler_WaveNormalMap), _BumpScale.y).xzy * effectAttenuation;
				//	float3 normalWS = normalize(baseNormal1 + baseNormal2 + waveNormal);
				//	float waveMask = saturate(waveNormal.x * waveNormal.z) * topMask;
				//	waterColor = lerp(waterColor, waterColor * _WaveBrightness, waveMask);
				//#else
					float3 normalWS = normalize(lerp(baseNormal1, baseNormal2, 0.5));
				//#endif
				
				float2 uvRefraction = lerp(normalWS.xz, normalWS.zy, 0.5) * _Refraction;
				normalWS = lerp(i.normalWS * normalWS, normalWS, dot(i.normalWS, half3(0, 1, 0)));

				// _USE_OPAQUE_TEXTURE unused - related code commented out (sceneColor stays 0)
				//#if defined(_USE_OPAQUE_TEXTURE)
				//	float2 refractedScreewnUV = (i.screenPosition.xy + uvRefraction * saturatedDepthDiff) / i.screenPosition.w;
				//	sceneColor = SAMPLE_TEXTURE2D_X(_CameraOpaqueTexture, sampler_CameraOpaqueTexture, refractedScreewnUV).rgb;
				//#endif

				// Lighting============================================================================================================
				half4 shadowMask = half4(1, 1, 1, 1);
				float4 shadowCoord = float4(0, 0, 0, 0);
				half3 bakedGI = 1;
				half attenuation = 1;
				half shadowAttenuation = 1;
				Light mainLight = (Light)0;
				#if defined(_USE_LIGHTING)
				{
					#if defined(SHADOWS_SHADOWMASK) && defined(LIGHTMAP_ON)
						shadowMask = shadowMask = SAMPLE_SHADOWMASK(i.lightmapUV);
					#elif !defined (LIGHTMAP_ON)
						shadowMask = unity_ProbesOcclusion;
					#else
						shadowMask = half4(1, 1, 1, 1);
					#endif

					#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
						shadowCoord = i.shadowCoord;
					#elif defined(MAIN_LIGHT_CALCULATE_SHADOWS)
						shadowCoord = TransformWorldToShadowCoord(i.positionWS);
					#else
						shadowCoord = float4(0, 0, 0, 0);
					#endif
					shadowCoord.xy += uvRefraction * 0.1;

					mainLight = GetMainLight(shadowCoord, i.positionWS, shadowMask);
					bakedGI = SAMPLE_GI(i.lightmapUV, i.vertexSH, normalWS);
					MixRealtimeAndBakedGI(mainLight, normalWS, bakedGI);
					attenuation = mainLight.distanceAttenuation * mainLight.shadowAttenuation;
					shadowAttenuation = saturate(attenuation + 0.1);
				}
				#endif

				#if defined(_USE_SCENE_CAUSTICS)
				{
					float2 causticsUV_sideX = scenePositionWS.yz;
					float2 causticsUV_sideZ = scenePositionWS.xy;
					float2 causticsUV = causticsUV_sideX + causticsUV_sideZ;
					causticsUV *= _TexTiling.z;

					float2 causticsUVScroll = frac((float2)_UVAnimation.xy * (float2)_TexTiling.z * _Time.z);
					//#if defined(_TRANSFORMSPACEMODE_WORLD)
						causticsUV += causticsUVScroll;
					//#endif
					half3 sceneCaustics = SAMPLE_TEXTURE2D(_CausticsMap, sampler_CausticsMap, uvRefraction + causticsUV).rgb;
					sceneColor += sceneCaustics * _CausticsBrightness * effectAttenuation * step(0, face);	
				}
				#endif

				#if defined(_USE_REFLECTION)
				{
					half3 reflectVector = reflect(-viewDirectionWS, normalWS);
					half perceptualRoughness = 1 - _Smoothness;
					half3 indirectSpecular = GlossyEnvironmentReflection(reflectVector, perceptualRoughness, bakedGI.r);
					waterColor = lerp(waterColor, indirectSpecular, _Reflectness);
				}
				#endif

				#if defined(_USE_DEPTH_OF_FIELD)
				{
					float absorption = exp(-depthDiff * max(_DepthOfField, 0.0001));
					float depthRatio = 1 - saturate(absorption);
					depthRatio = clamp(depthRatio, 0.3, 1);
					waterColor = lerp(sceneColor, waterColor, depthRatio);

					// _USE_OPAQUE_TEXTURE unused -> always applied
					//#if !defined(_USE_OPAQUE_TEXTURE)
						alpha *= depthRatio;
					//#endif
				}
				#endif

				// Lighting
				#if defined(_USE_LIGHTING)
				{
					half4 specularSmoothness = SampleSpecularSmoothness(_SpecColor);
					float ndotl = saturate(dot(_MainLightPosition.xyz, normalWS)); 
					half3 ambientColor = bakedGI;
					half3 attenuatedLightColor = mainLight.color * attenuation * ndotl;
					half3 diffuseColor = LightingLambert(ambientColor * attenuatedLightColor, mainLight.direction, normalWS);
					half3 specularColor = 0;
					#if defined(_USE_SPECULAR_LIGHTING)
						specularColor = LightingSpecular(attenuatedLightColor, mainLight.direction, normalWS, viewDirectionWS, specularSmoothness, specularSmoothness.a);
						specularColor *= effectAttenuation;
					#endif
					waterColor = (waterColor * (ambientColor + diffuseColor)) + specularColor;
					alpha = saturate(alpha + Max3(specularColor.r, specularColor.g, specularColor.b));
				}
				#endif

				#if defined(_USE_FOAM_EFFECT)
				{
					float yDiffWS = (i.positionWS - scenePositionWS).y;
					half foamRatio = -yDiffWS / max(_FoamStrength, 0.0001);
					foamRatio = exp(foamRatio);
					foamRatio = saturate(foamRatio * effectAttenuation);

					// ease : 1 - (x-1)^6
					half alphaEase = (saturatedDepthDiff - 1);
					alphaEase *= alphaEase;
					alphaEase *= alphaEase;
					alphaEase *= alphaEase;
					alphaEase = 1 - (alphaEase * alphaEase);
					foamRatio *= alphaEase;

					#if defined(_ULTRA_LOW_SPEC)
						foamRatio += 0.3;
					#endif

					// Forcing Floating Point High Precision.
					float2 baseUVScroll = frac((float2)_UVAnimation.xy * (float2)_TexTiling.x * _Time.z);

					float2 uvFoam = i.uv * _TexTiling.w;
					half foamTex = SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, uvFoam + uvRefraction + baseUVScroll).r;
					half foamFactor = step(1 - foamRatio + sideMask, foamTex);

					waterColor += _FoamColor.rgb * _FoamColor.a * foamFactor;
					alpha = max(alpha, foamFactor) * alphaEase;
				}
				#endif

				waterColor = MixFog(waterColor, i.argFogCoord);
				return half4(waterColor, alpha);
			}

			ENDHLSL
		}
	}
	//Fallback "Diffuse"
}
