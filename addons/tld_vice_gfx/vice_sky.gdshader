shader_type sky;
// TLD Vice / GTA 6 Ultra Physical Sky Shader v1.1.0 (Godot 4.8)
// Anti-blowout sunset HDR knee + rich Vice City twilight + procedural sunlit cirrus
// + Milky Way galactic band + crisp limb-darkened solar disc (no whiteout haze).

uniform vec3 sun_dir = vec3(0.0, 1.0, 0.0);
uniform vec3 moon_dir = vec3(0.0, -1.0, 0.0);
uniform float sun_power = 24.0;
uniform float turbidity = 1.15;
uniform float stars = 0.0;
uniform float exposure = 1.0;
uniform vec3 ground_color : source_color = vec3(0.62, 0.48, 0.34);
uniform float overcast = 0.0;
uniform float flash = 0.0;
uniform float sun_size = 0.0092;

// GTA 6 / Vice mod custom controls
uniform float vice_vibrance = 0.85;
uniform float sunset_warmth = 1.0;
uniform float cirrus_amount = 0.62;
uniform float milky_way = 0.75;
uniform float sun_corona = 0.75;

const vec3 TAU_R = vec3(0.056, 0.138, 0.355);
const vec3 TAU_OZONE = vec3(0.022, 0.032, 0.002);
const float TAU_M_CLEAN = 0.052;
const float G_WIDE = 0.58;
const float HG_WIDE_W = 0.44;
const float G_TIGHT = 0.985;
const float HG_TIGHT_W = 0.0032;

float air_mass(float s) {
	float e = max(s, 0.0);
	float deg = asin(clamp(e, 0.0, 1.0)) * 57.2958;
	return 1.0 / (e + 0.50572 * pow(deg + 6.07995, -1.6364));
}

float hash13(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * (3.0 - 2.0 * f);
	float a = hash12(i);
	float b = hash12(i + vec2(1.0, 0.0));
	float c = hash12(i + vec2(0.0, 1.0));
	float d = hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm4(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	mat2 rot = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
	for (int i = 0; i < 4; i++) {
		v += a * vnoise(p);
		p = rot * p * 2.06 + vec2(13.7, 7.3);
		a *= 0.5;
	}
	return v;
}

// Smooth HDR knee keeps sunset glow colorful instead of blowing out to pure white
vec3 soft_compress_sky(vec3 c, float knee) {
	float l = max(max(c.r, c.g), c.b);
	if (l <= knee) {
		return c;
	}
	float compressed = knee + (l - knee) / (1.0 + (l - knee) * 0.65);
	return c * (compressed / max(l, 0.0001));
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	vec3 sd = normalize(sun_dir);
	vec3 md = normalize(moon_dir);
	float h = dir.y;
	float e = sd.y;
	float mu = dot(dir, sd);
	float hv = max(h, 0.0);

	vec3 tau_m = vec3(TAU_M_CLEAN * turbidity) * vec3(1.0, 0.94, 0.85);
	vec3 tau = TAU_R + tau_m + TAU_OZONE * mix(0.6, 1.65, vice_vibrance);

	float m_sun = air_mass(e);
	vec3 sun_t = exp(-tau * m_sun);
	float below = smoothstep(-0.18, 0.02, e);
	vec3 sun_t_high = exp(-tau * m_sun * mix(1.0, 0.30, sqrt(hv)));
	vec3 sun_light = sun_t_high * sun_power * below;

	float m_view = air_mass(hv);
	float pr = 0.0596831 * (1.0 + mu * mu);
	float pm_wide = HG_WIDE_W * (1.0 - G_WIDE * G_WIDE) / pow(max(1.0 + G_WIDE * G_WIDE - 2.0 * G_WIDE * mu, 0.001), 1.5);
	float pm_tight = HG_TIGHT_W * sun_corona * (1.0 - G_TIGHT * G_TIGHT) / pow(max(1.0 + G_TIGHT * G_TIGHT - 2.0 * G_TIGHT * mu, 0.0004), 1.5);
	float pm = 0.0795775 * (pm_wide + pm_tight);
	// Suppress excessive forward Mie blaze when sun is right on the horizon
	pm *= mix(0.32, 0.95, smoothstep(0.0, 0.32, e));

	vec3 scat = (TAU_R * pr + tau_m * pm) / max(tau, vec3(0.001));
	vec3 inscatter = sun_light * scat * (1.0 - exp(-tau * m_view));

	// Multiple scattering zenith richness (deep tropical cobalt-cerulean sky)
	float day_lit = smoothstep(-0.14, 0.26, e);
	vec3 zenith_fill = mix(vec3(0.004, 0.010, 0.026), vec3(0.003, 0.013, 0.036), vice_vibrance);
	inscatter += sun_power * zenith_fill * day_lit * (0.68 + 0.32 * (1.0 - hv));

	// Controlled GTA 6 Vice City Golden-Hour / Sunset & Twilight palette (rich, never nuclear white)
	float tw = smoothstep(0.28, 0.0, abs(e - 0.04));
	vec2 dir_xz = normalize(vec2(dir.x, dir.z) + vec2(1e-5, 0.0));
	vec2 sun_xz = normalize(vec2(sd.x, sd.z) + vec2(1e-5, 0.0));
	float az_sun = max(dot(dir_xz, sun_xz), 0.0);
	float anti = max(-dot(dir_xz, sun_xz), 0.0);
	float near_h = exp(-hv * 8.5);
	float mid_h = exp(-pow((hv - 0.14) * 5.2, 2.0));

	float tw_vis = tw * smoothstep(-0.16, 0.01, e) * sunset_warmth;
	vec3 sunset_gold = vec3(0.95, 0.36, 0.12) * (pow(az_sun, 2.6) * 0.62 + 0.14);
	vec3 vice_rose = vec3(0.84, 0.22, 0.46) * (0.42 + 0.58 * pow(az_sun, 1.5)) * mid_h * vice_vibrance;
	inscatter += (sunset_gold * near_h + vice_rose * 0.34) * tw_vis;

	// Belt of Venus opposite the sun
	float belt = smoothstep(0.015, 0.075, hv) * smoothstep(0.28, 0.09, hv);
	inscatter += vec3(0.50, 0.22, 0.38) * belt * anti * tw * 0.45 * sunset_warmth * smoothstep(-0.14, 0.02, e);
	inscatter += vec3(0.04, 0.07, 0.18) * smoothstep(0.14, 0.0, hv) * anti * tw * 0.40;

	// Night sky base
	vec3 night = vec3(0.0022, 0.0042, 0.0135) * (1.0 + 0.65 * (1.0 - hv));
	vec3 col = inscatter + night;

	// Apply smooth anti-blowout compression to sky atmosphere BEFORE clouds & crisp disc
	col = soft_compress_sky(col, 1.25);

	// Procedural High-Altitude Sunlit Cirrus Clouds
	if (cirrus_amount > 0.01 && h > 0.015 && overcast < 0.92) {
		vec2 dome_uv = dir.xz / (h + 0.16);
		vec2 wind = vec2(TIME * 0.0045, TIME * 0.0018);
		vec2 warp = vec2(
			fbm4(dome_uv * 0.55 + wind * 0.7),
			fbm4(dome_uv * 0.55 - wind * 0.5 + vec2(4.2, 9.1))
		);
		float streak = fbm4(dome_uv * vec2(0.85, 1.45) + (warp - 0.5) * 1.15 + wind);
		float detail = fbm4(dome_uv * 2.6 + wind * 1.6);
		float c_raw = streak * 0.72 + detail * 0.28;
		float thresh = mix(0.68, 0.42, clamp(cirrus_amount, 0.0, 1.0));
		float c_mask = smoothstep(thresh, thresh + 0.26, c_raw);
		c_mask *= smoothstep(0.015, 0.16, h) * (1.0 - overcast * 0.85);

		if (c_mask > 0.002) {
			float sun_fwd = pow(max(mu, 0.0), 5.0);
			vec3 c_day = vec3(0.88, 0.90, 0.95) * (0.42 + 0.42 * day_lit);
			vec3 c_sunset = mix(vec3(0.95, 0.42, 0.28), vec3(1.02, 0.34, 0.52), vice_vibrance * 0.55);
			vec3 c_lit = mix(c_day, c_sunset * 1.05, clamp(tw_vis * 1.05, 0.0, 1.0));
			c_lit += sun_t * below * sun_fwd * 0.48 * sunset_warmth;
			vec3 c_night = vec3(0.032, 0.050, 0.105);
			vec3 c_col = mix(c_night, c_lit, smoothstep(-0.14, 0.08, e));
			col = mix(col, max(col * 0.68, c_col), c_mask * 0.58);
		}
	}

	// Night Stars + Tilted Milky Way Galactic Band
	if (stars > 0.001 && h > 0.0 && !AT_CUBEMAP_PASS) {
		float air_fade = smoothstep(0.0, 0.14, h) * exp(-tau.b * m_view * 0.42);
		if (milky_way > 0.01) {
			vec3 g_axis = normalize(vec3(0.42, 0.55, -0.72));
			float g_lat = abs(dot(dir, g_axis));
			float band = exp(-g_lat * g_lat * 18.0);
			vec2 g_uv = vec2(atan(dir.z, dir.x) * 2.5, dir.y * 4.0);
			float dust = fbm4(g_uv * 2.4);
			float rift = smoothstep(0.35, 0.72, fbm4(g_uv * 5.2 + vec2(2.3, 6.1)));
			vec3 mw_col = mix(vec3(0.035, 0.052, 0.105), vec3(0.085, 0.068, 0.125), dust);
			col += mw_col * band * (0.45 + 0.75 * dust) * (1.0 - 0.55 * rift) * stars * milky_way * air_fade;
		}
		vec3 sp1 = dir * 230.0;
		vec3 cell1 = floor(sp1);
		float r1 = hash13(cell1);
		float d1 = length(fract(sp1) - 0.5);
		float b1 = hash13(cell1 + 7.0);
		float twk1 = 1.0 + 0.32 * sin(TIME * (1.8 + b1 * 4.5) + r1 * 50.0);
		float s1 = step(0.9960, r1) * smoothstep(0.42, 0.0, d1) * (0.35 + 1.35 * b1 * b1) * twk1;
		vec3 sc1 = mix(vec3(0.76, 0.86, 1.0), vec3(1.0, 0.86, 0.70), step(0.66, hash13(cell1 + 3.0)));
		vec3 sp2 = dir * 460.0;
		vec3 cell2 = floor(sp2);
		float r2 = hash13(cell2 + 19.0);
		float d2 = length(fract(sp2) - 0.5);
		float s2 = step(0.9945, r2) * smoothstep(0.38, 0.0, d2) * 0.45;
		col += (sc1 * s1 * 1.85 + vec3(0.78, 0.85, 0.98) * s2) * stars * air_fade;
	}

	// Cool silver-blue lunar halo at night
	if (md.y > -0.05 && overcast < 0.9) {
		float m_mu = max(dot(dir, md), 0.0);
		float m_vis = smoothstep(-0.05, 0.12, md.y) * (1.0 - day_lit * 0.85) * (1.0 - overcast);
		float m_halo = pow(m_mu, 28.0) * 0.10 + pow(m_mu, 220.0) * 0.22;
		col += vec3(0.42, 0.56, 0.88) * m_halo * m_vis;
	}

	// Crisp limb-darkened Solar Disc + refined, non-blinding corona
	if (!AT_CUBEMAP_PASS) {
		float ang = acos(clamp(mu, -1.0, 1.0));
		if (ang < sun_size * 1.3) {
			float r = ang / sun_size;
			float limb = 1.0 - 0.58 * (1.0 - sqrt(max(1.0 - min(r * r, 1.0), 0.0)));
			// Controlled peak so the sun disc is vivid orange-gold at sunset, never a screen-wide fireball
			col += sun_t * below * 42.0 * limb * smoothstep(1.05, 0.95, r) * step(-0.01, h);
		}
		float halo = pow(max(mu, 0.0), 64.0) * 0.10 + pow(max(mu, 0.0), 320.0) * 0.30;
		col += sun_t * below * halo * sun_corona * smoothstep(-0.04, 0.04, h);
	}

	// Ground hemisphere
	if (h < 0.0) {
		float lit = max(e, 0.0) * 1.15 + 0.08;
		vec3 g = ground_color * sun_t * below * sun_power * 0.045 * lit + ground_color * night * 4.2;
		vec3 hz = soft_compress_sky(inscatter + night, 1.25);
		col = mix(hz, g, smoothstep(0.0, 0.08, -h));
	}

	// Overcast storm clouds & lightning flash
	if (overcast > 0.0) {
		float lum = dot(col, vec3(0.3, 0.55, 0.15));
		vec3 grey = vec3(0.50, 0.55, 0.62) * clamp(lum, 0.0, 4.0) * mix(0.72, 1.0, smoothstep(-0.05, 0.6, h));
		col = mix(col, grey * (1.0 - overcast * 0.52), overcast);
	}
	col += vec3(0.75, 0.82, 1.0) * flash * smoothstep(-0.1, 0.3, h);

	// Prevent cubemap/ambient pass from overexposing world geometry at sunset
	if (AT_CUBEMAP_PASS) {
		col = min(col, vec3(2.8));
	}
	COLOR = col * exposure;
}
