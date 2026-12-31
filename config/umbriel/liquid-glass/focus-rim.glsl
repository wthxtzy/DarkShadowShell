// Fixed overhead light skims the rounded glass rim. No clock or scene capture.
vec4 border(vec2 uv) {
    float distance = umbriel_border_distance(uv);
    float antialias = 0.5 / max(umbriel_scale, 1.0);
    float rim = 1.0 - smoothstep(0.75 - antialias, 0.75 + antialias, distance);
    vec2 halfSize = umbriel_border_hole.zw * umbriel_size * 0.5;
    vec2 point = (uv - umbriel_border_hole.xy) * umbriel_size - halfSize;
    vec2 edge = abs(point) - halfSize;
    float radius = point.y < 0.0
        ? (point.x < 0.0 ? umbriel_border_radius.x : umbriel_border_radius.y)
        : (point.x < 0.0 ? umbriel_border_radius.w : umbriel_border_radius.z);
    vec2 corner = max(vec2(0.0), edge + min(radius, min(halfSize.x, halfSize.y)));
    vec2 axis = edge.x > edge.y ? vec2(1.0, 0.0) : vec2(0.0, 1.0);
    float cornerLength = length(corner);
    vec2 normal = (cornerLength > 0.001 ? corner / cornerLength : axis) * sign(point);
    float facing = max(dot(normal, vec2(-0.45, -0.893)), 0.0);
    float alpha = rim * mix(0.08, 0.54, facing * facing);
    return vec4(vec3(1.0, 0.99, 0.97) * alpha, alpha);
}
