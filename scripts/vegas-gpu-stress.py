#!/usr/bin/env python3
"""GPU frequency/voltage stability stress for the vegas (MT6835 / Mali-G57) phone.

Run as root on the phone:  vegas-gpu-stress.py <freq_MHz> [seconds]   (e.g. 1100 30)
 - pins devfreq (min=max=freq), headless EGL/GLES3 (surfaceless, render node)
 - ALU pass: heavy sin/cos/fract loop -> readback hash compared with a golden hash taken
   at a safe low clock (any difference = silent compute error = unstable)
 - memory pass: random texture gathers over a 2048x2048 texture -> readback hash vs golden
 - logs START/END per step with fsync (a hang leaves a START without END)
 - watches thermal zones (aborts > 90 C), cur_freq, kernel GPU fault messages
Exit code: 0 pass, 1 mismatches/faults, 2 aborted (thermal/setup).
"""
import ctypes as C, hashlib, os, subprocess, sys, time, glob

DEV = "/sys/class/devfreq/13000000.gpu"
LOG = "/root/gpustress.log"
SAFE_HZ = 390_000_000
TEMP_ABORT = 80.0    # any thermal zone incl. LVTS SoC sensors (GPU throttle trip is 85 C)
# one draw per render pass: each pass is one GPU fragment job, and the kernel kills any job
# running > 500 ms (missing tiles). At 390 MHz alu ~150 ms, mem ~70 ms per pass.
ALU_DRAWS = int(os.environ.get("ALU_DRAWS", "1"))
MEM_DRAWS = int(os.environ.get("MEM_DRAWS", "1"))

def log(msg):
    line = "%s %s" % (time.strftime("%H:%M:%S"), msg)
    print(line, flush=True)
    with open(LOG, "a") as f:
        f.write(line + "\n"); f.flush(); os.fsync(f.fileno())

def wr(path, val):
    with open(path, "w") as f:
        f.write(str(val))

def rd(path):
    with open(path) as f:
        return f.read().strip()

def pin(hz):
    avail = sorted(int(x) for x in rd(DEV + "/available_frequencies").split())
    wr(DEV + "/min_freq", avail[0])
    wr(DEV + "/max_freq", hz)
    wr(DEV + "/min_freq", hz)

def restore():
    """Back to normal DVFS at the user's GPU speed mode (vegas-gpu-turbo), else lowest..1100 MHz."""
    avail = sorted(int(x) for x in rd(DEV + "/available_frequencies").split())
    wr(DEV + "/min_freq", avail[0])
    ctl = "/usr/local/sbin/vegas-gpu-turbo-ctl"
    if os.path.exists(ctl) and subprocess.run([ctl, "apply"], capture_output=True).returncode == 0:
        return
    wr(DEV + "/max_freq", 1_100_000_000)

IIO = "/sys/bus/iio/devices/iio:device0"
PMIC_T = ("chip-temp", "vproc-temp", "vcore-temp", "vgpu-temp")
BAT_ABORT = 42.0      # battery/back of phone, deg C
PMIC_DROP_ABORT = 60  # PMIC thermal sensors fall ~1.8 mV/C: 60 mV ~ +33 C over start

def pmic_mv():
    """PMIC (MT6377) die temperature sensors, raw mV (lower = hotter)."""
    out = {}
    for c in PMIC_T:
        for f in glob.glob("%s/in_voltage*_%s_input" % (IIO, c)):
            try: out[c] = int(rd(f))
            except Exception: pass
    return out

def heat_check(base):
    t = temps(); m = pmic_mv()
    drop = max([base.get(k, v) - v for k, v in m.items()] or [0])
    bat = t.get("battery", 0.0)
    soc = max([v for k, v in t.items() if k != "battery" and not k.startswith("bq")] or [0])
    heat_check.soc_max = max(getattr(heat_check, "soc_max", 0.0), soc)
    return bat, drop, (bat > BAT_ABORT or drop > PMIC_DROP_ABORT or max(t.values() or [0]) > TEMP_ABORT)

def temps():
    out = {}
    for z in glob.glob("/sys/class/thermal/thermal_zone*"):
        try:
            out[rd(z + "/type")] = int(rd(z + "/temp")) / 1000.0
        except Exception:
            pass
    return out

def gpu_faults():
    d = subprocess.run(["dmesg"], capture_output=True, text=True).stdout
    return sum(1 for l in d.splitlines() if "panfrost" in l and any(
        k in l.lower() for k in ("fault", "timeout", "reset", "error", "unhandled")))

def gpu_busy_ns():
    """Sum of GPU engine busy ns for this process (panfrost fdinfo)."""
    tot = 0
    for fd in glob.glob("/proc/self/fd/*"):
        try:
            if "renderD" not in os.readlink(fd): continue
            with open("/proc/self/fdinfo/" + os.path.basename(fd)) as f:
                for l in f:
                    if l.startswith("drm-engine-") and not l.startswith("drm-engine-capacity"):
                        tot += int(l.split()[1])
        except Exception:
            pass
    return tot

# ---------------- headless GLES ----------------
egl = C.CDLL("libEGL.so.1"); gl = C.CDLL("libGLESv2.so.2")
P = C.c_void_p
egl.eglGetProcAddress.restype = P; egl.eglGetProcAddress.argtypes = [C.c_char_p]
egl.eglInitialize.argtypes = [P, P, P]; egl.eglBindAPI.argtypes = [C.c_uint]
egl.eglChooseConfig.argtypes = [P, P, P, C.c_int, P]
egl.eglCreateContext.restype = P; egl.eglCreateContext.argtypes = [P, P, P, P]
egl.eglMakeCurrent.argtypes = [P, P, P, P]

def egl_init():
    gpd = C.CFUNCTYPE(P, C.c_uint, P, P)(egl.eglGetProcAddress(b"eglGetPlatformDisplayEXT"))
    gbm = C.CDLL("libgbm.so.1"); gbm.gbm_create_device.restype = P; gbm.gbm_create_device.argtypes = [C.c_int]
    rfd = os.open("/dev/dri/renderD128", os.O_RDWR)       # the GPU render node, no swrast fallback
    dpy = gpd(0x31D7, gbm.gbm_create_device(rfd), None)   # EGL_PLATFORM_GBM_KHR
    mj, mn = C.c_int(), C.c_int()
    if not egl.eglInitialize(dpy, C.byref(mj), C.byref(mn)):
        sys.exit("eglInitialize failed")
    egl.eglBindAPI(0x30A0)
    cfg = P(); n = C.c_int()
    attr = (C.c_int * 3)(0x3040, 0x40, 0x3038)  # RENDERABLE_TYPE = ES3_BIT
    egl.eglChooseConfig(dpy, attr, C.byref(cfg), 1, C.byref(n))
    ca = (C.c_int * 3)(0x3098, 3, 0x3038)
    ctx = egl.eglCreateContext(dpy, cfg, None, ca)
    if not ctx or not egl.eglMakeCurrent(dpy, None, None, ctx):
        sys.exit("no GLES3 surfaceless context")
    gl.glGetString.restype = C.c_char_p; gl.glGetString.argtypes = [C.c_uint]
    r = gl.glGetString(0x1F01).decode()
    log("GL_RENDERER = %s" % r)
    if "panfrost" not in r.lower():
        sys.exit("NOT running on the GPU (%s): refusing to run a meaningless test" % r)
    return dpy

for fn, res, args in (
    ("glCreateShader", C.c_uint, [C.c_uint]), ("glCreateProgram", C.c_uint, []),
    ("glShaderSource", None, [C.c_uint, C.c_int, P, P]), ("glCompileShader", None, [C.c_uint]),
    ("glGetShaderiv", None, [C.c_uint, C.c_uint, P]), ("glGetShaderInfoLog", None, [C.c_uint, C.c_int, P, C.c_char_p]),
    ("glAttachShader", None, [C.c_uint, C.c_uint]), ("glLinkProgram", None, [C.c_uint]),
    ("glUseProgram", None, [C.c_uint]), ("glGetUniformLocation", C.c_int, [C.c_uint, C.c_char_p]),
    ("glUniform1f", None, [C.c_int, C.c_float]), ("glUniform1i", None, [C.c_int, C.c_int]),
    ("glGenFramebuffers", None, [C.c_int, P]), ("glBindFramebuffer", None, [C.c_uint, C.c_uint]),
    ("glGenTextures", None, [C.c_int, P]), ("glBindTexture", None, [C.c_uint, C.c_uint]),
    ("glTexImage2D", None, [C.c_uint, C.c_int, C.c_int, C.c_int, C.c_int, C.c_int, C.c_uint, C.c_uint, P]),
    ("glTexParameteri", None, [C.c_uint, C.c_uint, C.c_int]),
    ("glFramebufferTexture2D", None, [C.c_uint, C.c_uint, C.c_uint, C.c_uint, C.c_int]),
    ("glViewport", None, [C.c_int] * 4), ("glDrawArrays", None, [C.c_uint, C.c_int, C.c_int]),
    ("glReadPixels", None, [C.c_int, C.c_int, C.c_int, C.c_int, C.c_uint, C.c_uint, P]),
    ("glFinish", None, []), ("glGenBuffers", None, [C.c_int, P]), ("glBindBuffer", None, [C.c_uint, C.c_uint]),
    ("glBufferData", None, [C.c_uint, C.c_ssize_t, P, C.c_uint]),
    ("glVertexAttribPointer", None, [C.c_uint, C.c_int, C.c_uint, C.c_ubyte, C.c_int, P]),
    ("glEnableVertexAttribArray", None, [C.c_uint]), ("glBindAttribLocation", None, [C.c_uint, C.c_uint, C.c_char_p]),
    ("glActiveTexture", None, [C.c_uint]), ("glGetError", C.c_uint, []),
    ("glClearColor", None, [C.c_float] * 4), ("glClear", None, [C.c_uint]),
):
    f = getattr(gl, fn); f.restype = res; f.argtypes = args

VS = b"#version 300 es\nlayout(location=0) in vec2 p; void main(){gl_Position=vec4(p,0.,1.);}\n"
FS_ALU = b"""#version 300 es
precision highp float; out vec4 o; uniform float seed;
void main(){ vec2 p=gl_FragCoord.xy; float a=p.x*0.013+seed, b=p.y*0.017-seed, c=0.5;
 for(int i=0;i<384;i++){ a=fract(a*1.618+sin(b)*0.37+c*0.01); b=fract(b*1.414+cos(a)*0.29);
   c=fract(c+a*b+sqrt(a+0.5)*0.1); }
 o=vec4(a,b,c,1.0);}
"""
FS_MEM = b"""#version 300 es
precision highp float; out vec4 o; uniform sampler2D t; uniform float seed;
void main(){ uvec2 q=uvec2(gl_FragCoord.xy); uint h=q.x*2654435761u ^ q.y*40503u ^ uint(seed*1000.);
 vec4 acc=vec4(0.);
 for(int i=0;i<24;i++){ h=h*1664525u+1013904223u; vec2 uv=vec2(float(h>>16 & 2047u),float(h & 2047u))/2048.;
   acc+=texture(t,uv); }
 o=acc/24.;}
"""

def prog(fs):
    sh = []
    for typ, src in ((0x8B31, VS), (0x8B30, fs)):
        s = gl.glCreateShader(typ)
        buf = C.c_char_p(src); gl.glShaderSource(s, 1, C.byref(buf), None); gl.glCompileShader(s)
        ok = C.c_int(); gl.glGetShaderiv(s, 0x8B81, C.byref(ok))
        if not ok.value:
            log_buf = C.create_string_buffer(2048); gl.glGetShaderInfoLog(s, 2048, None, log_buf)
            sys.exit("shader compile failed: " + log_buf.value.decode())
        sh.append(s)
    pg = gl.glCreateProgram()
    for s in sh: gl.glAttachShader(pg, s)
    gl.glLinkProgram(pg)
    return pg

def make_fbo(w, h):
    tex = C.c_uint(); gl.glGenTextures(1, C.byref(tex)); gl.glBindTexture(0x0DE1, tex)
    gl.glTexImage2D(0x0DE1, 0, 0x8058, w, h, 0, 0x1908, 0x1401, None)  # RGBA8
    gl.glTexParameteri(0x0DE1, 0x2801, 0x2600); gl.glTexParameteri(0x0DE1, 0x2800, 0x2600)
    fb = C.c_uint(); gl.glGenFramebuffers(1, C.byref(fb)); gl.glBindFramebuffer(0x8D40, fb)
    gl.glFramebufferTexture2D(0x8D40, 0x8CE0, 0x0DE1, tex, 0)
    return fb.value

class Bench:
    def __init__(self):
        egl_init()
        vb = C.c_uint(); gl.glGenBuffers(1, C.byref(vb)); gl.glBindBuffer(0x8892, vb)
        tri = (C.c_float * 6)(-1, -1, 3, -1, -1, 3)
        gl.glBufferData(0x8892, C.sizeof(tri), C.cast(tri, P), 0x88E4)
        gl.glVertexAttribPointer(0, 2, 0x1406, 0, 0, None); gl.glEnableVertexAttribArray(0)
        self.alu = prog(FS_ALU); self.mem = prog(FS_MEM)
        # source texture (2048x2048 pseudo random) for the memory pass
        import random
        random.seed(1234)
        data = os.urandom(2048 * 2048 * 4)
        self.src = C.c_uint(); gl.glGenTextures(1, C.byref(self.src)); gl.glBindTexture(0x0DE1, self.src)
        gl.glTexImage2D(0x0DE1, 0, 0x8058, 2048, 2048, 0, 0x1908, 0x1401, data)
        gl.glTexParameteri(0x0DE1, 0x2801, 0x2600); gl.glTexParameteri(0x0DE1, 0x2800, 0x2600)
        self.fb_alu = make_fbo(512, 512); self.fb_mem = make_fbo(512, 512)
        self.out_alu = C.create_string_buffer(512 * 512 * 4)
        self.out_mem = C.create_string_buffer(512 * 512 * 4)

    def run_alu(self, seed):
        gl.glBindFramebuffer(0x8D40, self.fb_alu); gl.glViewport(0, 0, 512, 512)
        gl.glClearColor(0, 0, 0, 0); gl.glClear(0x4000)   # unwritten tiles must show, not keep old data
        gl.glUseProgram(self.alu); gl.glUniform1f(gl.glGetUniformLocation(self.alu, b"seed"), seed)
        for _ in range(ALU_DRAWS): gl.glDrawArrays(0x0004, 0, 3)
        gl.glFinish()
        gl.glReadPixels(0, 0, 512, 512, 0x1908, 0x1401, C.cast(self.out_alu, P))
        return hashlib.md5(self.out_alu.raw).hexdigest()

    def run_mem(self, seed):
        gl.glBindFramebuffer(0x8D40, self.fb_mem); gl.glViewport(0, 0, 512, 512)
        gl.glClearColor(0, 0, 0, 0); gl.glClear(0x4000)
        gl.glUseProgram(self.mem); gl.glActiveTexture(0x84C0); gl.glBindTexture(0x0DE1, self.src)
        gl.glUniform1i(gl.glGetUniformLocation(self.mem, b"t"), 0)
        gl.glUniform1f(gl.glGetUniformLocation(self.mem, b"seed"), seed)
        for _ in range(MEM_DRAWS): gl.glDrawArrays(0x0004, 0, 3)
        gl.glFinish()
        gl.glReadPixels(0, 0, 512, 512, 0x1908, 0x1401, C.cast(self.out_mem, P))
        return hashlib.md5(self.out_mem.raw).hexdigest()

def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    target = int(float(sys.argv[1]) * 1e6)
    secs = float(sys.argv[2]) if len(sys.argv) > 2 else 30.0
    b = Bench()
    seeds = [0.17, 0.53, 0.91]
    # golden at the safe clock
    log("GOLDEN at %d MHz" % (SAFE_HZ // 10**6)); pin(SAFE_HZ); time.sleep(0.5)
    golden = {s: (b.run_alu(s), b.run_mem(s)) for s in seeds}
    if any(b.run_alu(s) != golden[s][0] or b.run_mem(s) != golden[s][1] for s in seeds):
        log("ABORT: golden not repeatable at safe clock (test itself is non-deterministic)"); restore(); return 2
    # sanity: output must not be blank and must depend on the seed, else the GPU is not really rendering
    zero_alu = hashlib.md5(bytes(512 * 512 * 4)).hexdigest(); zero_mem = hashlib.md5(bytes(512 * 512 * 4)).hexdigest()
    ga = {golden[s][0] for s in seeds}; gm = {golden[s][1] for s in seeds}
    if zero_alu in ga or zero_mem in gm or len(ga) != 3 or len(gm) != 3:
        log("ABORT: readback blank or seed-independent -> GPU not executing jobs, test would be vacuous"); restore(); return 2
    t0 = time.time(); b.run_alu(seeds[0]); ta = time.time() - t0
    t0 = time.time(); b.run_mem(seeds[0]); tm_ = time.time() - t0
    log("sanity OK: 3 distinct non-blank hashes; at %d MHz alu pass %.0f ms, mem pass %.0f ms" % (SAFE_HZ // 10**6, ta * 1e3, tm_ * 1e3))
    f0 = gpu_faults()
    log("START %d MHz for %.0fs  temps=%s" % (target // 10**6, secs,
        {k: v for k, v in sorted(temps().items())}))
    base = pmic_mv(); dmax = 0
    pin(target); time.sleep(0.3)
    busy0 = gpu_busy_ns(); w0 = time.time()
    t_end = time.time() + secs; it = 0; bad_alu = bad_mem = 0; tmax = 0.0; freqs = set()
    while time.time() < t_end:
        s = seeds[it % 3]
        a = b.run_alu(s); m = b.run_mem(s); it += 1
        if a != golden[s][0]: bad_alu += 1
        if m != golden[s][1]: bad_mem += 1
        if it % 5 == 0:
            bat, drop, hot = heat_check(base); tmax = max(tmax, bat); dmax = max(dmax, drop)
            freqs.add(int(rd(DEV + "/cur_freq")) // 10**6)
            if hot:
                log("ABORT heat: battery %.1f C, PMIC sensor drop %d mV, SoC max %.1f C at %d MHz" % (bat, drop, heat_check.soc_max, target // 10**6)); restore(); return 2
    busy = (gpu_busy_ns() - busy0) / 1e9; wall = time.time() - w0
    faults = gpu_faults() - f0
    ok = (bad_alu == 0 and bad_mem == 0 and faults == 0)
    log("END   %d MHz: iters=%d alu_bad=%d mem_bad=%d gpu_faults=%d bat_max=%.1fC pmic_drop=%dmV soc_max=%.1fC cur_freq=%s it/s=%.1f gpu_busy=%.0f%% -> %s" % (
        target // 10**6, it, bad_alu, bad_mem, faults, tmax, dmax, getattr(heat_check, "soc_max", 0.0), sorted(freqs), it / wall,
        100.0 * busy / wall, "PASS" if ok else "FAIL"))
    restore()
    return 0 if ok else 1

if __name__ == "__main__":
    sys.exit(main())
