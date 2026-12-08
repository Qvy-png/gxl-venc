savedcmd_venc_v4l2.o := aarch64-linux-gnu-gcc -Wp,-MMD,./.venc_v4l2.o.d -nostdinc -I/kw/arch/arm64/include -I/kw/arch/arm64/include/generated -I/kw/include -I/kw/include -I/kw/arch/arm64/include/uapi -I/kw/arch/arm64/include/generated/uapi -I/kw/include/uapi -I/kw/include/generated/uapi -include /kw/include/linux/compiler-version.h -include /kw/include/linux/kconfig.h -include /kw/include/linux/compiler_types.h -D__KERNEL__ -mlittle-endian -DCC_USING_PATCHABLE_FUNCTION_ENTRY -DKASAN_SHADOW_SCALE_SHIFT= -fshort-wchar -funsigned-char -fno-common -fno-PIE -fno-strict-aliasing -std=gnu11 -fms-extensions -mgeneral-regs-only -DCONFIG_CC_HAS_K_CONSTRAINT=1 -Wno-psabi -mabi=lp64 -fno-asynchronous-unwind-tables -fno-unwind-tables -mbranch-protection=pac-ret -Wa,-march=armv8.5-a -DARM64_ASM_ARCH='"armv8.5-a"' -DKASAN_SHADOW_SCALE_SHIFT= -fno-delete-null-pointer-checks -O2 -fno-allow-store-data-races -fstack-protector-strong -fno-omit-frame-pointer -fno-optimize-sibling-calls -ftrivial-auto-var-init=zero -fno-stack-clash-protection -fpatchable-function-entry=4,2 -fmin-function-alignment=8 -fstrict-flex-arrays=3 -fno-strict-overflow -fno-stack-check -fconserve-stack -fno-builtin-wcslen -Wall -Wextra -Wundef -Werror=implicit-function-declaration -Werror=implicit-int -Werror=return-type -Werror=strict-prototypes -Wno-format-security -Wno-trigraphs -Wno-frame-address -Wno-address-of-packed-member -Wmissing-declarations -Wmissing-prototypes -Wframe-larger-than=1024 -Wno-main -Wno-type-limits -Wno-dangling-pointer -Wvla-larger-than=1 -Wno-pointer-sign -Wcast-function-type -Wno-array-bounds -Wno-stringop-overflow -Wno-alloc-size-larger-than -Wimplicit-fallthrough=5 -Werror=date-time -Werror=incompatible-pointer-types -Werror=designated-init -Wenum-conversion -Wunused -Wno-unused-but-set-variable -Wno-unused-const-variable -Wno-packed-not-aligned -Wno-format-overflow -Wno-format-truncation -Wno-stringop-truncation -Wno-override-init -Wno-missing-field-initializers -Wno-shift-negative-value -Wno-maybe-uninitialized -Wno-sign-compare -Wno-unused-parameter -g -gdwarf-5 -mstack-protector-guard=sysreg -mstack-protector-guard-reg=sp_el0 -mstack-protector-guard-offset=1376  -DMODULE  -DKBUILD_BASENAME='"venc_v4l2"' -DKBUILD_MODNAME='"amvenc_avc_gxl"' -D__KBUILD_MODNAME=amvenc_avc_gxl -c -o venc_v4l2.o venc_v4l2.c  

source_venc_v4l2.o := venc_v4l2.c

deps_venc_v4l2.o := \
  /kw/include/linux/compiler-version.h \
    $(wildcard include/config/CC_VERSION_TEXT) \
  /kw/include/linux/kconfig.h \
    $(wildcard include/config/CPU_BIG_ENDIAN) \
    $(wildcard include/config/BOOGER) \
    $(wildcard include/config/FOO) \
  /kw/include/linux/compiler_types.h \
    $(wildcard include/config/DEBUG_INFO_BTF) \
    $(wildcard include/config/PAHOLE_HAS_BTF_TAG) \
    $(wildcard include/config/FUNCTION_ALIGNMENT) \
    $(wildcard include/config/CC_HAS_SANE_FUNCTION_ALIGNMENT) \
    $(wildcard include/config/X86_64) \
    $(wildcard include/config/ARM64) \
    $(wildcard include/config/LD_DEAD_CODE_DATA_ELIMINATION) \
    $(wildcard include/config/LTO_CLANG) \
    $(wildcard include/config/HAVE_ARCH_COMPILER_H) \
    $(wildcard include/config/KCSAN) \
    $(wildcard include/config/CC_HAS_ASSUME) \
    $(wildcard include/config/CC_HAS_COUNTED_BY) \
    $(wildcard include/config/FORTIFY_SOURCE) \
    $(wildcard include/config/UBSAN_BOUNDS) \
    $(wildcard include/config/CC_HAS_COUNTED_BY_PTR) \
    $(wildcard include/config/CC_HAS_MULTIDIMENSIONAL_NONSTRING) \
    $(wildcard include/config/CFI) \
    $(wildcard include/config/ARCH_USES_CFI_GENERIC_LLVM_PASS) \
    $(wildcard include/config/CC_HAS_BROKEN_COUNTED_BY_REF) \
    $(wildcard include/config/CC_HAS_ASM_INLINE) \
  /kw/include/linux/compiler-context-analysis.h \
  /kw/include/linux/compiler_attributes.h \
  /kw/include/linux/compiler-gcc.h \
    $(wildcard include/config/ARCH_USE_BUILTIN_BSWAP) \
    $(wildcard include/config/SHADOW_CALL_STACK) \
    $(wildcard include/config/KCOV) \
    $(wildcard include/config/CC_HAS_TYPEOF_UNQUAL) \
  /kw/arch/arm64/include/asm/compiler.h \
    $(wildcard include/config/ARM64_PTR_AUTH_KERNEL) \
    $(wildcard include/config/ARM64_PTR_AUTH) \
    $(wildcard include/config/BUILTIN_RETURN_ADDRESS_STRIPS_PAC) \
  /kw/arch/arm64/include/generated/asm/percpu_types.h \
  /kw/include/asm-generic/percpu_types.h \
  /kw/include/linux/module.h \
    $(wildcard include/config/MODULES) \
    $(wildcard include/config/SYSFS) \
    $(wildcard include/config/MODULES_TREE_LOOKUP) \
    $(wildcard include/config/LIVEPATCH) \
    $(wildcard include/config/STACKTRACE_BUILD_ID) \
    $(wildcard include/config/ARCH_USES_CFI_TRAPS) \
    $(wildcard include/config/MODULE_SIG) \
    $(wildcard include/config/GENERIC_BUG) \
    $(wildcard include/config/KALLSYMS) \
    $(wildcard include/config/SMP) \
    $(wildcard include/config/TRACEPOINTS) \
    $(wildcard include/config/TREE_SRCU) \
    $(wildcard include/config/BPF_EVENTS) \
    $(wildcard include/config/DEBUG_INFO_BTF_MODULES) \
    $(wildcard include/config/JUMP_LABEL) \
    $(wildcard include/config/TRACING) \
    $(wildcard include/config/EVENT_TRACING) \
    $(wildcard include/config/DYNAMIC_FTRACE) \
    $(wildcard include/config/KPROBES) \
    $(wildcard include/config/HAVE_STATIC_CALL_INLINE) \
    $(wildcard include/config/KUNIT) \
    $(wildcard include/config/PRINTK_INDEX) \
    $(wildcard include/config/MODULE_UNLOAD) \
    $(wildcard include/config/CONSTRUCTORS) \
    $(wildcard include/config/FUNCTION_ERROR_INJECTION) \
    $(wildcard include/config/DYNAMIC_DEBUG_CORE) \
    $(wildcard include/config/MITIGATION_RETPOLINE) \
  /kw/include/linux/list.h \
    $(wildcard include/config/LIST_HARDENED) \
    $(wildcard include/config/DEBUG_LIST) \
  /kw/include/linux/container_of.h \
  /kw/include/linux/build_bug.h \
  /kw/include/linux/compiler.h \
    $(wildcard include/config/TRACE_BRANCH_PROFILING) \
    $(wildcard include/config/PROFILE_ALL_BRANCHES) \
    $(wildcard include/config/OBJTOOL) \
  /kw/arch/arm64/include/asm/rwonce.h \
    $(wildcard include/config/LTO) \
  /kw/include/asm-generic/rwonce.h \
  /kw/include/linux/kasan-checks.h \
    $(wildcard include/config/KASAN_GENERIC) \
    $(wildcard include/config/KASAN_SW_TAGS) \
  /kw/include/linux/types.h \
    $(wildcard include/config/HAVE_UID16) \
    $(wildcard include/config/UID16) \
    $(wildcard include/config/ARCH_DMA_ADDR_T_64BIT) \
    $(wildcard include/config/PHYS_ADDR_T_64BIT) \
    $(wildcard include/config/64BIT) \
    $(wildcard include/config/ARCH_32BIT_USTAT_F_TINODE) \
  /kw/include/uapi/linux/types.h \
  /kw/arch/arm64/include/generated/uapi/asm/types.h \
  /kw/include/uapi/asm-generic/types.h \
  /kw/include/asm-generic/int-ll64.h \
  /kw/include/uapi/asm-generic/int-ll64.h \
  /kw/arch/arm64/include/uapi/asm/bitsperlong.h \
  /kw/include/asm-generic/bitsperlong.h \
  /kw/include/uapi/asm-generic/bitsperlong.h \
  /kw/include/uapi/linux/posix_types.h \
  /kw/include/linux/stddef.h \
  /kw/include/uapi/linux/stddef.h \
  /kw/arch/arm64/include/uapi/asm/posix_types.h \
  /kw/include/uapi/asm-generic/posix_types.h \
  /kw/include/linux/kcsan-checks.h \
    $(wildcard include/config/KCSAN_WEAK_MEMORY) \
    $(wildcard include/config/KCSAN_IGNORE_ATOMICS) \
  /kw/include/linux/poison.h \
    $(wildcard include/config/ILLEGAL_POINTER_VALUE) \
  /kw/include/linux/const.h \
  /kw/include/vdso/const.h \
  /kw/include/uapi/linux/const.h \
  /kw/arch/arm64/include/asm/barrier.h \
    $(wildcard include/config/ARM64_PSEUDO_NMI) \
  /kw/arch/arm64/include/asm/alternative-macros.h \
  /kw/include/vdso/bits.h \
  /kw/arch/arm64/include/asm/cpucaps.h \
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
    $(wildcard include/config/ARM64_WORKAROUND_DISABLE_CNP) \
    $(wildcard include/config/ARM64_WORKAROUND_REPEAT_TLBI) \
    $(wildcard include/config/ARM64_ERRATUM_3194386) \
    $(wildcard include/config/ARM64_ERRATUM_4193714) \
    $(wildcard include/config/HW_PERF_EVENTS) \
    $(wildcard include/config/ARM64_LSUI) \
  /kw/arch/arm64/include/generated/asm/cpucap-defs.h \
  /kw/arch/arm64/include/asm/insn-def.h \
  /kw/arch/arm64/include/asm/brk-imm.h \
  /kw/include/linux/stringify.h \
  /kw/include/asm-generic/barrier.h \
  /kw/include/linux/stat.h \
  /kw/arch/arm64/include/asm/stat.h \
    $(wildcard include/config/COMPAT) \
  /kw/arch/arm64/include/generated/uapi/asm/stat.h \
  /kw/include/uapi/asm-generic/stat.h \
  /kw/include/linux/time.h \
    $(wildcard include/config/POSIX_TIMERS) \
  /kw/include/linux/cache.h \
    $(wildcard include/config/ARCH_HAS_CACHE_LINE_SIZE) \
  /kw/include/uapi/linux/kernel.h \
  /kw/include/uapi/linux/sysinfo.h \
  /kw/include/vdso/cache.h \
  /kw/arch/arm64/include/asm/cache.h \
    $(wildcard include/config/KASAN_HW_TAGS) \
  /kw/include/linux/bitops.h \
  /kw/include/linux/bits.h \
  /kw/include/uapi/linux/bits.h \
  /kw/include/linux/overflow.h \
  /kw/include/linux/limits.h \
  /kw/include/uapi/linux/limits.h \
  /kw/include/vdso/limits.h \
  /kw/include/linux/typecheck.h \
  /kw/include/asm-generic/bitops/generic-non-atomic.h \
  /kw/arch/arm64/include/asm/bitops.h \
  /kw/include/asm-generic/bitops/builtin-__ffs.h \
  /kw/include/asm-generic/bitops/builtin-ffs.h \
  /kw/include/asm-generic/bitops/builtin-__fls.h \
  /kw/include/asm-generic/bitops/builtin-fls.h \
  /kw/include/asm-generic/bitops/ffz.h \
  /kw/include/asm-generic/bitops/fls64.h \
  /kw/include/asm-generic/bitops/sched.h \
  /kw/include/asm-generic/bitops/hweight.h \
  /kw/include/asm-generic/bitops/arch_hweight.h \
  /kw/include/asm-generic/bitops/const_hweight.h \
  /kw/include/asm-generic/bitops/atomic.h \
  /kw/include/linux/atomic.h \
  /kw/arch/arm64/include/asm/atomic.h \
  /kw/arch/arm64/include/asm/cmpxchg.h \
  /kw/arch/arm64/include/asm/lse.h \
  /kw/arch/arm64/include/asm/atomic_ll_sc.h \
    $(wildcard include/config/CC_HAS_K_CONSTRAINT) \
  /kw/include/linux/export.h \
    $(wildcard include/config/MODVERSIONS) \
    $(wildcard include/config/GENDWARFKSYMS) \
  /kw/include/linux/linkage.h \
    $(wildcard include/config/ARCH_USE_SYM_ANNOTATIONS) \
  /kw/arch/arm64/include/asm/linkage.h \
  /kw/arch/arm64/include/asm/alternative.h \
  /kw/include/linux/init.h \
    $(wildcard include/config/MEMORY_HOTPLUG) \
    $(wildcard include/config/HAVE_ARCH_PREL32_RELOCATIONS) \
  /kw/arch/arm64/include/asm/atomic_lse.h \
  /kw/include/linux/atomic/atomic-arch-fallback.h \
    $(wildcard include/config/GENERIC_ATOMIC64) \
  /kw/include/linux/atomic/atomic-long.h \
  /kw/include/linux/atomic/atomic-instrumented.h \
  /kw/include/linux/instrumented.h \
    $(wildcard include/config/DEBUG_ATOMIC) \
    $(wildcard include/config/DEBUG_ATOMIC_LARGEST_ALIGN) \
  /kw/include/linux/bug.h \
    $(wildcard include/config/PRINTK) \
    $(wildcard include/config/BUG_ON_DATA_CORRUPTION) \
  /kw/arch/arm64/include/asm/bug.h \
  /kw/arch/arm64/include/asm/asm-bug.h \
    $(wildcard include/config/DEBUG_BUGVERBOSE) \
  /kw/include/asm-generic/bug.h \
    $(wildcard include/config/DEBUG_BUGVERBOSE_DETAILED) \
    $(wildcard include/config/BUG) \
    $(wildcard include/config/GENERIC_BUG_RELATIVE_POINTERS) \
  /kw/include/linux/instrumentation.h \
    $(wildcard include/config/NOINSTR_VALIDATION) \
  /kw/include/linux/once_lite.h \
  /kw/include/linux/panic.h \
    $(wildcard include/config/PANIC_TIMEOUT) \
  /kw/include/linux/stdarg.h \
  /kw/include/linux/printk.h \
    $(wildcard include/config/MESSAGE_LOGLEVEL_DEFAULT) \
    $(wildcard include/config/CONSOLE_LOGLEVEL_DEFAULT) \
    $(wildcard include/config/CONSOLE_LOGLEVEL_QUIET) \
    $(wildcard include/config/EARLY_PRINTK) \
    $(wildcard include/config/DYNAMIC_DEBUG) \
  /kw/include/linux/kern_levels.h \
  /kw/include/linux/ratelimit_types.h \
  /kw/include/uapi/linux/param.h \
  /kw/arch/arm64/include/uapi/asm/param.h \
  /kw/include/asm-generic/param.h \
    $(wildcard include/config/HZ) \
  /kw/include/uapi/asm-generic/param.h \
  /kw/include/linux/spinlock_types_raw.h \
    $(wildcard include/config/DEBUG_SPINLOCK) \
    $(wildcard include/config/DEBUG_LOCK_ALLOC) \
  /kw/arch/arm64/include/asm/spinlock_types.h \
  /kw/include/asm-generic/qspinlock_types.h \
    $(wildcard include/config/NR_CPUS) \
  /kw/include/asm-generic/qrwlock_types.h \
  /kw/arch/arm64/include/uapi/asm/byteorder.h \
  /kw/include/linux/byteorder/little_endian.h \
  /kw/include/uapi/linux/byteorder/little_endian.h \
  /kw/include/linux/swab.h \
  /kw/include/uapi/linux/swab.h \
  /kw/arch/arm64/include/generated/uapi/asm/swab.h \
  /kw/include/uapi/asm-generic/swab.h \
  /kw/include/linux/byteorder/generic.h \
  /kw/include/linux/lockdep_types.h \
    $(wildcard include/config/PROVE_RAW_LOCK_NESTING) \
    $(wildcard include/config/LOCKDEP) \
    $(wildcard include/config/LOCK_STAT) \
  /kw/include/linux/dynamic_debug.h \
  /kw/include/linux/jump_label.h \
    $(wildcard include/config/HAVE_ARCH_JUMP_LABEL_RELATIVE) \
  /kw/include/linux/cleanup.h \
  /kw/include/linux/err.h \
  /kw/arch/arm64/include/generated/uapi/asm/errno.h \
  /kw/include/uapi/asm-generic/errno.h \
  /kw/include/uapi/asm-generic/errno-base.h \
  /kw/include/linux/args.h \
  /kw/arch/arm64/include/asm/jump_label.h \
  /kw/arch/arm64/include/asm/insn.h \
  /kw/include/linux/kmsan-checks.h \
    $(wildcard include/config/KMSAN) \
  /kw/include/asm-generic/bitops/instrumented-atomic.h \
  /kw/include/asm-generic/bitops/lock.h \
  /kw/include/asm-generic/bitops/instrumented-lock.h \
  /kw/include/asm-generic/bitops/non-atomic.h \
  /kw/include/asm-generic/bitops/non-instrumented-non-atomic.h \
  /kw/include/asm-generic/bitops/le.h \
  /kw/include/asm-generic/bitops/ext2-atomic-setbit.h \
  /kw/include/linux/kasan-enabled.h \
    $(wildcard include/config/ARCH_DEFER_KASAN) \
    $(wildcard include/config/KASAN) \
  /kw/include/linux/static_key.h \
  /kw/arch/arm64/include/asm/cputype.h \
  /kw/arch/arm64/include/asm/sysreg.h \
    $(wildcard include/config/BROKEN_GAS_INST) \
    $(wildcard include/config/ARM64_PA_BITS_52) \
    $(wildcard include/config/ARM64_4K_PAGES) \
    $(wildcard include/config/ARM64_16K_PAGES) \
    $(wildcard include/config/ARM64_64K_PAGES) \
    $(wildcard include/config/AMPERE_ERRATUM_AC04_CPU_23) \
  /kw/include/linux/kasan-tags.h \
  /kw/arch/arm64/include/asm/gpr-num.h \
  /kw/arch/arm64/include/generated/asm/sysreg-defs.h \
  /kw/include/linux/bitfield.h \
  /kw/arch/arm64/include/asm/mte-def.h \
  /kw/include/linux/math64.h \
    $(wildcard include/config/ARCH_SUPPORTS_INT128) \
  /kw/include/linux/math.h \
  /kw/arch/arm64/include/generated/asm/div64.h \
  /kw/include/asm-generic/div64.h \
    $(wildcard include/config/CC_OPTIMIZE_FOR_PERFORMANCE) \
  /kw/include/vdso/math64.h \
  /kw/include/linux/time64.h \
  /kw/include/vdso/time64.h \
  /kw/include/uapi/linux/time.h \
  /kw/include/uapi/linux/time_types.h \
  /kw/include/linux/time32.h \
  /kw/include/linux/timex.h \
  /kw/include/uapi/linux/timex.h \
  /kw/arch/arm64/include/asm/timex.h \
  /kw/arch/arm64/include/asm/arch_timer.h \
    $(wildcard include/config/ARM_ARCH_TIMER_OOL_WORKAROUND) \
  /kw/arch/arm64/include/asm/hwcap.h \
  /kw/arch/arm64/include/uapi/asm/hwcap.h \
  /kw/arch/arm64/include/asm/cpufeature.h \
    $(wildcard include/config/ARM64_SW_TTBR0_PAN) \
    $(wildcard include/config/ARM64_DEBUG_PRIORITY_MASKING) \
    $(wildcard include/config/ARM64_BTI_KERNEL) \
    $(wildcard include/config/ARM64_PA_BITS) \
    $(wildcard include/config/ARM64_HW_AFDBM) \
    $(wildcard include/config/ARM64_AMU_EXTN) \
    $(wildcard include/config/ARM64_LPA2) \
  /kw/include/linux/kernel.h \
    $(wildcard include/config/PREEMPT_VOLUNTARY_BUILD) \
    $(wildcard include/config/PREEMPT_DYNAMIC) \
    $(wildcard include/config/HAVE_PREEMPT_DYNAMIC_CALL) \
    $(wildcard include/config/HAVE_PREEMPT_DYNAMIC_KEY) \
    $(wildcard include/config/PREEMPT_) \
    $(wildcard include/config/DEBUG_ATOMIC_SLEEP) \
    $(wildcard include/config/MMU) \
    $(wildcard include/config/PROVE_LOCKING) \
  /kw/include/linux/align.h \
  /kw/include/vdso/align.h \
  /kw/include/linux/array_size.h \
  /kw/include/linux/kstrtox.h \
  /kw/include/linux/log2.h \
    $(wildcard include/config/ARCH_HAS_ILOG2_U32) \
    $(wildcard include/config/ARCH_HAS_ILOG2_U64) \
  /kw/include/linux/minmax.h \
  /kw/include/linux/sprintf.h \
  /kw/include/linux/static_call_types.h \
    $(wildcard include/config/HAVE_STATIC_CALL) \
  /kw/include/linux/trace_printk.h \
  /kw/include/linux/instruction_pointer.h \
  /kw/include/linux/util_macros.h \
    $(wildcard include/config/FOO_SUSPEND) \
  /kw/include/linux/wordpart.h \
  /kw/include/linux/cpumask.h \
    $(wildcard include/config/FORCE_NR_CPUS) \
    $(wildcard include/config/HOTPLUG_CPU) \
    $(wildcard include/config/DEBUG_PER_CPU_MAPS) \
    $(wildcard include/config/CPUMASK_OFFSTACK) \
  /kw/include/linux/bitmap.h \
  /kw/include/linux/errno.h \
  /kw/include/uapi/linux/errno.h \
  /kw/include/linux/find.h \
  /kw/include/linux/string.h \
    $(wildcard include/config/BINARY_PRINTF) \
  /kw/include/uapi/linux/string.h \
  /kw/arch/arm64/include/asm/string.h \
    $(wildcard include/config/ARCH_HAS_UACCESS_FLUSHCACHE) \
  /kw/include/linux/fortify-string.h \
    $(wildcard include/config/CC_HAS_KASAN_MEMINTRINSIC_PREFIX) \
    $(wildcard include/config/GENERIC_ENTRY) \
  /kw/include/linux/bitmap-str.h \
  /kw/include/linux/cpumask_types.h \
  /kw/include/linux/threads.h \
    $(wildcard include/config/BASE_SMALL) \
  /kw/include/linux/gfp_types.h \
  /kw/include/linux/numa.h \
    $(wildcard include/config/NUMA_KEEP_MEMINFO) \
    $(wildcard include/config/NUMA) \
    $(wildcard include/config/HAVE_ARCH_NODE_DEV_GROUP) \
  /kw/include/linux/nodemask.h \
    $(wildcard include/config/HIGHMEM) \
  /kw/include/linux/nodemask_types.h \
    $(wildcard include/config/NODES_SHIFT) \
  /kw/include/linux/random.h \
    $(wildcard include/config/VMGENID) \
  /kw/include/uapi/linux/random.h \
  /kw/include/uapi/linux/ioctl.h \
  /kw/arch/arm64/include/generated/uapi/asm/ioctl.h \
  /kw/include/asm-generic/ioctl.h \
  /kw/include/uapi/asm-generic/ioctl.h \
  /kw/include/linux/irqnr.h \
  /kw/include/uapi/linux/irqnr.h \
  /kw/arch/arm64/include/asm/sparsemem.h \
  /kw/arch/arm64/include/asm/pgtable-prot.h \
    $(wildcard include/config/HAVE_ARCH_USERFAULTFD_WP) \
  /kw/arch/arm64/include/asm/memory.h \
    $(wildcard include/config/ARM64_VA_BITS) \
    $(wildcard include/config/KASAN_SHADOW_OFFSET) \
    $(wildcard include/config/RANDOMIZE_BASE) \
    $(wildcard include/config/DEBUG_VIRTUAL) \
    $(wildcard include/config/EFI) \
    $(wildcard include/config/ARM_GIC_V3_ITS) \
  /kw/include/linux/sizes.h \
  /kw/arch/arm64/include/asm/page-def.h \
  /kw/include/vdso/page.h \
    $(wildcard include/config/PAGE_SHIFT) \
  /kw/include/linux/mmdebug.h \
    $(wildcard include/config/DEBUG_VM) \
    $(wildcard include/config/DEBUG_VM_IRQSOFF) \
    $(wildcard include/config/DEBUG_VM_PGFLAGS) \
  /kw/arch/arm64/include/asm/boot.h \
  /kw/arch/arm64/include/asm/sections.h \
  /kw/include/asm-generic/sections.h \
    $(wildcard include/config/HAVE_FUNCTION_DESCRIPTORS) \
  /kw/include/asm-generic/memory_model.h \
    $(wildcard include/config/FLATMEM) \
    $(wildcard include/config/SPARSEMEM_VMEMMAP) \
    $(wildcard include/config/SPARSEMEM) \
  /kw/include/linux/pfn.h \
  /kw/arch/arm64/include/asm/pgtable-hwdef.h \
    $(wildcard include/config/PGTABLE_LEVELS) \
    $(wildcard include/config/ARM64_CONT_PTE_SHIFT) \
    $(wildcard include/config/ARM64_CONT_PMD_SHIFT) \
    $(wildcard include/config/ARM64_VA_BITS_52) \
  /kw/arch/arm64/include/asm/pgtable-types.h \
  /kw/include/asm-generic/pgtable-nop4d.h \
  /kw/arch/arm64/include/asm/rsi.h \
  /kw/arch/arm64/include/asm/rsi_cmds.h \
  /kw/include/linux/arm-smccc.h \
    $(wildcard include/config/HAVE_ARM_SMCCC) \
    $(wildcard include/config/ARM) \
  /kw/include/linux/uuid.h \
  /kw/arch/arm64/include/asm/rsi_smc.h \
  /kw/arch/arm64/include/generated/asm/kernel-hwcap.h \
  /kw/include/linux/percpu.h \
    $(wildcard include/config/KMALLOC_PARTITION_CACHES) \
    $(wildcard include/config/PAGE_SIZE_4KB) \
    $(wildcard include/config/NEED_PER_CPU_PAGE_FIRST_CHUNK) \
    $(wildcard include/config/HAVE_SETUP_PER_CPU_AREA) \
  /kw/include/linux/alloc_tag.h \
    $(wildcard include/config/MEM_ALLOC_PROFILING_DEBUG) \
    $(wildcard include/config/MEM_ALLOC_PROFILING) \
    $(wildcard include/config/ARCH_MODULE_NEEDS_WEAK_PER_CPU) \
    $(wildcard include/config/MEM_ALLOC_PROFILING_ENABLED_BY_DEFAULT) \
  /kw/include/linux/codetag.h \
    $(wildcard include/config/CODE_TAGGING) \
  /kw/include/linux/preempt.h \
    $(wildcard include/config/PREEMPT_RT) \
    $(wildcard include/config/PREEMPT_COUNT) \
    $(wildcard include/config/DEBUG_PREEMPT) \
    $(wildcard include/config/TRACE_PREEMPT_TOGGLE) \
    $(wildcard include/config/PREEMPTION) \
    $(wildcard include/config/PREEMPT_NOTIFIERS) \
    $(wildcard include/config/PREEMPT_NONE) \
    $(wildcard include/config/PREEMPT_VOLUNTARY) \
    $(wildcard include/config/PREEMPT) \
    $(wildcard include/config/PREEMPT_LAZY) \
  /kw/arch/arm64/include/asm/preempt.h \
  /kw/include/linux/thread_info.h \
    $(wildcard include/config/THREAD_INFO_IN_TASK) \
    $(wildcard include/config/ARCH_HAS_PREEMPT_LAZY) \
    $(wildcard include/config/HAVE_ARCH_WITHIN_STACK_FRAMES) \
    $(wildcard include/config/SH) \
  /kw/include/linux/restart_block.h \
  /kw/arch/arm64/include/asm/current.h \
  /kw/arch/arm64/include/asm/thread_info.h \
    $(wildcard include/config/ARM64_MPAM) \
  /kw/arch/arm64/include/asm/stack_pointer.h \
  /kw/arch/arm64/include/asm/percpu.h \
  /kw/include/asm-generic/percpu.h \
  /kw/include/linux/percpu-defs.h \
    $(wildcard include/config/DEBUG_FORCE_WEAK_PER_CPU) \
    $(wildcard include/config/AMD_MEM_ENCRYPT) \
  /kw/include/linux/smp.h \
    $(wildcard include/config/UP_LATE_INIT) \
    $(wildcard include/config/CSD_LOCK_WAIT_DEBUG) \
  /kw/include/linux/smp_types.h \
  /kw/include/linux/llist.h \
    $(wildcard include/config/ARCH_HAVE_NMI_SAFE_CMPXCHG) \
  /kw/arch/arm64/include/asm/smp.h \
    $(wildcard include/config/ARM64_ACPI_PARKING_PROTOCOL) \
  /kw/include/linux/irqflags.h \
    $(wildcard include/config/TRACE_IRQFLAGS) \
    $(wildcard include/config/IRQSOFF_TRACER) \
    $(wildcard include/config/PREEMPT_TRACER) \
    $(wildcard include/config/DEBUG_IRQFLAGS) \
    $(wildcard include/config/TRACE_IRQFLAGS_SUPPORT) \
  /kw/include/linux/irqflags_types.h \
  /kw/arch/arm64/include/asm/irqflags.h \
  /kw/arch/arm64/include/asm/ptrace.h \
  /kw/arch/arm64/include/uapi/asm/ptrace.h \
  /kw/arch/arm64/include/uapi/asm/sve_context.h \
  /kw/include/linux/irqchip/arm-gic-v3-prio.h \
  /kw/arch/arm64/include/asm/stacktrace/frame.h \
  /kw/include/linux/sched.h \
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
    $(wildcard include/config/TRIVIAL_PREEMPT_RCU) \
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
    $(wildcard include/config/PERF_EVENTS) \
    $(wildcard include/config/NUMA_BALANCING) \
    $(wildcard include/config/SCHED_CACHE) \
    $(wildcard include/config/ARCH_HAS_LAZY_MMU_MODE) \
    $(wildcard include/config/FAULT_INJECTION) \
    $(wildcard include/config/LATENCYTOP) \
    $(wildcard include/config/FUNCTION_GRAPH_TRACER) \
    $(wildcard include/config/MEMCG) \
    $(wildcard include/config/UPROBES) \
    $(wildcard include/config/BCACHE) \
    $(wildcard include/config/VMAP_STACK) \
    $(wildcard include/config/SECURITY) \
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
  /kw/include/uapi/linux/sched.h \
  /kw/arch/arm64/include/asm/processor.h \
    $(wildcard include/config/KUSER_HELPERS) \
    $(wildcard include/config/ARM64_FORCE_52BIT) \
    $(wildcard include/config/HAVE_HW_BREAKPOINT) \
    $(wildcard include/config/ARM64_TAGGED_ADDR_ABI) \
  /kw/include/vdso/processor.h \
  /kw/arch/arm64/include/asm/vdso/processor.h \
  /kw/arch/arm64/include/asm/hw_breakpoint.h \
    $(wildcard include/config/CPU_PM) \
  /kw/arch/arm64/include/asm/virt.h \
    $(wildcard include/config/KVM) \
  /kw/arch/arm64/include/asm/kasan.h \
  /kw/arch/arm64/include/asm/mte-kasan.h \
  /kw/arch/arm64/include/asm/pointer_auth.h \
  /kw/include/uapi/linux/prctl.h \
  /kw/arch/arm64/include/asm/spectre.h \
  /kw/arch/arm64/include/asm/fpsimd.h \
  /kw/arch/arm64/include/uapi/asm/sigcontext.h \
  /kw/include/linux/futex_types.h \
    $(wildcard include/config/FUTEX) \
    $(wildcard include/config/FUTEX_PRIVATE_HASH) \
    $(wildcard include/config/FUTEX_ROBUST_UNLOCK) \
  /kw/include/linux/mutex_types.h \
    $(wildcard include/config/MUTEX_SPIN_ON_OWNER) \
    $(wildcard include/config/DEBUG_MUTEXES) \
  /kw/include/linux/osq_lock.h \
  /kw/include/linux/spinlock_types.h \
  /kw/include/linux/rwlock_types.h \
  /kw/include/linux/pid_types.h \
  /kw/include/linux/sem_types.h \
  /kw/include/linux/shm.h \
  /kw/arch/arm64/include/asm/page.h \
  /kw/include/linux/personality.h \
  /kw/include/uapi/linux/personality.h \
  /kw/include/asm-generic/getorder.h \
  /kw/arch/arm64/include/asm/shmparam.h \
  /kw/include/asm-generic/shmparam.h \
  /kw/include/linux/kmsan_types.h \
  /kw/include/linux/plist_types.h \
  /kw/include/linux/hrtimer_types.h \
  /kw/include/linux/timerqueue_types.h \
  /kw/include/linux/rbtree_types.h \
  /kw/include/linux/timer_types.h \
  /kw/include/linux/seccomp_types.h \
    $(wildcard include/config/SECCOMP) \
  /kw/include/linux/refcount_types.h \
  /kw/include/linux/resource.h \
  /kw/include/uapi/linux/resource.h \
  /kw/arch/arm64/include/generated/uapi/asm/resource.h \
  /kw/include/asm-generic/resource.h \
  /kw/include/uapi/asm-generic/resource.h \
  /kw/include/linux/latencytop.h \
  /kw/include/linux/sched/prio.h \
  /kw/include/linux/sched/types.h \
  /kw/include/linux/signal_types.h \
    $(wildcard include/config/OLD_SIGACTION) \
  /kw/include/uapi/linux/signal.h \
  /kw/arch/arm64/include/asm/signal.h \
  /kw/arch/arm64/include/uapi/asm/signal.h \
  /kw/include/asm-generic/signal.h \
  /kw/include/uapi/asm-generic/signal.h \
  /kw/include/uapi/asm-generic/signal-defs.h \
  /kw/arch/arm64/include/generated/uapi/asm/siginfo.h \
  /kw/include/uapi/asm-generic/siginfo.h \
  /kw/include/linux/spinlock.h \
  /kw/include/linux/bottom_half.h \
  /kw/include/linux/lockdep.h \
    $(wildcard include/config/DEBUG_LOCKING_API_SELFTESTS) \
  /kw/arch/arm64/include/generated/asm/mmiowb.h \
  /kw/include/asm-generic/mmiowb.h \
    $(wildcard include/config/MMIOWB) \
  /kw/arch/arm64/include/asm/spinlock.h \
  /kw/arch/arm64/include/generated/asm/qspinlock.h \
  /kw/include/asm-generic/qspinlock.h \
  /kw/arch/arm64/include/generated/asm/qrwlock.h \
  /kw/include/asm-generic/qrwlock.h \
  /kw/include/linux/rwlock.h \
  /kw/include/linux/spinlock_api_smp.h \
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
  /kw/include/linux/rwlock_api_smp.h \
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
  /kw/include/linux/syscall_user_dispatch_types.h \
  /kw/include/linux/mm_types_task.h \
    $(wildcard include/config/ARCH_WANT_BATCHED_UNMAP_TLB_FLUSH) \
  /kw/arch/arm64/include/asm/tlbbatch.h \
  /kw/include/linux/netdevice_xmit.h \
    $(wildcard include/config/NET_ACT_MIRRED) \
    $(wildcard include/config/NET_EGRESS) \
    $(wildcard include/config/NF_DUP_NETDEV) \
  /kw/include/linux/task_io_accounting.h \
    $(wildcard include/config/TASK_IO_ACCOUNTING) \
  /kw/include/linux/posix-timers_types.h \
  /kw/include/linux/rseq_types.h \
    $(wildcard include/config/RSEQ) \
    $(wildcard include/config/RSEQ_SLICE_EXTENSION) \
  /kw/include/linux/irq_work_types.h \
  /kw/include/linux/workqueue_types.h \
  /kw/include/linux/seqlock_types.h \
  /kw/include/linux/kcsan.h \
  /kw/include/linux/rv.h \
    $(wildcard include/config/RV_LTL_MONITOR) \
    $(wildcard include/config/RV_HA_MONITOR) \
    $(wildcard include/config/RV_REACTORS) \
  /kw/include/linux/uidgid_types.h \
  /kw/include/linux/tracepoint-defs.h \
  /kw/include/linux/unwind_deferred_types.h \
  /kw/arch/arm64/include/generated/asm/kmap_size.h \
  /kw/include/asm-generic/kmap_size.h \
    $(wildcard include/config/DEBUG_KMAP_LOCAL) \
  /kw/include/generated/rq-offsets.h \
  /kw/include/linux/sched/ext.h \
    $(wildcard include/config/EXT_GROUP_SCHED) \
  /kw/include/clocksource/arm_arch_timer.h \
    $(wildcard include/config/ARM_ARCH_TIMER) \
  /kw/include/linux/timecounter.h \
  /kw/include/asm-generic/timex.h \
  /kw/include/vdso/time32.h \
  /kw/include/vdso/time.h \
  /kw/arch/arm64/include/asm/compat.h \
  /kw/include/asm-generic/compat.h \
    $(wildcard include/config/COMPAT_FOR_U64_ALIGNMENT) \
  /kw/include/linux/sched/task_stack.h \
    $(wildcard include/config/STACK_GROWSUP) \
    $(wildcard include/config/DEBUG_STACK_USAGE) \
  /kw/include/uapi/linux/magic.h \
  /kw/include/linux/refcount.h \
  /kw/include/linux/kasan.h \
    $(wildcard include/config/KASAN_STACK) \
    $(wildcard include/config/KASAN_VMALLOC) \
  /kw/include/uapi/linux/stat.h \
  /kw/include/linux/uidgid.h \
    $(wildcard include/config/MULTIUSER) \
    $(wildcard include/config/USER_NS) \
  /kw/include/linux/highuid.h \
  /kw/include/linux/buildid.h \
    $(wildcard include/config/VMCORE_INFO) \
  /kw/include/linux/kmod.h \
  /kw/include/linux/umh.h \
  /kw/include/linux/gfp.h \
    $(wildcard include/config/ZONE_DMA) \
    $(wildcard include/config/ZONE_DMA32) \
    $(wildcard include/config/ZONE_DEVICE) \
    $(wildcard include/config/CONTIG_ALLOC) \
  /kw/include/linux/mmzone.h \
    $(wildcard include/config/ARCH_FORCE_MAX_ORDER) \
    $(wildcard include/config/PAGE_BLOCK_MAX_ORDER) \
    $(wildcard include/config/HAVE_GIGANTIC_FOLIOS) \
    $(wildcard include/config/HUGETLB_PAGE) \
    $(wildcard include/config/HUGETLB_PAGE_OPTIMIZE_VMEMMAP) \
    $(wildcard include/config/CMA) \
    $(wildcard include/config/MEMORY_ISOLATION) \
    $(wildcard include/config/ZSMALLOC) \
    $(wildcard include/config/UNACCEPTED_MEMORY) \
    $(wildcard include/config/IOMMU_SUPPORT) \
    $(wildcard include/config/SWAP) \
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
  /kw/include/linux/list_nulls.h \
  /kw/include/linux/wait.h \
  /kw/include/linux/seqlock.h \
    $(wildcard include/config/CC_IS_GCC) \
    $(wildcard include/config/GCC_VERSION) \
    $(wildcard include/config/UBSAN_ALIGNMENT) \
  /kw/include/linux/mutex.h \
  /kw/include/linux/debug_locks.h \
  /kw/include/linux/pageblock-flags.h \
    $(wildcard include/config/HUGETLB_PAGE_SIZE_VARIABLE) \
  /kw/include/linux/page-flags-layout.h \
  /kw/include/generated/bounds.h \
  /kw/include/linux/mm_types.h \
    $(wildcard include/config/HAVE_ALIGNED_STRUCT_PAGE) \
    $(wildcard include/config/SLAB_OBJ_EXT) \
    $(wildcard include/config/HUGETLB_PMD_PAGE_TABLE_SHARING) \
    $(wildcard include/config/SLAB_FREELIST_HARDENED) \
    $(wildcard include/config/USERFAULTFD) \
    $(wildcard include/config/ANON_VMA_NAME) \
    $(wildcard include/config/PER_VMA_LOCK) \
    $(wildcard include/config/HAVE_ARCH_COMPAT_MMAP_BASES) \
    $(wildcard include/config/MEMBARRIER) \
    $(wildcard include/config/ARCH_HAS_ELF_CORE_EFLAGS) \
    $(wildcard include/config/AIO) \
    $(wildcard include/config/MMU_NOTIFIER) \
    $(wildcard include/config/SPLIT_PMD_PTLOCKS) \
    $(wildcard include/config/IOMMU_MM_DATA) \
    $(wildcard include/config/KSM) \
    $(wildcard include/config/MM_ID) \
    $(wildcard include/config/CORE_DUMP_DEFAULT_ELF_HEADERS) \
  /kw/include/linux/auxvec.h \
  /kw/include/uapi/linux/auxvec.h \
  /kw/arch/arm64/include/uapi/asm/auxvec.h \
  /kw/include/linux/kref.h \
  /kw/include/linux/rbtree.h \
  /kw/include/linux/rcupdate.h \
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
  /kw/include/linux/context_tracking_irq.h \
    $(wildcard include/config/CONTEXT_TRACKING_IDLE) \
  /kw/include/linux/rcutree.h \
  /kw/include/linux/maple_tree.h \
    $(wildcard include/config/MAPLE_RCU_DISABLED) \
    $(wildcard include/config/DEBUG_MAPLE_TREE) \
  /kw/include/linux/rwsem.h \
    $(wildcard include/config/RWSEM_SPIN_ON_OWNER) \
    $(wildcard include/config/DEBUG_RWSEMS) \
  /kw/include/linux/completion.h \
  /kw/include/linux/swait.h \
  /kw/include/linux/uprobes.h \
  /kw/include/linux/timer.h \
    $(wildcard include/config/DEBUG_OBJECTS_TIMERS) \
    $(wildcard include/config/NO_HZ_COMMON) \
  /kw/include/linux/ktime.h \
  /kw/include/linux/jiffies.h \
  /kw/include/vdso/jiffies.h \
  /kw/include/generated/timeconst.h \
  /kw/include/vdso/ktime.h \
  /kw/include/linux/timekeeping.h \
    $(wildcard include/config/POSIX_AUX_CLOCKS) \
    $(wildcard include/config/GENERIC_CMOS_UPDATE) \
  /kw/include/linux/clocksource_ids.h \
  /kw/include/linux/debugobjects.h \
    $(wildcard include/config/DEBUG_OBJECTS) \
    $(wildcard include/config/DEBUG_OBJECTS_FREE) \
  /kw/arch/arm64/include/asm/uprobes.h \
  /kw/arch/arm64/include/asm/debug-monitors.h \
  /kw/arch/arm64/include/asm/esr.h \
  /kw/arch/arm64/include/asm/probes.h \
  /kw/include/linux/workqueue.h \
    $(wildcard include/config/DEBUG_OBJECTS_WORK) \
    $(wildcard include/config/FREEZER) \
    $(wildcard include/config/WQ_WATCHDOG) \
  /kw/include/linux/percpu_counter.h \
  /kw/arch/arm64/include/asm/mmu.h \
    $(wildcard include/config/ARM64_E0PD) \
  /kw/include/linux/page-flags.h \
    $(wildcard include/config/PAGE_IDLE_FLAG) \
    $(wildcard include/config/ARCH_USES_PG_ARCH_2) \
    $(wildcard include/config/ARCH_USES_PG_ARCH_3) \
    $(wildcard include/config/MIGRATION) \
    $(wildcard include/config/DEBUG_KMAP_LOCAL_FORCE_MAP) \
  /kw/include/linux/local_lock.h \
  /kw/include/linux/local_lock_internal.h \
  /kw/include/linux/zswap.h \
    $(wildcard include/config/ZSWAP) \
  /kw/include/linux/memory_hotplug.h \
    $(wildcard include/config/ARCH_HAS_ADD_PAGES) \
    $(wildcard include/config/MEMORY_HOTREMOVE) \
  /kw/include/linux/notifier.h \
  /kw/include/linux/srcu.h \
    $(wildcard include/config/TINY_SRCU) \
    $(wildcard include/config/NEED_SRCU_NMI_SAFE) \
  /kw/include/linux/rcu_segcblist.h \
  /kw/include/linux/srcutree.h \
  /kw/include/linux/rcu_node_tree.h \
    $(wildcard include/config/RCU_FANOUT) \
    $(wildcard include/config/RCU_FANOUT_LEAF) \
  /kw/arch/arm64/include/generated/asm/mmzone.h \
  /kw/include/asm-generic/mmzone.h \
  /kw/include/linux/topology.h \
    $(wildcard include/config/USE_PERCPU_NUMA_NODE_ID) \
    $(wildcard include/config/SCHED_SMT) \
    $(wildcard include/config/GENERIC_ARCH_TOPOLOGY) \
  /kw/include/linux/arch_topology.h \
  /kw/arch/arm64/include/asm/topology.h \
  /kw/arch/arm64/include/asm/numa.h \
  /kw/include/asm-generic/numa.h \
    $(wildcard include/config/NUMA_EMU) \
  /kw/include/asm-generic/topology.h \
  /kw/include/linux/sysctl.h \
    $(wildcard include/config/SYSCTL) \
  /kw/include/uapi/linux/sysctl.h \
  /kw/include/linux/elf.h \
    $(wildcard include/config/ARCH_HAVE_EXTRA_ELF_NOTES) \
    $(wildcard include/config/ARCH_USE_GNU_PROPERTY) \
    $(wildcard include/config/ARCH_HAVE_ELF_PROT) \
  /kw/arch/arm64/include/asm/elf.h \
    $(wildcard include/config/COMPAT_VDSO) \
  /kw/arch/arm64/include/generated/asm/user.h \
  /kw/include/asm-generic/user.h \
  /kw/include/uapi/linux/elf.h \
  /kw/include/uapi/linux/elf-em.h \
  /kw/include/linux/fs.h \
    $(wildcard include/config/FANOTIFY_ACCESS_PERMISSIONS) \
    $(wildcard include/config/FS_POSIX_ACL) \
    $(wildcard include/config/CGROUP_WRITEBACK) \
    $(wildcard include/config/IMA) \
    $(wildcard include/config/FILE_LOCKING) \
    $(wildcard include/config/FSNOTIFY) \
    $(wildcard include/config/EPOLL) \
    $(wildcard include/config/FS_DAX) \
    $(wildcard include/config/BLOCK) \
    $(wildcard include/config/UNICODE) \
  /kw/include/linux/fs/super.h \
  /kw/include/linux/fs/super_types.h \
    $(wildcard include/config/QUOTA) \
    $(wildcard include/config/FS_ENCRYPTION) \
    $(wildcard include/config/FS_VERITY) \
  /kw/include/linux/fs_dirent.h \
  /kw/include/linux/errseq.h \
  /kw/include/linux/list_lru.h \
  /kw/include/linux/shrinker.h \
    $(wildcard include/config/SHRINKER_DEBUG) \
  /kw/include/linux/xarray.h \
    $(wildcard include/config/XARRAY_MULTI) \
  /kw/include/linux/sched/mm.h \
    $(wildcard include/config/MMU_LAZY_TLB_REFCOUNT) \
    $(wildcard include/config/ARCH_HAS_MEMBARRIER_CALLBACKS) \
    $(wildcard include/config/ARCH_HAS_SYNC_CORE_BEFORE_USERMODE) \
  /kw/include/linux/sync_core.h \
    $(wildcard include/config/ARCH_HAS_PREPARE_SYNC_CORE_CMD) \
  /kw/include/linux/sched/coredump.h \
  /kw/include/linux/list_bl.h \
  /kw/include/linux/bit_spinlock.h \
  /kw/include/linux/percpu-rwsem.h \
  /kw/include/linux/rcuwait.h \
  /kw/include/linux/sched/signal.h \
    $(wildcard include/config/SCHED_AUTOGROUP) \
    $(wildcard include/config/BSD_PROCESS_ACCT) \
    $(wildcard include/config/TASKSTATS) \
  /kw/include/linux/rculist.h \
    $(wildcard include/config/PROVE_RCU_LIST) \
  /kw/include/linux/signal.h \
    $(wildcard include/config/DYNAMIC_SIGFRAME) \
    $(wildcard include/config/PROC_FS) \
  /kw/include/linux/sched/jobctl.h \
  /kw/include/linux/sched/task.h \
    $(wildcard include/config/HAVE_EXIT_THREAD) \
    $(wildcard include/config/ARCH_WANTS_DYNAMIC_TASK_STRUCT) \
    $(wildcard include/config/HAVE_ARCH_THREAD_STRUCT_WHITELIST) \
  /kw/include/linux/uaccess.h \
    $(wildcard include/config/ARCH_HAS_SUBPAGE_FAULTS) \
    $(wildcard include/config/ARCH_MEMORY_ORDER_TSO) \
    $(wildcard include/config/HARDENED_USERCOPY) \
  /kw/include/linux/fault-inject-usercopy.h \
    $(wildcard include/config/FAULT_INJECTION_USERCOPY) \
  /kw/include/linux/nospec.h \
  /kw/include/linux/ucopysize.h \
    $(wildcard include/config/HARDENED_USERCOPY_DEFAULT_ON) \
  /kw/arch/arm64/include/asm/uaccess.h \
    $(wildcard include/config/CC_HAS_ASM_GOTO_OUTPUT) \
  /kw/arch/arm64/include/asm/kernel-pgtable.h \
    $(wildcard include/config/RELOCATABLE) \
  /kw/arch/arm64/include/asm/asm-extable.h \
  /kw/arch/arm64/include/asm/mte.h \
  /kw/arch/arm64/include/asm/extable.h \
    $(wildcard include/config/BPF_JIT) \
  /kw/include/asm-generic/access_ok.h \
    $(wildcard include/config/ALTERNATE_USER_ADDRESS_SPACE) \
  /kw/include/linux/cred.h \
  /kw/include/linux/capability.h \
  /kw/include/uapi/linux/capability.h \
  /kw/include/linux/key.h \
    $(wildcard include/config/KEY_NOTIFICATIONS) \
    $(wildcard include/config/NET) \
  /kw/include/linux/assoc_array.h \
    $(wildcard include/config/ASSOCIATIVE_ARRAY) \
  /kw/include/linux/sched/user.h \
    $(wildcard include/config/VFIO_PCI_ZDEV_KVM) \
    $(wildcard include/config/IOMMUFD) \
    $(wildcard include/config/SECRETMEM) \
    $(wildcard include/config/WATCH_QUEUE) \
  /kw/include/linux/ratelimit.h \
  /kw/include/linux/pid.h \
  /kw/include/linux/rhashtable-types.h \
  /kw/include/linux/posix-timers.h \
  /kw/include/linux/alarmtimer.h \
    $(wildcard include/config/RTC_CLASS) \
  /kw/include/linux/hrtimer.h \
    $(wildcard include/config/HIGH_RES_TIMERS) \
    $(wildcard include/config/TIME_LOW_RES) \
    $(wildcard include/config/TIMERFD) \
  /kw/include/linux/hrtimer_defs.h \
  /kw/include/linux/timerqueue.h \
  /kw/include/linux/hrtimer_rearm.h \
    $(wildcard include/config/HRTIMER_REARM_DEFERRED) \
  /kw/include/linux/rcuref.h \
  /kw/include/linux/rcu_sync.h \
  /kw/include/linux/quota.h \
    $(wildcard include/config/QUOTA_NETLINK_INTERFACE) \
  /kw/include/uapi/linux/dqblk_xfs.h \
  /kw/include/linux/dqblk_v1.h \
  /kw/include/linux/dqblk_v2.h \
  /kw/include/linux/dqblk_qtree.h \
  /kw/include/linux/projid.h \
  /kw/include/uapi/linux/quota.h \
  /kw/include/linux/unicode.h \
  /kw/include/linux/dcache.h \
  /kw/include/linux/rculist_bl.h \
  /kw/include/linux/lockref.h \
    $(wildcard include/config/ARCH_USE_CMPXCHG_LOCKREF) \
  /kw/include/linux/stringhash.h \
    $(wildcard include/config/DCACHE_WORD_ACCESS) \
  /kw/include/linux/hash.h \
    $(wildcard include/config/HAVE_ARCH_HASH) \
  /kw/include/linux/vfsdebug.h \
    $(wildcard include/config/DEBUG_VFS) \
  /kw/include/linux/wait_bit.h \
  /kw/include/linux/kdev_t.h \
  /kw/include/uapi/linux/kdev_t.h \
  /kw/include/linux/path.h \
  /kw/include/linux/radix-tree.h \
  /kw/include/linux/semaphore.h \
  /kw/include/linux/fcntl.h \
    $(wildcard include/config/ARCH_32BIT_OFF_T) \
  /kw/include/uapi/linux/fcntl.h \
  /kw/arch/arm64/include/uapi/asm/fcntl.h \
  /kw/include/uapi/asm-generic/fcntl.h \
  /kw/include/uapi/linux/openat2.h \
  /kw/include/linux/migrate_mode.h \
  /kw/include/linux/delayed_call.h \
  /kw/include/linux/ioprio.h \
  /kw/include/linux/sched/rt.h \
  /kw/include/linux/iocontext.h \
    $(wildcard include/config/BLK_ICQ) \
  /kw/include/uapi/linux/ioprio.h \
  /kw/include/linux/mount.h \
  /kw/include/linux/mnt_idmapping.h \
  /kw/include/linux/slab.h \
    $(wildcard include/config/FAILSLAB) \
    $(wildcard include/config/KFENCE) \
    $(wildcard include/config/SLUB_TINY) \
    $(wildcard include/config/SLUB_DEBUG) \
    $(wildcard include/config/KMALLOC_PARTITION_RANDOM) \
    $(wildcard include/config/KMALLOC_PARTITION_TYPED) \
    $(wildcard include/config/SLAB_BUCKETS) \
    $(wildcard include/config/KVFREE_RCU_BATCHED) \
  /kw/include/linux/percpu-refcount.h \
  /kw/include/linux/rw_hint.h \
  /kw/include/linux/file_ref.h \
  /kw/include/uapi/linux/fs.h \
  /kw/include/linux/kobject.h \
    $(wildcard include/config/UEVENT_HELPER) \
    $(wildcard include/config/DEBUG_KOBJECT_RELEASE) \
  /kw/include/linux/sysfs.h \
  /kw/include/linux/kernfs.h \
    $(wildcard include/config/KERNFS) \
  /kw/include/linux/idr.h \
  /kw/include/linux/kobject_ns.h \
  /kw/include/linux/moduleparam.h \
    $(wildcard include/config/ALPHA) \
    $(wildcard include/config/PPC64) \
  /kw/include/linux/rbtree_latch.h \
  /kw/include/linux/error-injection.h \
  /kw/include/asm-generic/error-injection.h \
  /kw/arch/arm64/include/asm/module.h \
  /kw/include/asm-generic/module.h \
    $(wildcard include/config/HAVE_MOD_ARCH_SPECIFIC) \
  /kw/include/linux/platform_device.h \
    $(wildcard include/config/HAS_IOMEM) \
    $(wildcard include/config/SUSPEND) \
    $(wildcard include/config/HIBERNATE_CALLBACKS) \
    $(wildcard include/config/PM_SLEEP) \
    $(wildcard include/config/SUPERH) \
  /kw/include/linux/device.h \
    $(wildcard include/config/GENERIC_MSI_IRQ) \
    $(wildcard include/config/ENERGY_MODEL) \
    $(wildcard include/config/PINCTRL) \
    $(wildcard include/config/ARCH_HAS_DMA_OPS) \
    $(wildcard include/config/DMA_DECLARE_COHERENT) \
    $(wildcard include/config/DMA_CMA) \
    $(wildcard include/config/SWIOTLB) \
    $(wildcard include/config/SWIOTLB_DYNAMIC) \
    $(wildcard include/config/PM) \
    $(wildcard include/config/OF) \
    $(wildcard include/config/DEVTMPFS) \
  /kw/include/linux/dev_printk.h \
  /kw/include/linux/energy_model.h \
  /kw/include/linux/sched/cpufreq.h \
    $(wildcard include/config/CPU_FREQ) \
  /kw/include/linux/sched/topology.h \
    $(wildcard include/config/SCHED_CLUSTER) \
    $(wildcard include/config/SCHED_MC) \
    $(wildcard include/config/CPU_FREQ_GOV_SCHEDUTIL) \
  /kw/include/linux/sched/idle.h \
  /kw/include/linux/sched/sd_flags.h \
  /kw/include/linux/ioport.h \
  /kw/include/linux/klist.h \
  /kw/include/linux/pm.h \
    $(wildcard include/config/VT_CONSOLE_SLEEP) \
    $(wildcard include/config/CXL_SUSPEND) \
    $(wildcard include/config/PM_CLK) \
    $(wildcard include/config/PM_GENERIC_DOMAINS) \
  /kw/include/linux/device/bus.h \
    $(wildcard include/config/ACPI) \
  /kw/include/linux/device/class.h \
  /kw/include/linux/device/devres.h \
  /kw/include/linux/device/driver.h \
  /kw/include/linux/device-id/acpi.h \
  /kw/include/linux/device-id/of.h \
  /kw/arch/arm64/include/generated/asm/device.h \
  /kw/include/asm-generic/device.h \
  /kw/include/linux/pm_wakeup.h \
  /kw/include/linux/device-id/platform.h \
  /kw/include/generated/uapi/linux/version.h \
  /kw/include/media/v4l2-ctrls.h \
  /kw/include/linux/videodev2.h \
  /kw/include/uapi/linux/videodev2.h \
    $(wildcard include/config/VIDEO_ADV_DEBUG) \
  /kw/include/uapi/linux/v4l2-common.h \
  /kw/include/uapi/linux/v4l2-controls.h \
  /kw/include/media/media-request.h \
    $(wildcard include/config/MEDIA_CONTROLLER) \
  /kw/include/media/media-device.h \
  /kw/include/linux/pci.h \
    $(wildcard include/config/PCI_IOV) \
    $(wildcard include/config/PCIEAER) \
    $(wildcard include/config/PCIEPORTBUS) \
    $(wildcard include/config/PCIEASPM) \
    $(wildcard include/config/HOTPLUG_PCI_PCIE) \
    $(wildcard include/config/PCIE_PTM) \
    $(wildcard include/config/PCI_MSI) \
    $(wildcard include/config/PCIE_DPC) \
    $(wildcard include/config/PCI_ATS) \
    $(wildcard include/config/PCI_PRI) \
    $(wildcard include/config/PCI_PASID) \
    $(wildcard include/config/PCI_P2PDMA) \
    $(wildcard include/config/PCI_DOE) \
    $(wildcard include/config/PCI_NPEM) \
    $(wildcard include/config/PCI_IDE) \
    $(wildcard include/config/PCI_TSM) \
    $(wildcard include/config/PCIE_TPH) \
    $(wildcard include/config/PCI_DOMAINS_GENERIC) \
    $(wildcard include/config/PCI) \
    $(wildcard include/config/CARDBUS) \
    $(wildcard include/config/HOTPLUG_PCI) \
    $(wildcard include/config/DEBUG_FS) \
    $(wildcard include/config/PCI_DOMAINS) \
    $(wildcard include/config/PCI_QUIRKS) \
    $(wildcard include/config/PCI_MMCONFIG) \
    $(wildcard include/config/ACPI_MCFG) \
    $(wildcard include/config/X86) \
    $(wildcard include/config/EEH) \
    $(wildcard include/config/S390) \
  /kw/include/linux/device-id/pci.h \
  /kw/include/linux/interrupt.h \
    $(wildcard include/config/IRQ_FORCED_THREADING) \
    $(wildcard include/config/GENERIC_IRQ_PROBE) \
  /kw/include/linux/irqreturn.h \
  /kw/include/linux/hardirq.h \
  /kw/include/linux/context_tracking_state.h \
    $(wildcard include/config/CONTEXT_TRACKING_USER) \
    $(wildcard include/config/CONTEXT_TRACKING) \
    $(wildcard include/config/RCU_DYNTICKS_TORTURE) \
  /kw/include/linux/ftrace_irq.h \
    $(wildcard include/config/HWLAT_TRACER) \
    $(wildcard include/config/OSNOISE_TRACER) \
  /kw/include/linux/vtime.h \
    $(wildcard include/config/VIRT_CPU_ACCOUNTING) \
    $(wildcard include/config/HAVE_VIRT_CPU_ACCOUNTING_IDLE) \
    $(wildcard include/config/IRQ_TIME_ACCOUNTING) \
  /kw/arch/arm64/include/asm/hardirq.h \
  /kw/arch/arm64/include/asm/irq.h \
  /kw/include/asm-generic/irq.h \
  /kw/arch/arm64/include/asm/kvm_arm.h \
  /kw/include/asm-generic/hardirq.h \
  /kw/include/linux/irq.h \
    $(wildcard include/config/GENERIC_IRQ_EFFECTIVE_AFF_MASK) \
    $(wildcard include/config/GENERIC_IRQ_IPI) \
    $(wildcard include/config/IRQ_DOMAIN_HIERARCHY) \
    $(wildcard include/config/DEPRECATED_IRQ_CPU_ONOFFLINE) \
    $(wildcard include/config/GENERIC_IRQ_MIGRATION) \
    $(wildcard include/config/GENERIC_PENDING_IRQ) \
    $(wildcard include/config/HARDIRQS_SW_RESEND) \
    $(wildcard include/config/GENERIC_IRQ_CHIP) \
    $(wildcard include/config/GENERIC_IRQ_MULTI_HANDLER) \
  /kw/include/linux/irqhandler.h \
  /kw/include/linux/io.h \
    $(wildcard include/config/HAS_IOPORT_MAP) \
    $(wildcard include/config/STRICT_DEVMEM) \
  /kw/arch/arm64/include/asm/io.h \
  /kw/include/linux/pgtable.h \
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
  /kw/arch/arm64/include/asm/pgtable.h \
    $(wildcard include/config/ARCH_SUPPORTS_PMD_PFNMAP) \
    $(wildcard include/config/PAGE_TABLE_CHECK) \
    $(wildcard include/config/ARM64_CONTPTE) \
  /kw/arch/arm64/include/asm/proc-fns.h \
  /kw/arch/arm64/include/asm/tlbflush.h \
  /kw/include/linux/mmu_notifier.h \
  /kw/include/linux/mmap_lock.h \
  /kw/include/linux/interval_tree.h \
  /kw/arch/arm64/include/asm/fixmap.h \
    $(wildcard include/config/ACPI_APEI_GHES) \
    $(wildcard include/config/ARM_SDE_INTERFACE) \
  /kw/include/asm-generic/fixmap.h \
  /kw/arch/arm64/include/asm/por.h \
  /kw/include/linux/page_table_check.h \
  /kw/include/asm-generic/pgtable_uffd.h \
    $(wildcard include/config/PTE_MARKER_UFFD_WP) \
  /kw/arch/arm64/include/generated/asm/early_ioremap.h \
  /kw/include/asm-generic/early_ioremap.h \
    $(wildcard include/config/GENERIC_EARLY_IOREMAP) \
  /kw/include/asm-generic/io.h \
    $(wildcard include/config/GENERIC_IOMAP) \
    $(wildcard include/config/TRACE_MMIO_ACCESS) \
    $(wildcard include/config/HAS_IOPORT) \
    $(wildcard include/config/GENERIC_IOREMAP) \
  /kw/include/asm-generic/pci_iomap.h \
    $(wildcard include/config/NO_GENERIC_PCI_IOPORT_MAP) \
    $(wildcard include/config/GENERIC_PCI_IOMAP) \
  /kw/include/linux/logic_pio.h \
    $(wildcard include/config/INDIRECT_PIO) \
  /kw/include/linux/fwnode.h \
  /kw/arch/arm64/include/generated/asm/irq_regs.h \
  /kw/include/asm-generic/irq_regs.h \
  /kw/include/linux/irqdesc.h \
    $(wildcard include/config/GENERIC_IRQ_STAT_SNAPSHOT) \
    $(wildcard include/config/GENERIC_IRQ_DEBUGFS) \
    $(wildcard include/config/SPARSE_IRQ) \
    $(wildcard include/config/IRQ_DOMAIN) \
  /kw/include/linux/irq_work.h \
    $(wildcard include/config/IRQ_WORK) \
  /kw/arch/arm64/include/asm/irq_work.h \
  /kw/arch/arm64/include/generated/asm/hw_irq.h \
  /kw/include/asm-generic/hw_irq.h \
  /kw/include/linux/resource_ext.h \
  /kw/include/linux/msi_api.h \
  /kw/include/uapi/linux/pci.h \
  /kw/include/uapi/linux/pci_regs.h \
  /kw/include/linux/pci_ids.h \
  /kw/include/linux/dmapool.h \
    $(wildcard include/config/HAS_DMA) \
  /kw/include/linux/scatterlist.h \
    $(wildcard include/config/NEED_SG_DMA_LENGTH) \
    $(wildcard include/config/NEED_SG_DMA_FLAGS) \
    $(wildcard include/config/DEBUG_SG) \
    $(wildcard include/config/SGL_ALLOC) \
    $(wildcard include/config/ARCH_NO_SG_CHAIN) \
    $(wildcard include/config/SG_POOL) \
  /kw/include/linux/mm.h \
    $(wildcard include/config/HAVE_ARCH_MMAP_RND_BITS) \
    $(wildcard include/config/HAVE_ARCH_MMAP_RND_COMPAT_BITS) \
    $(wildcard include/config/PPC32) \
    $(wildcard include/config/X86_USER_SHADOW_STACK) \
    $(wildcard include/config/RISCV_USER_CFI) \
    $(wildcard include/config/ARCH_HAS_PKEYS) \
    $(wildcard include/config/ARCH_PKEY_BITS) \
    $(wildcard include/config/PARISC) \
    $(wildcard include/config/SPARC64) \
    $(wildcard include/config/HAVE_ARCH_USERFAULTFD_MINOR) \
    $(wildcard include/config/MSEAL_SYSTEM_MAPPINGS) \
    $(wildcard include/config/FIND_NORMAL_PAGE) \
    $(wildcard include/config/SHMEM) \
    $(wildcard include/config/ARCH_HAS_PTE_SPECIAL) \
    $(wildcard include/config/ARCH_SUPPORTS_PUD_PFNMAP) \
    $(wildcard include/config/ASYNC_KERNEL_PGTABLE_FREE) \
    $(wildcard include/config/SPLIT_PTE_PTLOCKS) \
    $(wildcard include/config/DEBUG_VM_RB) \
    $(wildcard include/config/PAGE_POISONING) \
    $(wildcard include/config/INIT_ON_ALLOC_DEFAULT_ON) \
    $(wildcard include/config/INIT_ON_FREE_DEFAULT_ON) \
    $(wildcard include/config/DEBUG_PAGEALLOC) \
    $(wildcard include/config/ARCH_WANT_OPTIMIZE_DAX_VMEMMAP) \
    $(wildcard include/config/HUGETLBFS) \
    $(wildcard include/config/MAPPING_DIRTY_HELPERS) \
    $(wildcard include/config/PAGE_POOL) \
  /kw/include/linux/pgalloc_tag.h \
  /kw/include/linux/range.h \
  /kw/include/linux/page_ext.h \
  /kw/include/linux/stacktrace.h \
    $(wildcard include/config/ARCH_STACKWALK) \
    $(wildcard include/config/STACKTRACE) \
    $(wildcard include/config/HAVE_RELIABLE_STACKTRACE) \
  /kw/include/linux/page_ref.h \
    $(wildcard include/config/DEBUG_PAGE_REF) \
  /kw/include/linux/memremap.h \
    $(wildcard include/config/DEVICE_PRIVATE) \
  /kw/include/linux/cacheinfo.h \
    $(wildcard include/config/ACPI_PPTT) \
    $(wildcard include/config/ARCH_HAS_CPU_CACHE_ALIASING) \
  /kw/include/linux/cpuhplock.h \
  /kw/include/linux/iommu-debug-pagealloc.h \
    $(wildcard include/config/IOMMU_DEBUG_PAGEALLOC) \
  /kw/include/linux/huge_mm.h \
    $(wildcard include/config/PGTABLE_HAS_HUGE_LEAVES) \
    $(wildcard include/config/PERSISTENT_HUGE_ZERO_FOLIO) \
  /kw/include/linux/vmstat.h \
    $(wildcard include/config/VM_EVENT_COUNTERS) \
    $(wildcard include/config/DEBUG_TLBFLUSH) \
    $(wildcard include/config/PER_VMA_LOCK_STATS) \
  /kw/include/linux/vm_event_item.h \
    $(wildcard include/config/BALLOON) \
    $(wildcard include/config/BALLOON_MIGRATION) \
  /kw/arch/arm64/include/asm/pci.h \
  /kw/include/linux/dma-mapping.h \
    $(wildcard include/config/DMA_API_DEBUG) \
    $(wildcard include/config/IOMMU_DMA) \
    $(wildcard include/config/DMA_NEED_SYNC) \
    $(wildcard include/config/NEED_DMA_MAP_STATE) \
  /kw/include/linux/dma-direction.h \
  /kw/include/asm-generic/pci.h \
  /kw/include/media/media-devnode.h \
  /kw/include/linux/poll.h \
  /kw/include/uapi/linux/poll.h \
  /kw/arch/arm64/include/generated/uapi/asm/poll.h \
  /kw/include/uapi/asm-generic/poll.h \
  /kw/include/uapi/linux/eventpoll.h \
  /kw/include/linux/cdev.h \
  /kw/include/linux/debugfs.h \
  /kw/include/linux/seq_file.h \
  /kw/include/linux/string_helpers.h \
  /kw/include/linux/ctype.h \
  /kw/include/linux/string_choices.h \
  /kw/include/media/media-entity.h \
  /kw/include/uapi/linux/media.h \
  /kw/include/media/v4l2-device.h \
    $(wildcard include/config/VIDEO_V4L2_SUBDEV_API) \
  /kw/include/media/v4l2-subdev.h \
  /kw/include/uapi/linux/v4l2-subdev.h \
  /kw/include/uapi/linux/v4l2-mediabus.h \
  /kw/include/uapi/linux/media-bus-format.h \
  /kw/include/media/v4l2-async.h \
  /kw/include/media/v4l2-common.h \
    $(wildcard include/config/VIDEO_V4L2_I2C) \
    $(wildcard include/config/SPI) \
  /kw/include/media/v4l2-dev.h \
  /kw/include/linux/i2c.h \
    $(wildcard include/config/I2C) \
    $(wildcard include/config/I2C_SLAVE) \
    $(wildcard include/config/I2C_BOARDINFO) \
    $(wildcard include/config/I2C_MUX) \
  /kw/include/linux/acpi.h \
    $(wildcard include/config/ACPI_TABLE_LIB) \
    $(wildcard include/config/ACPI_DEBUGGER) \
    $(wildcard include/config/LOONGARCH) \
    $(wildcard include/config/RISCV) \
    $(wildcard include/config/ACPI_PROCESSOR_CSTATE) \
    $(wildcard include/config/ACPI_HOTPLUG_CPU) \
    $(wildcard include/config/ACPI_HOTPLUG_IOAPIC) \
    $(wildcard include/config/X86_IO_APIC) \
    $(wildcard include/config/ACPI_WMI) \
    $(wildcard include/config/ACPI_THERMAL_LIB) \
    $(wildcard include/config/ACPI_HMAT) \
    $(wildcard include/config/ACPI_NUMA) \
    $(wildcard include/config/HIBERNATION) \
    $(wildcard include/config/ACPI_HOTPLUG_MEMORY) \
    $(wildcard include/config/ACPI_CONTAINER) \
    $(wildcard include/config/ACPI_GTDT) \
    $(wildcard include/config/ACPI_MRRM) \
    $(wildcard include/config/ACPI_EC) \
    $(wildcard include/config/GPIOLIB) \
    $(wildcard include/config/ACPI_TABLE_UPGRADE) \
    $(wildcard include/config/ACPI_WATCHDOG) \
    $(wildcard include/config/ACPI_SPCR_TABLE) \
    $(wildcard include/config/ACPI_GENERIC_GSI) \
    $(wildcard include/config/ACPI_LPIT) \
    $(wildcard include/config/ACPI_PROCESSOR_IDLE) \
    $(wildcard include/config/ACPI_PCC) \
    $(wildcard include/config/ACPI_FFH) \
  /kw/include/linux/property.h \
  /kw/include/linux/node.h \
    $(wildcard include/config/HMEM_REPORTING) \
  /kw/include/acpi/acpi.h \
  /kw/include/acpi/platform/acenv.h \
  /kw/include/acpi/platform/acgcc.h \
  /kw/include/acpi/platform/aclinux.h \
    $(wildcard include/config/ACPI_REDUCED_HARDWARE_ONLY) \
    $(wildcard include/config/ACPI_DEBUG) \
  /kw/arch/arm64/include/asm/acenv.h \
  /kw/include/acpi/acnames.h \
  /kw/include/acpi/actypes.h \
  /kw/include/acpi/acexcep.h \
  /kw/include/acpi/actbl.h \
  /kw/include/acpi/actbl1.h \
  /kw/include/acpi/actbl2.h \
  /kw/include/acpi/actbl3.h \
  /kw/include/acpi/acrestyp.h \
  /kw/include/acpi/platform/acenvex.h \
  /kw/include/acpi/platform/aclinuxex.h \
  /kw/include/acpi/platform/acgccex.h \
  /kw/include/acpi/acoutput.h \
  /kw/include/acpi/acpiosxf.h \
  /kw/include/acpi/acpixf.h \
  /kw/include/acpi/acconfig.h \
  /kw/include/acpi/acbuffer.h \
  /kw/include/acpi/acpi_numa.h \
  /kw/include/linux/fw_table.h \
    $(wildcard include/config/CXL_BUS) \
  /kw/include/acpi/acpi_bus.h \
    $(wildcard include/config/X86_ANDROID_TABLETS) \
    $(wildcard include/config/ACPI_SYSTEM_POWER_STATES_SUPPORT) \
    $(wildcard include/config/ACPI_SLEEP) \
  /kw/include/acpi/acpi_drivers.h \
    $(wildcard include/config/ACPI_DOCK) \
  /kw/include/acpi/acpi_io.h \
  /kw/arch/arm64/include/asm/acpi.h \
    $(wildcard include/config/ACPI_APEI) \
  /kw/include/linux/cpuidle.h \
    $(wildcard include/config/ARCH_NEEDS_CPU_IDLE_COUPLED) \
    $(wildcard include/config/CPU_IDLE) \
    $(wildcard include/config/ARCH_HAS_CPU_RELAX) \
  /kw/include/linux/context_tracking.h \
    $(wildcard include/config/HAVE_CONTEXT_TRACKING_USER_OFFSTACK) \
    $(wildcard include/config/CONTEXT_TRACKING_USER_FORCE) \
  /kw/include/linux/efi.h \
    $(wildcard include/config/X86_32) \
    $(wildcard include/config/EFI_ESRT) \
    $(wildcard include/config/EFI_SOFT_RESERVE) \
    $(wildcard include/config/EFI_CAPSULE_LOADER) \
    $(wildcard include/config/EFI_EMBEDDED_FIRMWARE) \
    $(wildcard include/config/LOAD_UEFI_KEYS) \
    $(wildcard include/config/XEN_EFI) \
  /kw/include/linux/proc_fs.h \
    $(wildcard include/config/PROC_PID_ARCH_STATUS) \
  /kw/include/linux/rtc.h \
    $(wildcard include/config/RTC_INTF_DEV_UIE_EMUL) \
    $(wildcard include/config/RTC_HCTOSYS_DEVICE) \
    $(wildcard include/config/RTC_NVMEM) \
    $(wildcard include/config/RTC_INTF_SYSFS) \
  /kw/include/linux/nvmem-provider.h \
    $(wildcard include/config/NVMEM) \
  /kw/include/linux/gpio/consumer.h \
    $(wildcard include/config/HTE) \
    $(wildcard include/config/GPIO_SYSFS) \
  /kw/include/linux/gpio/defs.h \
  /kw/include/uapi/linux/rtc.h \
  /kw/include/linux/pstore.h \
    $(wildcard include/config/ARM_THUMB) \
  /kw/include/linux/kmsg_dump.h \
  /kw/include/linux/reboot.h \
  /kw/include/uapi/linux/reboot.h \
  /kw/arch/arm64/include/generated/asm/emergency-restart.h \
  /kw/include/asm-generic/emergency-restart.h \
  /kw/include/linux/memblock.h \
    $(wildcard include/config/ARCH_KEEP_MEMBLOCK) \
    $(wildcard include/config/HAVE_MEMBLOCK_PHYS_MAP) \
    $(wildcard include/config/MEMTEST) \
    $(wildcard include/config/MEMBLOCK_KHO_SCRATCH) \
  /kw/arch/arm64/include/generated/asm/dma.h \
  /kw/include/asm-generic/dma.h \
  /kw/include/linux/psci.h \
    $(wildcard include/config/ARM_PSCI_FW) \
  /kw/arch/arm64/include/asm/smp_plat.h \
  /kw/include/linux/device-id/i2c.h \
  /kw/include/linux/regulator/consumer.h \
    $(wildcard include/config/REGULATOR) \
  /kw/include/linux/suspend.h \
    $(wildcard include/config/VT) \
    $(wildcard include/config/HIBERNATION_SNAPSHOT_DEV) \
    $(wildcard include/config/PM_SLEEP_DEBUG) \
    $(wildcard include/config/PM_AUTOSLEEP) \
  /kw/include/linux/swap.h \
    $(wildcard include/config/THP_SWAP) \
  /kw/include/linux/memcontrol.h \
    $(wildcard include/config/MEMCG_NMI_SAFETY_REQUIRES_ATOMIC) \
  /kw/include/linux/cgroup.h \
    $(wildcard include/config/DEBUG_CGROUP_REF) \
    $(wildcard include/config/CGROUP_CPUACCT) \
    $(wildcard include/config/SOCK_CGROUP_DATA) \
    $(wildcard include/config/CGROUP_DATA) \
    $(wildcard include/config/CGROUP_BPF) \
  /kw/include/uapi/linux/cgroupstats.h \
  /kw/include/uapi/linux/taskstats.h \
  /kw/include/linux/ns_common.h \
  /kw/include/linux/ns/ns_common_types.h \
    $(wildcard include/config/IPC_NS) \
    $(wildcard include/config/NET_NS) \
    $(wildcard include/config/PID_NS) \
    $(wildcard include/config/TIME_NS) \
    $(wildcard include/config/UTS_NS) \
  /kw/include/linux/ns/nstree_types.h \
  /kw/include/uapi/linux/nsfs.h \
  /kw/include/linux/nsproxy.h \
  /kw/include/linux/user_namespace.h \
    $(wildcard include/config/INOTIFY_USER) \
    $(wildcard include/config/FANOTIFY) \
    $(wildcard include/config/BINFMT_MISC) \
    $(wildcard include/config/PERSISTENT_KEYRINGS) \
  /kw/include/linux/rculist_nulls.h \
  /kw/include/linux/kernel_stat.h \
  /kw/include/linux/cgroup-defs.h \
    $(wildcard include/config/EXT_SUB_SCHED) \
    $(wildcard include/config/CGROUP_NET_CLASSID) \
    $(wildcard include/config/CGROUP_NET_PRIO) \
  /kw/include/linux/u64_stats_sync.h \
  /kw/arch/arm64/include/generated/asm/local64.h \
  /kw/include/asm-generic/local64.h \
  /kw/arch/arm64/include/generated/asm/local.h \
  /kw/include/asm-generic/local.h \
  /kw/include/linux/bpf-cgroup-defs.h \
    $(wildcard include/config/BPF_LSM) \
  /kw/include/linux/psi_types.h \
  /kw/include/linux/kthread.h \
  /kw/include/linux/cgroup_subsys.h \
    $(wildcard include/config/CGROUP_DEVICE) \
    $(wildcard include/config/CGROUP_FREEZER) \
    $(wildcard include/config/CGROUP_PERF) \
    $(wildcard include/config/CGROUP_HUGETLB) \
    $(wildcard include/config/CGROUP_PIDS) \
    $(wildcard include/config/CGROUP_RDMA) \
    $(wildcard include/config/CGROUP_MISC) \
    $(wildcard include/config/CGROUP_DMEM) \
    $(wildcard include/config/CGROUP_DEBUG) \
  /kw/include/linux/cgroup_namespace.h \
  /kw/include/linux/cgroup_refcnt.h \
  /kw/include/linux/page_counter.h \
  /kw/include/linux/vmpressure.h \
  /kw/include/linux/eventfd.h \
  /kw/include/uapi/linux/eventfd.h \
  /kw/include/linux/writeback.h \
  /kw/include/linux/flex_proportions.h \
  /kw/include/linux/backing-dev-defs.h \
  /kw/include/linux/blk_types.h \
    $(wildcard include/config/FAIL_MAKE_REQUEST) \
    $(wildcard include/config/BLK_CGROUP_IOCOST) \
    $(wildcard include/config/BLK_INLINE_ENCRYPTION) \
    $(wildcard include/config/BLK_DEV_INTEGRITY) \
  /kw/include/linux/bvec.h \
  /kw/include/linux/highmem.h \
  /kw/include/linux/cacheflush.h \
  /kw/arch/arm64/include/asm/cacheflush.h \
  /kw/include/linux/kgdb.h \
    $(wildcard include/config/HAVE_ARCH_KGDB) \
    $(wildcard include/config/KGDB) \
    $(wildcard include/config/KGDB_HONOUR_BLOCKLIST) \
  /kw/include/linux/kprobes.h \
    $(wildcard include/config/KRETPROBE_ON_RETHOOK) \
    $(wildcard include/config/OPTPROBES) \
    $(wildcard include/config/KPROBES_ON_FTRACE) \
  /kw/include/linux/ftrace.h \
    $(wildcard include/config/TRACER_SNAPSHOT) \
    $(wildcard include/config/HAVE_FUNCTION_GRAPH_FREGS) \
    $(wildcard include/config/FUNCTION_TRACER) \
    $(wildcard include/config/HAVE_DYNAMIC_FTRACE_WITH_ARGS) \
    $(wildcard include/config/HAVE_FTRACE_REGS_HAVING_PT_REGS) \
    $(wildcard include/config/HAVE_REGS_AND_STACK_ACCESS_API) \
    $(wildcard include/config/DYNAMIC_FTRACE_WITH_REGS) \
    $(wildcard include/config/DYNAMIC_FTRACE_WITH_ARGS) \
    $(wildcard include/config/DYNAMIC_FTRACE_WITH_DIRECT_CALLS) \
    $(wildcard include/config/DYNAMIC_FTRACE_WITH_JMP) \
    $(wildcard include/config/STACK_TRACER) \
    $(wildcard include/config/DYNAMIC_FTRACE_WITH_CALL_OPS) \
    $(wildcard include/config/FRAME_POINTER) \
    $(wildcard include/config/FUNCTION_GRAPH_RETVAL) \
    $(wildcard include/config/FTRACE_SYSCALLS) \
  /kw/include/linux/trace_recursion.h \
    $(wildcard include/config/FTRACE_RECORD_RECURSION) \
    $(wildcard include/config/FTRACE_VALIDATE_RCU_IS_WATCHING) \
  /kw/include/linux/trace_clock.h \
  /kw/arch/arm64/include/generated/asm/trace_clock.h \
  /kw/include/asm-generic/trace_clock.h \
  /kw/include/linux/kallsyms.h \
    $(wildcard include/config/KALLSYMS_ALL) \
  /kw/include/linux/ptrace.h \
  /kw/include/linux/pid_namespace.h \
    $(wildcard include/config/MEMFD_CREATE) \
  /kw/include/uapi/linux/ptrace.h \
  /kw/include/linux/seccomp.h \
    $(wildcard include/config/HAVE_ARCH_SECCOMP_FILTER) \
    $(wildcard include/config/SECCOMP_FILTER) \
    $(wildcard include/config/CHECKPOINT_RESTORE) \
    $(wildcard include/config/SECCOMP_CACHE_DEBUG) \
  /kw/include/uapi/linux/seccomp.h \
  /kw/arch/arm64/include/asm/seccomp.h \
  /kw/arch/arm64/include/generated/asm/unistd_compat_32.h \
  /kw/include/asm-generic/seccomp.h \
  /kw/include/uapi/linux/unistd.h \
  /kw/arch/arm64/include/asm/unistd.h \
  /kw/arch/arm64/include/generated/uapi/asm/unistd_64.h \
  /kw/arch/arm64/include/asm/ftrace.h \
  /kw/include/linux/compat.h \
    $(wildcard include/config/ARCH_HAS_SYSCALL_WRAPPER) \
    $(wildcard include/config/X86_X32_ABI) \
    $(wildcard include/config/COMPAT_OLD_SIGACTION) \
    $(wildcard include/config/ODD_RT_SIGACTION) \
  /kw/include/linux/sem.h \
  /kw/include/uapi/linux/sem.h \
  /kw/include/linux/ipc.h \
  /kw/include/uapi/linux/ipc.h \
  /kw/arch/arm64/include/generated/uapi/asm/ipcbuf.h \
  /kw/include/uapi/asm-generic/ipcbuf.h \
  /kw/arch/arm64/include/generated/uapi/asm/sembuf.h \
  /kw/include/uapi/asm-generic/sembuf.h \
  /kw/include/linux/socket.h \
  /kw/arch/arm64/include/generated/uapi/asm/socket.h \
  /kw/include/uapi/asm-generic/socket.h \
  /kw/arch/arm64/include/generated/uapi/asm/sockios.h \
  /kw/include/uapi/asm-generic/sockios.h \
  /kw/include/uapi/linux/sockios.h \
  /kw/include/linux/uio.h \
    $(wildcard include/config/ARCH_HAS_COPY_MC) \
  /kw/include/uapi/linux/uio.h \
  /kw/include/uapi/linux/socket.h \
  /kw/include/uapi/linux/if.h \
  /kw/include/uapi/linux/libc-compat.h \
  /kw/include/uapi/linux/hdlc/ioctl.h \
  /kw/include/uapi/linux/aio_abi.h \
  /kw/arch/arm64/include/asm/syscall_wrapper.h \
  /kw/include/linux/ftrace_regs.h \
  /kw/include/linux/objpool.h \
  /kw/include/linux/rethook.h \
  /kw/arch/arm64/include/asm/kprobes.h \
  /kw/include/asm-generic/kprobes.h \
  /kw/arch/arm64/include/asm/kgdb.h \
  /kw/include/asm-generic/cacheflush.h \
  /kw/include/linux/kmsan.h \
  /kw/include/linux/highmem-internal.h \
  /kw/include/linux/folio_batch.h \
  /kw/include/linux/bio.h \
    $(wildcard include/config/BLK_DEV_ZONED) \
  /kw/include/linux/mempool.h \
  /kw/include/linux/pagemap.h \
  /kw/include/linux/hugetlb_inline.h \
  /kw/include/uapi/linux/mempolicy.h \
  /kw/include/linux/freezer.h \
  /kw/include/uapi/regulator/regulator.h \
  /kw/include/linux/rtmutex.h \
    $(wildcard include/config/DEBUG_RT_MUTEXES) \
  /kw/include/linux/irqdomain.h \
    $(wildcard include/config/IRQ_DOMAIN_NOMAP) \
  /kw/include/linux/irqdomain_defs.h \
  /kw/include/linux/of.h \
    $(wildcard include/config/OF_DYNAMIC) \
    $(wildcard include/config/SPARC) \
    $(wildcard include/config/OF_PROMTREE) \
    $(wildcard include/config/OF_KOBJ) \
    $(wildcard include/config/OF_NUMA) \
    $(wildcard include/config/OF_OVERLAY) \
  /kw/include/uapi/linux/i2c.h \
  /kw/include/linux/spi/spi.h \
    $(wildcard include/config/SPI_SLAVE) \
    $(wildcard include/config/SPI_MASTER) \
  /kw/include/linux/device-id/spi.h \
  /kw/include/uapi/linux/spi/spi.h \
  /kw/include/media/v4l2-fh.h \
  /kw/include/media/v4l2-mediabus.h \
  /kw/include/media/v4l2-event.h \
  /kw/include/media/v4l2-ioctl.h \
  /kw/include/media/v4l2-mem2mem.h \
  /kw/include/media/videobuf2-v4l2.h \
  /kw/include/media/videobuf2-core.h \
  /kw/include/linux/dma-buf.h \
  /kw/include/linux/iosys-map.h \
  /kw/include/linux/file.h \
  /kw/include/linux/dma-fence.h \
  /kw/include/linux/pci-p2pdma.h \
  /kw/include/media/frame_vector.h \
  /kw/include/media/videobuf2-dma-contig.h \
  compat.h \
  /kw/include/linux/clk.h \
    $(wildcard include/config/COMMON_CLK) \
    $(wildcard include/config/HAVE_CLK_PREPARE) \
    $(wildcard include/config/HAVE_CLK) \
  /kw/include/linux/vmalloc.h \
    $(wildcard include/config/HAVE_ARCH_HUGE_VMALLOC) \
  /kw/arch/arm64/include/asm/vmalloc.h \
  /kw/include/linux/regmap.h \
    $(wildcard include/config/REGMAP) \
  /kw/include/linux/delay.h \
  /kw/arch/arm64/include/generated/asm/delay.h \
  /kw/include/asm-generic/delay.h \
  /kw/include/linux/iopoll.h \
  /kw/include/linux/reset.h \
    $(wildcard include/config/RESET_CONTROLLER) \
  /kw/include/linux/soc/amlogic/meson-canvas.h \
  hcodec_regs.h \
  encoder.h \
    $(wildcard include/config/AMLOGIC_MEDIA_GE2D) \

venc_v4l2.o: $(deps_venc_v4l2.o)

$(deps_venc_v4l2.o):
