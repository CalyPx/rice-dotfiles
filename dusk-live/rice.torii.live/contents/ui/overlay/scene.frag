#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    float time; float level; float bass; float beat; float treble;
    vec4 b0; vec4 b1; vec4 b2; vec4 b3; vec4 b4; vec4 b5; vec4 b6; vec4 b7;
};
layout(binding = 1) uniform sampler2D mask;

// colours picked from the painting: night ink, shadow indigo, sky teal
const vec3 INK = vec3(0.035, 0.070, 0.140), INDIGO = vec3(0.130, 0.150, 0.330), TEAL = vec3(0.150, 0.360, 0.460);
const vec2 LAMP[17] = vec2[](vec2(1799,669), vec2(1674,672), vec2(253,729), vec2(1538,718), vec2(92,725), vec2(1725,755), vec2(1189,758), vec2(720,794),
    vec2(1138,830), vec2(578,846), vec2(777,844), vec2(830,908), vec2(1279,925), vec2(1858,928), vec2(948,932), vec2(1556,939), vec2(1373,979));

float hash(vec2 p) { p = fract(p * vec2(123.34, 345.45)); p += dot(p, p + 34.345); return fract(p.x * p.y); }
float noise(vec2 p) { vec2 i = floor(p), f = fract(p); f = f*f*(3.0-2.0*f);
    return mix(mix(hash(i), hash(i+vec2(1,0)), f.x), mix(hash(i+vec2(0,1)), hash(i+vec2(1,1)), f.x), f.y); }
float raw(int i) { i = clamp(i, 0, 31); vec4 v = i < 16 ? (i < 8 ? (i < 4 ? b0 : b1) : (i < 12 ? b2 : b3)) : (i < 24 ? (i < 20 ? b4 : b5) : (i < 28 ? b6 : b7)); return v[i & 3]; }
float band(float f) { float x = clamp(f, 0.0, 1.0) * 31.0; int i = int(x); return mix(raw(i), raw(i + 1), smoothstep(0.0, 1.0, fract(x))); }

void main() {
    vec2 uv = qt_TexCoord0, p = uv * vec2(1920.0, 1200.0);
    float sky = 1.0 - texture(mask, uv).r;
    vec3 add = vec3(0.0), col = vec3(0.0); float A = 0.0;

    if (sky > 0.0 && level > 0.002) {
        // a faint cold light low in the sky
        float w = noise(vec2(p.x * 0.0024 + 3.0, time * 0.09)) * 150.0, up = 560.0 + w - p.y;
        float ray = 0.5 + 0.6 * noise(vec2(p.x * 0.022 + w * 0.04, time * 0.35));
        add += mix(TEAL, INDIGO, clamp(up / 300.0, 0.0, 1.0)) * smoothstep(-60.0, 60.0, up) * exp(-max(up, 0.0) / 190.0) * ray * sky * (0.16 * level + 0.34 * bass);

        // the bars: a dark line of posts standing behind the hills, low notes on the left
        if (p.x > 336.0 && p.x < 1694.0) {
            const float cell = 14.0;
            float id = floor((p.x - 336.0) / cell), cx = 336.0 + (id + 0.5) * cell;
            float e = band((cx - 336.0) / 1358.0);
            float ground = 744.0 - 72.0 * smoothstep(1080.0, 1340.0, cx) - 18.0 * smoothstep(1500.0, 1690.0, cx) - 18.0 * (1.0 - smoothstep(340.0, 560.0, cx));
            float h = 5.0 + 215.0 * pow(e, 0.85), top = ground - h;
            float bar = (1.0 - smoothstep(3.6, 4.6, abs(p.x - cx))) * smoothstep(top - 0.8, top + 0.8, p.y);
            float t = clamp((ground - p.y) / 200.0, 0.0, 1.0);
            col = mix(mix(INK, INDIGO, smoothstep(0.0, 0.55, t)), TEAL, smoothstep(0.45, 1.0, t));
            A = bar * sky * mix(0.92, 0.62, t) * smoothstep(0.0, 0.03, level);
        }
    }
    // the painted lanterns swell a little with the bass
    if (p.y > 440.0) for (int i = 0; i < 17; i++) {
        vec2 d = p - LAMP[i]; float r2 = dot(d, d); if (r2 > 19600.0) continue;
        add += vec3(1.0, 0.60, 0.24) * (0.30 * bass + 0.16 * beat) * (0.7 + 0.3 * sin(float(i) * 2.4)) * (0.5 * exp(-r2 / 1300.0) + 0.16 * exp(-r2 / 6500.0));
    }
    fragColor = vec4(add * (1.0 - A) + col * A, A) * qt_Opacity;
}
