#language slang 2026
// Mono CRT — его профиль cool-retro-term «Monochrome» (agridyne/dotfiles-dt, cool-retro-term-monochrome.json) шейдером
// kitty (custom_shaders, kitty ≥ 0.51). Своё, по значениям профиля: burnIn 0.2, bloom 0.3, flickering 0.1,
// staticNoise 0.1, jitter 0.2, horizontalSync 0.2, glowingLine 0.1, contrast 0.75, ambientLight 0.3, без кривизны.
//
// Два слоя (варианты — mono-crt-*.pipeline, выбор — omarchy-mono-crt):
//   анимированный — STAGE 0 выгорание (прошлый кадр из persist гаснет поверх текущего), STAGE 1 копия кадра в persist,
//                   STAGE 2 зерно, мерцание, дрожание, сбои развёртки, бегущая полоса; работает, пока окно в фокусе
//                   и есть активность (или всегда — вариант always), в простое останавливается;
//   статичный     — STAGE 3 свечение текста, контраст, яркость светлого; виден всегда, но кадры рисует только когда
//                   меняется содержимое (animation_step 0) — терминал в простое выглядит как ЭЛТ и не тратит энергию.
// Анимированные стадии пишут прямо в backbuffer, поэтому, когда они стоят, статичная стадия берёт чистый кадр kitty.

import kitty_custom_shader_types;

static const int STAGE = 3;
static const float BURN_IN = 0.2f;
static const float BLOOM = 0.3f;
static const float FLICKER = 0.1f;
static const float JITTER = 0.2f;
static const float HSYNC = 0.2f;
static const float GLOW_LINE = 0.1f;
static const float CONTRAST = 0.75f;
static const float BLOOM_RADIUS = 10.0f;  // радиус ореола в пикселях (HiDPI)
static const float BLOOM_GAIN = 0.8f;
static const float TEXT_GAIN = 0.22f;     // #bebec0 → почти белый, как у него


// целочисленный хэш (PCG): у sin()-хэша на больших аргументах (пиксель × 78 + время) float32 теряет точность —
// шум превращался в ступени яркости вдоль наклонных линий (видимая косая полоса через весь терминал)
uint
pcg(uint v) {
    uint state = v * 747796405u + 2891336453u;
    uint word = ((state >> ((state >> 28u) + 4u)) ^ state) * 277803737u;
    return (word >> 22u) ^ word;
}

float
hash(float2 p) {
    int2 q = int2(floor(p));
    return float(pcg(uint(q.x) ^ pcg(uint(q.y)))) * (1.0f / 4294967296.0f);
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
        // после паузы (анимация стояла) прошлый кадр устарел — не показывать его призрак
        float fade = dt > 0.3f ? 0.0f : exp(-dt / (0.05f + BURN_IN * 1.5f));
        return float4(max(color.rgb, prev.rgb * fade * 0.85f), color.a);
    }
    if (STAGE == 1) {
        return color;  // в persist — уже с выгоранием (output_texture persist, backbuffer не меняется)
    }
    if (STAGE == 2) {
        float time = d.wrapped_time(3600);
        float2 uv = t.pos;
        float2 px = float2(1.0f) / float2(d.viewport_size_pixels);
        // дрожание кадра и редкие сбои строчной развёртки
        float jit = (hash(float2(floor(time * 24.0f), 1.0f)) - 0.5f) * JITTER * 1.2f * px.x;
        float glitch = step(0.985f, hash(float2(floor(time * 6.0f), 7.0f)));
        uv.x += jit + glitch * HSYNC * 0.004f * sin(uv.y * 60.0f + time * 20.0f);
        float4 c = t.backbuffer.Sample(uv);
        float a = max(c.a, 0.001f);
        float3 s = c.rgb / a;
        // бегущая полоса, зерно, мерцание
        float band = frac(time * 0.12f);
        s += exp(-abs(t.pos.y - (1.0f - band)) * 90.0f) * GLOW_LINE * 0.25f;
        // зерна нет: на его видео картинка гладкая (staticNoise профиля не виден после сжатия), а у нас оно бросалось в глаза
        s *= 1.0f + (hash(float2(floor(time * 18.0f), 3.0f)) - 0.5f) * FLICKER * 0.35f;
        return float4(clamp(s, 0.0f, 1.0f) * c.a, c.a);
    }

    // STAGE 3 — статичный слой: свечение текста (как его cool-retro-term: ореол заметно подсвечивает фон между буквами)
    // и яркость светлого — текст почти белый
    float2 px3 = float2(1.0f) / float2(d.viewport_size_pixels);
    float4 c3 = color;
    // плотная спираль (золотой угол): 24 выборки, вес спадает к краю — мягкий ореол без «копий» букв
    float3 glow = float3(0.0f);
    float wsum = 0.0f;
    [ForceUnroll]
    for (int i = 0; i < 24; i++) {
        float r = sqrt((float(i) + 0.5f) / 24.0f);
        float ang = float(i) * 2.39996f;
        float w = 1.0f - r * 0.85f;
        float4 sc = t.backbuffer.Sample(t.pos + float2(cos(ang), sin(ang)) * r * BLOOM_RADIUS * px3);
        glow += sc.rgb * smoothstep(0.12f, 0.6f, lum(sc.rgb)) * w;
        wsum += w;
    }
    glow *= 6.0f / wsum;
    c3.rgb += glow * BLOOM * BLOOM_GAIN;
    float a3 = max(c3.a, 0.001f);
    float3 st = c3.rgb / a3;
    st = (st - 0.5f) * (0.55f + CONTRAST * 0.6f) + 0.5f;
    st *= 1.0f + TEXT_GAIN * smoothstep(0.3f, 0.9f, lum(st));
    // ореол виден и на прозрачном фоне: альфа поднимается под свечением
    float ga = clamp(lum(glow * BLOOM * BLOOM_GAIN) * 2.0f, 0.0f, 1.0f);
    float outA = max(c3.a, ga);
    return float4(clamp(st, 0.0f, 1.0f) * outA, outA);
}
