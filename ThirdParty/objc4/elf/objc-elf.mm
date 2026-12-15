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
* objc-elf.mm
* Image registration and lookup for ELF, and the pieces of the runtime
* that have no ELF implementation yet.
*
* On Darwin dyld tells the runtime about every image, in batches, before
* the image's initializers run. Here each image tells the runtime about
* itself, from the constructor of the objcrt.c linked into it. The loader
* runs the constructors of an image's dependencies first, so a class's
* superclass in another image is registered before the class is.
*
* A registered shared object is never unloaded: its classes, selectors and
* method lists are used in place. The runtime pins it with RTLD_NODELETE.
**********************************************************************/

#include "objc-private.h"
#include "objc-file.h"

const char *_objc_elf_crash_message;
const char *_objc_elf_crash_message2;


/***********************************************************************
* The registered images.
* Headers are added at the front and never removed or freed, so readers
* walk the list without a lock.
**********************************************************************/

struct elf_image_node {
    objc_elf_header header;
    const ElfW(Dyn) *dynamic;
    elf_image_node *next;
};

static std::atomic<elf_image_node *> RegisteredImages{nullptr};

static const elf_image_node *nodeForHeader(const void *mh)
{
    for (auto node = RegisteredImages.load(std::memory_order_acquire);
         node; node = node->next)
    {
        if (&node->header == mh) return node;
    }
    return nullptr;
}

static bool imageContains(const objc_elf_header *header, uintptr_t addr,
                          bool writableOnly)
{
    for (size_t i = 0; i < header->phnum; i++) {
        const ElfW(Phdr) *ph = &header->phdr[i];
        if (ph->p_type != PT_LOAD) continue;
        if (writableOnly && !(ph->p_flags & PF_W)) continue;
        uintptr_t start = header->slide + ph->p_vaddr;
        if (addr >= start && addr - start < ph->p_memsz) return true;
    }
    return false;
}

static const elf_image_node *nodeContaining(const void *addr)
{
    for (auto node = RegisteredImages.load(std::memory_order_acquire);
         node; node = node->next)
    {
        if (imageContains(&node->header, (uintptr_t)addr, false)) return node;
    }
    return nullptr;
}

const struct mach_header *
dyld_image_header_containing_address(const void *addr)
{
    // A Mach-O header lies inside its image, so the runtime asks with a
    // header to learn whether it is one. These headers are on the heap.
    auto node = nodeForHeader(addr);
    if (!node) node = nodeContaining(addr);
    return node ? (const struct mach_header *)&node->header : nullptr;
}

const char *dyld_image_path_containing_address(const void *addr)
{
    // The runtime asks with an image's header as well as with addresses
    // inside an image.
    auto node = nodeForHeader(addr);
    if (!node) node = nodeContaining(addr);
    if (node) return node->header.path;

    // An object without Objective-C metadata.
    Dl_info info;
    if (dladdr(addr, &info) && info.dli_fname) return info.dli_fname;
    return nullptr;
}

const struct mach_header *_dyld_get_prog_image_header(void)
{
    for (auto node = RegisteredImages.load(std::memory_order_acquire);
         node; node = node->next)
    {
        if (node->header.filetype == MH_EXECUTE)
            return (const struct mach_header *)&node->header;
    }
    return nullptr;
}

const struct mach_header *_dyld_get_dlopen_image_header(void *handle)
{
    // A header is not a handle; dlinfo() must not be given one.
    if (!handle || nodeForHeader(handle)) return nullptr;

    struct link_map *map = nullptr;
    if (dlinfo(handle, RTLD_DI_LINKMAP, &map) != 0 || !map) return nullptr;
    for (auto node = RegisteredImages.load(std::memory_order_acquire);
         node; node = node->next)
    {
        if (node->dynamic == map->l_ld)
            return (const struct mach_header *)&node->header;
    }
    return nullptr;
}

struct _dyld_section_info_result
_dyld_lookup_section_info(const struct mach_header *mh,
                          _dyld_section_location_info_t info,
                          enum _dyld_section_location_kind kind)
{
    auto header = (const objc_elf_header *)mh;
    const objc_elf_image *image = info ? info : header->image;
    const objc_elf_section &section = image->sections[kind];
    size_t size = (const char *)section.stop - (const char *)section.start;

    if (size == 0) return { nullptr, 0 };

    if (kind == _dyld_section_location_objc_image_info) {
        // One entry for the image, where the linker has put one per
        // object file.
        return { (void *)header->info, sizeof(header->info) };
    }
    return { (void *)section.start, size };
}

void _objc_elf_foreach_data_segment(const headerType *mhdr,
    void (*fn)(const segmentType *seg, intptr_t slide, void *ctx), void *ctx)
{
    for (size_t i = 0; i < mhdr->phnum; i++) {
        const ElfW(Phdr) *ph = &mhdr->phdr[i];
        if (ph->p_type != PT_LOAD || !(ph->p_flags & PF_W)) continue;
        segmentType seg = { (uintptr_t)ph->p_vaddr, (size_t)ph->p_memsz };
        fn(&seg, (intptr_t)mhdr->slide, ctx);
    }
}


/***********************************************************************
* _objc_elf_malloc_size
* malloc_size() for the runtime: 0 for NULL and for memory of a loaded
* object, the usable size of the heap block otherwise.
**********************************************************************/
static int objectContains(struct dl_phdr_info *info, size_t, void *data)
{
    uintptr_t addr = (uintptr_t)data;
    for (size_t i = 0; i < info->dlpi_phnum; i++) {
        const ElfW(Phdr) *ph = &info->dlpi_phdr[i];
        if (ph->p_type != PT_LOAD) continue;
        uintptr_t start = info->dlpi_addr + ph->p_vaddr;
        if (addr >= start && addr - start < ph->p_memsz) return 1;
    }
    return 0;
}

size_t _objc_elf_malloc_size(const void *ptr)
{
    if (!ptr) return 0;
    if (nodeContaining(ptr)) return 0;
    if (dl_iterate_phdr(objectContains, (void *)ptr)) return 0;
    return malloc_usable_size((void *)ptr);
}


/***********************************************************************
* mergedImageInfo
* The linker concatenates the objc_imageinfo entries of an image's object
* files, where the Mach-O linker merges them into one. Combine them into
* what holds for the whole image.
**********************************************************************/
static bool mergedImageInfo(const objc_elf_image *image, const char *path,
                            uint32_t merged[2])
{
    enum : uint32_t {
        // objc-abi.h, objc_image_info
        DyldCategoriesOptimized = 1<<0,
        SupportsGC = 1<<1,
        RequiresGC = 1<<2,
        OptimizedByDyld = 1<<3,
        SignedClassRO = 1<<4,
        IsSimulated = 1<<5,
        HasCategoryClassProperties = 1<<6,
        OptimizedByDyldClosure = 1<<7,
        SwiftUnstableVersionMask = 0xffu << 8,
        SwiftStableVersionMask = 0xffffu << 16,

        // true of the image only if true of every object file
        AllOf = SignedClassRO | HasCategoryClassProperties,
        // true of the image if true of any object file
        AnyOf = SupportsGC | RequiresGC | IsSimulated,
        // set by dyld, which is not here
        Never = DyldCategoriesOptimized | OptimizedByDyld
                | OptimizedByDyldClosure,
    };

    const objc_elf_section &section =
        image->sections[objc_elf_section_image_info];
    size_t size = (const char *)section.stop - (const char *)section.start;
    if (size == 0) return false;
    if (size % (2 * sizeof(uint32_t)) != 0) {
        _objc_fatal("%s: the objc_imageinfo section has %zu bytes, which "
                    "is not a whole number of entries", path, size);
    }

    uint32_t all = AllOf, any = 0, swiftUnstable = 0, swiftStable = 0;
    for (size_t offset = 0; offset < size; offset += 2 * sizeof(uint32_t)) {
        uint32_t entry[2];
        memcpy(entry, (const char *)section.start + offset, sizeof(entry));
        if (entry[0] != 0) {
            _objc_fatal("%s: objc_imageinfo entry %zu has version %u; "
                        "the runtime knows version 0", path,
                        offset / (2 * sizeof(uint32_t)), entry[0]);
        }
        all &= entry[1];
        any |= entry[1] & AnyOf;
        swiftUnstable = std::max(swiftUnstable,
                                 entry[1] & SwiftUnstableVersionMask);
        swiftStable = std::max(swiftStable,
                               entry[1] & SwiftStableVersionMask);
    }

    merged[0] = 0;
    merged[1] = (all | any | swiftUnstable | swiftStable) & ~(uint32_t)Never;
    return true;
}


/***********************************************************************
* _objc_elf_register_image
* Called by an image's objcrt.c constructor, and for the runtime's own
* image by the constructor below. Reads the image's metadata and calls
* its +load methods, as dyld's two notifications do on Darwin.
**********************************************************************/

struct find_object_ctx {
    uintptr_t addr;
    unsigned index;
    bool found;
    bool isProgram;
    uintptr_t slide;
    const ElfW(Phdr) *phdr;
    size_t phnum;
};

static int findObject(struct dl_phdr_info *info, size_t, void *data)
{
    auto ctx = (find_object_ctx *)data;
    unsigned index = ctx->index++;
    for (size_t i = 0; i < info->dlpi_phnum; i++) {
        const ElfW(Phdr) *ph = &info->dlpi_phdr[i];
        if (ph->p_type != PT_LOAD) continue;
        uintptr_t start = info->dlpi_addr + ph->p_vaddr;
        if (ctx->addr >= start && ctx->addr - start < ph->p_memsz) {
            ctx->found = true;
            // The loader reports the program first.
            ctx->isProgram = (index == 0);
            ctx->slide = info->dlpi_addr;
            ctx->phdr = info->dlpi_phdr;
            ctx->phnum = info->dlpi_phnum;
            return 1;
        }
    }
    return 0;
}

// Set once this library's own image, which holds NSBlock, has been read.
static bool LibobjcImageRead;

void _objc_elf_register_image(const struct objc_elf_image *image)
{
    if (image->version != OBJC_ELF_IMAGE_VERSION
        || image->section_count != objc_elf_section_count)
    {
        _objc_fatal("an image registered with version %u and %u sections of "
                    "the registration format; this runtime reads version %u "
                    "with %u sections (the image's objcrt.o and libobjc "
                    "come from different builds)",
                    image->version, image->section_count,
                    (unsigned)OBJC_ELF_IMAGE_VERSION,
                    (unsigned)objc_elf_section_count);
    }

    _objc_init();

    find_object_ctx found = {};
    found.addr = (uintptr_t)image->dso;
    dl_iterate_phdr(findObject, &found);
    if (!found.found) {
        _objc_fatal("an image registered from %p, which the loader does not "
                    "know as part of a loaded object", image->dso);
    }

    Dl_info dlinfo;
    const char *name = "?";
    if (dladdr(image->dso, &dlinfo) && dlinfo.dli_fname) name = dlinfo.dli_fname;

    for (auto node = RegisteredImages.load(std::memory_order_acquire);
         node; node = node->next)
    {
        if (node->header.phdr == found.phdr) {
            _objc_fatal("%s registered twice (is objcrt.o linked into it "
                        "more than once?)", name);
        }
    }

    auto node = (elf_image_node *)calloc(1, sizeof(elf_image_node));
    node->header.magic = OBJC_ELF_HEADER_MAGIC;
    node->header.filetype = found.isProgram ? MH_EXECUTE : MH_DYLIB;
    node->header.image = image;
    node->header.slide = found.slide;
    node->header.phdr = found.phdr;
    node->header.phnum = found.phnum;
    node->header.path = strdup(name);
    for (size_t i = 0; i < found.phnum; i++) {
        if (found.phdr[i].p_type == PT_DYNAMIC) {
            node->dynamic =
                (const ElfW(Dyn) *)(found.slide + found.phdr[i].p_vaddr);
        }
    }
    bool hasInfo = mergedImageInfo(image, name, node->header.info);

    void *handle = nullptr;
    if (!found.isProgram) {
        // Keep the object loaded: the runtime uses its metadata in place.
        handle = dlopen(name, RTLD_NOLOAD | RTLD_NODELETE | RTLD_LAZY);
        if (!handle) {
            _objc_fatal("%s: cannot be kept loaded (%s)", name, dlerror());
        }
    }

    node->next = RegisteredImages.load(std::memory_order_relaxed);
    RegisteredImages.store(node, std::memory_order_release);

    // Blocks become objects before code of the image can run.
    if (LibobjcImageRead) {
        _objc_elf_blocks_image(handle);
    }

    if (!hasInfo) {
        // objcrt.o without any Objective-C in the image.
        return;
    }

    _dyld_objc_notify_mapped_info info = {
        (const struct mach_header *)&node->header,
        node->header.path,
        (_dyld_section_location_info_t)image,
        0, 0
    };
    map_images(1, &info, [](uint32_t) { });
    load_images(&info);
}


/***********************************************************************
* The runtime's own image.
* The classes the runtime defines (NSObject, Protocol) are metadata like
* any other. objcrt.c's constructor has a priority, which would run it
* before this library's C++ static constructors; this one has none, and
* this file is linked last, so it runs after them.
**********************************************************************/

#define X(kind, name)                                                       \
    extern const char __start_##name[]                                      \
        __attribute__((weak, visibility("hidden")));                        \
    extern const char __stop_##name[]                                       \
        __attribute__((weak, visibility("hidden")));
OBJC_ELF_SECTIONS(X)
#undef X

static struct objc_elf_image libobjcImage = {
    OBJC_ELF_IMAGE_VERSION,
    objc_elf_section_count,
    &libobjcImage,
    {
#define X(kind, name) { __start_##name, __stop_##name },
        OBJC_ELF_SECTIONS(X)
#undef X
    },
};

__attribute__((constructor, used))
static void libobjc_elf_init(void)
{
    _objc_elf_register_image(&libobjcImage);
    LibobjcImageRead = true;
    _objc_elf_blocks_init();
    _objc_elf_blocks_image(nullptr);
}


/***********************************************************************
* _objc_elf_thread_count
* The number of threads of the process, or SIZE_MAX if it cannot be read.
**********************************************************************/
size_t _objc_elf_thread_count(void)
{
    // /proc/self/stat: pid (comm) state ppid ... with num_threads the
    // 20th field. comm may hold spaces and parentheses; it ends at the
    // last ')'.
    char buf[1024];
    int fd = open("/proc/self/stat", O_RDONLY | O_CLOEXEC);
    if (fd < 0) return SIZE_MAX;
    ssize_t n;
    do {
        n = read(fd, buf, sizeof(buf) - 1);
    } while (n < 0 && errno == EINTR);
    close(fd);
    if (n <= 0) return SIZE_MAX;
    buf[n] = '\0';

    char *p = strrchr(buf, ')');
    if (!p) return SIZE_MAX;
    p++;
    // p is before field 3; skip to field 20.
    for (int field = 3; field < 20; field++) {
        while (*p == ' ') p++;
        while (*p && *p != ' ') p++;
    }
    while (*p == ' ') p++;
    char *end;
    errno = 0;
    unsigned long long count = strtoull(p, &end, 10);
    if (end == p || errno || count == 0) return SIZE_MAX;
    return (size_t)count;
}


/***********************************************************************
* Blocks as method implementations.
* Replace (self, _cmd) with (block, self), leaving the other arguments
* and any indirect return address in place, as in objc-blocktramps-*.s.
* Each IMP owns a mapping that is writable during setup and executable
* after publication. The block pointer follows the position-independent code.
**********************************************************************/

extern "C" {
extern const char elfBlockIMPStart[], elfBlockIMPEnd[];
#if defined(__x86_64__)
extern const char elfBlockStretIMPStart[], elfBlockStretIMPEnd[];
#endif
}

asm(".pushsection .text\n"
#if defined(__x86_64__)
    "elfBlockIMPStart:\n"
    "endbr64\n"
    "movq %rdi, %rsi\n"
    "movq elfBlockIMPEnd(%rip), %rdi\n"
    "jmp *16(%rdi)\n"
    ".p2align 3\n"
    "elfBlockIMPEnd:\n"
    "elfBlockStretIMPStart:\n"
    "endbr64\n"
    "movq %rsi, %rdx\n"
    "movq elfBlockStretIMPEnd(%rip), %rsi\n"
    "jmp *16(%rsi)\n"
    ".p2align 3\n"
    "elfBlockStretIMPEnd:\n"
#elif defined(__aarch64__)
    "elfBlockIMPStart:\n"
    "hint #34\n" // bti c
    "mov x1, x0\n"
    "ldr x0, elfBlockIMPEnd\n"
    "ldr x16, [x0, #16]\n"
    "br x16\n"
    ".p2align 3\n"
    "elfBlockIMPEnd:\n"
#else
#error Unsupported block IMP ABI
#endif
    ".popsection\n");

struct BlockIMP {
    void *code;
    size_t size;
    id block;
    BlockIMP *next;
};

static BlockIMP *BlockIMPs; // Protected by runtimeLock.

void _imp_implementationWithBlock_init(void)
{
}

IMP _imp_implementationWithBlockNoCopy(id block)
{
    lockdebug::assert_locked(&runtimeLock.get());
    const char *start = elfBlockIMPStart;
    const char *end = elfBlockIMPEnd;
#if defined(__x86_64__)
    // In a block with a signature, bit 29 marks indirect return.
    constexpr uint32_t signatureAndStret = (1U << 30) | (1U << 29);
    uint32_t flags;
    memcpy(&flags, (const char *)block + sizeof(void *), sizeof flags);
    if ((flags & signatureAndStret) == signatureAndStret) {
        start = elfBlockStretIMPStart;
        end = elfBlockStretIMPEnd;
    }
#endif
    size_t codeSize = (uintptr_t)end - (uintptr_t)start;
    size_t size = codeSize + sizeof block;
    void *code = mmap(nullptr, size, PROT_READ | PROT_WRITE,
                      MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (code == MAP_FAILED) _objc_fatal("cannot allocate block IMP: %s", strerror(errno));
    memcpy(code, start, codeSize);
    memcpy((char *)code + codeSize, &block, sizeof block);
    __builtin___clear_cache((char *)code, (char *)code + codeSize);
    if (mprotect(code, size, PROT_READ | PROT_EXEC) != 0)
        _objc_fatal("cannot make block IMP executable: %s", strerror(errno));
    BlockIMPs = new BlockIMP{code, size, block, BlockIMPs};
    return (IMP)code;
}

IMP imp_implementationWithBlock(id block)
{
    id copy = (id)_objc_elf_block_copy(block);
    mutex_locker_t lock(runtimeLock);
    return _imp_implementationWithBlockNoCopy(copy);
}

id imp_getBlock(IMP anImp)
{
    mutex_locker_t lock(runtimeLock);
    for (auto entry = BlockIMPs; entry; entry = entry->next) {
        if (entry->code == (void *)anImp) return entry->block;
    }
    return nil;
}

BOOL imp_removeBlock(IMP anImp)
{
    BlockIMP *removed;
    {
        mutex_locker_t lock(runtimeLock);
        auto link = &BlockIMPs;
        while (*link && (*link)->code != (void *)anImp) link = &(*link)->next;
        if (!*link) return NO;
        removed = *link;
        *link = removed->next;
        if (munmap(removed->code, removed->size) != 0)
            _objc_fatal("cannot unmap block IMP: %s", strerror(errno));
    }
    objc_release(removed->block);
    delete removed;
    return YES;
}
