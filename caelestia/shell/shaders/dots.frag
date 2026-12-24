#version 440
// caelestia: шкала из точек (вариант Matrix) — ползунки, индикаторы, кольца. Одна сетка кругов; точка на границе значения
// горит частично, поэтому движение плавное.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 res;     // размер, px
    vec2 count;   // точек вдоль и поперёк (кольцо: по дуге, 1)
    float value;
    float mode;   // 0 — слева направо, 1 — снизу вверх, 2 — кольцо
    float dotR;   // радиус точки, px
    float start;  // кольцо: начало и размах, радианы
    float sweep;
    vec4 fg;
    vec4 bg;
};
void main() {
    vec2 p = qt_TexCoord0 * res;
    float i, d;
    if (mode > 1.5) {
        vec2 v = p - res * 0.5;
        float r = min(res.x, res.y) * 0.5 - dotR - 0.5;
        float full = 6.2831853;
        float slots = sweep >= full - 0.01 ? count.x : max(count.x - 1.0, 1.0);
        float a = mod(atan(v.y, v.x) - start, full);
        if (a > sweep + (full - sweep) * 0.5) a -= full;
        i = clamp(floor(a / sweep * slots + 0.5), 0.0, slots);
        if (sweep >= full - 0.01) i = mod(i, slots);
        float at = start + i / slots * sweep;
        d = length(v - r * vec2(cos(at), sin(at)));
    } else {
        vec2 n = mode > 0.5 ? count.yx : count;
        vec2 cell = res / n;
        vec2 k = clamp(floor(p / cell), vec2(0.0), n - 1.0);
        d = length(p - (k + 0.5) * cell);
        i = mode > 0.5 ? n.y - 1.0 - k.y : k.x;
    }
    float lit = clamp(value * count.x - i, 0.0, 1.0);
    float px = max(fwidth(p.x), 0.0001);
    vec4 c = mix(bg, fg, lit);
    fragColor = vec4(c.rgb * c.a, c.a) * (1.0 - smoothstep(dotR - px, dotR + px * 0.5, d)) * qt_Opacity;
}
