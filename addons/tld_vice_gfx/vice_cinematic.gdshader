shader_type canvas_item;
// TLD Vice / GTA 6 Cinematic Camera & Color Grading Pass v1.1.0 (Godot 4.8)
// Runs on CanvasLayer layer = -5 (AFTER 3D scene + bloom + tonemapping, BEFORE HUD/menus).
// Upgraded in 1.1.0:
// - Crisp 8-neighbor AMD FidelityFX-style CAS Sharpening + Local Detail Clarity (micro-contrast)
// - Highlight Roll-Off Protection (zero clipped sunset whiteouts!)
// - Refined Anamorphic lens flare, 3-way Vice grading, vignette, grain, letterbox & F6 split wipe.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;

uniform float sharpen = 0.68;
uniform float clarity = 0.38;
uniform float vibrance = 0.22;
uniform float saturation = 1.07;
uniform float contrast = 1.07;
uniform float warmth = 0.10;
uniform float shadow_teal = 0.20;
uniform float highlight_gold = 0.16;
uniform float vice_magenta = 0.10;
uniform float anamorphic = 0.24;
uniform vec3 flare_tint : source_color = vec3(0.76, 0.88, 1.0);
uniform float chroma_aberration = 0.12;
uniform float vignette = 0.22;
uniform float film_grain = 0.07;
uniform float letterbox = 0.0;
uniform float sunset_factor = 0.0;
uniform float split_x = 0.0;

float luma(vec3 c) {
	return dot(c, vec3(0.2126, 0.7152, 0.0722));
}

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// Upgraded 8-tap Contrast Adaptive Sharpening (crisper textures, zero harsh ringing halos)
vec3 sample_cas_8tap(vec2 uv, vec2 px, float amount) {
	vec3 c = texture(screen_tex, uv).rgb;
	if (amount <= 0.001) {
		return c;
	}
	vec3 n = texture(screen_tex, uv + vec2(0.0, -px.y)).rgb;
	vec3 s = texture(screen_tex, uv + vec2(0.0, px.y)).rgb;
	vec3 w = texture(screen_tex, uv + vec2(-px.x, 0.0)).rgb;
	vec3 e = texture(screen_tex, uv + vec2(px.x, 0.0)).rgb;
	vec3 nw = texture(screen_tex, uv + vec2(-px.x, -px.y)).rgb;
	vec3 ne = texture(screen_tex, uv + vec2(px.x, -px.y)).rgb;
	vec3 sw = texture(screen_tex, uv + vec2(-px.x, px.y)).rgb;
	vec3 se = texture(screen_tex, uv + vec2(px.x, px.y)).rgb;

	vec3 mn = min(min(min(n, s), min(w, e)), c);
	vec3 mx = max(max(max(n, s), max(w, e)), c);
	vec3 mn2 = min(mn, min(min(nw, ne), min(sw, se)));
	vec3 mx2 = max(mx, max(max(nw, ne), max(sw, se)));
	mn = (mn + mn2) * 0.5;
	mx = (mx + mx2) * 0.5;

	vec3 rcp_mx = 1.0 / max(mx, vec3(0.0001));
	vec3 amp = clamp(min(mn, 2.0 - mx) * rcp_mx, 0.0, 1.0);
	amp = sqrt(amp);
	float peak = -1.0 / mix(8.5, 4.3, clamp(amount, 0.0, 1.0));
	vec3 w_cas = amp * peak;
	vec3 cross_sum = n + s + w + e;
	vec3 diag_sum = (nw + ne + sw + se) * 0.25;
	vec3 res = (c + (cross_sum * 0.8 + diag_sum * 0.8) * w_cas) / (1.0 + 4.0 * w_cas);
	// Clamp to local neighborhood to completely prevent bright ringing artifacts
	res = clamp(res, mn * 0.94, mx * 1.04);
	return mix(c, res, clamp(amount, 0.0, 1.0));
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	bool handled = false;
	vec3 out_col = vec3(0.0);

	// Interactive Before / After split-screen wipe
	if (split_x > 0.001) {
		float line_dist = abs(uv.x - split_x);
		if (line_dist < px.x * 1.8) {
			out_col = vec3(1.0, 0.72, 0.45);
			handled = true;
		} else if (uv.x < split_x) {
			out_col = texture(screen_tex, uv).rgb;
			handled = true;
		}
	}

	// Optional 2.35:1 cinematic letterbox bars
	if (!handled && letterbox > 0.001) {
		float bar = letterbox * 0.118;
		if (uv.y < bar || uv.y > 1.0 - bar) {
			out_col = vec3(0.0);
			handled = true;
		}
	}

	if (!handled) {
		// 1) Crisp 8-tap Contrast Adaptive Sharpening (CAS)
		vec3 col = sample_cas_8tap(uv, px, sharpen);

		// 1b) Local Micro-Contrast / Detail Clarity (makes sand ripples, bricks, and cars pop!)
		if (clarity > 0.001) {
			vec3 blur_mid = textureLod(screen_tex, uv, 1.8).rgb;
			vec3 detail = col - blur_mid;
			// Suppress clarity on extreme highlights & sky to avoid haloing around sunset poles
			float lum_c = luma(col);
			float edge_guard = 1.0 - smoothstep(0.18, 0.55, length(detail));
			float hi_guard = 1.0 - smoothstep(0.72, 0.96, lum_c);
			col += detail * clarity * 0.62 * edge_guard * hi_guard;
			col = max(col, vec3(0.0));
		}

		// 2) Subtle Radial Lens Chromatic Aberration (edges only, zero in center)
		if (chroma_aberration > 0.001) {
			vec2 d = uv - vec2(0.5);
			float r2 = dot(d, d);
			vec2 ca_off = d * r2 * chroma_aberration * 0.008;
			float cr = texture(screen_tex, clamp(uv + ca_off, vec2(0.001), vec2(0.999))).r;
			float cb = texture(screen_tex, clamp(uv - ca_off, vec2(0.001), vec2(0.999))).b;
			col.r = mix(col.r, cr, 0.55);
			col.b = mix(col.b, cb, 0.55);
		}

		// 3) Refined Anamorphic Horizontal Lens Streak (high threshold so sunset sky never streaks out)
		if (anamorphic > 0.001) {
			vec3 streak = vec3(0.0);
			float wsum = 0.0;
			for (int i = -4; i <= 4; i++) {
				if (i == 0) continue;
				float fi = float(i);
				float w = exp(-abs(fi) * 0.48);
				vec2 suv = clamp(uv + vec2(fi * px.x * 10.0, 0.0), vec2(0.001), vec2(0.999));
				vec3 sc = textureLod(screen_tex, suv, 2.0).rgb;
				float hi = smoothstep(0.93, 1.25, max(max(sc.r, sc.g), sc.b));
				streak += sc * hi * w;
				wsum += w;
			}
			streak /= max(wsum, 0.001);
			vec3 dynamic_flare = mix(flare_tint, vec3(1.0, 0.62, 0.56), sunset_factor * 0.50);
			col += streak * dynamic_flare * anamorphic * 0.24;
		}

		// 4) 3-Way GTA 6 / Vice Filmic Color Grading with Highlight Roll-Off Protection
		float c_amt = contrast - 1.0;
		if (abs(c_amt) > 0.001) {
			vec3 clamped = clamp(col, 0.0, 1.0);
			vec3 scurve = clamped * clamped * (3.0 - 2.0 * clamped);
			col = mix(col, scurve, clamp(c_amt * 0.82, -0.5, 0.60));
			col = (col - 0.5) * (1.0 + c_amt * 0.30) + 0.5;
		}
		col = max(col, vec3(0.0));

		// Warmth / Temperature balance (attenuated in bright highlights to prevent warm channel clip)
		if (abs(warmth) > 0.001) {
			float lum_w = clamp(luma(col), 0.0, 1.0);
			float w_eff = warmth * (1.0 - smoothstep(0.70, 0.98, lum_w) * 0.65);
			col *= vec3(1.0 + w_eff * 0.10, 1.0 + w_eff * 0.015, 1.0 - w_eff * 0.12);
		}

		// Split-toning: teal shadows + upper-midtone golden warmth (protected from clipping whites!)
		float lum = clamp(luma(col), 0.0, 1.0);
		float sh_w = pow(1.0 - lum, 2.2) * shadow_teal;
		float hi_w = pow(lum, 1.5) * (1.0 - smoothstep(0.76, 1.0, lum)) * highlight_gold;
		float mid_w = 4.0 * lum * (1.0 - lum) * vice_magenta * (0.40 + 0.85 * sunset_factor);
		col += vec3(-0.024, 0.012, 0.044) * sh_w;
		col += vec3(0.048, 0.024, -0.016) * hi_w;
		col += vec3(0.042, -0.010, 0.032) * mid_w;

		// Smart Vibrance
		float mx_c = max(max(col.r, col.g), col.b);
		float mn_c = min(min(col.r, col.g), col.b);
		float cur_sat = mx_c - mn_c;
		float vib_factor = 1.0 + vibrance * (1.0 - clamp(cur_sat * 1.15, 0.0, 1.0));
		float g_lum = luma(col);
		col = mix(vec3(g_lum), col, vib_factor * saturation);

		// Soft Filmic Shoulder above 0.88 (preserves sunset sky color & horizon silhouette detail!)
		float peak_c = max(max(col.r, col.g), col.b);
		if (peak_c > 0.88) {
			float knee = 0.88 + (peak_c - 0.88) / (1.0 + (peak_c - 0.88) * 1.65);
			col *= knee / max(peak_c, 0.0001);
		}

		// 5) Cinematic Vignette
		if (vignette > 0.001) {
			vec2 v = (uv - vec2(0.5)) * vec2(1.18, 1.0);
			float r = length(v);
			float vig = smoothstep(0.44, 1.20, r);
			col *= 1.0 - vig * vignette * 0.58;
		}

		// 6) Subtle 35mm Film Grain
		if (film_grain > 0.001) {
			float n = hash12(FRAGCOORD.xy + vec2(fract(TIME * 17.3) * 193.0, fract(TIME * 31.7) * 257.0)) - 0.5;
			float grain_mask = 1.0 - smoothstep(0.62, 1.0, lum) * 0.60;
			col += vec3(n) * film_grain * 0.055 * grain_mask;
		}

		out_col = clamp(col, 0.0, 1.0);
	}

	COLOR = vec4(out_col, 1.0);
}
