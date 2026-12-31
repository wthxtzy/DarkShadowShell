// New windows unfold from the lower center of their own presentation.
vec4 animation(vec2 uv) {
    float progress = umbriel_clamped_progress;
    float height = mix(0.20, 1.0, progress);
    float y = (uv.y - 1.0 + height) / height;
    if (y < 0.0) return vec4(0.0);

    float neck = smoothstep(0.0, 1.0, y);
    float width = mix(mix(0.72, 0.15, neck), 1.0, progress);
    float x = (uv.x - 0.5) / width + 0.5;
    if (x < 0.0 || x > 1.0) return vec4(0.0);
    return umbriel_sample(vec2(x, y)) * smoothstep(0.0, 0.38, progress);
}
