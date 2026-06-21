// ── Retro CRT shader for Ghostty ───────────────────────────────────────────
// Shadertoy-compatible. iChannel0 = terminal screen, iResolution, iTime provided
// by Ghostty. Tune the constants below to taste, then reload (ctrl+shift+,).

// ── Tunables ────────────────────────────────────────────────────────────────
const float CURVATURE       = 0.18;  // screen barrel curve. 0 = flat, ~0.3 = chunky
const float SCANLINE_DEPTH  = 0.28;  // darkness of scanlines. 0 = off, 1 = heavy
const float SCANLINE_COUNT  = 1.0;   // density multiplier (1 = one line per pixel row)
const float MASK_DEPTH      = 0.18;  // aperture-grille / RGB phosphor mask strength
const float ABERRATION      = 0.0016;// chromatic aberration (RGB color fringing)
const float VIGNETTE        = 0.30;  // darkening toward the edges
const float BRIGHTNESS      = 1.22;  // overall gain to compensate for darkening
const float FLICKER         = 0.018; // subtle brightness flicker over time
const float GLOW            = 0.14;  // phosphor bloom / halation
const float CORNER_ROUND    = 0.012; // black rounded-corner bezel size

// Barrel-distort the UV coords to fake screen curvature.
vec2 curve(vec2 uv) {
    uv = uv * 2.0 - 1.0;
    vec2 offset = abs(uv.yx) / vec2(1.0 / CURVATURE, 1.0 / CURVATURE);
    uv = uv + uv * offset * offset;
    return uv * 0.5 + 0.5;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec2 cuv = curve(uv);

    // Anything pushed outside the curved screen is bezel (black).
    if (cuv.x < 0.0 || cuv.x > 1.0 || cuv.y < 0.0 || cuv.y > 1.0) {
        fragColor = vec4(0.0, 0.0, 0.0, 1.0);
        return;
    }

    // Chromatic aberration: sample R/G/B with tiny horizontal offsets.
    vec2 dir = cuv - 0.5;
    float r = texture(iChannel0, cuv - dir * ABERRATION).r;
    float g = texture(iChannel0, cuv).g;
    float b = texture(iChannel0, cuv + dir * ABERRATION).b;
    vec3 col = vec3(r, g, b);

    // Phosphor glow / halation: cheap blur of neighbours added back in.
    vec2 px = 1.0 / iResolution.xy;
    vec3 bloom = vec3(0.0);
    bloom += texture(iChannel0, cuv + vec2( px.x,  0.0)).rgb;
    bloom += texture(iChannel0, cuv + vec2(-px.x,  0.0)).rgb;
    bloom += texture(iChannel0, cuv + vec2( 0.0,  px.y)).rgb;
    bloom += texture(iChannel0, cuv + vec2( 0.0, -px.y)).rgb;
    col += (bloom * 0.25) * GLOW;

    // Scanlines: darken every other physical row.
    float scan = sin(cuv.y * iResolution.y * 3.14159 * SCANLINE_COUNT);
    col *= 1.0 - SCANLINE_DEPTH * (0.5 + 0.5 * scan * scan);

    // Aperture mask: tint successive columns toward R / G / B phosphors.
    float m = mod(fragCoord.x, 3.0);
    vec3 mask = m < 1.0 ? vec3(1.0, 1.0 - MASK_DEPTH, 1.0 - MASK_DEPTH)
              : m < 2.0 ? vec3(1.0 - MASK_DEPTH, 1.0, 1.0 - MASK_DEPTH)
                        : vec3(1.0 - MASK_DEPTH, 1.0 - MASK_DEPTH, 1.0);
    col *= mask;

    // Vignette darkening toward the corners.
    float vig = (cuv.x * (1.0 - cuv.x)) * (cuv.y * (1.0 - cuv.y)) * 16.0;
    col *= mix(1.0, pow(vig, 0.25), VIGNETTE);

    // Subtle time-based flicker (needs custom-shader-animation = true).
    col *= 1.0 + FLICKER * sin(iTime * 60.0);

    // Overall brightness gain.
    col *= BRIGHTNESS;

    // Rounded-corner bezel: black out the very corners of the curved screen.
    vec2 cdist = min(cuv, 1.0 - cuv);
    if (cdist.x < CORNER_ROUND && cdist.y < CORNER_ROUND) {
        float d = length(vec2(CORNER_ROUND) - cdist);
        if (d > CORNER_ROUND) col = vec3(0.0);
    }

    fragColor = vec4(col, 1.0);
}
