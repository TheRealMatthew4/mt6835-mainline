savedcmd_memdump.o := clang -Wp,-MMD,./.memdump.o.d -nostdinc -I$HOME/mt6835-mainline/linux/arch/arm64/include -I$HOME/mt6835-mainline/build-v619/arch/arm64/include/generated -I$HOME/mt6835-mainline/linux/include -I$HOME/mt6835-mainline/build-v619/include -I$HOME/mt6835-mainline/linux/arch/arm64/include/uapi -I$HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/uapi -I$HOME/mt6835-mainline/linux/include/uapi -I$HOME/mt6835-mainline/build-v619/include/generated/uapi -include $HOME/mt6835-mainline/linux/include/linux/compiler-version.h -include $HOME/mt6835-mainline/linux/include/linux/kconfig.h -include $HOME/mt6835-mainline/linux/include/linux/compiler_types.h -D__KERNEL__ --target=aarch64-linux-gnu -fintegrated-as -Werror=unknown-warning-option -Werror=ignored-optimization-argument -Werror=option-ignored -Werror=unused-command-line-argument -mlittle-endian -DKASAN_SHADOW_SCALE_SHIFT= -std=gnu11 -fshort-wchar -funsigned-char -fno-common -fno-PIE -fno-strict-aliasing -mgeneral-regs-only -DCONFIG_CC_HAS_K_CONSTRAINT=1 -Wno-psabi -fno-asynchronous-unwind-tables -fno-unwind-tables -mbranch-protection=pac-ret+bti -Wa,-march=armv8.5-a -DARM64_ASM_ARCH='"armv8.5-a"' -DKASAN_SHADOW_SCALE_SHIFT= -fno-delete-null-pointer-checks -O2 -fstack-protector-strong -fno-omit-frame-pointer -fno-optimize-sibling-calls -ftrivial-auto-var-init=zero -fno-stack-clash-protection -falign-functions=4 -fstrict-flex-arrays=3 -fms-extensions -fno-strict-overflow -fno-stack-check -fno-builtin-wcslen -Wall -Wextra -Wundef -Werror=implicit-function-declaration -Werror=implicit-int -Werror=return-type -Werror=strict-prototypes -Wno-format-security -Wno-trigraphs -Wno-frame-address -Wno-address-of-packed-member -Wmissing-declarations -Wmissing-prototypes -Wframe-larger-than=2048 -Wno-gnu -Wno-microsoft-anon-tag -Wno-format-overflow-non-kprintf -Wno-format-truncation-non-kprintf -Wno-default-const-init-unsafe -Wno-pointer-sign -Wcast-function-type -Wno-unterminated-string-initialization -Wimplicit-fallthrough -Werror=date-time -Werror=incompatible-pointer-types -Wenum-conversion -Wunused -Wno-unused-but-set-variable -Wno-unused-const-variable -Wno-format-overflow -Wno-override-init -Wno-pointer-to-enum-cast -Wno-tautological-constant-out-of-range-compare -Wno-unaligned-access -Wno-enum-compare-conditional -Wno-missing-field-initializers -Wno-type-limits -Wno-shift-negative-value -Wno-enum-enum-conversion -Wno-sign-compare -Wno-unused-parameter -g -fno-var-tracking -mstack-protector-guard=sysreg -mstack-protector-guard-reg=sp_el0 -mstack-protector-guard-offset=1240  -DMODULE  -DKBUILD_BASENAME='"memdump"' -DKBUILD_MODNAME='"memdump"' -D__KBUILD_MODNAME=memdump -c -o memdump.o memdump.c  

source_memdump.o := memdump.c

deps_memdump.o := \
  $HOME/mt6835-mainline/linux/include/linux/compiler-version.h \
    $(wildcard include/config/CC_VERSION_TEXT) \
  $HOME/mt6835-mainline/linux/include/linux/kconfig.h \
    $(wildcard include/config/CPU_BIG_ENDIAN) \
    $(wildcard include/config/BOOGER) \
    $(wildcard include/config/FOO) \
  $HOME/mt6835-mainline/linux/include/linux/compiler_types.h \
    $(wildcard include/config/DEBUG_INFO_BTF) \
    $(wildcard include/config/PAHOLE_HAS_BTF_TAG) \
    $(wildcard include/config/FUNCTION_ALIGNMENT) \
    $(wildcard include/config/CC_HAS_SANE_FUNCTION_ALIGNMENT) \
    $(wildcard include/config/X86_64) \
    $(wildcard include/config/ARM64) \
    $(wildcard include/config/LD_DEAD_CODE_DATA_ELIMINATION) \
    $(wildcard include/config/LTO_CLANG) \
    $(wildcard include/config/HAVE_ARCH_COMPILER_H) \
    $(wildcard include/config/CC_HAS_ASSUME) \
    $(wildcard include/config/CC_HAS_COUNTED_BY) \
    $(wildcard include/config/CC_HAS_MULTIDIMENSIONAL_NONSTRING) \
    $(wildcard include/config/UBSAN_INTEGER_WRAP) \
    $(wildcard include/config/CFI) \
    $(wildcard include/config/ARCH_USES_CFI_GENERIC_LLVM_PASS) \
    $(wildcard include/config/CC_HAS_ASM_INLINE) \
  $HOME/mt6835-mainline/linux/include/linux/compiler_attributes.h \
  $HOME/mt6835-mainline/linux/include/linux/compiler-clang.h \
    $(wildcard include/config/ARCH_USE_BUILTIN_BSWAP) \
    $(wildcard include/config/CC_HAS_TYPEOF_UNQUAL) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/compiler.h \
    $(wildcard include/config/ARM64_PTR_AUTH_KERNEL) \
    $(wildcard include/config/ARM64_PTR_AUTH) \
    $(wildcard include/config/BUILTIN_RETURN_ADDRESS_STRIPS_PAC) \
  $HOME/mt6835-mainline/linux/include/linux/debugfs.h \
    $(wildcard include/config/DEBUG_FS) \
  $HOME/mt6835-mainline/linux/include/linux/fs.h \
    $(wildcard include/config/FANOTIFY_ACCESS_PERMISSIONS) \
    $(wildcard include/config/READ_ONLY_THP_FOR_FS) \
    $(wildcard include/config/SMP) \
    $(wildcard include/config/FS_POSIX_ACL) \
    $(wildcard include/config/SECURITY) \
    $(wildcard include/config/CGROUP_WRITEBACK) \
    $(wildcard include/config/IMA) \
    $(wildcard include/config/FILE_LOCKING) \
    $(wildcard include/config/FSNOTIFY) \
    $(wildcard include/config/PREEMPTION) \
    $(wildcard include/config/EPOLL) \
    $(wildcard include/config/LOCKDEP) \
    $(wildcard include/config/COMPAT) \
    $(wildcard include/config/MMU) \
    $(wildcard include/config/FS_DAX) \
    $(wildcard include/config/SWAP) \
    $(wildcard include/config/BLOCK) \
    $(wildcard include/config/DEBUG_LOCK_ALLOC) \
    $(wildcard include/config/UNICODE) \
  $HOME/mt6835-mainline/linux/include/linux/fs/super.h \
  $HOME/mt6835-mainline/linux/include/linux/fs/super_types.h \
    $(wildcard include/config/QUOTA) \
    $(wildcard include/config/FS_ENCRYPTION) \
    $(wildcard include/config/FS_VERITY) \
  $HOME/mt6835-mainline/linux/include/linux/fs_dirent.h \
  $HOME/mt6835-mainline/linux/include/linux/stat.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/stat.h \
  $HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/uapi/asm/stat.h \
  $HOME/mt6835-mainline/linux/include/uapi/asm-generic/stat.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/uapi/asm/bitsperlong.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitsperlong.h \
    $(wildcard include/config/64BIT) \
  $HOME/mt6835-mainline/linux/include/uapi/asm-generic/bitsperlong.h \
  $HOME/mt6835-mainline/linux/include/linux/time.h \
    $(wildcard include/config/POSIX_TIMERS) \
  $HOME/mt6835-mainline/linux/include/linux/cache.h \
    $(wildcard include/config/ARCH_HAS_CACHE_LINE_SIZE) \
  $HOME/mt6835-mainline/linux/include/uapi/linux/kernel.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/sysinfo.h \
  $HOME/mt6835-mainline/linux/include/linux/types.h \
    $(wildcard include/config/HAVE_UID16) \
    $(wildcard include/config/UID16) \
    $(wildcard include/config/ARCH_DMA_ADDR_T_64BIT) \
    $(wildcard include/config/PHYS_ADDR_T_64BIT) \
    $(wildcard include/config/ARCH_32BIT_USTAT_F_TINODE) \
  $HOME/mt6835-mainline/linux/include/uapi/linux/types.h \
  $HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/uapi/asm/types.h \
  $HOME/mt6835-mainline/linux/include/uapi/asm-generic/types.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/int-ll64.h \
  $HOME/mt6835-mainline/linux/include/uapi/asm-generic/int-ll64.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/posix_types.h \
  $HOME/mt6835-mainline/linux/include/linux/stddef.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/stddef.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/uapi/asm/posix_types.h \
  $HOME/mt6835-mainline/linux/include/uapi/asm-generic/posix_types.h \
  $HOME/mt6835-mainline/linux/include/linux/const.h \
  $HOME/mt6835-mainline/linux/include/vdso/const.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/const.h \
  $HOME/mt6835-mainline/linux/include/vdso/cache.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/cache.h \
    $(wildcard include/config/KASAN_SW_TAGS) \
    $(wildcard include/config/KASAN_HW_TAGS) \
  $HOME/mt6835-mainline/linux/include/linux/bitops.h \
  $HOME/mt6835-mainline/linux/include/linux/bits.h \
  $HOME/mt6835-mainline/linux/include/vdso/bits.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/bits.h \
  $HOME/mt6835-mainline/linux/include/linux/build_bug.h \
  $HOME/mt6835-mainline/linux/include/linux/compiler.h \
    $(wildcard include/config/TRACE_BRANCH_PROFILING) \
    $(wildcard include/config/PROFILE_ALL_BRANCHES) \
    $(wildcard include/config/OBJTOOL) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/rwonce.h \
    $(wildcard include/config/LTO) \
  $HOME/mt6835-mainline/linux/include/asm-generic/rwonce.h \
  $HOME/mt6835-mainline/linux/include/linux/kasan-checks.h \
    $(wildcard include/config/KASAN_GENERIC) \
  $HOME/mt6835-mainline/linux/include/linux/kcsan-checks.h \
    $(wildcard include/config/KCSAN) \
    $(wildcard include/config/KCSAN_WEAK_MEMORY) \
    $(wildcard include/config/KCSAN_IGNORE_ATOMICS) \
  $HOME/mt6835-mainline/linux/include/linux/overflow.h \
  $HOME/mt6835-mainline/linux/include/linux/limits.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/limits.h \
  $HOME/mt6835-mainline/linux/include/vdso/limits.h \
  $HOME/mt6835-mainline/linux/include/linux/typecheck.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/generic-non-atomic.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/barrier.h \
    $(wildcard include/config/ARM64_PSEUDO_NMI) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/alternative-macros.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/cpucaps.h \
    $(wildcard include/config/ARM64_PAN) \
    $(wildcard include/config/ARM64_EPAN) \
    $(wildcard include/config/ARM64_SVE) \
    $(wildcard include/config/ARM64_SME) \
    $(wildcard include/config/ARM64_CNP) \
    $(wildcard include/config/ARM64_MTE) \
    $(wildcard include/config/ARM64_BTI) \
    $(wildcard include/config/ARM64_TLB_RANGE) \
    $(wildcard include/config/ARM64_POE) \
    $(wildcard include/config/ARM64_GCS) \
    $(wildcard include/config/ARM64_HAFT) \
    $(wildcard include/config/UNMAP_KERNEL_AT_EL0) \
    $(wildcard include/config/ARM64_ERRATUM_843419) \
    $(wildcard include/config/ARM64_ERRATUM_1742098) \
    $(wildcard include/config/ARM64_ERRATUM_2645198) \
    $(wildcard include/config/ARM64_ERRATUM_2658417) \
    $(wildcard include/config/CAVIUM_ERRATUM_23154) \
    $(wildcard include/config/NVIDIA_CARMEL_CNP_ERRATUM) \
    $(wildcard include/config/ARM64_WORKAROUND_REPEAT_TLBI) \
    $(wildcard include/config/ARM64_ERRATUM_3194386) \
    $(wildcard include/config/HW_PERF_EVENTS) \
  $HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/asm/cpucap-defs.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/insn-def.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/brk-imm.h \
  $HOME/mt6835-mainline/linux/include/linux/stringify.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/barrier.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/bitops.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/builtin-__ffs.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/builtin-ffs.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/builtin-__fls.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/builtin-fls.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/ffz.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/fls64.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/sched.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/hweight.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/arch_hweight.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/const_hweight.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/atomic.h \
  $HOME/mt6835-mainline/linux/include/linux/atomic.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/atomic.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/cmpxchg.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/lse.h \
    $(wildcard include/config/ARM64_LSE_ATOMICS) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/atomic_ll_sc.h \
    $(wildcard include/config/CC_HAS_K_CONSTRAINT) \
  $HOME/mt6835-mainline/linux/include/linux/export.h \
    $(wildcard include/config/MODVERSIONS) \
    $(wildcard include/config/GENDWARFKSYMS) \
  $HOME/mt6835-mainline/linux/include/linux/linkage.h \
    $(wildcard include/config/ARCH_USE_SYM_ANNOTATIONS) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/linkage.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/alternative.h \
    $(wildcard include/config/MODULES) \
  $HOME/mt6835-mainline/linux/include/linux/init.h \
    $(wildcard include/config/MEMORY_HOTPLUG) \
    $(wildcard include/config/HAVE_ARCH_PREL32_RELOCATIONS) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/atomic_lse.h \
  $HOME/mt6835-mainline/linux/include/linux/atomic/atomic-arch-fallback.h \
    $(wildcard include/config/GENERIC_ATOMIC64) \
  $HOME/mt6835-mainline/linux/include/linux/atomic/atomic-long.h \
  $HOME/mt6835-mainline/linux/include/linux/atomic/atomic-instrumented.h \
  $HOME/mt6835-mainline/linux/include/linux/instrumented.h \
  $HOME/mt6835-mainline/linux/include/linux/kmsan-checks.h \
    $(wildcard include/config/KMSAN) \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/instrumented-atomic.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/lock.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/instrumented-lock.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/non-atomic.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/non-instrumented-non-atomic.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/le.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/uapi/asm/byteorder.h \
  $HOME/mt6835-mainline/linux/include/linux/byteorder/little_endian.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/byteorder/little_endian.h \
  $HOME/mt6835-mainline/linux/include/linux/swab.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/swab.h \
  $HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/uapi/asm/swab.h \
  $HOME/mt6835-mainline/linux/include/uapi/asm-generic/swab.h \
  $HOME/mt6835-mainline/linux/include/linux/byteorder/generic.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/bitops/ext2-atomic-setbit.h \
  $HOME/mt6835-mainline/linux/include/linux/kasan-enabled.h \
    $(wildcard include/config/ARCH_DEFER_KASAN) \
    $(wildcard include/config/KASAN) \
  $HOME/mt6835-mainline/linux/include/linux/static_key.h \
  $HOME/mt6835-mainline/linux/include/linux/jump_label.h \
    $(wildcard include/config/JUMP_LABEL) \
    $(wildcard include/config/HAVE_ARCH_JUMP_LABEL_RELATIVE) \
  $HOME/mt6835-mainline/linux/include/linux/cleanup.h \
  $HOME/mt6835-mainline/linux/include/linux/err.h \
  $HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/uapi/asm/errno.h \
  $HOME/mt6835-mainline/linux/include/uapi/asm-generic/errno.h \
  $HOME/mt6835-mainline/linux/include/uapi/asm-generic/errno-base.h \
  $HOME/mt6835-mainline/linux/include/linux/args.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/jump_label.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/insn.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/cputype.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/sysreg.h \
    $(wildcard include/config/BROKEN_GAS_INST) \
    $(wildcard include/config/ARM64_PA_BITS_52) \
    $(wildcard include/config/ARM64_4K_PAGES) \
    $(wildcard include/config/ARM64_16K_PAGES) \
    $(wildcard include/config/ARM64_64K_PAGES) \
    $(wildcard include/config/AMPERE_ERRATUM_AC04_CPU_23) \
  $HOME/mt6835-mainline/linux/include/linux/kasan-tags.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/gpr-num.h \
  $HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/asm/sysreg-defs.h \
  $HOME/mt6835-mainline/linux/include/linux/bitfield.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/mte-def.h \
  $HOME/mt6835-mainline/linux/include/linux/math64.h \
    $(wildcard include/config/ARCH_SUPPORTS_INT128) \
  $HOME/mt6835-mainline/linux/include/linux/math.h \
  $HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/asm/div64.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/div64.h \
    $(wildcard include/config/CC_OPTIMIZE_FOR_PERFORMANCE) \
  $HOME/mt6835-mainline/linux/include/vdso/math64.h \
  $HOME/mt6835-mainline/linux/include/linux/time64.h \
  $HOME/mt6835-mainline/linux/include/vdso/time64.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/time.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/time_types.h \
  $HOME/mt6835-mainline/linux/include/linux/time32.h \
  $HOME/mt6835-mainline/linux/include/linux/timex.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/timex.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/param.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/uapi/asm/param.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/param.h \
    $(wildcard include/config/HZ) \
  $HOME/mt6835-mainline/linux/include/uapi/asm-generic/param.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/timex.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/arch_timer.h \
    $(wildcard include/config/ARM_ARCH_TIMER_OOL_WORKAROUND) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/hwcap.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/uapi/asm/hwcap.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/cpufeature.h \
    $(wildcard include/config/ARM64_SW_TTBR0_PAN) \
    $(wildcard include/config/ARM64_DEBUG_PRIORITY_MASKING) \
    $(wildcard include/config/ARM64_BTI_KERNEL) \
    $(wildcard include/config/ARM64_PA_BITS) \
    $(wildcard include/config/ARM64_HW_AFDBM) \
    $(wildcard include/config/ARM64_AMU_EXTN) \
    $(wildcard include/config/ARM64_LPA2) \
  $HOME/mt6835-mainline/linux/include/linux/bug.h \
    $(wildcard include/config/GENERIC_BUG) \
    $(wildcard include/config/PRINTK) \
    $(wildcard include/config/BUG_ON_DATA_CORRUPTION) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/bug.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/asm-bug.h \
    $(wildcard include/config/DEBUG_BUGVERBOSE) \
  $HOME/mt6835-mainline/linux/include/asm-generic/bug.h \
    $(wildcard include/config/DEBUG_BUGVERBOSE_DETAILED) \
    $(wildcard include/config/BUG) \
    $(wildcard include/config/GENERIC_BUG_RELATIVE_POINTERS) \
  $HOME/mt6835-mainline/linux/include/linux/instrumentation.h \
    $(wildcard include/config/NOINSTR_VALIDATION) \
  $HOME/mt6835-mainline/linux/include/linux/once_lite.h \
  $HOME/mt6835-mainline/linux/include/linux/panic.h \
    $(wildcard include/config/PANIC_TIMEOUT) \
  $HOME/mt6835-mainline/linux/include/linux/stdarg.h \
  $HOME/mt6835-mainline/linux/include/linux/printk.h \
    $(wildcard include/config/MESSAGE_LOGLEVEL_DEFAULT) \
    $(wildcard include/config/CONSOLE_LOGLEVEL_DEFAULT) \
    $(wildcard include/config/CONSOLE_LOGLEVEL_QUIET) \
    $(wildcard include/config/EARLY_PRINTK) \
    $(wildcard include/config/PRINTK_INDEX) \
    $(wildcard include/config/DYNAMIC_DEBUG) \
    $(wildcard include/config/DYNAMIC_DEBUG_CORE) \
  $HOME/mt6835-mainline/linux/include/linux/kern_levels.h \
  $HOME/mt6835-mainline/linux/include/linux/ratelimit_types.h \
  $HOME/mt6835-mainline/linux/include/linux/spinlock_types_raw.h \
    $(wildcard include/config/DEBUG_SPINLOCK) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/spinlock_types.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/qspinlock_types.h \
    $(wildcard include/config/NR_CPUS) \
  $HOME/mt6835-mainline/linux/include/asm-generic/qrwlock_types.h \
  $HOME/mt6835-mainline/linux/include/linux/lockdep_types.h \
    $(wildcard include/config/PROVE_RAW_LOCK_NESTING) \
    $(wildcard include/config/LOCK_STAT) \
  $HOME/mt6835-mainline/linux/include/linux/kernel.h \
    $(wildcard include/config/PREEMPT_VOLUNTARY_BUILD) \
    $(wildcard include/config/PREEMPT_DYNAMIC) \
    $(wildcard include/config/HAVE_PREEMPT_DYNAMIC_CALL) \
    $(wildcard include/config/HAVE_PREEMPT_DYNAMIC_KEY) \
    $(wildcard include/config/PREEMPT_) \
    $(wildcard include/config/DEBUG_ATOMIC_SLEEP) \
    $(wildcard include/config/PROVE_LOCKING) \
    $(wildcard include/config/TRACING) \
    $(wildcard include/config/DYNAMIC_FTRACE) \
  $HOME/mt6835-mainline/linux/include/linux/align.h \
  $HOME/mt6835-mainline/linux/include/vdso/align.h \
  $HOME/mt6835-mainline/linux/include/linux/array_size.h \
  $HOME/mt6835-mainline/linux/include/linux/container_of.h \
  $HOME/mt6835-mainline/linux/include/linux/hex.h \
  $HOME/mt6835-mainline/linux/include/linux/kstrtox.h \
  $HOME/mt6835-mainline/linux/include/linux/log2.h \
    $(wildcard include/config/ARCH_HAS_ILOG2_U32) \
    $(wildcard include/config/ARCH_HAS_ILOG2_U64) \
  $HOME/mt6835-mainline/linux/include/linux/minmax.h \
  $HOME/mt6835-mainline/linux/include/linux/sprintf.h \
  $HOME/mt6835-mainline/linux/include/linux/static_call_types.h \
    $(wildcard include/config/HAVE_STATIC_CALL) \
    $(wildcard include/config/HAVE_STATIC_CALL_INLINE) \
  $HOME/mt6835-mainline/linux/include/linux/instruction_pointer.h \
  $HOME/mt6835-mainline/linux/include/linux/util_macros.h \
    $(wildcard include/config/FOO_SUSPEND) \
  $HOME/mt6835-mainline/linux/include/linux/wordpart.h \
  $HOME/mt6835-mainline/linux/include/linux/cpumask.h \
    $(wildcard include/config/FORCE_NR_CPUS) \
    $(wildcard include/config/HOTPLUG_CPU) \
    $(wildcard include/config/DEBUG_PER_CPU_MAPS) \
    $(wildcard include/config/CPUMASK_OFFSTACK) \
  $HOME/mt6835-mainline/linux/include/linux/bitmap.h \
  $HOME/mt6835-mainline/linux/include/linux/errno.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/errno.h \
  $HOME/mt6835-mainline/linux/include/linux/find.h \
  $HOME/mt6835-mainline/linux/include/linux/string.h \
    $(wildcard include/config/BINARY_PRINTF) \
    $(wildcard include/config/FORTIFY_SOURCE) \
  $HOME/mt6835-mainline/linux/include/uapi/linux/string.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/string.h \
    $(wildcard include/config/ARCH_HAS_UACCESS_FLUSHCACHE) \
  $HOME/mt6835-mainline/linux/include/linux/bitmap-str.h \
  $HOME/mt6835-mainline/linux/include/linux/cpumask_types.h \
  $HOME/mt6835-mainline/linux/include/linux/threads.h \
    $(wildcard include/config/BASE_SMALL) \
  $HOME/mt6835-mainline/linux/include/linux/gfp_types.h \
  $HOME/mt6835-mainline/linux/include/linux/numa.h \
    $(wildcard include/config/NUMA_KEEP_MEMINFO) \
    $(wildcard include/config/NUMA) \
    $(wildcard include/config/HAVE_ARCH_NODE_DEV_GROUP) \
  $HOME/mt6835-mainline/linux/include/linux/nodemask.h \
    $(wildcard include/config/HIGHMEM) \
  $HOME/mt6835-mainline/linux/include/linux/nodemask_types.h \
    $(wildcard include/config/NODES_SHIFT) \
  $HOME/mt6835-mainline/linux/include/linux/random.h \
    $(wildcard include/config/VMGENID) \
  $HOME/mt6835-mainline/linux/include/linux/list.h \
    $(wildcard include/config/LIST_HARDENED) \
    $(wildcard include/config/DEBUG_LIST) \
  $HOME/mt6835-mainline/linux/include/linux/poison.h \
    $(wildcard include/config/ILLEGAL_POINTER_VALUE) \
  $HOME/mt6835-mainline/linux/include/uapi/linux/random.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/ioctl.h \
  $HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/uapi/asm/ioctl.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/ioctl.h \
  $HOME/mt6835-mainline/linux/include/uapi/asm-generic/ioctl.h \
  $HOME/mt6835-mainline/linux/include/linux/irqnr.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/irqnr.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/sparsemem.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/pgtable-prot.h \
    $(wildcard include/config/HAVE_ARCH_USERFAULTFD_WP) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/memory.h \
    $(wildcard include/config/ARM64_VA_BITS) \
    $(wildcard include/config/KASAN_SHADOW_OFFSET) \
    $(wildcard include/config/RANDOMIZE_BASE) \
    $(wildcard include/config/DEBUG_VIRTUAL) \
    $(wildcard include/config/EFI) \
    $(wildcard include/config/ARM_GIC_V3_ITS) \
  $HOME/mt6835-mainline/linux/include/linux/sizes.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/page-def.h \
  $HOME/mt6835-mainline/linux/include/vdso/page.h \
    $(wildcard include/config/PAGE_SHIFT) \
  $HOME/mt6835-mainline/linux/include/linux/mmdebug.h \
    $(wildcard include/config/DEBUG_VM) \
    $(wildcard include/config/DEBUG_VM_IRQSOFF) \
    $(wildcard include/config/DEBUG_VM_PGFLAGS) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/boot.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/sections.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/sections.h \
    $(wildcard include/config/HAVE_FUNCTION_DESCRIPTORS) \
  $HOME/mt6835-mainline/linux/include/asm-generic/memory_model.h \
    $(wildcard include/config/FLATMEM) \
    $(wildcard include/config/SPARSEMEM_VMEMMAP) \
    $(wildcard include/config/SPARSEMEM) \
  $HOME/mt6835-mainline/linux/include/linux/pfn.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/pgtable-hwdef.h \
    $(wildcard include/config/PGTABLE_LEVELS) \
    $(wildcard include/config/ARM64_CONT_PTE_SHIFT) \
    $(wildcard include/config/ARM64_CONT_PMD_SHIFT) \
    $(wildcard include/config/ARM64_VA_BITS_52) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/pgtable-types.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/rsi.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/rsi_cmds.h \
  $HOME/mt6835-mainline/linux/include/linux/arm-smccc.h \
    $(wildcard include/config/HAVE_ARM_SMCCC) \
    $(wildcard include/config/ARM) \
  $HOME/mt6835-mainline/linux/include/linux/uuid.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/rsi_smc.h \
  $HOME/mt6835-mainline/linux/include/linux/percpu.h \
    $(wildcard include/config/RANDOM_KMALLOC_CACHES) \
    $(wildcard include/config/PAGE_SIZE_4KB) \
    $(wildcard include/config/NEED_PER_CPU_PAGE_FIRST_CHUNK) \
    $(wildcard include/config/HAVE_SETUP_PER_CPU_AREA) \
  $HOME/mt6835-mainline/linux/include/linux/alloc_tag.h \
    $(wildcard include/config/MEM_ALLOC_PROFILING_DEBUG) \
    $(wildcard include/config/MEM_ALLOC_PROFILING) \
    $(wildcard include/config/ARCH_MODULE_NEEDS_WEAK_PER_CPU) \
    $(wildcard include/config/MEM_ALLOC_PROFILING_ENABLED_BY_DEFAULT) \
  $HOME/mt6835-mainline/linux/include/linux/codetag.h \
    $(wildcard include/config/CODE_TAGGING) \
  $HOME/mt6835-mainline/linux/include/linux/preempt.h \
    $(wildcard include/config/PREEMPT_RT) \
    $(wildcard include/config/PREEMPT_COUNT) \
    $(wildcard include/config/DEBUG_PREEMPT) \
    $(wildcard include/config/TRACE_PREEMPT_TOGGLE) \
    $(wildcard include/config/PREEMPT_NOTIFIERS) \
    $(wildcard include/config/PREEMPT_NONE) \
    $(wildcard include/config/PREEMPT_VOLUNTARY) \
    $(wildcard include/config/PREEMPT) \
    $(wildcard include/config/PREEMPT_LAZY) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/preempt.h \
  $HOME/mt6835-mainline/linux/include/linux/thread_info.h \
    $(wildcard include/config/THREAD_INFO_IN_TASK) \
    $(wildcard include/config/GENERIC_ENTRY) \
    $(wildcard include/config/ARCH_HAS_PREEMPT_LAZY) \
    $(wildcard include/config/HAVE_ARCH_WITHIN_STACK_FRAMES) \
    $(wildcard include/config/SH) \
  $HOME/mt6835-mainline/linux/include/linux/restart_block.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/current.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/thread_info.h \
    $(wildcard include/config/SHADOW_CALL_STACK) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/stack_pointer.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/percpu.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/percpu.h \
  $HOME/mt6835-mainline/linux/include/linux/percpu-defs.h \
    $(wildcard include/config/DEBUG_FORCE_WEAK_PER_CPU) \
    $(wildcard include/config/AMD_MEM_ENCRYPT) \
  $HOME/mt6835-mainline/linux/include/linux/smp.h \
    $(wildcard include/config/UP_LATE_INIT) \
    $(wildcard include/config/CSD_LOCK_WAIT_DEBUG) \
  $HOME/mt6835-mainline/linux/include/linux/smp_types.h \
  $HOME/mt6835-mainline/linux/include/linux/llist.h \
    $(wildcard include/config/ARCH_HAVE_NMI_SAFE_CMPXCHG) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/smp.h \
    $(wildcard include/config/ARM64_ACPI_PARKING_PROTOCOL) \
  $HOME/mt6835-mainline/linux/include/linux/irqflags.h \
    $(wildcard include/config/TRACE_IRQFLAGS) \
    $(wildcard include/config/IRQSOFF_TRACER) \
    $(wildcard include/config/PREEMPT_TRACER) \
    $(wildcard include/config/DEBUG_IRQFLAGS) \
    $(wildcard include/config/TRACE_IRQFLAGS_SUPPORT) \
  $HOME/mt6835-mainline/linux/include/linux/irqflags_types.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/irqflags.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/ptrace.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/uapi/asm/ptrace.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/uapi/asm/sve_context.h \
  $HOME/mt6835-mainline/linux/include/linux/irqchip/arm-gic-v3-prio.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/stacktrace/frame.h \
  $HOME/mt6835-mainline/linux/include/linux/sched.h \
    $(wildcard include/config/VIRT_CPU_ACCOUNTING_NATIVE) \
    $(wildcard include/config/SCHED_INFO) \
    $(wildcard include/config/SCHEDSTATS) \
    $(wildcard include/config/SCHED_CORE) \
    $(wildcard include/config/FAIR_GROUP_SCHED) \
    $(wildcard include/config/RT_GROUP_SCHED) \
    $(wildcard include/config/RT_MUTEXES) \
    $(wildcard include/config/UCLAMP_TASK) \
    $(wildcard include/config/UCLAMP_BUCKETS_COUNT) \
    $(wildcard include/config/KMAP_LOCAL) \
    $(wildcard include/config/SCHED_CLASS_EXT) \
    $(wildcard include/config/CGROUP_SCHED) \
    $(wildcard include/config/CFS_BANDWIDTH) \
    $(wildcard include/config/BLK_DEV_IO_TRACE) \
    $(wildcard include/config/PREEMPT_RCU) \
    $(wildcard include/config/TASKS_RCU) \
    $(wildcard include/config/TASKS_TRACE_RCU) \
    $(wildcard include/config/MEMCG_V1) \
    $(wildcard include/config/LRU_GEN) \
    $(wildcard include/config/COMPAT_BRK) \
    $(wildcard include/config/CGROUPS) \
    $(wildcard include/config/BLK_CGROUP) \
    $(wildcard include/config/PSI) \
    $(wildcard include/config/PAGE_OWNER) \
    $(wildcard include/config/EVENTFD) \
    $(wildcard include/config/ARCH_HAS_CPU_PASID) \
    $(wildcard include/config/X86_BUS_LOCK_DETECT) \
    $(wildcard include/config/TASK_DELAY_ACCT) \
    $(wildcard include/config/STACKPROTECTOR) \
    $(wildcard include/config/ARCH_HAS_SCALED_CPUTIME) \
    $(wildcard include/config/VIRT_CPU_ACCOUNTING_GEN) \
    $(wildcard include/config/NO_HZ_FULL) \
    $(wildcard include/config/POSIX_CPUTIMERS) \
    $(wildcard include/config/POSIX_CPU_TIMERS_TASK_WORK) \
    $(wildcard include/config/KEYS) \
    $(wildcard include/config/SYSVIPC) \
    $(wildcard include/config/DETECT_HUNG_TASK) \
    $(wildcard include/config/IO_URING) \
    $(wildcard include/config/AUDIT) \
    $(wildcard include/config/AUDITSYSCALL) \
    $(wildcard include/config/DETECT_HUNG_TASK_BLOCKER) \
    $(wildcard include/config/UBSAN) \
    $(wildcard include/config/UBSAN_TRAP) \
    $(wildcard include/config/COMPACTION) \
    $(wildcard include/config/TASK_XACCT) \
    $(wildcard include/config/CPUSETS) \
    $(wildcard include/config/X86_CPU_RESCTRL) \
    $(wildcard include/config/FUTEX) \
    $(wildcard include/config/PERF_EVENTS) \
    $(wildcard include/config/NUMA_BALANCING) \
    $(wildcard include/config/FAULT_INJECTION) \
    $(wildcard include/config/LATENCYTOP) \
    $(wildcard include/config/KUNIT) \
    $(wildcard include/config/FUNCTION_GRAPH_TRACER) \
    $(wildcard include/config/KCOV) \
    $(wildcard include/config/MEMCG) \
    $(wildcard include/config/UPROBES) \
    $(wildcard include/config/BCACHE) \
    $(wildcard include/config/VMAP_STACK) \
    $(wildcard include/config/LIVEPATCH) \
    $(wildcard include/config/BPF_SYSCALL) \
    $(wildcard include/config/KSTACK_ERASE) \
    $(wildcard include/config/KSTACK_ERASE_METRICS) \
    $(wildcard include/config/X86_MCE) \
    $(wildcard include/config/KRETPROBES) \
    $(wildcard include/config/RETHOOK) \
    $(wildcard include/config/ARCH_HAS_PARANOID_L1D_FLUSH) \
    $(wildcard include/config/RV) \
    $(wildcard include/config/RV_PER_TASK_MONITORS) \
    $(wildcard include/config/USER_EVENTS) \
    $(wildcard include/config/UNWIND_USER) \
    $(wildcard include/config/SCHED_PROXY_EXEC) \
    $(wildcard include/config/SCHED_MM_CID) \
  $HOME/mt6835-mainline/linux/include/uapi/linux/sched.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/processor.h \
    $(wildcard include/config/KUSER_HELPERS) \
    $(wildcard include/config/ARM64_FORCE_52BIT) \
    $(wildcard include/config/HAVE_HW_BREAKPOINT) \
    $(wildcard include/config/ARM64_TAGGED_ADDR_ABI) \
  $HOME/mt6835-mainline/linux/include/vdso/processor.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/vdso/processor.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/hw_breakpoint.h \
    $(wildcard include/config/CPU_PM) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/virt.h \
    $(wildcard include/config/KVM) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/kasan.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/mte-kasan.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/pointer_auth.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/prctl.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/spectre.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/fpsimd.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/uapi/asm/sigcontext.h \
  $HOME/mt6835-mainline/linux/include/linux/pid_types.h \
  $HOME/mt6835-mainline/linux/include/linux/sem_types.h \
  $HOME/mt6835-mainline/linux/include/linux/shm.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/page.h \
  $HOME/mt6835-mainline/linux/include/linux/personality.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/personality.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/getorder.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/shmparam.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/shmparam.h \
  $HOME/mt6835-mainline/linux/include/linux/kmsan_types.h \
  $HOME/mt6835-mainline/linux/include/linux/mutex_types.h \
    $(wildcard include/config/MUTEX_SPIN_ON_OWNER) \
    $(wildcard include/config/DEBUG_MUTEXES) \
  $HOME/mt6835-mainline/linux/include/linux/osq_lock.h \
  $HOME/mt6835-mainline/linux/include/linux/spinlock_types.h \
  $HOME/mt6835-mainline/linux/include/linux/rwlock_types.h \
  $HOME/mt6835-mainline/linux/include/linux/plist_types.h \
  $HOME/mt6835-mainline/linux/include/linux/hrtimer_types.h \
  $HOME/mt6835-mainline/linux/include/linux/timerqueue_types.h \
  $HOME/mt6835-mainline/linux/include/linux/rbtree_types.h \
  $HOME/mt6835-mainline/linux/include/linux/timer_types.h \
  $HOME/mt6835-mainline/linux/include/linux/seccomp_types.h \
    $(wildcard include/config/SECCOMP) \
  $HOME/mt6835-mainline/linux/include/linux/refcount_types.h \
  $HOME/mt6835-mainline/linux/include/linux/resource.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/resource.h \
  $HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/uapi/asm/resource.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/resource.h \
  $HOME/mt6835-mainline/linux/include/uapi/asm-generic/resource.h \
  $HOME/mt6835-mainline/linux/include/linux/latencytop.h \
  $HOME/mt6835-mainline/linux/include/linux/sched/prio.h \
  $HOME/mt6835-mainline/linux/include/linux/sched/types.h \
  $HOME/mt6835-mainline/linux/include/linux/signal_types.h \
    $(wildcard include/config/OLD_SIGACTION) \
  $HOME/mt6835-mainline/linux/include/uapi/linux/signal.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/signal.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/uapi/asm/signal.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/signal.h \
  $HOME/mt6835-mainline/linux/include/uapi/asm-generic/signal.h \
  $HOME/mt6835-mainline/linux/include/uapi/asm-generic/signal-defs.h \
  $HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/uapi/asm/siginfo.h \
  $HOME/mt6835-mainline/linux/include/uapi/asm-generic/siginfo.h \
  $HOME/mt6835-mainline/linux/include/linux/spinlock.h \
  $HOME/mt6835-mainline/linux/include/linux/bottom_half.h \
  $HOME/mt6835-mainline/linux/include/linux/lockdep.h \
    $(wildcard include/config/DEBUG_LOCKING_API_SELFTESTS) \
  $HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/asm/mmiowb.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/mmiowb.h \
    $(wildcard include/config/MMIOWB) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/spinlock.h \
  $HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/asm/qspinlock.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/qspinlock.h \
  $HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/asm/qrwlock.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/qrwlock.h \
  $HOME/mt6835-mainline/linux/include/linux/rwlock.h \
  $HOME/mt6835-mainline/linux/include/linux/spinlock_api_smp.h \
    $(wildcard include/config/INLINE_SPIN_LOCK) \
    $(wildcard include/config/INLINE_SPIN_LOCK_BH) \
    $(wildcard include/config/INLINE_SPIN_LOCK_IRQ) \
    $(wildcard include/config/INLINE_SPIN_LOCK_IRQSAVE) \
    $(wildcard include/config/INLINE_SPIN_TRYLOCK) \
    $(wildcard include/config/INLINE_SPIN_TRYLOCK_BH) \
    $(wildcard include/config/UNINLINE_SPIN_UNLOCK) \
    $(wildcard include/config/INLINE_SPIN_UNLOCK_BH) \
    $(wildcard include/config/INLINE_SPIN_UNLOCK_IRQ) \
    $(wildcard include/config/INLINE_SPIN_UNLOCK_IRQRESTORE) \
    $(wildcard include/config/GENERIC_LOCKBREAK) \
  $HOME/mt6835-mainline/linux/include/linux/rwlock_api_smp.h \
    $(wildcard include/config/INLINE_READ_LOCK) \
    $(wildcard include/config/INLINE_WRITE_LOCK) \
    $(wildcard include/config/INLINE_READ_LOCK_BH) \
    $(wildcard include/config/INLINE_WRITE_LOCK_BH) \
    $(wildcard include/config/INLINE_READ_LOCK_IRQ) \
    $(wildcard include/config/INLINE_WRITE_LOCK_IRQ) \
    $(wildcard include/config/INLINE_READ_LOCK_IRQSAVE) \
    $(wildcard include/config/INLINE_WRITE_LOCK_IRQSAVE) \
    $(wildcard include/config/INLINE_READ_TRYLOCK) \
    $(wildcard include/config/INLINE_WRITE_TRYLOCK) \
    $(wildcard include/config/INLINE_READ_UNLOCK) \
    $(wildcard include/config/INLINE_WRITE_UNLOCK) \
    $(wildcard include/config/INLINE_READ_UNLOCK_BH) \
    $(wildcard include/config/INLINE_WRITE_UNLOCK_BH) \
    $(wildcard include/config/INLINE_READ_UNLOCK_IRQ) \
    $(wildcard include/config/INLINE_WRITE_UNLOCK_IRQ) \
    $(wildcard include/config/INLINE_READ_UNLOCK_IRQRESTORE) \
    $(wildcard include/config/INLINE_WRITE_UNLOCK_IRQRESTORE) \
  $HOME/mt6835-mainline/linux/include/linux/syscall_user_dispatch_types.h \
  $HOME/mt6835-mainline/linux/include/linux/mm_types_task.h \
    $(wildcard include/config/ARCH_WANT_BATCHED_UNMAP_TLB_FLUSH) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/tlbbatch.h \
  $HOME/mt6835-mainline/linux/include/linux/netdevice_xmit.h \
    $(wildcard include/config/NET_ACT_MIRRED) \
    $(wildcard include/config/NET_EGRESS) \
    $(wildcard include/config/NF_DUP_NETDEV) \
  $HOME/mt6835-mainline/linux/include/linux/task_io_accounting.h \
    $(wildcard include/config/TASK_IO_ACCOUNTING) \
  $HOME/mt6835-mainline/linux/include/linux/posix-timers_types.h \
  $HOME/mt6835-mainline/linux/include/linux/rseq_types.h \
    $(wildcard include/config/RSEQ) \
  $HOME/mt6835-mainline/linux/include/linux/irq_work_types.h \
  $HOME/mt6835-mainline/linux/include/linux/workqueue_types.h \
  $HOME/mt6835-mainline/linux/include/linux/seqlock_types.h \
  $HOME/mt6835-mainline/linux/include/linux/kcsan.h \
  $HOME/mt6835-mainline/linux/include/linux/rv.h \
    $(wildcard include/config/RV_LTL_MONITOR) \
    $(wildcard include/config/RV_REACTORS) \
  $HOME/mt6835-mainline/linux/include/linux/uidgid_types.h \
  $HOME/mt6835-mainline/linux/include/linux/tracepoint-defs.h \
    $(wildcard include/config/TRACEPOINTS) \
  $HOME/mt6835-mainline/linux/include/linux/unwind_deferred_types.h \
  $HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/asm/kmap_size.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/kmap_size.h \
    $(wildcard include/config/DEBUG_KMAP_LOCAL) \
  $HOME/mt6835-mainline/build-v619/include/generated/rq-offsets.h \
  $HOME/mt6835-mainline/linux/include/linux/sched/ext.h \
    $(wildcard include/config/EXT_GROUP_SCHED) \
  $HOME/mt6835-mainline/linux/include/clocksource/arm_arch_timer.h \
    $(wildcard include/config/ARM_ARCH_TIMER) \
  $HOME/mt6835-mainline/linux/include/linux/timecounter.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/timex.h \
  $HOME/mt6835-mainline/linux/include/vdso/time32.h \
  $HOME/mt6835-mainline/linux/include/vdso/time.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/compat.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/compat.h \
    $(wildcard include/config/COMPAT_FOR_U64_ALIGNMENT) \
  $HOME/mt6835-mainline/linux/include/linux/sched/task_stack.h \
    $(wildcard include/config/STACK_GROWSUP) \
    $(wildcard include/config/DEBUG_STACK_USAGE) \
  $HOME/mt6835-mainline/linux/include/uapi/linux/magic.h \
  $HOME/mt6835-mainline/linux/include/linux/refcount.h \
  $HOME/mt6835-mainline/linux/include/linux/kasan.h \
    $(wildcard include/config/KASAN_STACK) \
    $(wildcard include/config/KASAN_VMALLOC) \
  $HOME/mt6835-mainline/linux/include/uapi/linux/stat.h \
  $HOME/mt6835-mainline/linux/include/linux/uidgid.h \
    $(wildcard include/config/MULTIUSER) \
    $(wildcard include/config/USER_NS) \
  $HOME/mt6835-mainline/linux/include/linux/highuid.h \
  $HOME/mt6835-mainline/linux/include/linux/errseq.h \
  $HOME/mt6835-mainline/linux/include/linux/list_lru.h \
  $HOME/mt6835-mainline/linux/include/linux/shrinker.h \
    $(wildcard include/config/SHRINKER_DEBUG) \
  $HOME/mt6835-mainline/linux/include/linux/completion.h \
  $HOME/mt6835-mainline/linux/include/linux/swait.h \
  $HOME/mt6835-mainline/linux/include/linux/wait.h \
  $HOME/mt6835-mainline/linux/include/linux/xarray.h \
    $(wildcard include/config/XARRAY_MULTI) \
  $HOME/mt6835-mainline/linux/include/linux/gfp.h \
    $(wildcard include/config/ZONE_DMA) \
    $(wildcard include/config/ZONE_DMA32) \
    $(wildcard include/config/ZONE_DEVICE) \
    $(wildcard include/config/CONTIG_ALLOC) \
  $HOME/mt6835-mainline/linux/include/linux/mmzone.h \
    $(wildcard include/config/ARCH_FORCE_MAX_ORDER) \
    $(wildcard include/config/PAGE_BLOCK_MAX_ORDER) \
    $(wildcard include/config/CMA) \
    $(wildcard include/config/MEMORY_ISOLATION) \
    $(wildcard include/config/ZSMALLOC) \
    $(wildcard include/config/UNACCEPTED_MEMORY) \
    $(wildcard include/config/IOMMU_SUPPORT) \
    $(wildcard include/config/HUGETLB_PAGE) \
    $(wildcard include/config/TRANSPARENT_HUGEPAGE) \
    $(wildcard include/config/LRU_GEN_STATS) \
    $(wildcard include/config/LRU_GEN_WALKS_MMU) \
    $(wildcard include/config/MEMORY_FAILURE) \
    $(wildcard include/config/PAGE_EXTENSION) \
    $(wildcard include/config/DEFERRED_STRUCT_PAGE_INIT) \
    $(wildcard include/config/HAVE_MEMORYLESS_NODES) \
    $(wildcard include/config/SPARSEMEM_EXTREME) \
    $(wildcard include/config/SPARSEMEM_VMEMMAP_PREINIT) \
    $(wildcard include/config/HAVE_ARCH_PFN_VALID) \
  $HOME/mt6835-mainline/linux/include/linux/list_nulls.h \
  $HOME/mt6835-mainline/linux/include/linux/seqlock.h \
    $(wildcard include/config/CC_IS_GCC) \
    $(wildcard include/config/GCC_VERSION) \
  $HOME/mt6835-mainline/linux/include/linux/mutex.h \
  $HOME/mt6835-mainline/linux/include/linux/debug_locks.h \
  $HOME/mt6835-mainline/linux/include/linux/pageblock-flags.h \
    $(wildcard include/config/HUGETLB_PAGE_SIZE_VARIABLE) \
  $HOME/mt6835-mainline/linux/include/linux/page-flags-layout.h \
  $HOME/mt6835-mainline/build-v619/include/generated/bounds.h \
  $HOME/mt6835-mainline/linux/include/linux/mm_types.h \
    $(wildcard include/config/HAVE_ALIGNED_STRUCT_PAGE) \
    $(wildcard include/config/SLAB_OBJ_EXT) \
    $(wildcard include/config/HUGETLB_PMD_PAGE_TABLE_SHARING) \
    $(wildcard include/config/SLAB_FREELIST_HARDENED) \
    $(wildcard include/config/USERFAULTFD) \
    $(wildcard include/config/ANON_VMA_NAME) \
    $(wildcard include/config/PER_VMA_LOCK) \
    $(wildcard include/config/HAVE_ARCH_COMPAT_MMAP_BASES) \
    $(wildcard include/config/MEMBARRIER) \
    $(wildcard include/config/FUTEX_PRIVATE_HASH) \
    $(wildcard include/config/ARCH_HAS_ELF_CORE_EFLAGS) \
    $(wildcard include/config/AIO) \
    $(wildcard include/config/MMU_NOTIFIER) \
    $(wildcard include/config/SPLIT_PMD_PTLOCKS) \
    $(wildcard include/config/IOMMU_MM_DATA) \
    $(wildcard include/config/KSM) \
    $(wildcard include/config/MM_ID) \
    $(wildcard include/config/CORE_DUMP_DEFAULT_ELF_HEADERS) \
  $HOME/mt6835-mainline/linux/include/linux/auxvec.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/auxvec.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/uapi/asm/auxvec.h \
  $HOME/mt6835-mainline/linux/include/linux/kref.h \
  $HOME/mt6835-mainline/linux/include/linux/rbtree.h \
  $HOME/mt6835-mainline/linux/include/linux/rcupdate.h \
    $(wildcard include/config/TINY_RCU) \
    $(wildcard include/config/RCU_STRICT_GRACE_PERIOD) \
    $(wildcard include/config/RCU_LAZY) \
    $(wildcard include/config/RCU_STALL_COMMON) \
    $(wildcard include/config/VIRT_XFER_TO_GUEST_WORK) \
    $(wildcard include/config/RCU_NOCB_CPU) \
    $(wildcard include/config/TASKS_RCU_GENERIC) \
    $(wildcard include/config/TASKS_RUDE_RCU) \
    $(wildcard include/config/TREE_RCU) \
    $(wildcard include/config/DEBUG_OBJECTS_RCU_HEAD) \
    $(wildcard include/config/PROVE_RCU) \
    $(wildcard include/config/ARCH_WEAK_RELEASE_ACQUIRE) \
  $HOME/mt6835-mainline/linux/include/linux/context_tracking_irq.h \
    $(wildcard include/config/CONTEXT_TRACKING_IDLE) \
  $HOME/mt6835-mainline/linux/include/linux/rcutree.h \
  $HOME/mt6835-mainline/linux/include/linux/maple_tree.h \
    $(wildcard include/config/MAPLE_RCU_DISABLED) \
    $(wildcard include/config/DEBUG_MAPLE_TREE) \
  $HOME/mt6835-mainline/linux/include/linux/rwsem.h \
    $(wildcard include/config/RWSEM_SPIN_ON_OWNER) \
    $(wildcard include/config/DEBUG_RWSEMS) \
  $HOME/mt6835-mainline/linux/include/linux/uprobes.h \
  $HOME/mt6835-mainline/linux/include/linux/timer.h \
    $(wildcard include/config/DEBUG_OBJECTS_TIMERS) \
    $(wildcard include/config/NO_HZ_COMMON) \
  $HOME/mt6835-mainline/linux/include/linux/ktime.h \
  $HOME/mt6835-mainline/linux/include/linux/jiffies.h \
  $HOME/mt6835-mainline/linux/include/vdso/jiffies.h \
  $HOME/mt6835-mainline/build-v619/include/generated/timeconst.h \
  $HOME/mt6835-mainline/linux/include/vdso/ktime.h \
  $HOME/mt6835-mainline/linux/include/linux/timekeeping.h \
    $(wildcard include/config/POSIX_AUX_CLOCKS) \
    $(wildcard include/config/GENERIC_CMOS_UPDATE) \
  $HOME/mt6835-mainline/linux/include/linux/clocksource_ids.h \
  $HOME/mt6835-mainline/linux/include/linux/debugobjects.h \
    $(wildcard include/config/DEBUG_OBJECTS) \
    $(wildcard include/config/DEBUG_OBJECTS_FREE) \
  $HOME/mt6835-mainline/linux/include/linux/workqueue.h \
    $(wildcard include/config/DEBUG_OBJECTS_WORK) \
    $(wildcard include/config/FREEZER) \
    $(wildcard include/config/SYSFS) \
    $(wildcard include/config/WQ_WATCHDOG) \
  $HOME/mt6835-mainline/linux/include/linux/percpu_counter.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/mmu.h \
    $(wildcard include/config/ARM64_E0PD) \
  $HOME/mt6835-mainline/linux/include/linux/page-flags.h \
    $(wildcard include/config/PAGE_IDLE_FLAG) \
    $(wildcard include/config/ARCH_USES_PG_ARCH_2) \
    $(wildcard include/config/ARCH_USES_PG_ARCH_3) \
    $(wildcard include/config/MIGRATION) \
    $(wildcard include/config/HUGETLB_PAGE_OPTIMIZE_VMEMMAP) \
    $(wildcard include/config/DEBUG_KMAP_LOCAL_FORCE_MAP) \
  $HOME/mt6835-mainline/linux/include/linux/local_lock.h \
  $HOME/mt6835-mainline/linux/include/linux/local_lock_internal.h \
  $HOME/mt6835-mainline/linux/include/linux/zswap.h \
    $(wildcard include/config/ZSWAP) \
  $HOME/mt6835-mainline/linux/include/linux/memory_hotplug.h \
    $(wildcard include/config/ARCH_HAS_ADD_PAGES) \
    $(wildcard include/config/MEMORY_HOTREMOVE) \
  $HOME/mt6835-mainline/linux/include/linux/notifier.h \
    $(wildcard include/config/TREE_SRCU) \
  $HOME/mt6835-mainline/linux/include/linux/srcu.h \
    $(wildcard include/config/TINY_SRCU) \
    $(wildcard include/config/NEED_SRCU_NMI_SAFE) \
  $HOME/mt6835-mainline/linux/include/linux/rcu_segcblist.h \
  $HOME/mt6835-mainline/linux/include/linux/srcutree.h \
  $HOME/mt6835-mainline/linux/include/linux/rcu_node_tree.h \
    $(wildcard include/config/RCU_FANOUT) \
    $(wildcard include/config/RCU_FANOUT_LEAF) \
  $HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/asm/mmzone.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/mmzone.h \
  $HOME/mt6835-mainline/linux/include/linux/topology.h \
    $(wildcard include/config/USE_PERCPU_NUMA_NODE_ID) \
    $(wildcard include/config/SCHED_SMT) \
    $(wildcard include/config/GENERIC_ARCH_TOPOLOGY) \
  $HOME/mt6835-mainline/linux/include/linux/arch_topology.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/topology.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/numa.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/numa.h \
    $(wildcard include/config/NUMA_EMU) \
  $HOME/mt6835-mainline/linux/include/asm-generic/topology.h \
  $HOME/mt6835-mainline/linux/include/linux/sched/mm.h \
    $(wildcard include/config/MMU_LAZY_TLB_REFCOUNT) \
    $(wildcard include/config/ARCH_HAS_MEMBARRIER_CALLBACKS) \
    $(wildcard include/config/ARCH_HAS_SYNC_CORE_BEFORE_USERMODE) \
  $HOME/mt6835-mainline/linux/include/linux/sync_core.h \
    $(wildcard include/config/ARCH_HAS_PREPARE_SYNC_CORE_CMD) \
  $HOME/mt6835-mainline/linux/include/linux/sched/coredump.h \
  $HOME/mt6835-mainline/linux/include/linux/list_bl.h \
  $HOME/mt6835-mainline/linux/include/linux/bit_spinlock.h \
  $HOME/mt6835-mainline/linux/include/linux/percpu-rwsem.h \
  $HOME/mt6835-mainline/linux/include/linux/rcuwait.h \
  $HOME/mt6835-mainline/linux/include/linux/sched/signal.h \
    $(wildcard include/config/SCHED_AUTOGROUP) \
    $(wildcard include/config/BSD_PROCESS_ACCT) \
    $(wildcard include/config/TASKSTATS) \
  $HOME/mt6835-mainline/linux/include/linux/rculist.h \
    $(wildcard include/config/PROVE_RCU_LIST) \
  $HOME/mt6835-mainline/linux/include/linux/signal.h \
    $(wildcard include/config/DYNAMIC_SIGFRAME) \
    $(wildcard include/config/PROC_FS) \
  $HOME/mt6835-mainline/linux/include/linux/sched/jobctl.h \
  $HOME/mt6835-mainline/linux/include/linux/sched/task.h \
    $(wildcard include/config/HAVE_EXIT_THREAD) \
    $(wildcard include/config/ARCH_WANTS_DYNAMIC_TASK_STRUCT) \
    $(wildcard include/config/HAVE_ARCH_THREAD_STRUCT_WHITELIST) \
  $HOME/mt6835-mainline/linux/include/linux/uaccess.h \
    $(wildcard include/config/ARCH_HAS_SUBPAGE_FAULTS) \
    $(wildcard include/config/HARDENED_USERCOPY) \
  $HOME/mt6835-mainline/linux/include/linux/fault-inject-usercopy.h \
    $(wildcard include/config/FAULT_INJECTION_USERCOPY) \
  $HOME/mt6835-mainline/linux/include/linux/nospec.h \
  $HOME/mt6835-mainline/linux/include/linux/ucopysize.h \
    $(wildcard include/config/HARDENED_USERCOPY_DEFAULT_ON) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/uaccess.h \
    $(wildcard include/config/CC_HAS_ASM_GOTO_OUTPUT) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/kernel-pgtable.h \
    $(wildcard include/config/RELOCATABLE) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/asm-extable.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/mte.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/extable.h \
    $(wildcard include/config/BPF_JIT) \
  $HOME/mt6835-mainline/linux/include/asm-generic/access_ok.h \
    $(wildcard include/config/ALTERNATE_USER_ADDRESS_SPACE) \
  $HOME/mt6835-mainline/linux/include/linux/cred.h \
  $HOME/mt6835-mainline/linux/include/linux/capability.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/capability.h \
  $HOME/mt6835-mainline/linux/include/linux/key.h \
    $(wildcard include/config/KEY_NOTIFICATIONS) \
    $(wildcard include/config/NET) \
  $HOME/mt6835-mainline/linux/include/linux/sysctl.h \
    $(wildcard include/config/SYSCTL) \
  $HOME/mt6835-mainline/linux/include/uapi/linux/sysctl.h \
  $HOME/mt6835-mainline/linux/include/linux/assoc_array.h \
    $(wildcard include/config/ASSOCIATIVE_ARRAY) \
  $HOME/mt6835-mainline/linux/include/linux/sched/user.h \
    $(wildcard include/config/VFIO_PCI_ZDEV_KVM) \
    $(wildcard include/config/IOMMUFD) \
    $(wildcard include/config/WATCH_QUEUE) \
  $HOME/mt6835-mainline/linux/include/linux/ratelimit.h \
  $HOME/mt6835-mainline/linux/include/linux/pid.h \
  $HOME/mt6835-mainline/linux/include/linux/posix-timers.h \
  $HOME/mt6835-mainline/linux/include/linux/alarmtimer.h \
    $(wildcard include/config/RTC_CLASS) \
  $HOME/mt6835-mainline/linux/include/linux/hrtimer.h \
    $(wildcard include/config/HIGH_RES_TIMERS) \
    $(wildcard include/config/TIME_LOW_RES) \
    $(wildcard include/config/TIMERFD) \
  $HOME/mt6835-mainline/linux/include/linux/hrtimer_defs.h \
  $HOME/mt6835-mainline/linux/include/linux/timerqueue.h \
  $HOME/mt6835-mainline/linux/include/linux/rcuref.h \
  $HOME/mt6835-mainline/linux/include/linux/rcu_sync.h \
  $HOME/mt6835-mainline/linux/include/linux/quota.h \
    $(wildcard include/config/QUOTA_NETLINK_INTERFACE) \
  $HOME/mt6835-mainline/linux/include/uapi/linux/dqblk_xfs.h \
  $HOME/mt6835-mainline/linux/include/linux/dqblk_v1.h \
  $HOME/mt6835-mainline/linux/include/linux/dqblk_v2.h \
  $HOME/mt6835-mainline/linux/include/linux/dqblk_qtree.h \
  $HOME/mt6835-mainline/linux/include/linux/projid.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/quota.h \
  $HOME/mt6835-mainline/linux/include/linux/unicode.h \
  $HOME/mt6835-mainline/linux/include/linux/dcache.h \
  $HOME/mt6835-mainline/linux/include/linux/rculist_bl.h \
  $HOME/mt6835-mainline/linux/include/linux/lockref.h \
    $(wildcard include/config/ARCH_USE_CMPXCHG_LOCKREF) \
  $HOME/mt6835-mainline/linux/include/linux/stringhash.h \
    $(wildcard include/config/DCACHE_WORD_ACCESS) \
  $HOME/mt6835-mainline/linux/include/linux/hash.h \
    $(wildcard include/config/HAVE_ARCH_HASH) \
  $HOME/mt6835-mainline/linux/include/linux/vfsdebug.h \
    $(wildcard include/config/DEBUG_VFS) \
  $HOME/mt6835-mainline/linux/include/linux/wait_bit.h \
  $HOME/mt6835-mainline/linux/include/linux/kdev_t.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/kdev_t.h \
  $HOME/mt6835-mainline/linux/include/linux/path.h \
  $HOME/mt6835-mainline/linux/include/linux/radix-tree.h \
  $HOME/mt6835-mainline/linux/include/linux/semaphore.h \
  $HOME/mt6835-mainline/linux/include/linux/fcntl.h \
    $(wildcard include/config/ARCH_32BIT_OFF_T) \
  $HOME/mt6835-mainline/linux/include/uapi/linux/fcntl.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/uapi/asm/fcntl.h \
  $HOME/mt6835-mainline/linux/include/uapi/asm-generic/fcntl.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/openat2.h \
  $HOME/mt6835-mainline/linux/include/linux/migrate_mode.h \
  $HOME/mt6835-mainline/linux/include/linux/delayed_call.h \
  $HOME/mt6835-mainline/linux/include/linux/ioprio.h \
  $HOME/mt6835-mainline/linux/include/linux/sched/rt.h \
  $HOME/mt6835-mainline/linux/include/linux/iocontext.h \
    $(wildcard include/config/BLK_ICQ) \
  $HOME/mt6835-mainline/linux/include/uapi/linux/ioprio.h \
  $HOME/mt6835-mainline/linux/include/linux/mount.h \
  $HOME/mt6835-mainline/linux/include/linux/mnt_idmapping.h \
  $HOME/mt6835-mainline/linux/include/linux/slab.h \
    $(wildcard include/config/FAILSLAB) \
    $(wildcard include/config/KFENCE) \
    $(wildcard include/config/SLUB_TINY) \
    $(wildcard include/config/SLUB_DEBUG) \
    $(wildcard include/config/SLAB_BUCKETS) \
    $(wildcard include/config/KVFREE_RCU_BATCHED) \
  $HOME/mt6835-mainline/linux/include/linux/percpu-refcount.h \
  $HOME/mt6835-mainline/linux/include/linux/rw_hint.h \
  $HOME/mt6835-mainline/linux/include/linux/file_ref.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/fs.h \
  $HOME/mt6835-mainline/linux/include/linux/seq_file.h \
  $HOME/mt6835-mainline/linux/include/linux/string_helpers.h \
  $HOME/mt6835-mainline/linux/include/linux/ctype.h \
  $HOME/mt6835-mainline/linux/include/linux/string_choices.h \
  $HOME/mt6835-mainline/linux/include/linux/io.h \
    $(wildcard include/config/HAS_IOPORT_MAP) \
    $(wildcard include/config/PCI) \
    $(wildcard include/config/STRICT_DEVMEM) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/io.h \
  $HOME/mt6835-mainline/linux/include/linux/pgtable.h \
    $(wildcard include/config/HIGHPTE) \
    $(wildcard include/config/ARCH_HAS_NONLEAF_PMD_YOUNG) \
    $(wildcard include/config/ARCH_HAS_HW_PTE_YOUNG) \
    $(wildcard include/config/GUP_GET_PXX_LOW_HIGH) \
    $(wildcard include/config/ARCH_WANT_PMD_MKWRITE) \
    $(wildcard include/config/HAVE_ARCH_TRANSPARENT_HUGEPAGE_PUD) \
    $(wildcard include/config/MEM_SOFT_DIRTY) \
    $(wildcard include/config/HAVE_ARCH_SOFT_DIRTY) \
    $(wildcard include/config/ARCH_ENABLE_THP_MIGRATION) \
    $(wildcard include/config/HAVE_ARCH_HUGE_VMAP) \
    $(wildcard include/config/X86_ESPFIX64) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/pgtable.h \
    $(wildcard include/config/DEBUG_PAGEALLOC) \
    $(wildcard include/config/ARCH_SUPPORTS_PMD_PFNMAP) \
    $(wildcard include/config/PAGE_TABLE_CHECK) \
    $(wildcard include/config/ARM64_CONTPTE) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/proc-fns.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/tlbflush.h \
  $HOME/mt6835-mainline/linux/include/linux/mmu_notifier.h \
  $HOME/mt6835-mainline/linux/include/linux/mmap_lock.h \
  $HOME/mt6835-mainline/linux/include/linux/interval_tree.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/fixmap.h \
    $(wildcard include/config/ACPI_APEI_GHES) \
    $(wildcard include/config/ARM_SDE_INTERFACE) \
  $HOME/mt6835-mainline/linux/include/asm-generic/fixmap.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/por.h \
  $HOME/mt6835-mainline/linux/include/linux/page_table_check.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/pgtable_uffd.h \
    $(wildcard include/config/PTE_MARKER_UFFD_WP) \
  $HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/asm/early_ioremap.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/early_ioremap.h \
    $(wildcard include/config/GENERIC_EARLY_IOREMAP) \
  $HOME/mt6835-mainline/linux/include/asm-generic/io.h \
    $(wildcard include/config/GENERIC_IOMAP) \
    $(wildcard include/config/TRACE_MMIO_ACCESS) \
    $(wildcard include/config/HAS_IOPORT) \
    $(wildcard include/config/GENERIC_IOREMAP) \
  $HOME/mt6835-mainline/linux/include/asm-generic/pci_iomap.h \
    $(wildcard include/config/NO_GENERIC_PCI_IOPORT_MAP) \
    $(wildcard include/config/GENERIC_PCI_IOMAP) \
  $HOME/mt6835-mainline/linux/include/linux/logic_pio.h \
    $(wildcard include/config/INDIRECT_PIO) \
  $HOME/mt6835-mainline/linux/include/linux/fwnode.h \
  $HOME/mt6835-mainline/linux/include/linux/module.h \
    $(wildcard include/config/MODULES_TREE_LOOKUP) \
    $(wildcard include/config/STACKTRACE_BUILD_ID) \
    $(wildcard include/config/ARCH_USES_CFI_TRAPS) \
    $(wildcard include/config/MODULE_SIG) \
    $(wildcard include/config/KALLSYMS) \
    $(wildcard include/config/BPF_EVENTS) \
    $(wildcard include/config/DEBUG_INFO_BTF_MODULES) \
    $(wildcard include/config/EVENT_TRACING) \
    $(wildcard include/config/KPROBES) \
    $(wildcard include/config/MODULE_UNLOAD) \
    $(wildcard include/config/CONSTRUCTORS) \
    $(wildcard include/config/FUNCTION_ERROR_INJECTION) \
    $(wildcard include/config/MITIGATION_RETPOLINE) \
  $HOME/mt6835-mainline/linux/include/linux/buildid.h \
    $(wildcard include/config/VMCORE_INFO) \
  $HOME/mt6835-mainline/linux/include/linux/kmod.h \
  $HOME/mt6835-mainline/linux/include/linux/umh.h \
  $HOME/mt6835-mainline/linux/include/linux/elf.h \
    $(wildcard include/config/ARCH_HAVE_EXTRA_ELF_NOTES) \
    $(wildcard include/config/ARCH_USE_GNU_PROPERTY) \
    $(wildcard include/config/ARCH_HAVE_ELF_PROT) \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/elf.h \
    $(wildcard include/config/COMPAT_VDSO) \
  $HOME/mt6835-mainline/build-v619/arch/arm64/include/generated/asm/user.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/user.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/elf.h \
  $HOME/mt6835-mainline/linux/include/uapi/linux/elf-em.h \
  $HOME/mt6835-mainline/linux/include/linux/kobject.h \
    $(wildcard include/config/UEVENT_HELPER) \
    $(wildcard include/config/DEBUG_KOBJECT_RELEASE) \
  $HOME/mt6835-mainline/linux/include/linux/sysfs.h \
  $HOME/mt6835-mainline/linux/include/linux/kernfs.h \
    $(wildcard include/config/KERNFS) \
  $HOME/mt6835-mainline/linux/include/linux/idr.h \
  $HOME/mt6835-mainline/linux/include/linux/kobject_ns.h \
  $HOME/mt6835-mainline/linux/include/linux/moduleparam.h \
    $(wildcard include/config/ALPHA) \
    $(wildcard include/config/PPC64) \
  $HOME/mt6835-mainline/linux/include/linux/rbtree_latch.h \
  $HOME/mt6835-mainline/linux/include/linux/error-injection.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/error-injection.h \
  $HOME/mt6835-mainline/linux/include/linux/dynamic_debug.h \
  $HOME/mt6835-mainline/linux/arch/arm64/include/asm/module.h \
  $HOME/mt6835-mainline/linux/include/asm-generic/module.h \
    $(wildcard include/config/HAVE_MOD_ARCH_SPECIFIC) \

memdump.o: $(deps_memdump.o)

$(deps_memdump.o):
