shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled,
		shadows_disabled, ambient_light_disabled;

// TLD Vice / GTA 6 Linear-HDR Depth-Aware Atmospheric Pass v1.1.0 (Godot 4.8)
// Refined anti-blowout volumetric sun shafts + subtle sunlit horizon depth haze.

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;

uniform vec2 sun_screen_uv = vec2(0.5, 0.3);
uniform float sun_facing = 0.0;
uniform float sun_elevation = 0.25;
uniform vec3 ray_color : source_color = vec3(1.0, 0.66, 0.36);
uniform float godrays_strength = 0.48;
uniform float horizon_haze = 0.30;
uniform vec3 haze_color : source_color = vec3(0.95, 0.58, 0.38);
uniform float overcast = 0.0;
uniform float split_x = 0.0;

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0);
}

bool is_sky_depth(float d) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return d >= 0.99995;
#else
	return d <= 0.00001;
#endif
}

float linear_depth_at(vec2 uv, float d, mat4 inv_proj) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(uv, d) * 2.0 - 1.0;
#else
	vec3 ndc = vec3(uv * 2.0 - 1.0, d);
#endif
	vec4 vp = inv_proj * vec4(ndc, 1.0);
	return length(vp.xyz / vp.w);
}

float bayer_dither(vec2 p) {
	vec2 f = mod(floor(p), 4.0);
	float idx = f.x + f.y * 4.0;
	return fract(sin(idx * 12.9898 + dot(floor(p * 0.25), vec2(4.1414, 7.231))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	if (split_x > 0.001 && uv.x < split_x) {
		discard;
	}

	float d_center = texture(depth_tex, uv).r;
	bool sky_here = is_sky_depth(d_center);
	vec3 add_col = vec3(0.0);

	// 1) Controlled Screen-Space Sun God-Rays (never washes out sunset sky or silhouettes)
	float ray_vis = godrays_strength * sun_facing * (1.0 - overcast * 0.85) * smoothstep(-0.08, 0.06, sun_elevation);
	if (ray_vis > 0.003) {
		vec2 to_sun = sun_screen_uv - uv;
		float dist_sun = length(to_sun);
		float radial_mask = exp(-dist_sun * 2.85);
		if (radial_mask > 0.005) {
			const int STEPS = 18;
			float jitter = bayer_dither(FRAGCOORD.xy);
			vec2 step_uv = (to_sun / float(STEPS)) * 0.90;
			vec2 cur_uv = uv + step_uv * jitter;
			float illum = 0.0;
			float weight = 1.0;
			float weight_sum = 0.0;
			for (int i = 0; i < STEPS; i++) {
				vec2 suv = clamp(cur_uv, vec2(0.001), vec2(0.999));
				float sd = texture(depth_tex, suv).r;
				float open = is_sky_depth(sd) ? 1.0 : 0.0;
				illum += open * weight;
				weight_sum += weight;
				weight *= 0.91;
				cur_uv += step_uv;
			}
			float shaft = illum / max(weight_sum, 0.001);
			// Keep rays subtle over open sky (prevents whiteout), visible over foreground silhouettes
			float fg_boost = sky_here ? 0.14 : 0.62;
			// Softly fade right at the sun center where sky is already bright
			float center_guard = smoothstep(0.03, 0.18, dist_sun) * 0.75 + 0.25;
			vec3 ray_add = ray_color * shaft * radial_mask * ray_vis * fg_boost * center_guard * 0.17;
			add_col += min(ray_add, vec3(0.18));
		}
	}

	// 2) Subtle Sun-Scattered Horizon Depth Mist (far desert & mountains only, crisp foreground)
	float haze_vis = horizon_haze * (1.0 - overcast * 0.7) * smoothstep(-0.12, 0.08, sun_elevation);
	if (haze_vis > 0.003 && !sky_here) {
		float dist = linear_depth_at(uv, d_center, INV_PROJECTION_MATRIX);
		float far_f = smoothstep(280.0, 2600.0, dist);
		if (far_f > 0.002) {
			float dir_glow = 0.35 + 0.55 * sun_facing * exp(-length(sun_screen_uv - uv) * 1.8);
			add_col += min(haze_color * far_f * far_f * haze_vis * dir_glow * 0.075, vec3(0.12));
		}
	}

	if (dot(add_col, add_col) < 0.000001) {
		discard;
	}
	ALBEDO = add_col;
	ALPHA = 1.0;
}
