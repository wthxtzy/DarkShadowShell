// One sample per pixel. The middle stays sharp while a short pulse bends the rim.
vec4 animation(vec2 uv) {
    vec2 inset = min(uv, 1.0 - uv) * umbriel_size;
    float distance = min(inset.x, inset.y);
    if (distance >= 16.0) return umbriel_sample(uv);

    float progress = clamp(umbriel_linear_progress, 0.0, 1.0);
    float time = 4.0 * progress * (1.0 - progress);
    float pulse = time * time;
    float bevel = 1.0 - smoothstep(0.0, 16.0, distance);
    vec2 axis = inset.x < inset.y ? vec2(1.0, 0.0) : vec2(0.0, 1.0);
    vec2 normal = axis * sign(uv - 0.5);
    vec2 shift = normal * (2.5 * pulse * bevel * bevel) / max(umbriel_size, vec2(1.0));
    vec4 color = umbriel_sample(clamp(uv - shift, vec2(0.0), vec2(1.0)));
    float light = 0.035 * pulse * bevel * max(dot(normal, vec2(-0.45, -0.89)), 0.0);
    color.rgb = mix(color.rgb, vec3(color.a), light);
    return color;
}
