// Cozy Catppuccin Mocha Warm Bloom & Soft Vignette Shader for Windows Terminal

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0)
{
    float  Time;
    float  Scale;
    float2 Resolution;
    float4 Background;
};

float4 main(float4 pos : SV_POSITION, float2 tex : TEXCOORD) : SV_TARGET
{
    float4 baseColor = shaderTexture.Sample(samplerState, tex);

    // Subtle 8-tap bloom around bright foreground text/icons
    float2 stepSize = (1.6 * max(Scale, 1.0)) / max(Resolution, float2(1.0, 1.0));
    float2 offsets[8] = {
        float2(-stepSize.x,  0.0),
        float2( stepSize.x,  0.0),
        float2( 0.0,        -stepSize.y),
        float2( 0.0,         stepSize.y),
        float2(-stepSize.x, -stepSize.y) * 0.707,
        float2( stepSize.x, -stepSize.y) * 0.707,
        float2(-stepSize.x,  stepSize.y) * 0.707,
        float2( stepSize.x,  stepSize.y) * 0.707
    };

    float3 bloom = float3(0.0, 0.0, 0.0);
    [unroll]
    for (int i = 0; i < 8; i++)
    {
        float4 s = shaderTexture.Sample(samplerState, tex + offsets[i]);
        float luma = dot(s.rgb, float3(0.299, 0.587, 0.114));
        float weight = smoothstep(0.26, 0.75, luma);
        bloom += s.rgb * weight;
    }
    bloom /= 8.0;

    // Cozy warm pastel tint for the soft halo
    float3 glowTint = float3(1.04, 0.99, 1.03);
    float3 rgb = baseColor.rgb + (bloom * glowTint * 0.22);

    // Very gentle edge vignette (max ~10% darkening at outer corners)
    float2 centered = tex - 0.5;
    float dist = length(centered);
    float vignette = 1.0 - smoothstep(0.45, 0.92, dist) * 0.10;
    rgb *= vignette;

    // Preserve premultiplied alpha so Acrylic transparency remains intact
    return float4(rgb, baseColor.a);
}
