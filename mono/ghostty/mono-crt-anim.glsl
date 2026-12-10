// Mono CRT для ghostty (custom-shader), анимированный слой — порт STAGE 2 из kitty/mono-crt.slang: дрожание кадра,
// редкие сбои строчной развёртки, бегущая полоса, мерцание. Значения — его профиль cool-retro-term «Monochrome».
// Выгорания нет: у ghostty нет текстуры прошлого кадра. За ним в цепочке идёт mono-crt-glow.glsl (статичный слой).
// Как часто рисуются кадры, решает custom-shader-animation (вариант выбирает omarchy-mono-crt).

const float FLICKER = 0.1;
const float JITTER = 0.2;
const float HSYNC = 0.2;
const float GLOW_LINE = 0.1;

// целочисленный хэш (PCG), как в kitty-версии: у sin()-хэша на больших аргументах float32 даёт ступени
uint pcg(uint v) {
    uint state = v * 747796405u + 2891336453u;
    uint word = ((state >> ((state >> 28u) + 4u)) ^ state) * 277803737u;
    return (word >> 22u) ^ word;
}

float hash(vec2 p) {
    ivec2 q = ivec2(floor(p));
    return float(pcg(uint(q.x) ^ pcg(uint(q.y)))) * (1.0 / 4294967296.0);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    float time = mod(iTime, 3600.0);
    vec2 uv = fragCoord / iResolution.xy;
    vec2 px = 1.0 / iResolution.xy;
    float jit = (hash(vec2(floor(time * 24.0), 1.0)) - 0.5) * JITTER * 1.2 * px.x;
    float glitch = step(0.985, hash(vec2(floor(time * 6.0), 7.0)));
    uv.x += jit + glitch * HSYNC * 0.004 * sin(uv.y * 60.0 + time * 20.0);
    vec4 c = texture(iChannel0, uv);
    float a = max(c.a, 0.001);
    vec3 s = c.rgb / a;  // ghostty отдаёт кадр с premultiplied alpha — прозрачный фон темы сохраняется
    // бегущая полоса снизу вверх (у ghostty y от низа окна)
    float band = fract(time * 0.12);
    s += exp(-abs(fragCoord.y / iResolution.y - band) * 90.0) * GLOW_LINE * 0.25;
    s *= 1.0 + (hash(vec2(floor(time * 18.0), 3.0)) - 0.5) * FLICKER * 0.35;
    fragColor = vec4(clamp(s, 0.0, 1.0) * c.a, c.a);
}
