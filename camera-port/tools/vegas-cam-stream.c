#include <errno.h>
#include <fcntl.h>
#include <linux/i2c-dev.h>
#include <linux/i2c.h>
#include <linux/videodev2.h>
#include <math.h>
#include <pthread.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <unistd.h>

#define IOVA_BASE0  0xC8100000UL
#define IOVA_BASE1  0xC9100000UL
#define BUF_MAP_SZ  0x1000000UL
#define MAX_STRIDE  5120
#define SAMPLE_W    1024
#define SAMPLE_H    768
#define OUT_W       768
#define OUT_H       1024
#define OUT_Y_SIZE  (OUT_W * OUT_H)
#define OUT_UV_SIZE (OUT_Y_SIZE / 4)
#define OUT_SIZE    (OUT_Y_SIZE + 2 * OUT_UV_SIZE)
#define NTHREADS    4

enum sensor_type { SENS_OV08D = 0, SENS_S5KKDS = 1, SENS_OV50D = 2 };

static int g_src_w = 3264;
static int g_src_h = 2448;
static int g_src_stride = 4080;
static int g_bl = 64;
static int g_ccm[9] = { 408, -112, -40,  -56, 360, -48,  -20, -104, 380 };

static float read_zoom(void) {
    FILE *f = fopen("/run/vegas-cam-zoom", "r");
    if (!f) return 1.0f;
    float z = 1.0f;
    if (fscanf(f, "%f", &z) != 1) z = 1.0f;
    fclose(f);
    if (z < 1.0f) z = 1.0f;
    if (z > 4.0f) z = 4.0f;
    return z;
}

static volatile int running = 1;
static volatile int snap_req = 0;
static void on_sig(int sig) { (void)sig; running = 0; }
static void on_snap(int sig) { (void)sig; snap_req = 1; }

static inline void wr32(volatile uint32_t *base, uint32_t off, uint32_t val) {
    base[off >> 2] = val;
}
static inline uint32_t rd32(volatile uint32_t *base, uint32_t off) {
    return base[off >> 2];
}

static void write_cmdq(const char *s) {
    int fd = open("/sys/kernel/debug/vegas-cmdq/cmd", O_WRONLY);
    if (fd >= 0) {
        write(fd, s, strlen(s));
        close(fd);
    }
}

static void i2c_wr16(int fd, uint16_t addr, uint16_t reg, uint16_t val) {
    uint8_t b[4] = { (uint8_t)(reg >> 8), (uint8_t)(reg & 0xFF), (uint8_t)(val >> 8), (uint8_t)(val & 0xFF) };
    struct i2c_msg msg = { .addr = addr, .flags = 0, .len = 4, .buf = b };
    struct i2c_rdwr_ioctl_data data = { .msgs = &msg, .nmsgs = 1 };
    ioctl(fd, I2C_RDWR, &data);
}

static void i2c_wr8(int fd, uint16_t addr, uint8_t reg, uint8_t val) {
    uint8_t b[2] = { reg, val };
    struct i2c_msg msg = { .addr = addr, .flags = 0, .len = 2, .buf = b };
    struct i2c_rdwr_ioctl_data data = { .msgs = &msg, .nmsgs = 1 };
    ioctl(fd, I2C_RDWR, &data);
}

static void i2c_wr16_8(int fd, uint16_t addr, uint16_t reg, uint8_t val) {
    uint8_t b[3] = { (uint8_t)(reg >> 8), (uint8_t)(reg & 0xFF), val };
    struct i2c_msg msg = { .addr = addr, .flags = 0, .len = 3, .buf = b };
    struct i2c_rdwr_ioctl_data data = { .msgs = &msg, .nmsgs = 1 };
    ioctl(fd, I2C_RDWR, &data);
}

static void apply_sensor_ae(int i2c_fd, int sens, float ev_scale) {
    if (i2c_fd < 0) return;
    if (sens == SENS_S5KKDS) {
        int total = (int)(ev_scale * 2048.0f);
        if (total < 8) total = 8;
        if (total > 4800 * 16) total = 4800 * 16;
        int exp = total > 4800 ? 4800 : total;
        int gain = (total * 32) / exp;
        if (gain < 32) gain = 32;
        if (gain > 512) gain = 512;
        i2c_wr16(i2c_fd, 0x2d, 0x0202, (uint16_t)exp);
        i2c_wr16(i2c_fd, 0x2d, 0x0204, (uint16_t)gain);
    } else if (sens == SENS_OV50D) {
        int total = (int)(ev_scale * 1600.0f);
        if (total < 8) total = 8;
        if (total > 3900 * 16) total = 3900 * 16;
        int exp = total > 3900 ? 3900 : total;
        int gain = (total * 256) / exp;
        if (gain < 256) gain = 256;
        if (gain > 4096) gain = 4096;
        int sh2 = exp << 1;
        i2c_wr16_8(i2c_fd, 0x10, 0x3500, (uint8_t)((sh2 >> 16) & 0xFF));
        i2c_wr16_8(i2c_fd, 0x10, 0x3501, (uint8_t)((sh2 >> 8) & 0xFF));
        i2c_wr16_8(i2c_fd, 0x10, 0x3502, (uint8_t)(sh2 & 0xFF));
        i2c_wr16_8(i2c_fd, 0x10, 0x3508, (uint8_t)((gain >> 8) & 0xFF));
        i2c_wr16_8(i2c_fd, 0x10, 0x3509, (uint8_t)(gain & 0xFF));
    } else {
        int total = (int)(ev_scale * 1024.0f);
        if (total < 4) total = 4;
        if (total > 2400 * 15) total = 2400 * 15;
        int exp = total > 2400 ? 2400 : total;
        int gain = (total * 16) / exp;
        if (gain < 16) gain = 16;
        if (gain > 248) gain = 248;
        i2c_wr8(i2c_fd, 0x10, 0xfd, 0x01);
        i2c_wr8(i2c_fd, 0x10, 0x03, (uint8_t)(exp >> 8));
        i2c_wr8(i2c_fd, 0x10, 0x04, (uint8_t)(exp & 0xFF));
        i2c_wr8(i2c_fd, 0x10, 0x24, (uint8_t)gain);
        i2c_wr8(i2c_fd, 0x10, 0x01, 0x03);
    }
}

static int setup_hw(int mem_fd, int buf_fd, volatile uint32_t **sv_out, uint8_t **buf0_out, uint8_t **buf1_out) {
    write_cmdq("m 0\n");
    write_cmdq("s bb00ffa7 c8000000 cc000000\n");

    uint32_t larbs[2] = { 0x1A001000, 0x1A002000 };
    for (int i = 0; i < 2; i++) {
        volatile uint32_t *l = mmap(NULL, 0x1000, PROT_READ | PROT_WRITE, MAP_SHARED, mem_fd, larbs[i]);
        if (l != MAP_FAILED) {
            for (uint32_t o = 0x380; o < 0x3C0; o += 4) wr32(l, o, 1);
            munmap((void *)l, 0x1000);
        }
    }

    volatile uint32_t *sv = mmap(NULL, 0x1000, PROT_READ | PROT_WRITE, MAP_SHARED, mem_fd, 0x1A092000);
    uint8_t *buf0 = mmap(NULL, BUF_MAP_SZ, PROT_READ | PROT_WRITE, MAP_SHARED, buf_fd, IOVA_BASE0);
    uint8_t *buf1 = mmap(NULL, BUF_MAP_SZ, PROT_READ | PROT_WRITE, MAP_SHARED, buf_fd, IOVA_BASE1);
    if (sv == MAP_FAILED || buf0 == MAP_FAILED || buf1 == MAP_FAILED) return -1;

    wr32(sv, 0x134, 0);
    wr32(sv, 0x014, 0);
    wr32(sv, 0x010, 0);
    wr32(sv, 0x020, 1);
    for (int i = 0; i < 100 && (rd32(sv, 0x020) & 3) != 3; i++) usleep(1000);
    wr32(sv, 0x020, 4);
    wr32(sv, 0x020, 0);

    wr32(sv, 0x018, 0x800FFFFF);
    wr32(sv, 0x01C, 0xFFFFFFFF);
    wr32(sv, 0x02C, 0x10);
    wr32(sv, 0x030, 0x8005);
    wr32(sv, 0x038, 0x01000000);
    wr32(sv, 0x048, 0);
    wr32(sv, 0x04C, 0x00000049);
    wr32(sv, 0x138, g_src_w << 16);
    wr32(sv, 0x13C, g_src_h << 16);
    wr32(sv, 0x130, 0x12001);
    wr32(sv, 0x2D0, 0x000E0010);
    wr32(sv, 0xA00, 0);
    wr32(sv, 0x800, 0);
    wr32(sv, 0x418, 0x61000000);
    wr32(sv, 0x420, IOVA_BASE0);
    wr32(sv, 0x424, 0);
    wr32(sv, 0x428, 0);
    wr32(sv, 0x430, g_src_stride - 1);
    wr32(sv, 0x434, g_src_h - 1);
    wr32(sv, 0x438, 0x08070000u | (uint32_t)g_src_stride);
    wr32(sv, 0x010, 0x00000015);
    wr32(sv, 0x014, 1);

    *sv_out = sv;
    *buf0_out = buf0;
    *buf1_out = buf1;
    return 0;
}

static inline uint8_t clamp_u8(int v) {
    return v < 0 ? 0 : (v > 255 ? 255 : (uint8_t)v);
}

static inline void isp_pixel(int r_raw, int g_raw, int b_raw,
                             int rg_fp, int bg_fp, const uint8_t lut[1024],
                             int *r_out, int *g_out, int *b_out) {
    int bl = g_bl;
    int ceil_v = 1023 - bl;
    int rn = r_raw > bl ? r_raw - bl : 0;
    int gn = g_raw > bl ? g_raw - bl : 0;
    int bn = b_raw > bl ? b_raw - bl : 0;

    int r_lin = (rn * rg_fp) >> 8;
    int g_lin = gn;
    int b_lin = (bn * bg_fp) >> 8;
    if (r_lin > ceil_v) r_lin = ceil_v;
    if (g_lin > ceil_v) g_lin = ceil_v;
    if (b_lin > ceil_v) b_lin = ceil_v;

    int r_c = (g_ccm[0] * r_lin + g_ccm[1] * g_lin + g_ccm[2] * b_lin) >> 8;
    int g_c = (g_ccm[3] * r_lin + g_ccm[4] * g_lin + g_ccm[5] * b_lin) >> 8;
    int b_c = (g_ccm[6] * r_lin + g_ccm[7] * g_lin + g_ccm[8] * b_lin) >> 8;
    if (r_c < 0) r_c = 0; else if (r_c > 1023) r_c = 1023;
    if (g_c < 0) g_c = 0; else if (g_c > 1023) g_c = 1023;
    if (b_c < 0) b_c = 0; else if (b_c > 1023) b_c = 1023;

    *r_out = lut[r_c];
    *g_out = lut[g_c];
    *b_out = lut[b_c];
}

struct prev_task {
    int y_start, y_end;
    const uint8_t *buf;
    uint8_t *y_plane, *u_plane, *v_plane;
    const uint8_t *lut;
    int is_grbg, rg_fp, bg_fp;
    int crop_w, crop_h, off_x, off_y;
    uint64_t sum_r, sum_g, sum_b;
    uint64_t hi_r, hi_g, hi_b;
    uint64_t ae_sum;
    uint32_t wb_cnt, hi_cnt, ae_cnt, clip_cnt, tot_cnt;
};

static void *prev_worker(void *arg) {
    struct prev_task *t = (struct prev_task *)arg;
    uint8_t row0_buf[MAX_STRIDE] __attribute__((aligned(16)));
    uint8_t row1_buf[MAX_STRIDE] __attribute__((aligned(16)));
    int stride = g_src_stride;
    int is_grbg = t->is_grbg, rg_fp = t->rg_fp, bg_fp = t->bg_fp;
    const uint8_t *lut = t->lut;
    int crop_w = t->crop_w, crop_h = t->crop_h, off_x = t->off_x, off_y = t->off_y;

    uint64_t sum_r = 0, sum_g = 0, sum_b = 0;
    uint64_t hi_r = 0, hi_g = 0, hi_b = 0, ae_sum = 0;
    uint32_t wb_cnt = 0, hi_cnt = 0, ae_cnt = 0, clip_cnt = 0, tot_cnt = 0;

    for (int oy = t->y_start; oy < t->y_end; oy++) {
        int sy = off_y + (((oy * (crop_h >> 1)) / SAMPLE_H) << 1);
        const uint8_t *src0 = t->buf + (size_t)sy * stride;
        memcpy(row0_buf, src0, stride);
        memcpy(row1_buf, src0 + stride, stride);
        int dx = SAMPLE_H - 1 - oy;
        int uv_x = dx >> 1;
        int uv_col = (dx & 1) == 0;
        int in_center_y = (oy >= SAMPLE_H / 4 && oy < (SAMPLE_H * 3) / 4);
        int do_stats = (oy & 1) == 0;

        for (int ox = 0; ox < SAMPLE_W; ox++) {
            int sx = off_x + (((ox * (crop_w >> 1)) / SAMPLE_W) << 1);
            int boff = (sx >> 2) * 5;
            int shift = (sx & 2) ? 20 : 0;
            uint64_t w0 = (uint64_t)row0_buf[boff] | ((uint64_t)row0_buf[boff+1]<<8) |
                          ((uint64_t)row0_buf[boff+2]<<16) | ((uint64_t)row0_buf[boff+3]<<24) |
                          ((uint64_t)row0_buf[boff+4]<<32);
            uint64_t w1 = (uint64_t)row1_buf[boff] | ((uint64_t)row1_buf[boff+1]<<8) |
                          ((uint64_t)row1_buf[boff+2]<<16) | ((uint64_t)row1_buf[boff+3]<<24) |
                          ((uint64_t)row1_buf[boff+4]<<32);
            int p00 = (int)((w0 >> shift) & 0x3FF);
            int p01 = (int)((w0 >> (shift + 10)) & 0x3FF);
            int p10 = (int)((w1 >> shift) & 0x3FF);
            int p11 = (int)((w1 >> (shift + 10)) & 0x3FF);

            int r_raw, g_raw, b_raw;
            if (is_grbg) {
                g_raw = (p00 + p11) >> 1;
                r_raw = p01;
                b_raw = p10;
            } else {
                r_raw = p00;
                g_raw = (p01 + p10) >> 1;
                b_raw = p11;
            }

            if (do_stats && (ox & 1) == 0) {
                int bl = g_bl;
                int rn = r_raw > bl ? r_raw - bl : 0;
                int gn = g_raw > bl ? g_raw - bl : 0;
                int bn = b_raw > bl ? b_raw - bl : 0;
                if (gn > 10 && g_raw < 900 && r_raw < 900 && b_raw < 900) {
                    sum_r += (uint64_t)rn;
                    sum_g += (uint64_t)gn;
                    sum_b += (uint64_t)bn;
                    wb_cnt++;
                    if (gn > 350 && rn > 180 && bn > 180) {
                        hi_r += (uint64_t)rn;
                        hi_g += (uint64_t)gn;
                        hi_b += (uint64_t)bn;
                        hi_cnt++;
                    }
                }
                tot_cnt++;
                if (g_raw >= 920 || r_raw >= 920 || b_raw >= 920) clip_cnt++;
                if (in_center_y && ox >= SAMPLE_W / 6 && ox < (SAMPLE_W * 5) / 6) {
                    ae_sum += (uint64_t)gn;
                    ae_cnt++;
                }
            }

            int r, g, b;
            isp_pixel(r_raw, g_raw, b_raw, rg_fp, bg_fp, lut, &r, &g, &b);

            t->y_plane[ox * OUT_W + dx] = clamp_u8(((66 * r + 129 * g + 25 * b + 128) >> 8) + 16);
            if (uv_col && (ox & 1) == 0) {
                int uv_idx = (ox >> 1) * (OUT_W >> 1) + uv_x;
                t->u_plane[uv_idx] = clamp_u8(((-38 * r - 74 * g + 112 * b + 128) >> 8) + 128);
                t->v_plane[uv_idx] = clamp_u8(((112 * r - 94 * g - 18 * b + 128) >> 8) + 128);
            }
        }
    }

    t->sum_r = sum_r; t->sum_g = sum_g; t->sum_b = sum_b;
    t->hi_r = hi_r; t->hi_g = hi_g; t->hi_b = hi_b;
    t->ae_sum = ae_sum;
    t->wb_cnt = wb_cnt; t->hi_cnt = hi_cnt; t->ae_cnt = ae_cnt;
    t->clip_cnt = clip_cnt; t->tot_cnt = tot_cnt;
    return NULL;
}

struct snap_task {
    int cy_start, cy_end;
    const uint16_t *bayer;
    uint8_t *rgb;
    const uint8_t *lut;
    int w, h, crop_w, crop_h, off_x, off_y;
    int is_grbg, rg_fp, bg_fp;
};

static void *snap_worker(void *arg) {
    struct snap_task *t = (struct snap_task *)arg;
    int w = t->w, h = t->h, crop_w = t->crop_w, crop_h = t->crop_h;
    int off_x = t->off_x, off_y = t->off_y;
    int is_grbg = t->is_grbg, rg_fp = t->rg_fp, bg_fp = t->bg_fp;
    const uint8_t *lut = t->lut;

    for (int cy = t->cy_start; cy < t->cy_end; cy++) {
        int y = off_y + cy;
        int ym = y ? y - 1 : 1;
        int yp = (y < h - 1) ? y + 1 : h - 2;
        const uint16_t *rm = t->bayer + (size_t)ym * w;
        const uint16_t *rc = t->bayer + (size_t)y * w;
        const uint16_t *rp = t->bayer + (size_t)yp * w;
        int dx = crop_h - 1 - cy;

        for (int cx = 0; cx < crop_w; cx++) {
            int x = off_x + cx;
            int xm = x ? x - 1 : 1;
            int xp = (x < w - 1) ? x + 1 : w - 2;
            int c = rc[x];
            int havg = (rc[xm] + rc[xp]) >> 1;
            int vavg = (rm[x] + rp[x]) >> 1;
            int hv = (rc[xm] + rc[xp] + rm[x] + rp[x]) >> 2;
            int diag = (rm[xm] + rm[xp] + rp[xm] + rp[xp]) >> 2;

            int r_raw, g_raw, b_raw;
            int p = ((y & 1) << 1) | (x & 1);
            if (is_grbg) {
                if (p == 0)      { r_raw = havg; g_raw = c;  b_raw = vavg; }
                else if (p == 1) { r_raw = c;    g_raw = hv; b_raw = diag; }
                else if (p == 2) { r_raw = diag; g_raw = hv; b_raw = c; }
                else             { r_raw = vavg; g_raw = c;  b_raw = havg; }
            } else {
                if (p == 0)      { r_raw = c;    g_raw = hv; b_raw = diag; }
                else if (p == 1) { r_raw = havg; g_raw = c;  b_raw = vavg; }
                else if (p == 2) { r_raw = vavg; g_raw = c;  b_raw = havg; }
                else             { r_raw = diag; g_raw = hv; b_raw = c; }
            }

            int r, g, b;
            isp_pixel(r_raw, g_raw, b_raw, rg_fp, bg_fp, lut, &r, &g, &b);
            size_t o = ((size_t)cx * crop_h + dx) * 3;
            t->rgb[o] = (uint8_t)r;
            t->rgb[o + 1] = (uint8_t)g;
            t->rgb[o + 2] = (uint8_t)b;
        }
    }
    return NULL;
}

static void save_fullres_snap(const uint8_t *hw_buf, int is_grbg,
                              int rg_fp, int bg_fp, const uint8_t lut[1024], float zoom) {
    int w = g_src_w, h = g_src_h, stride = g_src_stride;
    int crop_w = ((int)(w / zoom)) & ~1;
    int crop_h = ((int)(h / zoom)) & ~1;
    if (crop_w < 256) crop_w = 256;
    if (crop_h < 256) crop_h = 256;
    int off_x = ((w - crop_w) >> 1) & ~1;
    int off_y = ((h - crop_h) >> 1) & ~1;

    uint16_t *bayer = malloc((size_t)w * h * sizeof(uint16_t));
    uint8_t *rgb = malloc((size_t)crop_w * crop_h * 3);
    uint8_t row_buf[MAX_STRIDE] __attribute__((aligned(16)));
    if (!bayer || !rgb) {
        free(bayer);
        free(rgb);
        return;
    }

    int y0 = off_y > 0 ? off_y - 1 : 0;
    int y1 = (off_y + crop_h < h) ? off_y + crop_h + 1 : h;
    for (int y = y0; y < y1; y++) {
        memcpy(row_buf, hw_buf + (size_t)y * stride, stride);
        uint16_t *dst = bayer + (size_t)y * w;
        for (int x = 0; x < w; x += 4) {
            int boff = (x >> 2) * 5;
            uint64_t word = (uint64_t)row_buf[boff] | ((uint64_t)row_buf[boff+1]<<8) |
                            ((uint64_t)row_buf[boff+2]<<16) | ((uint64_t)row_buf[boff+3]<<24) |
                            ((uint64_t)row_buf[boff+4]<<32);
            dst[x]     = (uint16_t)(word & 0x3FF);
            dst[x + 1] = (uint16_t)((word >> 10) & 0x3FF);
            dst[x + 2] = (uint16_t)((word >> 20) & 0x3FF);
            dst[x + 3] = (uint16_t)((word >> 30) & 0x3FF);
        }
    }

    pthread_t th[NTHREADS];
    struct snap_task st[NTHREADS];
    for (int i = 0; i < NTHREADS; i++) {
        st[i] = (struct snap_task){
            .cy_start = (crop_h * i) / NTHREADS,
            .cy_end = (crop_h * (i + 1)) / NTHREADS,
            .bayer = bayer, .rgb = rgb, .lut = lut,
            .w = w, .h = h, .crop_w = crop_w, .crop_h = crop_h,
            .off_x = off_x, .off_y = off_y,
            .is_grbg = is_grbg, .rg_fp = rg_fp, .bg_fp = bg_fp,
        };
        if (i < NTHREADS - 1) pthread_create(&th[i], NULL, snap_worker, &st[i]);
    }
    snap_worker(&st[NTHREADS - 1]);
    for (int i = 0; i < NTHREADS - 1; i++) pthread_join(th[i], NULL);

    FILE *sf = fopen("/run/vegas-cam-snap.size", "w");
    if (sf) {
        fprintf(sf, "%d %d\n", crop_h, crop_w);
        fclose(sf);
    }
    FILE *fp = fopen("/run/vegas-cam-snap.rgb.tmp", "wb");
    if (fp) {
        size_t total = (size_t)crop_w * crop_h * 3;
        if (fwrite(rgb, 1, total, fp) == total) {
            fclose(fp);
            rename("/run/vegas-cam-snap.rgb.tmp", "/run/vegas-cam-snap.rgb");
        } else {
            fclose(fp);
            unlink("/run/vegas-cam-snap.rgb.tmp");
        }
    }
    free(bayer);
    free(rgb);
}

static void build_tone_lut(uint8_t lut[1024], float gain) {
    for (int i = 0; i < 1024; i++) {
        float x = (float)i * gain * 1.68f / 959.0f;
        float y = x / (1.0f + 0.14f * x);
        if (y > 1.0f) y = 1.0f;
        float g = (y <= 0.0031308f) ? (12.92f * y) : (1.055f * powf(y, 1.0f / 2.4f) - 0.055f);
        /* Pull milky shadow veil down to match 5.15 deep blacks (p5 ~ 17) */
        g = (g - 0.048f) / 0.952f;
        if (g < 0.0f) g = 0.0f;
        if (g > 1.0f) g = 1.0f;
        g = g * g * (3.0f - 2.0f * g) * 0.55f + g * 0.45f;
        lut[i] = clamp_u8((int)(g * 253.0f + 0.5f));
    }
}

int main(int argc, char **argv) {
    const char *vdev = (argc > 1) ? argv[1] : "/dev/video10";
    int sens = SENS_OV08D;
    if (argc > 2) {
        if (strcmp(argv[2], "grbg") == 0) sens = SENS_S5KKDS;
        else if (strcmp(argv[2], "ov50d") == 0) sens = SENS_OV50D;
    }
    if (sens == SENS_OV50D) {
        g_src_w = 4096;
        g_src_h = 3072;
        g_src_stride = 5120;
        g_bl = 64;
    } else if (sens == SENS_S5KKDS) {
        g_bl = 64;
    } else {
        /* OV08D wide: slightly stronger green separation & black floor */
        g_bl = 72;
        int ov08d_ccm[9] = { 440, -148, -36,  -72, 392, -64,  -20, -136, 412 };
        memcpy(g_ccm, ov08d_ccm, sizeof(g_ccm));
    }
    int is_grbg = (sens == SENS_S5KKDS || sens == SENS_OV50D);
    signal(SIGINT, on_sig);
    signal(SIGTERM, on_sig);
    signal(SIGUSR1, on_snap);

    int mem_fd = open("/dev/mem", O_RDWR | O_SYNC);
    int buf_fd = open("/dev/mem", O_RDWR);
    if (mem_fd < 0 || buf_fd < 0) { perror("open /dev/mem"); return 1; }

    volatile uint32_t *sv = NULL;
    uint8_t *bufs[2] = { NULL, NULL };
    uint32_t iovas[2] = { (uint32_t)IOVA_BASE0, (uint32_t)IOVA_BASE1 };
    if (setup_hw(mem_fd, buf_fd, &sv, &bufs[0], &bufs[1]) < 0) { perror("setup_hw"); return 1; }

    const char *i2c_dev = (sens == SENS_S5KKDS) ? "/dev/i2c-9" : (sens == SENS_OV50D ? "/dev/i2c-6" : "/dev/i2c-8");
    int i2c_fd = open(i2c_dev, O_RDWR);

    int vfd = open(vdev, O_RDWR);
    if (vfd < 0) { perror("open v4l2"); return 1; }

    struct v4l2_format fmt;
    memset(&fmt, 0, sizeof(fmt));
    fmt.type = V4L2_BUF_TYPE_VIDEO_OUTPUT;
    fmt.fmt.pix.width = OUT_W;
    fmt.fmt.pix.height = OUT_H;
    fmt.fmt.pix.pixelformat = V4L2_PIX_FMT_YUV420;
    fmt.fmt.pix.sizeimage = OUT_SIZE;
    fmt.fmt.pix.field = V4L2_FIELD_NONE;
    if (ioctl(vfd, VIDIOC_S_FMT, &fmt) < 0) { perror("VIDIOC_S_FMT"); return 1; }

    uint8_t *yuv = malloc(OUT_SIZE);
    uint8_t *y_plane = yuv;
    uint8_t *u_plane = yuv + OUT_Y_SIZE;
    uint8_t *v_plane = u_plane + OUT_UV_SIZE;

    uint8_t lut[1024];
    float dig_gain = 1.0f;
    float ev_scale = 0.5f;
    float r_gain = 1.45f, b_gain = 1.45f;
    build_tone_lut(lut, dig_gain);
    apply_sensor_ae(i2c_fd, sens, ev_scale);

    fprintf(stderr, "vegas-cam-stream: streaming %dx%d YU12 (%s) to %s\n",
            OUT_W, OUT_H, sens == SENS_OV50D ? "ov50d" : (is_grbg ? "grbg" : "rggb"), vdev);

    /* Kick off first frame into bufs[0] */
    int cur = 0;
    wr32(sv, 0x420, iovas[cur]);
    wr32(sv, 0x01C, 0xFFFFFFFF);
    wr32(sv, 0x134, 1);

    while (running) {
        for (int i = 0; i < 600 && running; i++) {
            if (rd32(sv, 0x01C) & 0x408) break;
            usleep(300);
        }
        wr32(sv, 0x134, 0);
        if (!running) break;

        uint8_t *ready_buf = bufs[cur];
        cur ^= 1;
        /* Immediately start DMA for the NEXT frame into the other buffer while CPU processes ready_buf */
        wr32(sv, 0x420, iovas[cur]);
        wr32(sv, 0x01C, 0xFFFFFFFF);
        wr32(sv, 0x134, 1);

        int rg_fp = (int)(r_gain * 256.0f + 0.5f);
        int bg_fp = (int)(b_gain * 256.0f + 0.5f);

        float zoom = read_zoom();
        int crop_w = ((int)(g_src_w / zoom)) & ~1;
        int crop_h = ((int)(g_src_h / zoom)) & ~1;
        if (crop_w < 256) crop_w = 256;
        if (crop_h < 256) crop_h = 256;
        int off_x = ((g_src_w - crop_w) >> 1) & ~1;
        int off_y = ((g_src_h - crop_h) >> 1) & ~1;

        pthread_t th[NTHREADS];
        struct prev_task pt[NTHREADS];
        for (int i = 0; i < NTHREADS; i++) {
            pt[i] = (struct prev_task){
                .y_start = (SAMPLE_H * i) / NTHREADS,
                .y_end = (SAMPLE_H * (i + 1)) / NTHREADS,
                .buf = ready_buf,
                .y_plane = y_plane, .u_plane = u_plane, .v_plane = v_plane,
                .lut = lut, .is_grbg = is_grbg, .rg_fp = rg_fp, .bg_fp = bg_fp,
                .crop_w = crop_w, .crop_h = crop_h, .off_x = off_x, .off_y = off_y,
            };
            if (i < NTHREADS - 1) pthread_create(&th[i], NULL, prev_worker, &pt[i]);
        }
        prev_worker(&pt[NTHREADS - 1]);
        for (int i = 0; i < NTHREADS - 1; i++) pthread_join(th[i], NULL);

        uint64_t sum_r = 0, sum_g = 0, sum_b = 0;
        uint64_t hi_r = 0, hi_g = 0, hi_b = 0, ae_sum = 0;
        uint32_t wb_cnt = 0, hi_cnt = 0, ae_cnt = 0, clip_cnt = 0, tot_cnt = 0;
        for (int i = 0; i < NTHREADS; i++) {
            sum_r += pt[i].sum_r; sum_g += pt[i].sum_g; sum_b += pt[i].sum_b;
            hi_r += pt[i].hi_r; hi_g += pt[i].hi_g; hi_b += pt[i].hi_b;
            ae_sum += pt[i].ae_sum;
            wb_cnt += pt[i].wb_cnt; hi_cnt += pt[i].hi_cnt; ae_cnt += pt[i].ae_cnt;
            clip_cnt += pt[i].clip_cnt; tot_cnt += pt[i].tot_cnt;
        }

        float warm_r = (sens == SENS_OV08D) ? 1.04f : 1.21f;
        float warm_b = (sens == SENS_OV08D) ? 0.97f : 0.92f;
        if (hi_cnt > 120) {
            float tr = ((float)hi_g / (float)hi_r) * warm_r;
            float tb = ((float)hi_g / (float)hi_b) * warm_b;
            if (tr < 1.05f) tr = 1.05f; else if (tr > 2.7f) tr = 2.7f;
            if (tb < 0.85f) tb = 0.85f; else if (tb > 2.5f) tb = 2.5f;
            r_gain = r_gain * 0.70f + tr * 0.30f;
            b_gain = b_gain * 0.70f + tb * 0.30f;
        } else if (wb_cnt > 50) {
            float tr = ((float)sum_g / (float)sum_r) * warm_r;
            float tb = ((float)sum_g / (float)sum_b) * warm_b;
            if (tr < 1.10f) tr = 1.10f; else if (tr > 2.7f) tr = 2.7f;
            if (tb < 0.85f) tb = 0.85f; else if (tb > 2.5f) tb = 2.5f;
            r_gain = r_gain * 0.80f + tr * 0.20f;
            b_gain = b_gain * 0.80f + tb * 0.20f;
        }

        if (ae_cnt > 50) {
            float center_g = (float)ae_sum / (float)ae_cnt;
            float clip_frac = tot_cnt ? ((float)clip_cnt / (float)tot_cnt) : 0.0f;
            float target = (clip_frac > 0.06f) ? 210.0f : 350.0f;
            float ratio = target / (center_g > 2.0f ? center_g : 2.0f);
            if (ratio > 1.50f) ratio = 1.50f;
            if (ratio < 0.55f) ratio = 0.55f;
            if (fabsf(ratio - 1.0f) > 0.06f) {
                ev_scale *= (1.0f + (ratio - 1.0f) * 0.55f);
                if (ev_scale < 0.004f) ev_scale = 0.004f;
                if (ev_scale > 35.0f) ev_scale = 35.0f;
                apply_sensor_ae(i2c_fd, sens, ev_scale);
                float new_dg = (ev_scale > 25.0f) ? (1.0f + (ev_scale - 25.0f) * 0.1f) : 1.0f;
                if (fabsf(new_dg - dig_gain) > 0.05f) {
                    dig_gain = new_dg;
                    build_tone_lut(lut, dig_gain);
                }
            }
        }

        if (snap_req) {
            snap_req = 0;
            save_fullres_snap(ready_buf, is_grbg, rg_fp, bg_fp, lut, zoom);
        }

        if (write(vfd, yuv, OUT_SIZE) < 0 && errno != EAGAIN) {
            perror("write v4l2");
            break;
        }
    }

    wr32(sv, 0x134, 0);
    free(yuv);
    if (i2c_fd >= 0) close(i2c_fd);
    close(vfd);
    munmap(bufs[0], BUF_MAP_SZ);
    munmap(bufs[1], BUF_MAP_SZ);
    munmap((void *)sv, 0x1000);
    close(buf_fd);
    close(mem_fd);
    return 0;
}
