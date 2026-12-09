#include "uniforms.hlsli"
#include "lighting.hlsli"
#include "utils.hlsli"
 
Texture2D<float4> basemap_texture : register(t0, FRAGMENT_TEXTURE_SPACE);
SamplerState basemap_sampler : register(s0, FRAGMENT_TEXTURE_SPACE);
 

cbuffer FrameUniforms : register(FRAME_SLOT, FRAGMENT_UNIFORM_SPACE)
{
    Frame frame;
};

struct Input
{
    float2 TexCoord : TEXCOORD0;
    float4 Position : SV_Position;
};

cbuffer MatUniforms : register(MATERIAL_SLOT, FRAGMENT_UNIFORM_SPACE)
{
    Material material;
};

float4 main(Input input) : SV_Target0
{
    float2 uv = input.TexCoord;
    
    //wave/heat
    if (material.iparams[0] & WAVE) uv.x += sin(frame.time + (uv.y * 20)) * 0.01;
    
    //pixelate
    if (material.iparams[0] & PIXELATE) uv = floor(uv * 100.0) / 100.0;
    
    //flip it 
    //uv.y = 1 - uv.y;
    
    float3 color = basemap_texture.Sample(basemap_sampler, uv).rgb;
    
    //vignette
    if (material.iparams[0] & VIGNETTE)
    {
        float d = distance(uv, float2(0.5, 0.5));
        color *= 1.0 - smoothstep(0.3, 0.8, d);
    }
    
    
    //posterize
    if (material.iparams[0] & POSTERIZE)
    {
        float levels = max(2.0, (float)2);
        color = floor(color * (levels - 1.0) + 0.5) / (levels - 1.0);
    }
    
    //invert
    if (material.iparams[0] & INVERT) color = float3(1, 1, 1) - color;

    //scanline
    if (material.iparams[0] & SCANLINE)
    {
        if (fmod(input.Position.y, 3.0) < 1.0)
            color *= 0.75;
    }
        
    
    
    //grayscale
    if (material.iparams[0] & GRAYSCALE)
    {
        float avg = (color.r + color.g + color.b) / 3;
        color = float3(avg, avg, avg);
    }
    
    
    //grain
    if (material.iparams[0] & GRAIN)
    {
        float noise = Random(input.Position.xy + frame.time);
        color += (noise - 0.5) * 0.25;
    }
        
    
    //tint
    if (material.iparams[0] & TINT) color *= material.base_color.rgb;
    
    // brightness
    //color *= 4.0;
    
    return float4(color, 1);
}