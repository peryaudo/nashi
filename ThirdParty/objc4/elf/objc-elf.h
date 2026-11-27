/*
 * Copyright (c) 2026 the Nashi project.
 *
 * @APPLE_LICENSE_HEADER_START@
 * 
 * This file contains Original Code and/or Modifications of Original Code
 * as defined in and that are subject to the Apple Public Source License
 * Version 2.0 (the 'License'). You may not use this file except in
 * compliance with the License. Please obtain a copy of the License at
 * http://www.opensource.apple.com/apsl/ and read it before using this
 * file.
 * 
 * The Original Code and all software distributed under the License are
 * distributed on an 'AS IS' basis, WITHOUT WARRANTY OF ANY KIND, EITHER
 * EXPRESS OR IMPLIED, AND APPLE HEREBY DISCLAIMS ALL SUCH WARRANTIES,
 * INCLUDING WITHOUT LIMITATION, ANY WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE, QUIET ENJOYMENT OR NON-INFRINGEMENT.
 * Please see the License for the specific language governing rights and
 * limitations under the License.
 * 
 * @APPLE_LICENSE_HEADER_END@
 */

/***********************************************************************
* objc-elf.h
* The runtime's view of an ELF and glibc system.
*
* The runtime is written against dyld, Mach-O and Darwin's libc. This
* header gives it, for an ELF image registered through objcrt.h, the few
* names of that vocabulary it uses (an image header, a section lookup,
* the image notifications), so that the code that reads metadata stays
* as it is upstream. Nothing here comes from dyld's or libc's sources:
* the declarations are written from what the runtime's own code needs.
**********************************************************************/

#ifndef _OBJC_ELF_H_
#define _OBJC_ELF_H_

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdarg.h>
#include <string.h>
#include <strings.h>
#include <ctype.h>
#include <errno.h>
#include <dlfcn.h>
#include <assert.h>
#include <atomic>
#include <limits.h>
#include <inttypes.h>
#include <fcntl.h>
#include <unistd.h>
#include <signal.h>
#include <time.h>
#include <pthread.h>
#include <malloc.h>
#include <link.h>
#include <execinfo.h>
#include <sys/mman.h>
#include <sys/time.h>
#include <sys/stat.h>
#include <sys/param.h>
#include <sys/types.h>
#include <sys/auxv.h>
#include <sys/syscall.h>

#include <ptrauth.h>

#include "objcrt.h"

// BSD spellings the runtime uses. Defined after the system headers, some
// of which have members of these names.
#define __unused __attribute__((unused))

// .. libc .............................................................

// The runtime asks malloc_size() of pointers that are either heap blocks or
// metadata inside an image, and frees only the former. glibc can size a
// heap block but cannot tell whether a pointer is one, so memory of a loaded
// object is told apart first. 0 for memory that malloc did not hand out.
extern size_t _objc_elf_malloc_size(const void *ptr);
static inline size_t malloc_size(const void *ptr) {
    return _objc_elf_malloc_size(ptr);
}

static inline void *reallocf(void *ptr, size_t size) {
    void *result = realloc(ptr, size);
    if (!result) free(ptr);
    return result;
}

// Qualifiers of <ptrauth.h> that the compiler's header leaves out where
// pointer authentication is off.
#ifndef __ptrauth_objc_sel
#   define __ptrauth_objc_sel
#endif
#ifndef __ptrauth_objc_method_list_pointer
#   define __ptrauth_objc_method_list_pointer
#endif
#ifndef ptrauth_function_pointer_type_discriminator
#   define ptrauth_function_pointer_type_discriminator(__type) \
        ((ptrauth_extra_data_t)0)
#endif

// Blocks. The runtime calls blocks and makes blocks that stay on the stack;
// it is built with -fblocks-runtime-optional, so it loads without a Blocks
// runtime, and copies a block only for a caller that has brought one.
extern "C" void *_Block_copy(const void *block) __attribute__((weak));
extern "C" void _Block_release(const void *block) __attribute__((weak));

// objc-blocks-elf.mm: the Blocks runtime in reach of a registering image
// (its dlopen handle, or nullptr), and objc_retainBlock.
extern void _objc_elf_blocks_init(void);
extern void _objc_elf_blocks_image(void *handle);
extern void *_objc_elf_block_copy(const void *block);
// True while areas of a Blocks runtime are being made classes;
// lookUpImpOrForward then calls _objc_elf_blocks_settle, as it does for a
// class that is all zero (an area of a Blocks runtime not met yet).
extern std::atomic<bool> _objc_elf_blocks_settling;
extern void _objc_elf_blocks_settle(const void *cls);

// C11 Annex K's memset_s, which glibc lacks: a memset the compiler must
// not remove. Returns nonzero without writing if the count exceeds the size.
static inline int memset_s(void *s, size_t smax, int c, size_t n) {
    if (!s || n > smax) return EINVAL;
    volatile unsigned char *p = (volatile unsigned char *)s;
    while (n--) *p++ = (unsigned char)c;
    return 0;
}

#define os_add_overflow(a, b, res) __builtin_add_overflow((a), (b), (res))
#define os_mul_overflow(a, b, res) __builtin_mul_overflow((a), (b), (res))

static inline char ***_NSGetEnviron(void) {
    return &environ;
}

static inline char **_NSGetProgname(void) {
    return &program_invocation_short_name;
}

// True when the process runs with privileges its user does not have.
static inline int issetugid(void) {
    return getauxval(AT_SECURE) != 0;
}

// True on the thread the process started with.
static inline int pthread_main_np(void) {
    return getpid() == (pid_t)syscall(SYS_gettid);
}

// The message a crash would carry. No crash reporter reads it; it stays
// in memory, where a debugger or a core file shows it.
extern const char *_objc_elf_crash_message;
extern const char *_objc_elf_crash_message2;
static inline const char *CRGetCrashLogMessage(void) {
    return _objc_elf_crash_message;
}
static inline void CRSetCrashLogMessage(const char *message) {
    _objc_elf_crash_message = message;
}
static inline void CRSetCrashLogMessage2(const char *message) {
    _objc_elf_crash_message2 = message;
}

// Termination reasons are Darwin's; the names keep the callers as they are.
#define OS_REASON_OBJC 0
#define OS_REASON_FLAG_ONE_TIME_FAILURE 0
#define OS_REASON_FLAG_CONSISTENT_FAILURE 0

// Darwin's feature flags and build variants. A feature has its default,
// and the debugging options kept for Apple's internal builds are open: the
// environment is already ignored for a privileged process.
#define os_feature_enabled_simple(domain, feature, default_value) (default_value)
#define os_variant_allows_internal_security_policies(subsystem) (true)

// .. images ...........................................................

// The kinds of image the runtime tells apart.
enum {
    MH_EXECUTE = 2,   // the program
    MH_DYLIB   = 6,   // a shared object; stays loaded once registered
    MH_BUNDLE  = 8,   // an image that can be unloaded; none on ELF
};

#define OBJC_ELF_HEADER_MAGIC 0x6f626a63  // 'objc'

// What the runtime keeps for a registered image: its header.
struct objc_elf_header {
    uint32_t magic;
    uint32_t filetype;
    const struct objc_elf_image *image;
    uintptr_t slide;               // load address of the ELF object
    const ElfW(Phdr) *phdr;
    size_t phnum;
    const char *path;
    uint32_t info[2];              // the image's objc_image_info, merged
};

// The API of the runtime names an image by a pointer to this type.
struct mach_header;

typedef struct objc_elf_header headerType;

// A loaded range of an image, as the runtime's data-range code reads it.
struct objc_elf_segment {
    uintptr_t vmaddr;
    size_t vmsize;
};
typedef struct objc_elf_segment segmentType;

// .. section lookup ...................................................

// The name the runtime's API has for an image's section table.
struct _dyld_section_location_info_s : objc_elf_image { };
typedef struct _dyld_section_location_info_s *_dyld_section_location_info_t;

enum _dyld_section_location_kind {
#define X(kind, name) _dyld_section_location_data_##kind = objc_elf_section_##kind,
    OBJC_ELF_SECTIONS(X)
#undef X
    _dyld_section_location_objc_image_info = objc_elf_section_image_info,
    _dyld_section_location_data_objc_fork_ok = objc_elf_section_fork_ok,
};

struct _dyld_section_info_result {
    void *buffer;
    size_t bufferSize;
};

extern struct _dyld_section_info_result
_dyld_lookup_section_info(const struct mach_header *mh,
                          _dyld_section_location_info_t info,
                          enum _dyld_section_location_kind kind);

// .. image notifications ..............................................

struct _dyld_objc_notify_mapped_info {
    const struct mach_header *mh;
    const char *path;
    _dyld_section_location_info_t sectionLocationMetadata;
    uint32_t dyldObjCRefsOptimized : 1,
             flags : 31;
};

// Nothing on ELF puts refs in read-only data that the runtime must write.
typedef void (*_dyld_objc_mark_image_mutable)(uint32_t objcImageIndex);

// .. what dyld knows about loaded images ..............................

// The header of the registered image that holds the address, or NULL.
// A header counts as an address of its own image.
extern const struct mach_header *
dyld_image_header_containing_address(const void *addr);

// The path of the loaded object that holds the address, or NULL.
extern const char *dyld_image_path_containing_address(const void *addr);

// The header of the program if it is a registered image, or NULL.
extern const struct mach_header *_dyld_get_prog_image_header(void);

// The header of the registered image a dlopen() handle stands for, or NULL.
extern const struct mach_header *_dyld_get_dlopen_image_header(void *handle);

// An identity of a registered image that no later image can have: headers
// are never freed, so it is the header's address.
typedef unsigned char uuid_t[16];
static inline bool _dyld_get_image_uuid(const struct mach_header *mh,
                                        uuid_t uuid) {
    memset(uuid, 0, sizeof(uuid_t));
    memcpy(uuid, &mh, sizeof(mh));
    return true;
}

// No memory of an image is promised to outlive every use of a pointer into
// it in a form the runtime can test cheaply, so names are always copied.
static inline bool _dyld_is_memory_immutable(const void *, size_t) {
    return false;
}

// There is no shared cache, so no image of it is overridden.
static inline bool dyld_shared_cache_some_image_overridden(void) {
    return false;
}

// Every program is built against the one SDK the target presents, the
// newest the runtime knows, so no behavior kept for older programs applies.
#define dyld_program_sdk_at_least(version) (true)

// .. calls into the port ..............................................

extern void _objc_elf_foreach_data_segment(const headerType *mhdr,
    void (*fn)(const segmentType *seg, intptr_t slide, void *ctx), void *ctx);

// The number of threads of the process.
extern size_t _objc_elf_thread_count(void);

#endif
