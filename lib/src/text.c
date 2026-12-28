/* Diablo Macro - finds a word on the screen even when its letters are drawn softer or spaced up to 3 px differently
   Copyright (C) 2026 D. GNU GPL v3 or later. New code, not part of Natro Macro.
   Both pictures are turned into "how much is this pixel text" (0-255). The word is cut into strips of 16 px; each strip may
   sit up to 3 px left or right of its place, and at most 1 px from its neighbour. Returns 1 and the best place, or 0 */
#include <emmintrin.h>
typedef unsigned char u8; typedef unsigned int u32;
/* build: see build.sh. Position independent: no constants, no library calls */
typedef struct { const u8 *hay; int hs; int x1, y1, x2, y2; const u8 *nee; int ns, nw, nh; u8 *buf; int limit; int ox, oy, oerr; } A;
#define STRIP 16
#define SH 3
static inline int ab(int a) { return a < 0 ? -a : a; }
static inline int mx(int a, int b) { return a > b ? a : b; }
/* keeps the compiler from storing the number as data, which position independent code can't reach */
static inline __attribute__((always_inline)) u32 hide(u32 a) { __asm__("" : "+r"(a)); return a; }
static inline int dist(u32 p, u32 q) { return mx(mx(ab((int)(p & 255) - (int)(q & 255)), ab((int)(p >> 8 & 255) - (int)(q >> 8 & 255))), ab((int)(p >> 16 & 255) - (int)(q >> 16 & 255))); }
#ifndef CC
#define CC
#endif
int CC text_find(A *a)
{
	int nw = a->nw, nh = a->nh, W = a->x2 - a->x1, H = a->y2 - a->y1, x, y, i, s;
	if (nw < 4 || nh < 4 || W < nw || H < nh) return 0;
	int np = (nw + 31) & ~15; /* rows with room for a whole last strip */
	u8 *n = a->buf, *w = n + np * nh, *h = w + np * nh;
	for (i = 0; i < 2 * np * nh; i++) n[i] = 0;
	int hw = W + 2 * SH; u8 *g = h + hw * H; /* g: is there text here or one pixel left or right */
	/* background = the colour of most pixels (or transparent), ink = the colour furthest from it */
	int clear = 0; u32 bg = 0, ink = 0; int bc = 0;
	for (y = 0; y < nh; y++) { const u32 *r = (const u32 *)(a->nee + y * a->ns); for (x = 0; x < nw; x++) clear += !(r[x] >> 24); }
	for (int py = 0; py < nh; py += 2) for (int px = 0; px < nw; px += 3) {
		u32 q = *(const u32 *)(a->nee + py * a->ns + px * 4); if (!(q >> 24)) continue; q &= 0xffffff;
		if (bc && q == bg) continue;
		int c = 0; for (y = 0; y < nh; y++) { const u32 *r = (const u32 *)(a->nee + y * a->ns); for (x = 0; x < nw; x++) c += (r[x] >> 24) && (r[x] & 0xffffff) == q; }
		if (c > bc) bc = c, bg = q;
	}
	int scale;
	if (clear * 10 > nw * nh) ink = bg, scale = 110, clear = 1;
	else {
		int far = 0; clear = 0; for (y = 0; y < nh; y++) { const u32 *r = (const u32 *)(a->nee + y * a->ns); for (x = 0; x < nw; x++) { int d = dist(r[x], bg); if (d > far) far = d, ink = r[x] & 0xffffff; } }
		scale = far;
	}
	if (scale < 40) return 0;
	int norm = 0, total = 0;
	for (y = 0; y < nh; y++) { const u32 *r = (const u32 *)(a->nee + y * a->ns); for (x = 0; x < nw; x++) {
		int v = (r[x] >> 24) ? 255 - dist(r[x], ink) * 255 / scale : 0; n[y * np + x] = v < 0 ? 0 : v; } }
	for (y = 0; y < nh; y++) for (x = 0; x < nw; x++) {
		int k = 1;
		if (clear && !n[y * np + x]) for (int dy = -1; dy <= 1 && k; dy++) for (int dx = -1; dx <= 1; dx++)
			if (y + dy >= 0 && y + dy < nh && x + dx >= 0 && x + dx < nw && n[(y + dy) * np + x + dx] > 127) { k = 0; break; }
		w[y * np + x] = k ? 255 : 0; norm += n[y * np + x];
	}
	if (!norm) return 0;
	/* first and last column that hold text */
	int c0 = nw, c1 = 0; for (y = 0; y < nh; y++) for (x = 0; x < nw; x++) if (n[y * np + x] > 127) { if (x < c0) c0 = x; if (x > c1) c1 = x; }
	if (c0 > c1) return 0;
	c0 = c0 > 1 ? c0 - 2 : 0; c1 = c1 + 3 < nw ? c1 + 3 : nw;
	/* the screen area as text amounts, 3 empty columns either side */
	{
		int f = (255 << 8) / scale; u32 ib = ink & 255, ig = ink >> 8 & 255, ir = ink >> 16 & 255;
		__m128i vi = _mm_set1_epi32(ink & hide(0xffffff)), vf = _mm_set1_epi32(f), low = _mm_set1_epi32(hide(255)), full = low, z = _mm_setzero_si128();
		__m128i lim = _mm_set1_epi8((char)hide(109)), one = _mm_set1_epi8((char)hide(1));
		for (y = 0; y < H; y++) { const u8 *r = a->hay + (a->y1 + y) * a->hs + a->x1 * 4; u8 *o = h + y * hw;
			for (x = 0; x < SH; x++) o[x] = 0, o[hw - 1 - x] = 0;
			o += SH;
			/* four pixels at a time: the largest of the three colour differences, times f */
			for (x = 0; x + 4 <= W; x += 4, r += 16) {
				__m128i p = _mm_loadu_si128((const __m128i *)r), d = _mm_or_si128(_mm_subs_epu8(p, vi), _mm_subs_epu8(vi, p));
				d = _mm_and_si128(_mm_max_epu8(_mm_max_epu8(d, _mm_srli_epi32(d, 8)), _mm_srli_epi32(d, 16)), low);
				d = _mm_sub_epi32(full, _mm_srli_epi32(_mm_madd_epi16(d, vf), 8));
				d = _mm_packs_epi32(d, z); d = _mm_packus_epi16(d, z);
				*(u32 *)(o + x) = (u32)_mm_cvtsi128_si32(d);
			}
			for (; x < W; x++, r += 4) { int d = mx(mx(ab((int)r[0] - (int)ib), ab((int)r[1] - (int)ig)), ab((int)r[2] - (int)ir)); d = 255 - ((d * f) >> 8); o[x] = d < 0 ? 0 : d; }
			o -= SH; u8 *t = g + y * hw; t[0] = t[hw - 1] = 0;
			for (x = 1; x + 16 < hw; x += 16) {
				__m128i m = _mm_max_epu8(_mm_max_epu8(_mm_loadu_si128((const __m128i *)(o + x - 1)), _mm_loadu_si128((const __m128i *)(o + x))), _mm_loadu_si128((const __m128i *)(o + x + 1)));
				_mm_storeu_si128((__m128i *)(t + x), _mm_min_epu8(_mm_subs_epu8(m, lim), one));
			}
			for (; x < hw - 1; x++) t[x] = (o[x - 1] >= 110) | (o[x] >= 110) | (o[x + 1] >= 110);
		}
	}
	/* up to 40 solid text pixels of the first 26 columns: a quick test that rules out nearly every place */
	int sm[40], sc = 0, sn = 0, e = c0 + 26 < c1 ? c0 + 26 : c1;
	for (x = c0; x < e; x++) for (y = 0; y < nh; y++) sn += n[y * np + x] > 200;
	int step = sn / 40 + 1; i = 0;
	for (x = c0; x < e; x++) for (y = 0; y < nh; y++) if (n[y * np + x] > 200 && i++ % step == 0 && sc < 40) sm[sc++] = y * hw + x + SH;
	if (sc < 4) return 0;
	/* mixed order, so an unlikely place fails early */
	for (i = 0; i < sc; i++) { int j = (i * 7) % sc, t = sm[i]; sm[i] = sm[j]; sm[j] = t; }
	int miss = sc / 4, unit = norm / 1000 + 1, best = unit * a->limit, found = 0;
	__m128i one = _mm_set1_epi8((char)hide(1)), vm = _mm_set1_epi8((char)miss);
	for (y = 0; y <= H - nh; y++) for (x = 0; x <= W - nw; x++) {
		const u8 *p = h + y * hw + x, *d = g + y * hw + x; int m = 0;
		/* sixteen places at once: how many of the text pixels are missing. Moves on when all sixteen are ruled out */
		if (x + 15 <= W - nw) {
			__m128i c = _mm_setzero_si128();
			for (i = 0; i < sc; i++) {
				c = _mm_add_epi8(c, _mm_xor_si128(_mm_loadu_si128((const __m128i *)(d + sm[i])), one));
				if ((i & 3) == 3 && _mm_movemask_epi8(_mm_cmpgt_epi8(c, vm)) == 0xFFFF) break;
			}
			int left = ~_mm_movemask_epi8(_mm_cmpgt_epi8(c, vm)) & 0xFFFF;
			if (!left) { x += 15; continue; }
			while (!(left & 1)) left >>= 1, x++;
			p = h + y * hw + x;
		} else {
			for (i = 0; i < sc; i++) if (!d[sm[i]] && ++m > miss) break;
			if (m > miss) continue;
		}
		int cost[2 * SH + 1], nx[2 * SH + 1], lo = 0;
		for (s = 0; s <= 2 * SH; s++) cost[s] = 1 << 28;
		cost[SH - 1] = cost[SH] = cost[SH + 1] = 0;
		for (int c = c0; c < c1 && lo < best; c += STRIP) {
			lo = 1 << 28;
			for (s = 0; s <= 2 * SH; s++) {
				int pr = cost[s]; if (s && cost[s - 1] < pr) pr = cost[s - 1]; if (s < 2 * SH && cost[s + 1] < pr) pr = cost[s + 1];
				if (pr < best) {
					__m128i t = _mm_setzero_si128();
					for (int yy = 0; yy < nh; yy++)
						t = _mm_add_epi32(t, _mm_sad_epu8(_mm_and_si128(_mm_loadu_si128((const __m128i *)(p + yy * hw + s + c)), _mm_loadu_si128((const __m128i *)(w + yy * np + c))), _mm_loadu_si128((const __m128i *)(n + yy * np + c))));
					pr += _mm_cvtsi128_si32(t) + _mm_cvtsi128_si32(_mm_srli_si128(t, 8));
				}
				nx[s] = pr; if (pr < lo) lo = pr;
			}
			for (s = 0; s <= 2 * SH; s++) cost[s] = nx[s];
		}
		if (lo < best && !clear) {
			/* the colour around the letters must be right too: the same words can be on blue, red or green */
			int sb = 0, sg = 0, sr = 0, cn = 0;
			for (int yy = 0; yy < nh; yy++) { const u8 *q = a->hay + (a->y1 + y + yy) * a->hs + (a->x1 + x) * 4; for (int xx = c0; xx < c1; xx++) if (n[yy * np + xx] < 26 && p[yy * hw + xx + SH] < 64) sb += q[xx * 4], sg += q[xx * 4 + 1], sr += q[xx * 4 + 2], cn++; }
			if (cn < 8 || ab(sb / cn - (int)(bg & 255)) > 45 || ab(sg / cn - (int)(bg >> 8 & 255)) > 45 || ab(sr / cn - (int)(bg >> 16 & 255)) > 45) continue;
		}
		if (lo < best) best = lo, found = 1, a->ox = a->x1 + x, a->oy = a->y1 + y;
	}
	a->oerr = best / unit;
	return found;
}
