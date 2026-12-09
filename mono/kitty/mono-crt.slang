#language slang 2026
// Mono CRT — его профиль cool-retro-term «Monochrome» (agridyne/dotfiles-dt, cool-retro-term-monochrome.json) шейдером
// kitty (custom_shaders, kitty ≥ 0.51). Своё, по значениям профиля: burnIn 0.2, bloom 0.3, flickering 0.1,
// staticNoise 0.1, jitter 0.2, horizontalSync 0.2, glowingLine 0.1, contrast 0.75, ambientLight 0.3, без кривизны.
//
// Два слоя (варианты — mono-crt-*.pipeline, выбор — omarchy-mono-crt):
//   анимированный — STAGE 0 выгорание (прошлый кадр из persist гаснет поверх текущего), STAGE 1 копия кадра в persist,
//                   STAGE 2 зерно, мерцание, дрожание, сбои развёртки, бегущая полоса; работает, пока окно в фокусе
//                   и есть активность (или всегда — вариант always), в простое останавливается;
//   статичный     — STAGE 3 свечение, контраст и подсветка стекла; виден всегда, но кадры рисует только когда
//                   меняется содержимое (animation_step 0) — терминал в простое выглядит как ЭЛТ и не тратит энергию.
// Анимированные стадии пишут прямо в backbuffer, поэтому, когда они стоят, статичная стадия берёт чистый кадр kitty.

import kitty_custom_shader_types;

static const int STAGE = 3;
static const float BURN_IN = 0.2f;
static const float BLOOM = 0.3f;
static const float FLICKER = 0.1f;
static const float NOISE = 0.1f;
static const float JITTER = 0.2f;
static const float HSYNC = 0.2f;
static const float GLOW_LINE = 0.1f;
static const float CONTRAST = 0.75f;
static const float AMBIENT = 0.3f;
static const int BLOOM_TAPS = 12;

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
        // зерно — крупинка 2×2 пикселя (HiDPI ≈ его cool-retro-term) и вдвое слабее: мелкий белый шум был слишком заметен
        float n = hash(floor(t.pos * float2(d.viewport_size_pixels) * 0.5f) + float2(0.0f, floor(time * 30.0f) * 4099.0f));
        s += (n - 0.5f) * NOISE * 0.11f;
        s *= 1.0f + (hash(float2(floor(time * 18.0f), 3.0f)) - 0.5f) * FLICKER * 0.35f;
        return float4(clamp(s, 0.0f, 1.0f) * c.a, c.a);
    }

    // STAGE 3 — статичный слой: свечение, контраст, подсветка стекла
    float2 px3 = float2(1.0f) / float2(d.viewport_size_pixels);
    float4 c3 = color;
    float3 glow = float3(0.0f);
    [ForceUnroll]
    for (int i = 0; i < 12; i++) {
        if (i < BLOOM_TAPS) {
            float3 sp = spiral[i];
            float4 sc = t.backbuffer.Sample(t.pos + sp.xy * px3 * 1.6f);
            float l = lum(sc.rgb);
            glow += sc.rgb * l * sp.z * step(0.18f, l);
        }
    }
    c3.rgb += glow * BLOOM * 0.35f;
    float a3 = max(c3.a, 0.001f);
    float3 st = c3.rgb / a3;
    st = (st - 0.5f) * (0.55f + CONTRAST * 0.6f) + 0.5f;
    st += AMBIENT * 0.06f * (1.0f - length(t.pos - 0.5f) * 0.9f);
    return float4(clamp(st, 0.0f, 1.0f) * c3.a, c3.a);
}
