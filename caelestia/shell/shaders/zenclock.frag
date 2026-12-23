#version 440
// caelestia: часы варианта Zen за объектом обоев. Часы гаснут там, где объект (карта wallpaper-fx-outline: в G —
// расстояние до его контура, 0.5 — сам контур), а сами обои остаются тем, что под окном: вторая копия не нужна.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 area;       // где на карте это окно: x, y, ширина, высота (0..1)
    float behind;    // 0 — без объекта, 1 — часы за ним
};
layout(binding = 1) uniform sampler2D source;
layout(binding = 2) uniform sampler2D field;

void main() {
    vec4 c = texture(source, qt_TexCoord0);
    float d = texture(field, area.xy + qt_TexCoord0 * area.zw).g;
    float w = max(fwidth(d), 0.02);
    float front = 1.0 - smoothstep(0.5 - w, 0.5 + w, d);
    fragColor = c * (1.0 - front * behind) * qt_Opacity;
}
