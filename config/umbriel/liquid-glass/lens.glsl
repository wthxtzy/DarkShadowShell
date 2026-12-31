// Umbriel 1.1 backdrop. Work in logical pixels so the lens keeps the same
// edge width on windows of different sizes.
uniform vec4 umbriel_glass[3];

vec3 rice_lens_sample(vec2 uv, vec2 offset) {
    return umbriel_sample(clamp(uv + offset, vec2(0.001), vec2(0.999))).rgb;
}

vec4 backdrop(vec2 uv) {
    vec3 controls = umbriel_glass[2].rgb;
    float finish = (1.0 - controls.r) * (255.0 / 89.0);
    vec2 size = max(umbriel_size, vec2(1.0));
    vec2 point = (uv - 0.5) * size;
    float radius = min(16.0, min(size.x, size.y) * 0.5);
    vec2 edge = abs(point) - (size * 0.5 - radius);
    float distance = length(max(edge, 0.0)) + min(max(edge.x, edge.y), 0.0) - radius;
    vec2 normal;
    if (max(edge.x, edge.y) > 0.0) {
        normal = normalize(max(edge, 0.0)) * sign(point);
    } else {
        normal = edge.x > edge.y ? vec2(sign(point.x), 0.0) : vec2(0.0, sign(point.y));
    }

    float bevel = 1.0 - smoothstep(0.0, 30.0, -distance);
    vec2 displacement = -normal * (22.0 * bevel * bevel) / size;
    vec2 lens = uv + displacement;
    vec3 glass = rice_lens_sample(lens, vec2(0.0));
    glass.r = rice_lens_sample(lens, displacement * 0.065).r;
    glass.b = rice_lens_sample(lens, displacement * -0.065).b;

    glass = mix(vec3(0.055, 0.065, 0.095), glass * (1.0 - 0.8 * controls.b), controls.g);

    float rim = 1.0 - smoothstep(0.5, 2.4, -distance);
    float light = max(dot(normal, vec2(-0.45, -0.89)), 0.0);
    glass = mix(glass, vec3(0.66, 0.71, 0.94), (0.045 + 0.12 * bevel * light) * finish);
    glass = mix(glass, vec3(0.91, 0.94, 1.0), min(1.0, rim * (0.25 + 0.45 * light) * finish));
    return vec4(glass, 1.0);
}
