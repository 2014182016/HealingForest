#ifndef VULCANUS_SURFACE_DATA_INCLUDED
#define VULCANUS_SURFACE_DATA_INCLUDED

struct VulcanusInitData
{
    half3 positionOS;
    half3 normalOS;
    half2 uv;
};

struct VulcanusSurfaceData
{
    half3 albedo;
    half3 specular;
    half  metallic;
    half  smoothness;
    half3 normalTS;
    half3 emission;
    half  occlusion;
    half  alpha;
};

#endif