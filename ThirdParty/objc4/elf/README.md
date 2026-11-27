# The ELF port of objc4

This directory, together with changes inside `../runtime/`, ports Apple's Objective-C runtime
(objc4-951.7, see `../VERSION`) to ELF and glibc as a shared library of its own, `libobjc.so.A`.
Everything here is part of that library and under the license of `../APPLE_LICENSE`; nothing of it
is used outside `ThirdParty/objc4/` except by linking against the library and including its
headers.

The port was made on 2026-11-26 for the Nashi project. This file is the record of the
modifications the license asks for: what was added, what was changed in Apple's files, and what
is not ported.

## Building

```
ThirdParty/objc4/elf/build --clang <clang of the pinned toolchain> --out <directory> [--debug]
```

makes `lib/libobjc.so.A` (with the link `lib/libobjc.so`), `lib/objcrt.o` and `include/` in the
directory. `--debug` compiles the runtime's assertions and its lock-order checks in. The tests are
`toolchain/tests/test_objc4.py` with the programs in `toolchain/tests/objc4/`; `make check` runs
them against both builds.

A program or library with Objective-C in it is compiled with `-fobjc-runtime=ios-26.2` and linked
with `objcrt.o` and `-lobjc`:

```
clang -target aarch64-nashi-linux-gnu -fobjc-runtime=ios-26.2 -I <dir>/include -c a.m
clang -target aarch64-nashi-linux-gnu -fuse-ld=lld a.o <dir>/lib/objcrt.o -L <dir>/lib -lobjc
```

## What the port consists of

| File | What it is |
| --- | --- |
| `objcrt.h`, `objcrt.c` | The registration of an image. `objcrt.o` is linked into every image that holds Objective-C metadata. It names the image's metadata sections by the `__start_`/`__stop_` symbols the linker defines for them and hands that table to the runtime from a constructor that runs before the image's other constructors. |
| `objc-elf.h` | What the runtime's sources see in place of dyld, Mach-O and Darwin's libc: an image header, the section lookup, the image notifications, and the few libc functions glibc lacks. Written from what the runtime's own code uses; nothing is taken from dyld or from Darwin's libc. |
| `objc-elf.mm` | The list of registered images and the lookups over it, the merging of an image's `objc_imageinfo` entries, the registration entry point (`_objc_elf_register_image`, which calls the runtime's `map_images` and `load_images` for the one image), the registration of the library's own image, the thread count, and the entry points of blocks as method implementations. |
| `objc-msg-arm64-elf.S` | `runtime/Messengers.subproj/objc-msg-arm64.s` rewritten for an ELF assembler, for the one configuration the port builds. Same instructions; named macro arguments, ELF relocations, symbol types and sizes, and DWARF call frame information in place of compact unwind entries. |
| `objc-probes.h` | The dtrace probes as macros that do nothing (generated from `objc-probes.d` on Darwin). |
| `include/` | `TargetConditionals.h`, `Availability.h`, `AvailabilityMacros.h` for the Nashi target, written for the port: the target presents itself as the iOS simulator, and availability annotations expand to nothing because the target ships its own runtime. |
| `libobjc.map` | Keeps the C++ symbols of the runtime out of the library's exports. |
| `build` | Builds the library, `objcrt.o` and the header directory. |

## How images are registered

The compiler puts Apple-format metadata into ELF sections named like the Mach-O ones without the
leading `__` (`objc_classlist`, `objc_catlist`, `objc_protolist`, `objc_selrefs`, `objc_classrefs`,
`objc_superrefs`, `objc_protorefs`, `objc_nlclslist`, `objc_nlcatlist`, `objc_imageinfo`, and the
others `objcrt.h` lists). The pinned clang does so unpatched when given `-fobjc-runtime=ios-<version>`.

- Each image registers itself from the constructor in its `objcrt.o`. The loader runs the
  constructors of an image's dependencies first, so a superclass in another image is registered
  before its subclass. The runtime reads the image's metadata and calls its `+load` methods before
  the constructor returns. On Darwin all images of a launch are read before any `+load` runs;
  here the images are read one after another, so a `+load` sees the classes of its own image and
  of the images it depends on, and not those of images that depend on it.
- The library registers its own image (`NSObject`, `Protocol`) from an ordinary constructor in
  `objc-elf.mm`, linked last so that it runs after the library's C++ static constructors.
- The linker concatenates the `objc_imageinfo` entries of an image's object files; the runtime
  merges them into one (`mergedImageInfo`).
- A registered shared object is never unloaded: the runtime uses its classes, selectors and method
  lists in place, as on Darwin, where a library with Objective-C is never unloaded either. The
  runtime pins the object with `RTLD_NODELETE`; `dlclose()` succeeds and changes nothing. No image
  is of the kind the runtime calls a bundle, and `unmap_image` is not called.
- Refused with a message and `abort()`: a registration of another format version, an image that
  registers twice (two `objcrt.o` in it), an `objc_imageinfo` section that is not a whole number
  of entries or holds an unknown version, an image that cannot be pinned.

## Changes in Apple's files

All are conditional on `OBJC_ELF` (defined in `runtime/objc-config.h` for ELF on Linux) or on
`__has_include`, except where noted, so the files still read as upstream for Darwin.

- `objc-config.h`: `OBJC_ELF`; no shared-cache optimizations (`SUPPORT_PREOPT 0`); the pthreads
  threading package (`Threading/pthreads.h`: pthread mutexes, pthread keys, `thread_local`).
- `objc-os.h`, `objc-os.mm`, `objc-file.h`: `objc-elf.h` in place of the Darwin headers; the image
  header and data-segment walk for ELF; no `__OBJC` segment, no arm64e check, no initializer
  offsets (the loader runs the library's static constructors); `_objc_init` registers no dyld
  callbacks and registers the fork handlers with `pthread_atfork`, which libSystem does on Darwin;
  the cover for `__cxa_atexit` is hidden.
- `objc-vm.h`, `objc-runtime-new.h`: 48-bit user addresses on aarch64 (`OBJC_VM_MAX_ADDRESS`,
  `FAST_DATA_MASK`).
- `objc-cache.mm`: the empty cache as ELF assembly; old method caches are freed only while the
  process has one thread (below).
- `objc-runtime-new.mm`, `objc-private.h`, `objc-internal.h`: assembler-level names follow
  `__USER_LABEL_PREFIX__` instead of a written `_` (unconditional; the same on Darwin); no block
  literal for the image-mutable callback; `calloc` for untagged memory.
- `objc-exception.mm`: the exception type info and its vtable as ELF assembly, in the layout GNU
  libstdc++ reads; `__is_pointer_p` answers false.
- `objc-errors.mm`: messages go to stderr; a fatal error ends in `abort()`; a fault, for which
  Darwin files a report, is logged.
- `NSObject.mm`: `objc_retain`/`objc_release` are the C functions (no assembly fast path);
  `swift_retain`/`swift_release` are looked up when first needed; `objc_retainBlock` needs a
  Blocks runtime in the process.
- `objc-opt.mm`: two functions the non-preoptimized branch lacked upstream.
- `Threading/pthreads.h`: `objc_is_threaded()` from the thread count; a lock held by a thread of
  the parent is made anew in a forked child. `Threading/lockdebug.h`: two includes.
- `Protocol.h`: the class is exported. Public headers: `__unused` written as
  `__attribute__((unused))` (glibc has members of that name), `OSAtomic` replaced where absent,
  Darwin-only includes behind `__has_include`.
- `objc-class.mm`, `objc-runtime.mm`, `Protocol.mm`, `objc-load.h`, `objc-abi.h`,
  `objc-auto.h`: Darwin-only includes and the duplicate-class linker set left out.

Not built on ELF: `objc-block-trampolines.mm` and the `objc-blocktramps-*.s`, `objc-sel-table.s`,
`retain-release-helpers-arm64.s`, the other messengers, `objcdt`, `markgc`.

## Configuration

The runtime is built as for the arm64 iOS simulator, which `include/TargetConditionals.h` states:
packed isa with the class in bits 3 to 54 (`ISA_MASK` 0x007ffffffffffff8, readable at run time as
`objc_debug_isa_class_mask` and as the absolute symbol `objc_absolute_packed_isa_class_mask`),
an inline reference count of 8 bits, tagged pointers marked in the top bit, method caches with the
mask in the high 16 bits beside a 48-bit bucket pointer, cached IMPs stored xor the class. clang
defines `__arm64__` for Darwin triples only; `TargetConditionals.h` defines it for aarch64.

The library needs glibc (2.38 or later as built here), `libstdc++` and `libgcc_s`. It has weak
references to a Blocks runtime and loads without one.

## Not ported, and open (for ADR-0002)

The means of realization is the first of PROMPT.md §6.1: the objc4 sources themselves, with image
registration and section scanning written anew for ELF. No switch under §6.2 was needed.

- **x86_64.** There is no ELF messenger for it; `build` refuses the machine with status 2.
  `objc-msg-x86_64.s` has to be rewritten as `objc-msg-arm64.s` was, and could not be run here.
- **Blocks as method implementations.** `imp_implementationWithBlock` aborts with a message:
  upstream builds its trampolines by remapping pages with Mach calls. `imp_getBlock` and
  `imp_removeBlock` answer that no IMP was made from a block, which is true.
- **Old method caches under threads.** Darwin frees a replaced cache once no thread's program
  counter is inside the messenger. Linux shows no thread's program counter to another thread, so
  the port frees them only while the process has a single thread, and keeps them otherwise. The
  memory kept is bounded by what the caches grew through, but is not returned in a process that
  stays multithreaded. Restartable sequences (`rseq`) are the Linux facility that could close this.
- **Blocks runtime.** Which one the process uses is the decision of `M2/blocks-runtime`; the
  runtime calls `_Block_copy` through a weak reference and aborts with a message if a block must
  be copied and there is none.
- **The link line.** `objcrt.o` and `-fobjc-runtime=ios-<version>` are given by hand; making the
  driver of the Nashi target add them, and making swiftc emit its Objective-C metadata into the
  same sections, belongs to `M2/objc-metadata-elf`.
- **Upstream's tests.** `../test/` is written for Darwin (its harness uses Mach and the malloc
  zones) and has not been run against the port.
- **+load across images** sees fewer images than on Darwin, as said above; images that depend on
  each other in a cycle are registered in the order the loader initializes them.
