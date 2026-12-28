/* Mk.39 Macro - runs the small model that recognises things in pictures (no outside service, no other library).
   Copyright (C) 2026 D. New code, not part of Natro Macro or Revolution Macro. GNU GPL v3 or later, see LICENSE.md.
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
/* model: "MK39", steps, floats needed, classes, width, height, 2 spare, then the steps, then the numbers.
   Returns how many things were found; for each one in out: class, score (before the sigmoid), x, y, log w, log h (x, y in cells of 8) */
__attribute__((section(".text.start"))) int vision(args *A)
{
	if (A->force == 9) return track(A);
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
