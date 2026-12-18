// Memory bandwidth: read / write / copy over a 64 MiB buffer per thread (well past the caches).
#define _GNU_SOURCE
#include <pthread.h>
#include <sched.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#define SZ (64u << 20)
static int mode, reps = 6;
static pthread_barrier_t bar;
static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec + t.tv_nsec * 1e-9; }
static void *run(void *arg) {
    int cpu = (int)(intptr_t)arg;
    cpu_set_t s; CPU_ZERO(&s); CPU_SET(cpu, &s); sched_setaffinity(0, sizeof s, &s);
    uint64_t *a = aligned_alloc(4096, SZ), *b = aligned_alloc(4096, SZ);
    memset(a, 1, SZ); memset(b, 2, SZ);
    volatile uint64_t sink = 0;
    pthread_barrier_wait(&bar);
    for (int r = 0; r < reps; r++) {
        if (mode == 0) { uint64_t x = 0; for (size_t i = 0; i < SZ / 8; i += 4) x += a[i] + a[i+1] + a[i+2] + a[i+3]; sink += x; }
        else if (mode == 1) { memset(a, r, SZ); __asm__ volatile("" :: "r"(a) : "memory"); }
        else { memcpy(b, a, SZ); __asm__ volatile("" :: "r"(b) : "memory"); }
    }
    pthread_barrier_wait(&bar);
    free(a); free(b); (void)sink; return NULL;
}
int main(int argc, char **argv) {
    int n = argc > 1 ? atoi(argv[1]) : 1;            // threads
    const char *names[] = {"read", "write", "copy"};
    for (mode = 0; mode < 3; mode++) {
        pthread_t t[8]; pthread_barrier_init(&bar, NULL, n + 1);
        for (int i = 0; i < n; i++) pthread_create(&t[i], NULL, run, (void *)(intptr_t)(n == 1 ? 6 : (i + (8 - n)) % 8));
        pthread_barrier_wait(&bar); double t0 = now();
        pthread_barrier_wait(&bar); double dt = now() - t0;
        for (int i = 0; i < n; i++) pthread_join(t[i], NULL);
        double bytes = (double)SZ * reps * n * (mode == 2 ? 2 : 1);
        printf("%d thread(s) %-5s %6.2f GB/s\n", n, names[mode], bytes / dt / 1e9);
    }
    return 0;
}
