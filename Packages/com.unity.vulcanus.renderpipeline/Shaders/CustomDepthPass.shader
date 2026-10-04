Shader "Vulcanus/SpecialFX/CustomDepthPass"
{
	Properties
	{
	}

	SubShader 
	{
		Tags {"Queue" = "Geometry" "RenderType" = "Opaque" }
		Blend One Zero
		ZTest LEqual
		ZWrite On
		Cull Back
		ColorMask 0
		
		Pass 
		{
			HLSLPROGRAM

			#pragma vertex vert
			#pragma fragment frag
			#pragma target 3.0
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

			CBUFFER_START(UnityPerMaterial)
			CBUFFER_END

			struct vertexInput
			{
				float4 vertex : POSITION;
			};

			struct vertexOutput
			{
				float4 vertex : SV_POSITION;
			};

			vertexOutput vert(vertexInput v) 
			{
				vertexOutput o;
				o.vertex = TransformObjectToHClip(v.vertex.xyz);
				return o;
			}

			half4 frag(vertexOutput i) : SV_Target
			{
				return 0;
			}

			ENDHLSL
		}
	}
	//Fallback "Diffuse"
}