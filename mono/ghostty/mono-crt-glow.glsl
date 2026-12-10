// Mono CRT для ghostty (custom-shader), статичный слой — порт STAGE 3 из kitty/mono-crt.slang: свечение текста
// (ореол подсвечивает фон между буквами, как его cool-retro-term), контраст, светлое — почти белое.
// Кадров сам не добавляет: при custom-shader-animation = false ghostty рисует, только когда меняется текст.

const float BLOOM = 0.3;
const float CONTRAST = 0.75;
const float BLOOM_RADIUS = 6.0;   // радиус ореола в пикселях (HiDPI)
const float BLOOM_GAIN = 0.3;
const float TEXT_GAIN = 0.22;     // #bebec0 → почти белый, как у него

const vec3 GLOW_TAPS[12] = vec3[12](
    vec3(0.20412, 0.00000, 0.82649),
    vec3(-0.26070, 0.23882, 0.69948),
    vec3(0.03990, -0.45469, 0.61203),
    vec3(0.32860, 0.42859, 0.54095),
    vec3(-0.60301, -0.10666, 0.47948),
    vec3(0.57122, -0.36338, 0.42455),
    vec3(-0.19105, 0.71075, 0.37442),
    vec3(-0.36439, -0.70158, 0.32802),
    vec3(0.79056, 0.28869, 0.28462),
    vec3(-0.82243, 0.33952, 0.24371),
    vec3(0.39644, -0.84725, 0.20490),
    vec3(0.29302, 0.93406, 0.16790)
);

float lum(vec3 c) {
    return 0.299 * c.r + 0.587 * c.g + 0.114 * c.b;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec2 px = 1.0 / iResolution.xy;
    vec4 c = texture(iChannel0, uv);
    // сначала 4 дешёвые пробы на краю радиуса: если рядом нет текста (большая часть терминала), остальное не считается
    vec3 glow = vec3(0.0);
    float probe = lum(c.rgb);
    probe = max(probe, lum(texture(iChannel0, uv + vec2(0.7, 0.0) * BLOOM_RADIUS * px).rgb));
    probe = max(probe, lum(texture(iChannel0, uv + vec2(-0.7, 0.0) * BLOOM_RADIUS * px).rgb));
    probe = max(probe, lum(texture(iChannel0, uv + vec2(0.0, 0.7) * BLOOM_RADIUS * px).rgb));
    probe = max(probe, lum(texture(iChannel0, uv + vec2(0.0, -0.7) * BLOOM_RADIUS * px).rgb));
    if (probe > 0.12) {
        for (int i = 0; i < 12; i++) {
            vec3 g = GLOW_TAPS[i];
            vec4 sc = texture(iChannel0, uv + g.xy * BLOOM_RADIUS * px);
            glow += sc.rgb * smoothstep(0.12, 0.6, lum(sc.rgb)) * g.z;
        }
        glow *= 1.15684;
    }
    c.rgb += glow * BLOOM * BLOOM_GAIN;
    float a = max(c.a, 0.001);
    vec3 st = c.rgb / a;
    st = (st - 0.5) * (0.55 + CONTRAST * 0.6) + 0.5;
    st *= 1.0 + TEXT_GAIN * smoothstep(0.3, 0.9, lum(st));
    // ореол виден и на прозрачном фоне: альфа поднимается под свечением
    float ga = clamp(lum(glow * BLOOM * BLOOM_GAIN) * 2.0, 0.0, 1.0);
    float outA = max(c.a, ga);
    fragColor = vec4(clamp(st, 0.0, 1.0) * outA, outA);
}
