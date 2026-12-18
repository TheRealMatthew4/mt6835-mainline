// CPU stress with error detection: worker threads on the CPUs under test repeat a
// deterministic integer + floating-point + cache workload; each result is compared
// with a reference computed once on a CPU running at stock speed.
// usage: cpustress <seconds> <ref_cpu> <cpu> [cpu...]
#define _GNU_SOURCE
#include <math.h>
#include <pthread.h>
#include <sched.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#define BUF (1u << 20)          /* 1 MiB per thread: L2/L3 traffic */
#define NSEED 16
static uint64_t golden[NSEED];
static volatile int stop;
static long iters[8], errs[8];
static uint64_t work(uint64_t seed, uint8_t *buf) {
    uint64_t x = seed * 0x9E3779B97F4A7C15ull, acc = 0;
    double f = (double)(seed % 1000) + 0.5, g = 1.0;
    for (int r = 0; r < 4; r++) {
        for (uint32_t i = 0; i < BUF; i += 8) {           /* integer + memory */
            x ^= x << 13; x ^= x >> 7; x ^= x << 17;
            *(uint64_t *)(buf + i) = x;
            acc += x * 0xD6E8FEB86659FD93ull + (acc >> 29);
        }
        for (uint32_t i = 0; i < BUF; i += 64) acc ^= *(uint64_t *)(buf + ((i * 2654435761u) & (BUF - 64)));
        for (int i = 0; i < 200000; i++) {                 /* floating point */
            f = fma(f, 1.0000001, 0.3) ; g = g * 0.9999999 + sqrt(f) * 1e-9;
            if (f > 1e6) f -= 999999.0;
        }
    }
    uint64_t fb; double h = f + g; memcpy(&fb, &h, 8);
    return acc ^ fb;
}
static void pin(int cpu) { cpu_set_t s; CPU_ZERO(&s); CPU_SET(cpu, &s); sched_setaffinity(0, sizeof s, &s); }
struct arg { int cpu, idx; };
static void *worker(void *p) {
    struct arg *a = p; pin(a->cpu);
    uint8_t *buf = aligned_alloc(64, BUF);
    for (uint64_t n = 0; !stop; n++) {
        uint64_t seed = n % NSEED;
        if (work(seed + 1, buf) != golden[seed]) errs[a->idx]++;
        iters[a->idx]++;
    }
    free(buf); return NULL;
}
int main(int argc, char **argv) {
    if (argc < 4) { fprintf(stderr, "usage: cpustress <secs> <ref_cpu> <cpu>...\n"); return 2; }
    int secs = atoi(argv[1]), ref = atoi(argv[2]), n = argc - 3;
    pin(ref); uint8_t *buf = aligned_alloc(64, BUF);
    for (int s = 0; s < NSEED; s++) golden[s] = work(s + 1, buf);
    free(buf);
    pthread_t t[8]; struct arg a[8];
    for (int i = 0; i < n; i++) { a[i].cpu = atoi(argv[3 + i]); a[i].idx = i; pthread_create(&t[i], NULL, worker, &a[i]); }
    for (int s = 0; s < secs; s++) {
        struct timespec ts = {1, 0}; nanosleep(&ts, NULL);
        FILE *z = fopen("/sys/class/thermal/thermal_zone0/temp", "r"); (void)z; if (z) fclose(z);
    }
    stop = 1;
    long ti = 0, te = 0;
    for (int i = 0; i < n; i++) { pthread_join(t[i], NULL); printf("cpu%d iters=%ld errors=%ld\n", a[i].cpu, iters[i], errs[i]); ti += iters[i]; te += errs[i]; }
    printf("TOTAL iters=%ld errors=%ld -> %s\n", ti, te, te ? "FAIL" : "PASS");
    return te ? 1 : 0;
}
