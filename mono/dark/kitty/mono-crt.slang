#language slang 2026
// Mono CRT — его профиль cool-retro-term «Monochrome» (agridyne/dotfiles-dt, cool-retro-term-monochrome.json) шейдером
// kitty (custom_shaders, kitty ≥ 0.51). Своё, по значениям профиля:
//   burnIn 0.2   — выгорание: прошлый кадр гаснет за ~0.35 с (STAGE 0 смешивает его с текущим через persist);
//   bloom 0.3    — свечение ярких символов (золотая спираль, как bloom.slang kitty);
//   flickering 0.1, staticNoise 0.1, jitter 0.2, horizontalSync 0.2 — мерцание яркости, зерно, дрожание по горизонтали
//                  и редкие сбои строчной развёртки;
//   glowingLine 0.1 — медленно бегущая сверху вниз светлая полоса;
//   contrast 0.75, ambientLight 0.3 — мягкий контраст и лёгкое свечение стекла к центру;
//   screenCurvature 0, rgbShift 0, chroma 0 — без кривизны и цвета.
// Конвейер — mono-crt.pipeline: STAGE 0 → текстура a, STAGE 1 копирует a в persist, STAGE 2 — итог на экран.

import kitty_custom_shader_types;

static const int STAGE = 0;
static const float BURN_IN = 0.2f;
static const float BLOOM = 0.3f;
static const float FLICKER = 0.1f;
static const float NOISE = 0.1f;
static const float JITTER = 0.2f;
static const float HSYNC = 0.2f;
static const float GLOW_LINE = 0.1f;
static const float CONTRAST = 0.75f;
static const float AMBIENT = 0.3f;

static const float3 spiral[12] = {
    float3(0.1693761725038636, 0.9855514761735895, 1.0),
    float3(-1.333070830962943, 0.4721463328627773, 0.7071067811865475),
    float3(-0.8464394909806497, -1.51113870578065, 0.5773502691896258),
    float3(1.554155680728463, -1.2588090085709776, 0.5),
    float3(1.681364377589461, 1.4741145918052656, 0.4472135954999579),
    float3(-1.2795157692199817, 2.088741103228784, 0.4082482904638631),
    float3(-2.4575847530631187, -0.9799373355024756, 0.3779644730092272),
    float3(0.5874641440200847, -2.7667464429345077, 0.35355339059327373),
    float3(2.997715703369726, 0.11704939884745152, 0.3333333333333333),
    float3(0.41360842451688395, 3.1351121305574803, 0.31622776601683794),
    float3(-3.167149933769243, 0.9844599011770256, 0.30151134457776363),
    float3(-1.5736713846521535, -3.0860263079123245, 0.2886751345948129)
};

float
hash(float2 p) {
    return frac(sin(dot(p, float2(12.9898f, 78.233f))) * 43758.5453f);
}

float
lum(float3 c) {
    return 0.299f * c.r + 0.587f * c.g + 0.114f * c.b;
}

public float4
fragment_main(float4 color, KittyTextures t, KittyCustomShaderData d) {
    if (STAGE == 0) {
        // выгорание: прошлый кадр гаснет экспоненциально, текущий — поверх
        float4 prev = t.persist.Sample(t.pos);
        float dt = clamp(d.time_since_last_render, 0.0f, 0.5f);
        float fade = exp(-dt / (0.05f + BURN_IN * 1.5f));
        float3 ghost = prev.rgb * fade * 0.85f;
        return float4(max(color.rgb, ghost), color.a);
    }
    if (STAGE == 1) {
        return t.a.Sample(t.pos);
    }

    float time = d.wrapped_time(3600);
    float2 uv = t.pos;
    float2 px = float2(1.0f) / float2(d.viewport_size_pixels);

    // дрожание кадра и редкие сбои строчной развёртки
    float jit = (hash(float2(floor(time * 24.0f), 1.0f)) - 0.5f) * JITTER * 1.2f * px.x;
    float glitch = step(0.985f, hash(float2(floor(time * 6.0f), 7.0f)));
    float hs = glitch * HSYNC * 0.004f * sin(uv.y * 60.0f + time * 20.0f);
    uv.x += jit + hs;

    float4 c = t.a.Sample(uv);

    // свечение
    float3 glow = float3(0.0f);
    [ForceUnroll]
    for (int i = 0; i < 12; i++) {
        float3 s = spiral[i];
        float4 sc = t.a.Sample(uv + s.xy * px * 1.6f);
        float l = lum(sc.rgb);
        glow += sc.rgb * l * s.z * step(0.18f, l);
    }
    c.rgb += glow * BLOOM * 0.35f;

    // бегущая светлая полоса
    float band = frac(time * 0.12f);
    float line = exp(-abs(uv.y - (1.0f - band)) * 90.0f);
    c.rgb += float3(line * GLOW_LINE * 0.25f) * c.a;

    // контраст и свечение стекла к центру
    float a = max(c.a, 0.001f);
    float3 straight = c.rgb / a;
    straight = (straight - 0.5f) * (0.55f + CONTRAST * 0.6f) + 0.5f;
    float vign = 1.0f - length(t.pos - 0.5f) * 0.9f;
    straight += AMBIENT * 0.06f * vign;

    // зерно и мерцание
    float n = hash(t.pos * float2(d.viewport_size_pixels) + float2(time * 61.0f, time * 37.0f));
    straight += (n - 0.5f) * NOISE * 0.22f;
    straight *= 1.0f + (hash(float2(floor(time * 18.0f), 3.0f)) - 0.5f) * FLICKER * 0.35f;

    return float4(clamp(straight, 0.0f, 1.0f) * c.a, c.a);
}
