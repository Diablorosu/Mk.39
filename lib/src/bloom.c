/* Diablo Macro - finds the sign above a bloom: a pink flower icon with "x / y" in white on a dark bar to its right
   Copyright (C) 2026 D. GNU GPL v3 or later. New code, not part of Natro Macro.
   Returns the size of the largest icon and its middle, or 0 */
typedef unsigned char u8;
/* build: buildt.sh bloom. Position independent: no constants, no library calls */
typedef struct { const u8 *hay; int hs, w, h; u8 *buf; int least; int ox, oy; } A;
#ifndef CC
#define CC
#endif
#define ROOM 4096
int CC bloom_find(A *a)
{
	int w = a->w, h = a->h, x, y, best = 0;
	u8 *m = a->buf; int *st = (int *)(((unsigned long long)(m + w * h) + 7) & ~7ull);
	for (y = 0; y < h; y++) { const u8 *r = a->hay + y * a->hs; u8 *o = m + y * w;
		for (x = 0; x < w; x++, r += 4) { int B = r[0], G = r[1], R = r[2], d = G - B; o[x] = (R > 200) & (G > 85) & (G < 200) & (B > 85) & (B < 205) & (d < 48) & (d > -45) & (R - G > 45); } }
	for (y = 0; y < h; y++) for (x = 0; x < w; x++) {
		if (!m[y * w + x]) continue;
		int n = 0, c = 0, x0 = x, x1 = x, y0 = y, y1 = y;
		st[n++] = y * w + x; m[y * w + x] = 0;
		while (n) {
			int p = st[--n], py = p / w, px = p - py * w; c++;
			if (px < x0) x0 = px; if (px > x1) x1 = px; if (py < y0) y0 = py; if (py > y1) y1 = py;
			for (int dy = -3; dy <= 3; dy++) for (int dx = -3; dx <= 3; dx++) {
				int qx = px + dx, qy = py + dy;
				if (qx < 0 || qy < 0 || qx >= w || qy >= h || !m[qy * w + qx] || n >= ROOM) continue;
				m[qy * w + qx] = 0; st[n++] = qy * w + qx;
			}
		}
		int bw = x1 - x0 + 1, bh = y1 - y0 + 1, s = bw > bh ? bw : bh;
		if (s < a->least || s > 90 || s <= best || bw * 5 < bh * 3 || bh * 5 < bw * 3 || c * 5 < bw * bh * 2) continue;
		/* to the right: white letters on a dark bar, which turns bright green from the left as the pollen comes in */
		int X0 = x1 + 3 + s / 6, X1 = X0 + s * 4, Y0 = y0 + bh / 6, Y1 = y0 + bh * 5 / 6, white = 0, dark = 0, all = 0;
		if (X1 > a->w) continue;
		for (int yy = Y0; yy < Y1; yy++) { const u8 *q = a->hay + yy * a->hs + X0 * 4;
			for (int xx = X0; xx < X1; xx++, q += 4) { int lo = q[0] < q[1] ? q[0] : q[1]; if (q[2] < lo) lo = q[2]; white += lo > 205; dark += (q[1] < 120 && q[2] < 120 && q[0] < 120) | (q[1] > 190 && q[2] < 110 && q[0] < 130); all++; } }
		if (white * 100 < all * 7 || white * 100 > all * 45 || dark * 100 < all * 30) continue;
		/* to the left: a round clock, half light brown and half dark brown. The signs of planters and sprouts have none */
		int cx = (x0 + x1) / 2 - s * 27 / 10, cy = (y0 + y1) / 2 - s * 11 / 20, r = s * 3 / 4, brown = 0; all = 0;
		if (cx - r < 0 || cy - r < 0 || cy + r > a->h) continue;
		for (int yy = cy - r; yy < cy + r; yy++) { const u8 *q = a->hay + yy * a->hs + (cx - r) * 4;
			for (int xx = cx - r; xx < cx + r; xx++, q += 4) { int B = q[0], G = q[1], R = q[2];
				brown += (R - G > 12) & (G - B > -2) & (((R > 160) & (R < 235) & (G > 110) & (G < 185) & (B > 55) & (B < 135) & (G - B > 25)) | ((R > 45) & (R < 110) & (G < 72) & (B < 62))); all++; } }
		if (brown * 100 < all * 12) continue;
		best = s; a->ox = (x0 + x1 + 1) / 2; a->oy = (y0 + y1 + 1) / 2;
	}
	return best;
}
