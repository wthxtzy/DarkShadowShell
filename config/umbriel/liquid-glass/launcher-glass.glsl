uniform vec4 umbriel_glass[3];
uniform vec4 umbriel_region_area[8];
uniform vec4 umbriel_region_box[8];
uniform vec4 umbriel_region_radii[8];

vec4 rice_panel_finish(vec4 color) {
    vec3 controls = umbriel_glass[2].rgb;
    const vec3 tint = vec3(0.055, 0.065, 0.095);
    vec3 base = tint * color.a;
    vec3 background = color.rgb * (1.0 - 0.8 * controls.b);
    color.rgb = mix(base, background, controls.g);
    color.rgb = mix(color.rgb, base, min(1.0, 0.354 * (1.0 - controls.r) * (255.0 / 89.0)));
    return color;
}

vec4 backdrop(vec2 uv) {
    vec2 p = uv * umbriel_size;
    vec4 lens = umbriel_glass[0];
    for (int i = 0; i < 8; ++i) {
        vec4 area = umbriel_region_area[i];
        vec2 local = p - area.xy;
        if (area.z <= 0.0 || any(lessThan(local, vec2(0.0))) ||
            any(greaterThanEqual(local, area.zw))) continue;

        vec4 box = umbriel_region_box[i];
        if (box.z <= 0.0 || box.w <= 0.0) break;
        vec2 point = p - box.xy - box.zw * 0.5;
        vec4 radii = umbriel_region_radii[i];
        float radius = point.y < 0.0
            ? (point.x < 0.0 ? radii.x : radii.y)
            : (point.x < 0.0 ? radii.w : radii.z);
        vec2 edge = abs(point) - box.zw * 0.5 + radius;
        vec2 corner = max(edge, vec2(0.0));
        float distance = length(corner) + min(max(edge.x, edge.y), 0.0) - radius;
        if (distance < -lens.y) break;

        vec2 axis = edge.x > edge.y ? vec2(1.0, 0.0) : vec2(0.0, 1.0);
        vec2 normal = (dot(corner, corner) > 0.001 ? normalize(corner) : axis) * sign(point);
        float bevel = 1.0 - smoothstep(0.0, lens.y, -distance);
        vec2 shift = -normal * (lens.x * bevel * bevel) / umbriel_size;
        vec4 color = rice_panel_finish(umbriel_sample_backdrop(uv + shift));
        float light = max(dot(normal, vec2(-0.45, -0.89)), 0.0);
        color.rgb = mix(color.rgb, vec3(color.a), bevel * light * lens.w * 0.06 * (1.0 - umbriel_glass[2].r) * (255.0 / 89.0));
        return color;
    }
    return rice_panel_finish(umbriel_sample_backdrop(uv));
}
