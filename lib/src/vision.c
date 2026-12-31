/* Mk.39 Macro - runs the small model that recognises things in pictures (no outside service, no other library).
   Build with build-vision.sh. The model file is made by export.py: a list of steps with their numbers.
   Maps are stored as [y][x][channel], channels rounded up to 16, with an empty border of one cell round them. */
typedef unsigned char u8; typedef unsigned int u32;
typedef float v4 __attribute__((vector_size(16), aligned(4), may_alias));
typedef float v8 __attribute__((vector_size(32), aligned(4), may_alias));
typedef struct { int op, a, b, o, w, h, ci, co, st, relu, data, res; } step; /* a, b, o: places in the workspace, in floats; w, h: size of the output */
typedef struct { const u8 *scan; float *work; const u8 *model; float *out; int stride, w, h, max; float cut; int force; } args;
#define P16(c) (((c)+15)&~15)
#define CELL(p,w,c,x,y) ((p)+((long long)((y)+1)*((w)+2)+(x)+1)*(c))

static void border(float *p, int w, int h, int c)
{
	long long row = (long long)(w+2)*c, i; int y;
	for (i = 0; i < row; i++) p[i] = 0, p[(h+1)*row+i] = 0;
	for (y = 1; y <= h; y++) for (i = 0; i < c; i++) p[y*row+i] = 0, p[y*row+row-c+i] = 0;
}
/* the picture (4 bytes a pixel) made 960x512 by averaging, values from -1 to 1 */
static void shrink(const args *A, float *o, int W, int H)
{
	int x, y, i, j; const float k = 1/127.5f;
	for (y = 0; y < H; y++) {
		float y0 = (float)y*A->h/H, y1 = (float)(y+1)*A->h/H; int a = (int)y0, b = (int)y1; if (b >= A->h) b = A->h-1; if (y1 - b < 1e-3f && b > a) b--;
		for (x = 0; x < W; x++) {
			float x0 = (float)x*A->w/W, x1 = (float)(x+1)*A->w/W, n = 0; int c = (int)x0, d = (int)x1; v4 s = {0}; float *q = CELL(o, W, 4, x, y);
			if (d >= A->w) d = A->w-1; if (x1 - d < 1e-3f && d > c) d--;
			for (j = a; j <= b; j++) {
				float fy = (j+1 < y1 ? j+1 : y1) - (j > y0 ? j : y0); const u8 *r = A->scan + (long long)j*A->stride + c*4;
				for (i = c; i <= d; i++, r += 4) { float f = fy*((i+1 < x1 ? i+1 : x1) - (i > x0 ? i : x0)); v4 t = {r[0], r[1], r[2], 0}; s += t*f; n += f; }
			}
			s = s*(k/n) - 1; q[0] = s[0], q[1] = s[1], q[2] = s[2], q[3] = 0;
		}
	}
	border(o, W, H, 4);
}
#define KERNELS(SUF, V, N, TGT) \
TGT static void conv_##SUF(const step *s, const float *in, float *out, const float *w) /* 3x3 over 3 colours, every second pixel */ \
{ \
	int x, y, i, j, c, k; const float *bias = w; w += 16; \
	for (y = 0; y < s->h; y++) for (x = 0; x < s->w; x++) { \
		V a[16/N]; float *q = CELL(out, s->w, 16, x, y); const float *f = w; \
		for (k = 0; k < 16/N; k++) a[k] = *(const V*)(bias+k*N); \
		for (j = -1; j <= 1; j++) { const float *p = CELL(in, s->w*2, 4, x*2-1, y*2+j); for (i = 0; i < 3; i++, p += 4) for (c = 0; c < 3; c++, f += 16) for (k = 0; k < 16/N; k++) a[k] += *(const V*)(f+k*N)*p[c]; } \
		for (k = 0; k < 16/N; k++) *(V*)(q+k*N) = (V)((a[k] > 0) & (__typeof__(a[k] > 0))a[k]); \
	} \
} \
TGT static void deep_##SUF(const step *s, const float *in, float *out, const float *w) /* 3x3 within each channel */ \
{ \
	int C = P16(s->ci), W = s->w*s->st, x, y, c; long long R = (long long)(W+2)*C; const float *b = w; w += C; \
	for (y = 0; y < s->h; y++) for (x = 0; x < s->w; x++) { \
		const float *p = CELL(in, W, C, x*s->st, y*s->st); float *q = CELL(out, s->w, C, x, y); \
		for (c = 0; c < C; c += N) { const float *f = w+c; const float *t = p+c; \
			V a = *(const V*)(b+c) + *(const V*)f * *(const V*)(t-R-C) + *(const V*)(f+C) * *(const V*)(t-R) + *(const V*)(f+2*C) * *(const V*)(t-R+C) \
			+ *(const V*)(f+3*C) * *(const V*)(t-C) + *(const V*)(f+4*C) * *(const V*)t + *(const V*)(f+5*C) * *(const V*)(t+C) \
			+ *(const V*)(f+6*C) * *(const V*)(t+R-C) + *(const V*)(f+7*C) * *(const V*)(t+R) + *(const V*)(f+8*C) * *(const V*)(t+R+C); \
			*(V*)(q+c) = (V)((a > 0) & (__typeof__(a > 0))a); } \
	} \
}
KERNELS(sse, v4, 4, )
KERNELS(avx, v8, 8, __attribute__((target("avx2,fma"))))
/* 1x1 over all channels. out = max(0, bias + weights*in), plus the map "old" when res */
static void point_sse(const step *s, const float *in, float *out, const float *w, const float *old)
{
	int I = P16(s->ci), C = P16(s->co), x, y, c, i, k;
	for (y = 0; y < s->h; y++) for (x = 0; x < s->w; x++) {
		const float *p = CELL(in, s->w, I, x, y), *f = w + C; float *q = CELL(out, s->w, C, x, y);
		for (c = 0; c < C; c += 16) {
			v4 a = *(const v4*)(w+c), b = *(const v4*)(w+c+4), d = *(const v4*)(w+c+8), e = *(const v4*)(w+c+12);
			for (i = 0; i < s->ci; i++, f += 16) { float v = p[i]; a += *(const v4*)f*v; b += *(const v4*)(f+4)*v; d += *(const v4*)(f+8)*v; e += *(const v4*)(f+12)*v; }
			*(v4*)(q+c) = a, *(v4*)(q+c+4) = b, *(v4*)(q+c+8) = d, *(v4*)(q+c+12) = e;
		}
		if (s->relu) for (k = 0; k < C; k += 4) { v4 a = *(v4*)(q+k); *(v4*)(q+k) = (v4)((a > 0) & (__typeof__(a > 0))a); }
		if (s->res) for (k = 0; k < C; k += 4) *(v4*)(q+k) += *(const v4*)(CELL(old, s->w, C, x, y)+k);
	}
}
__attribute__((target("avx2,fma"))) static void point_avx(const step *s, const float *in, float *out, const float *w, const float *old)
{
	int I = P16(s->ci), C = P16(s->co), x, y, c, i, k, n;
	for (y = 0; y < s->h; y++) for (x = 0; x < s->w; x += n) {
		const float *p = CELL(in, s->w, I, x, y), *f = w + C; float *q = CELL(out, s->w, C, x, y);
		n = (s->w - x >= 4) ? 4 : 1;
		for (c = 0; c < C; c += 16) {
			v8 b0 = *(const v8*)(w+c), b1 = *(const v8*)(w+c+8);
			if (n == 4) {
				v8 a0 = b0, a1 = b1, c0 = b0, c1 = b1, d0 = b0, d1 = b1, e0 = b0, e1 = b1;
				for (i = 0; i < s->ci; i++, f += 16) {
					v8 g = *(const v8*)f, h = *(const v8*)(f+8); const float *r = p+i;
					a0 += g*r[0]; a1 += h*r[0]; c0 += g*r[I]; c1 += h*r[I]; d0 += g*r[2*I]; d1 += h*r[2*I]; e0 += g*r[3*I]; e1 += h*r[3*I];
				}
				*(v8*)(q+c) = a0, *(v8*)(q+c+8) = a1, *(v8*)(q+C+c) = c0, *(v8*)(q+C+c+8) = c1, *(v8*)(q+2*C+c) = d0, *(v8*)(q+2*C+c+8) = d1, *(v8*)(q+3*C+c) = e0, *(v8*)(q+3*C+c+8) = e1;
			} else {
				for (i = 0; i < s->ci; i++, f += 16) b0 += *(const v8*)f*p[i], b1 += *(const v8*)(f+8)*p[i];
				*(v8*)(q+c) = b0, *(v8*)(q+c+8) = b1;
			}
		}
		if (s->relu) for (k = 0; k < C*n; k += 8) { v8 a = *(v8*)(q+k); *(v8*)(q+k) = (v8)((a > 0) & (__typeof__(a > 0))a); }
		if (s->res) for (k = 0; k < C*n; k += 8) *(v8*)(q+k) += *(const v8*)(CELL(old, s->w, C, x, y)+k);
	}
}
/* twice as large, plus another map */
static void twice(const step *s, const float *in, const float *b, float *out)
{
	int C = P16(s->co), x, y, c;
	for (y = 0; y < s->h; y++) for (x = 0; x < s->w; x++) {
		const float *p = CELL(in, s->w/2, C, x>>1, y>>1), *r = CELL(b, s->w, C, x, y); float *q = CELL(out, s->w, C, x, y);
		for (c = 0; c < C; c += 4) *(v4*)(q+c) = *(const v4*)(p+c) + *(const v4*)(r+c);
	}
}
static int modern(void)
{
	u32 a, b, c, d, lo, hi;
	__asm__("cpuid" : "=a"(a), "=b"(b), "=c"(c), "=d"(d) : "a"(1), "c"(0));
	if ((c & 0x18001000) != 0x18001000) return 0; /* AVX, OSXSAVE, FMA */
	__asm__("xgetbv" : "=a"(lo), "=d"(hi) : "c"(0));
	if ((lo & 6) != 6) return 0;
	__asm__("cpuid" : "=a"(a), "=b"(b), "=c"(c), "=d"(d) : "a"(7), "c"(0));
	return b >> 5 & 1;
}
/* how far the character really went since the last look, from the flowers on the ground: walls and other players stop it, and the keys don't
   tell. The ground from 9 tiles left to 9 right and from 7.5 behind to 3 ahead is drawn as seen from above, 10 points a tile, and laid on the
   last one. model: where to keep this one, work: the last one (max: 1 if there is one), out: the expected way, right and ahead in tiles.
   out becomes the way found, how badly it fits and how badly a usual wrong one fits. Returns 1 when it is clear */
#define GW 180
#define GH 105
static int track(const args *A)
{
	u8 *now = (u8*)A->model; const u8 *old = (const u8*)A->work; float f = 0.714f*A->h, best = 1e9f, sum = 0, sine = 0.390731f, cosine = 0.920505f; int x, y, dx, dy, px, py, bx = 0, by = 0, tried = 0;
	for (y = 0; y < GH; y++) {
		float ahead = (y - 75)*0.1f, a = ahead + 12.4f, far = a*cosine + 6.41f*sine, v = A->h*0.5f + (6.41f*cosine - a*sine)/far*f; int row = (int)v;
		for (x = 0; x < GW; x++) {
			float side = (x - 90)*0.1f, u = A->w*0.5f + side/far*f; int col = (int)u, value = 0;
			if (v < A->h*0.855f && u >= 1 && u < A->w-2 && !(ahead > -1.8f && side < 1.6f && side > -1.6f)) {
				const u8 *p = A->scan + (long long)row*A->stride + col*4, *q = p + A->stride;
				value = (p[0]+p[2]+p[4]+p[6]+q[0]+q[2]+q[4]+q[6]) >> 3; if (!value) value = 1;
			}
			now[y*GW+x] = value;
		}
	}
	if (!A->max) return 0;
	px = (int)(A->out[0]*10 + 100.5f) - 100, py = (int)(A->out[1]*10 + 100.5f) - 100;
	for (dy = py-13; dy <= py+13; dy++) for (dx = px-13; dx <= px+13; dx++) {
		int total = 0, n = 0; float fit;
		for (y = dy < 0 ? -dy : 0; y < GH && y+dy < GH; y += 3) for (x = dx < 0 ? -dx : 0; x < GW && x+dx < GW; x += 3) {
			int a = old[(y+dy)*GW+x+dx], b = now[y*GW+x], d;
			if (!a || !b) continue;
			d = a > b ? a-b : b-a; total += d > 70 ? 70 : d; n++;
		}
		if (n < 350) continue;
		fit = (float)total/n; sum += fit; tried++;
		fit *= 1 + 0.0008f*((dx-px)*(dx-px) + (dy-py)*(dy-py)); /* flowers stand a tile apart: when two places fit alike, the expected one */
		if (fit < best) best = fit, bx = dx, by = dy;
	}
	if (!tried) return 0;
	A->out[0] = bx*0.1f, A->out[1] = by*0.1f, A->out[2] = best, A->out[3] = sum/tried;
	return best < 0.8f*sum/tried;
}
/* the fight with the Coconut Crab, camera straight ahead: the ground from 7 tiles behind the character to 22 ahead and 22 to each side as cells of a tile.
   out: middle of the field (right, ahead of the character), how well it fits, how far right the crab is, how many points showed it,
   the most claw cells in a strip 5 tiles wide, number of red spots, then for each x, y (from the character), how red (0-1), cells seen. work: 60000 floats */
#define CW 44
#define CH 29
static float middle(const float *v, const u8 *use, float x0, float y0, float r, float R, int *n) /* median of the cells between r and R from a place */
{
	short bin[64] = {0}; int x, y, c = 0, i, t = 0, a = (int)(y0-R+6.5f), b = (int)(y0+R+7.5f), l = (int)(x0-R+21.5f), k = (int)(x0+R+22.5f);
	if (a < 0) a = 0; if (b > CH-1) b = CH-1; if (l < 0) l = 0; if (k > CW-1) k = CW-1;
	for (y = a; y <= b; y++) for (x = l; x <= k; x++) if (use[y*CW+x]) {
		float dx = x-21.5f-x0, dy = y-6.5f-y0, d = dx*dx+dy*dy;
		if (d < R*R && d >= r*r) bin[(int)(v[y*CW+x]*63.99f)]++, c++;
	}
	*n = c; if (!c) return 0;
	for (i = 0; i < 63 && (t += bin[i])*2 < c; i++);
	return (i+0.5f)/64;
}
static int crab(const args *A)
{
	float *o = A->out, *red = A->work, f = 0.714f*A->h, best = -1e9f, base, sine = 0.390731f, cosine = 0.920505f; float *C = red+CW*CH; int *I = (int*)(C+CW*CH*3);
	u8 *ok = (u8*)(I+(CW+1)*(CH+1)), *use = ok+CW*CH, plain[CW*CH]; int x, y, i, j, n, bx = 0, by = 0, found = 0; float mx, my, wx = o[0], wy = o[1];
	for (i = 0; i <= CW; i++) I[i] = 0;
	for (y = 0; y < CH; y++) {
		I[(y+1)*(CW+1)] = 0;
		for (x = 0; x < CW; x++) {
			int sr = 0, sg = 0, sb = 0, q = 0; float m1 = 0, m2 = 0, r, g, b, tex, v = 0;
			for (j = 0; j < 8; j++) {
				float a = y-7+0.0625f+j*0.125f+12.4f, far = a*cosine + 6.41f*sine, V = A->h*0.5f + (6.41f*cosine - a*sine)/far*f; const u8 *row = A->scan + (long long)(int)V*A->stride;
				if (V >= A->h*0.86f || V < 0) continue;
				for (i = 0; i < 8; i++) {
					float u = A->w*0.5f + (x-22+0.0625f+i*0.125f)/far*f; const u8 *p; int l;
					if (u < 0 || u >= A->w) continue;
					p = row + (int)u*4; l = p[0] < p[1] ? p[0] : p[1]; if (p[2] < l) l = p[2];
					sb += p[0], sg += p[1], sr += p[2], m1 += l, m2 += l*l, q++;
				}
			}
			i = y*CW+x; ok[i] = q > 57; r = g = b = 0;
			if (ok[i]) {
				float k = 1.0f/q; r = sr*k, g = sg*k, b = sb*k, tex = m2*k - m1*k*m1*k; v = (r-g+45)/280; v = v < 0 ? 0 : v > 1 ? 1 : v;
				{ float m = m1*k; /* flowers: light and dark side by side, by day and, a third as bright, at night. Uniform brown, the big coconuts, hides what is behind it */
				n = (tex > 0.045f*m*m && tex > 60 && g > b+2 && g > 0.85f*r) || (v > 0.3f && g > b-12 && r > 1.6f*g) || (g > r+6 && g > b+6 && b > 0.5f*g && b < 0.93f*g && tex > 12) ? 2 :
					(r > 1.22f*b && r > g+4 && r < 200) || (r > g+12 && b > g+12) || (g > r+40 && g > b-3 && b > 0.7f*g) ? 0 : (b > 50 && b < 200 && b-r < 36 && r-b < 25) ? 0 : -2; } /* grey: claws, crab, snow;  brown; the coloured trail on the ground */
			plain[i] = tex < 0.03f*m1*k*m1*k; } else n = 0;
			red[i] = v, C[i*3] = r, C[i*3+1] = g, C[i*3+2] = b; use[i] = ok[i] && (g > b+8 || r > 1.7f*g);
			I[(y+1)*(CW+1)+x+1] = n + I[y*(CW+1)+x+1] + I[(y+1)*(CW+1)+x] - I[y*(CW+1)+x];
		}
	}
	/* the field is 30 by 21 tiles: where does that fit best */
	for (y = 11; y > -17; y--) for (x = -12; x < 30; x++) {
		int a = y < 0 ? 0 : y, b = y+21 > CH ? CH : y+21, c = x < 0 ? 0 : x, d = x+30 > CW ? CW : x+30, t = I[b*(CW+1)+d] - I[a*(CW+1)+d] - I[b*(CW+1)+c] + I[a*(CW+1)+c];
		if (A->max) { float dx = x-7-wx, dy = y+3.5f-wy; t -= (int)(dx*dx+dy*dy); } /* near where it should be */
		if (t > best) best = t, bx = x, by = y;
	}
	mx = bx-7, my = by+3.5f; o[0] = mx, o[1] = my, o[2] = best/2;
	/* the crab: its health bar, else its eyes */
	{
		short *col = (short*)(use+CW*CH+8); int W = A->w*3/4, top = A->h*9/100, part, all = 0, least = A->w*A->h/20000, t; if (W > 4000) W = 4000;
		for (part = 0; part < 2 && all < least; part++) {
			all = 0; for (x = 0; x < W; x++) col[x] = 0;
			for (y = top; y < A->h*(part ? 30 : 34)/100; y++) { const u8 *p = A->scan + (long long)y*A->stride; x = y < A->h*36/100 ? A->w*14/100 : 0; for (p += x*4; x < W; x++, p += 4) /* not the quests at the upper left */
				if (part ? p[2] > 215 && p[1] < 45 && p[0] < 45 : p[2] > 6 && p[2] < 56 && p[1] > 206 && p[0] > 43 && p[0] < 93) col[x]++, all++; }
		}
		o[4] = all < least ? 0 : all; o[3] = 0;
		if (o[4]) { int v = A->w/16, top2 = 0, at = 0, sum = 0; /* where most of it stands together: a flower's bar can show as well */
			for (x = 0, t = 0; x < W; x++) { t += col[x] - (x >= v ? col[x-v] : 0); if (t > top2) top2 = t, at = x; }
			for (x = at-v+1 < 0 ? 0 : at-v+1; x < at && (sum += col[x])*2 < top2; x++); o[3] = (x - A->w*0.5f)/f*((my+10.5f+12.4f)*cosine + 6.41f*sine); }
	}
	/* claws: grey where flowers should be */
	{
		int strip[CW] = {0}, most = 0;
		for (y = 0; y < CH; y++) for (x = 0; x < CW; x++) if (ok[y*CW+x]) {
			float X = x-21.5f-mx, Y = y-6.5f-my, *p = C+(y*CW+x)*3, s = X < 0 ? -X : X;
			if (s > 15 || Y < -10.5f || Y > 10.5f) use[y*CW+x] = 0;
			if (s < 14 && Y > -9.5f && Y < 6.5f && !(X > 5 && Y < -3) && !(s > 9 && Y > 2) && p[1] < p[2]+14 && p[2] > 50 && p[0] < p[2]+75 && p[0] > p[2]-40 && p[1] > 60 && p[2] < p[1]+35 && plain[y*CW+x]) strip[x]++;
		} else use[y*CW+x] = 0;
		for (x = 2; x < CW-2; x++) { int t = strip[x-2]+strip[x-1]+strip[x]+strip[x+1]+strip[x+2]; if (t > most) most = t; }
		o[5] = most;
	}
	/* red spots: 5 tiles from middle to rim, redder than what is round them */
	base = middle(red, use, mx, my, 0, 40, &n);
	for (; found < 5; found++) {
		float top = 0.1f, sx = 0, sy = 0, sl = 0, cx, cy; int sn = 0;
		for (cy = my-10.5f; cy < my+10.6f; cy++) for (cx = mx-15; cx < mx+15.1f; cx++) {
			int in, out; float lv = middle(red, use, cx, cy, 0, 4.5f, &in), ar, s;
			if (in < 9 || lv - base < 0.05f && lv < 0.25f) continue;
			ar = middle(red, use, cx, cy, 5.7f, 7.1f, &out); s = lv - (out > 5 ? ar : base);
			if (in < 30) { s = s > 0 ? s*s*(in/30.0f) : 0; if (s <= top*top) continue; s = top + (s - top*top)/(2*top); } /* less sure when little of it shows */
			if (s > top) top = s, sx = cx, sy = cy, sl = lv, sn = in;
		}
		if (!sn) break;
		o[7+found*4] = sx, o[8+found*4] = sy, o[9+found*4] = sl, o[10+found*4] = sn;
		for (y = 0; y < CH; y++) for (x = 0; x < CW; x++) { float dx = x-21.5f-sx, dy = y-6.5f-sy; if (dx*dx+dy*dy < 5.6f*5.6f) use[y*CW+x] = 0; }
	}
	o[6] = found; return 1;
}
/* the AI for the fight with the Coconut Crab: which way to walk. Works out the same numbers as features() in tools/train/crabsim.py and runs the
   small net on them. work, in tiles and seconds: place of the character (right, ahead of the middle of the field), half the field's width and depth, walking
   speed, last way, time since the last red spot, since the last claw and since the first of these claws, the crab (right, ahead, speed, seen), number
   of red spots, of tokens, time since the last hit, health (0-1); then x, y, size, age of each spot, then x, y of each token. out: how good each of the 9 ways is, 0 = stay, then clockwise */
static float cut1(float v, float a, float b) { return v < a ? a : v > b ? b : v; }
static int mind(const args *A)
{
	static const float WX[9] = {0, 0, 0.70710678f, 1, 0.70710678f, 0, -0.70710678f, -1, -0.70710678f}, WY[9] = {0, 1, 0.70710678f, 0, -0.70710678f, -1, -0.70710678f, 0, 0.70710678f}, AHEAD[4] = {0.2f, 0.45f, 0.8f, 1.3f};
	const float *g = A->work, *spot = g+17, *tok; int ns = (int)g[13], nt = (int)g[14], w, h, i, j, k, L, best = 0; float f[2][160], *x = f[0], *y = f[1], near = 1e9f, nx = 0, ny = 0; const u8 *m = A->model+4;
	tok = spot + 4*ns;
	for (i = 0; i < 160; i++) x[i] = 0;
	for (w = 0; w < 9; w++) for (h = 0; h < 4; h++) {
		float px = g[0] + WX[w]*AHEAD[h]*g[4], py = g[1] + WY[w]*AHEAD[h]*g[4], top = -1, old = 0, a = px < 0 ? -px : px, b = py < 0 ? -py : py;
		for (i = 0; i < ns; i++) { const float *s = spot+4*i; float dx = px-s[0], dy = py-s[1], d = cut1((s[2] + 0.45f - __builtin_sqrtf(dx*dx+dy*dy))/2, -1, 1); if (d > top) top = d, old = cut1(s[3]/2, 0, 1); }
		a = g[2]-a, b = g[3]-b; x[w*4+h] = top, x[36+w*4+h] = old, x[72+w*4+h] = cut1((a < b ? a : b)/2, -1, 1);
	}
	for (i = 0; i < nt; i++) {
		float dx = tok[2*i]-g[0], dy = tok[2*i+1]-g[1], d = __builtin_sqrtf(dx*dx+dy*dy), e = -d/192, v = 1 + e*(1 + e/2*(1 + e/3));
		for (k = 0; k < 6; k++) v *= v;
		if (d > 60) continue;
		for (w = 0; w < 9; w++) { float c = (dx*WX[w]+dy*WY[w])/(d + 1e-6f); if (c > 0) x[108+w] += c*v; }
		if (d < near) near = d, nx = dx, ny = dy;
	}
	for (w = 0; w < 9; w++) if (x[108+w] > 3) x[108+w] = 3;
	x += 117; if (near < 98) x[0] = cut1(nx/6, -1, 1), x[1] = cut1(ny/6, -1, 1), x[2] = 1;
	x[3] = g[0]/g[2], x[4] = g[1]/g[3], x[5] = cut1((g[9]-g[0])/8, -2, 2), x[6] = cut1((g[10]-g[1])/8, -2, 2), x[7] = cut1(g[11]/8, -1, 1), x[8] = g[12];
	x[9+(int)g[5]] = 1; x[18] = g[4]/8, x[19] = cut1(g[6]/3, 0, 1), x[20] = cut1(g[7]/3, 0, 1), x[21] = cut1(g[8]/3, 0, 1), x[22] = cut1(g[15]/1.5f, 0, 1), x[23] = g[16];
	x = f[0]; L = *(const int*)A->model; /* the net: number of layers, then for each: inputs, outputs, scale, start values (floats), weights (16 bits) */
	for (k = 0; k < L; k++) {
		int I = ((const int*)m)[0], O = ((const int*)m)[1]; float scale = ((const float*)m)[2], *t; const float *b = (const float*)m+3; const short *c = (const short*)(b+O);
		for (j = 0; j < O; j++, c += I) { float v = 0; for (i = 0; i < I; i++) v += x[i]*c[i]; v = v*scale + b[j]; y[j] = k < L-1 && v < 0 ? 0 : v; }
		m = (const u8*)c; t = x, x = y, y = t;
	}
	for (i = 0; i < 9; i++) { A->out[i] = x[i]; if (x[i] > x[best]) best = i; }
	return best;
}
/* model: "MK39", steps, floats needed, classes, width, height, 2 spare, then the steps, then the numbers.
   Returns how many things were found; for each one in out: class, score (before the sigmoid), x, y, log w, log h (x, y in cells of 8) */
__attribute__((section(".text.start"))) int vision(args *A)
{
	if (A->force == 9) return track(A);
	if (A->force == 8) return crab(A);
	if (A->force == 7) return mind(A);
	const int *m = (const int*)A->model; int n = m[1], W = m[4], H = m[5], nc = m[3], i, x, y, c, found = 0, fast = A->force ? A->force-1 : modern();
	const step *s = (const step*)(m+8), *last = s+n-1; const float *num = (const float*)(s+n);
	if (m[0] != 0x39334B4D) return -1;
	shrink(A, A->work, W, H);
	for (i = 0; i < n; i++, s++) {
		const float *a = A->work+s->a, *w = num+s->data; float *o = A->work+s->o;
		if (s->op == 0) (fast ? conv_avx : conv_sse)(s, a, o, w);
		else if (s->op == 1) (fast ? deep_avx : deep_sse)(s, a, o, w);
		else if (s->op == 2) (fast ? point_avx : point_sse)(s, a, o, w, A->work+s->b);
		else twice(s, a, A->work+s->b, o);
		border(o, s->w, s->h, P16(s->co));
	}
	{
		int C = P16(last->co), R = (last->w+2)*C, j, k; const float *o = A->work+last->o;
		for (y = 0; y < last->h; y++) for (x = 0; x < last->w; x++) {
			const float *p = CELL(o, last->w, C, x, y);
			for (c = 0; c < nc; c++) {
				float v = p[c]; int top = 1;
				if (v < A->cut) continue;
				for (j = -1; j <= 1 && top; j++) for (k = -1; k <= 1; k++)
					if (x+k >= 0 && x+k < last->w && y+j >= 0 && y+j < last->h && p[c + j*R + k*C] > v) { top = 0; break; }
				if (!top || found >= A->max) continue;
				{ float *q = A->out + 6*found++; q[0] = c, q[1] = v, q[2] = x + p[nc+2], q[3] = y + p[nc+3], q[4] = p[nc], q[5] = p[nc+1]; }
			}
		}
	}
	return found;
}
