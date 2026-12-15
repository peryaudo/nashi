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
them against both builds, those of blocks with the Blocks runtime of the toolchain.

Since 2026-12-13, `Sources/ObjCRuntime/build-frameworks` also builds this library and
`objcrt.o` for the Swift resource directory of each framework build. `elf/build` disables
clang's default configuration because the kept compiler's configuration links clients
against the runtime that shipped with the compiler.

A program or library with Objective-C in it is compiled with `-fobjc-runtime=ios-26.2` and linked
with `objcrt.o` and `-lobjc`:

```
clang -target <arch>-nashi-linux-gnu -fobjc-runtime=ios-26.2 -I <dir>/include -c a.m
clang -target <arch>-nashi-linux-gnu -fuse-ld=lld a.o <dir>/lib/objcrt.o -L <dir>/lib -lobjc
```

## What the port consists of

| File | What it is |
| --- | --- |
| `objcrt.h`, `objcrt.c` | The registration of an image. `objcrt.o` is linked into every image that holds Objective-C metadata. It names the image's metadata sections by the `__start_`/`__stop_` symbols the linker defines for them and hands that table to the runtime from a constructor that runs before the image's other constructors. |
| `objc-elf.h` | What the runtime's sources see in place of dyld, Mach-O and Darwin's libc: an image header, the section lookup, the image notifications, and the few libc functions glibc lacks. Written from what the runtime's own code uses; nothing is taken from dyld or from Darwin's libc. |
| `objc-elf.mm` | The list of registered images and the lookups over it, the merging of an image's `objc_imageinfo` entries, the registration entry point (`_objc_elf_register_image`, which looks for a Blocks runtime in reach of the image and calls the runtime's `map_images` and `load_images` for the one image), the registration of the library's own image, the thread count, and the entry points of blocks as method implementations. |
| `objc-blocks-elf.mm` | Blocks as objects: the class `NSBlock`, the classes made of the areas of the Blocks runtime, and what the Blocks runtime calls back (see "Blocks" below). |
| `objc-msg-arm64-elf.S` | `runtime/Messengers.subproj/objc-msg-arm64.s` rewritten for an ELF assembler, for the one configuration the port builds on aarch64. Same instructions, and one more in the cache lookup: a class without any cache (zeroed memory, see "Blocks") goes to the lookup in C instead of being read as a cache at address 0. Named macro arguments, ELF relocations, symbol types and sizes, and DWARF call frame information in place of compact unwind entries. |
| `objc-msg-x86_64-elf.S` | `runtime/Messengers.subproj/objc-msg-x86_64.s` rewritten for an ELF assembler (2026-12-06), with what `objc-msg-simulator-x86_64.s` has for the configuration of the x86_64 simulator, the one the port builds on x86_64 (below): every entry point of the original, the `_stret`, `_fpret` and `_fp2ret` forms of `objc_msgSend` and `objc_msgLookup`, `objc_msgSendSuper_stret`, `objc_msgSendSuper2_stret`, `objc_msgLookupSuper2_stret`, `method_invoke_stret`, `_objc_msgForward_stret`, the fixup entries and the `_debug` aliases. Same instructions, and: the compare of the cache lookup for a class without any cache, as on aarch64; the forwarding flag that a method-table lookup sets is the one of `objc-msg-x86_64.s` (equal for a struct return only; the simulator file sets it equal for `_fpret` and `_fp2ret` too, which would send their forwarded messages to the struct-return handler), and a cached lookup of the struct-return kind sets it equal as the uncached one does. Named macro arguments and labels, references through the GOT and the PLT, symbol types and sizes, and DWARF call frame information in place of compact unwind entries. |
| `objc-probes.h` | The dtrace probes as macros that do nothing (generated from `objc-probes.d` on Darwin). |
| `include/` | `TargetConditionals.h`, `Availability.h`, `AvailabilityMacros.h` for the Nashi target, written for the port: the target presents itself as the iOS simulator, and availability annotations expand to nothing because the target ships its own runtime. |
| `libobjc.map` | Keeps the C++ symbols of the runtime out of the library's exports. |
| `build` | Builds the library, `objcrt.o` and the header directory. |

The paragraphs `Files added:` here and `Files changed:` below are the ones `tools/license-check`
reads, with the paths from `ThirdParty/objc4/`.

Files added: `elf/README.md`,
`elf/build`,
`elf/include/Availability.h`,
`elf/include/AvailabilityMacros.h`,
`elf/include/TargetConditionals.h`,
`elf/libobjc.map`,
`elf/objc-blocks-elf.mm`,
`elf/objc-elf.h`,
`elf/objc-elf.mm`,
`elf/objc-msg-arm64-elf.S`,
`elf/objc-msg-x86_64-elf.S`,
`elf/objc-probes.h`,
`elf/objcrt.c`,
`elf/objcrt.h`.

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
  `FAST_DATA_MASK`); the page size and the 47-bit user addresses of x86_64 Linux.
- `maptable.mm`: the stub that x86_64 crashes through on a corrupt map table is declared as an ELF
  function (`.hidden`, `.type`) instead of a Mach-O private extern (2026-12-06).
- `objc-cache.mm`: the empty cache as ELF assembly; old method caches are freed only while the
  process has one thread (below).
- `objc-runtime-new.mm`, `objc-private.h`, `objc-internal.h`: assembler-level names follow
  `__USER_LABEL_PREFIX__` instead of a written `_` (unconditional; the same on Darwin); no block
  literal for the image-mutable callback; `calloc` for untagged memory; `lookUpImpOrForward`
  first calls `_objc_elf_blocks_settle` for a class that is all zero, and for any class while
  the areas of a Blocks runtime are being made classes (see "Blocks").
- `objc-exception.mm`: the exception type info and its vtable as ELF assembly, in the layout GNU
  libstdc++ reads; `__is_pointer_p` answers false.
- `objc-errors.mm`: messages go to stderr; a fatal error ends in `abort()`; a fault, for which
  Darwin files a report, is logged.
- `NSObject.mm`: `objc_retain`/`objc_release` are the C functions (no assembly fast path);
  `swift_retain`/`swift_release` are looked up when first needed; `objc_retainBlock` copies
  with the Blocks runtime the port found (`_objc_elf_block_copy`) and aborts with a message when
  the process has none.
- `objc-opt.mm`: two functions the non-preoptimized branch lacked upstream.
- `Threading/pthreads.h`: `objc_is_threaded()` from the thread count; a lock held by a thread of
  the parent is made anew in a forked child. `Threading/lockdebug.h`: two includes.
- `Protocol.h`: the class is exported. Public headers: `__unused` written as
  `__attribute__((unused))` (glibc has members of that name), `OSAtomic` replaced where absent,
  Darwin-only includes behind `__has_include`.
- `objc-class.mm`, `objc-runtime.mm`, `Protocol.mm`, `objc-load.h`, `objc-abi.h`,
  `objc-auto.h`: Darwin-only includes and the duplicate-class linker set left out.

Files changed: `runtime/NSObject.mm`,
`runtime/Protocol.h`,
`runtime/Protocol.mm`,
`runtime/Threading/lockdebug.h`,
`runtime/Threading/pthreads.h`,
`runtime/hashtable2.h`,
`runtime/maptable.h`,
`runtime/maptable.mm`,
`runtime/objc-abi.h`,
`runtime/objc-auto.h`,
`runtime/objc-cache.mm`,
`runtime/objc-class.mm`,
`runtime/objc-config.h`,
`runtime/objc-errors.mm`,
`runtime/objc-exception.mm`,
`runtime/objc-file.h`,
`runtime/objc-internal.h`,
`runtime/objc-load.h`,
`runtime/objc-opt.mm`,
`runtime/objc-os.h`,
`runtime/objc-os.mm`,
`runtime/objc-private.h`,
`runtime/objc-runtime-new.h`,
`runtime/objc-runtime-new.mm`,
`runtime/objc-runtime.mm`,
`runtime/objc-vm.h`,
`runtime/runtime.h`.

Not built on ELF: `objc-block-trampolines.mm` and the `objc-blocktramps-*.s`, `objc-sel-table.s`,
`retain-release-helpers-arm64.s`, the other messengers, `objcdt`, `markgc`.

## Configuration

The runtime is built for the iOS simulator of the machine's architecture, which
`include/TargetConditionals.h` states, with `objc4`'s own configuration of that simulator
(`runtime/objc-config.h`); nothing of one architecture's layout is carried to the other, since no
public API answers differently for it. `build` takes the messenger of the machine (`MESSENGERS`)
and, on x86_64, `-mcx16`: the atomic queue of `objc-zalloc.mm` uses a 16-byte compare-and-swap,
which every x86_64 Apple platform has by default.

On x86_64 (ported and judged since 2026-12-06, `M4/objc4-x86_64`, ADR-0060), as for the x86_64
simulator: the isa is the class pointer itself (no packed isa, reference counts in the side table;
`objc_debug_isa_class_mask` is `~7` and there is no `objc_absolute_packed_isa_class_mask`), tagged
pointers are marked in the top bit with the tag in bits 60 to 63 and the extended tag in bits 52
to 59, method caches hold the bucket pointer and the mask apart with an end marker, cached IMPs
are stored xor the class, and messages that return a structure in memory or a `long double` go
through their own entry points. The library needs `ld-linux-x86-64.so.2` for `__tls_get_addr`.

On aarch64 (kept, and judged by no machine since main `6f5098f4`: its files are assembled for
their triple by `toolchain/tests/test_messengers.py` on every machine) the runtime is built as for
the arm64 iOS simulator:
packed isa with the class in bits 3 to 54 (`ISA_MASK` 0x007ffffffffffff8, readable at run time as
`objc_debug_isa_class_mask` and as the absolute symbol `objc_absolute_packed_isa_class_mask`),
an inline reference count of 8 bits, tagged pointers marked in the top bit, method caches with the
mask in the high 16 bits beside a 48-bit bucket pointer, cached IMPs stored xor the class. clang
defines `__arm64__` for Darwin triples only; `TargetConditionals.h` defines it for aarch64.

The library needs glibc (2.38 or later as built here), `libstdc++` and `libgcc_s`. It has weak
references to a Blocks runtime and loads without one.

## Blocks (for ADR-0002)

**The choice.** The Blocks runtime of a Nashi process is the one the Swift toolchain ships:
`libBlocksRuntime.so`, built by `toolchain/build` from `src/BlocksRuntime` of the pinned
swift-corelibs-libdispatch and installed beside the standard library (`lib/swift/linux/`). Apple's
libclosure is not vendored. The reasons, by PROMPT.md §2.2 item 6:

- One runtime in a process. The toolchain's `libdispatch.so` names `libBlocksRuntime.so` as a
  dependency, so every process that loads Dispatch has that one. A libclosure beside it would
  define the same symbols
  (`_Block_copy`, `_NSConcreteStackBlock`, ...) a second time, and which blocks belonged to which
  would depend on load order.
- Nothing is added: no source in the repository, no further license, no port. The library is
  Apple's official OSS under Apache-2.0 with the Swift runtime library exception, is built for
  x86_64 and aarch64 by the toolchain's own build, needs only libc, and is maintained with the
  toolchain. libclosure is written for Darwin and would have to be ported like objc4 was.
- It has what an Objective-C runtime needs of a Blocks runtime: the areas it leaves empty for
  the classes of blocks, `_Block_use_RR2` for the functions that retain and release captured
  objects and destruct a block, and `_Block_tryRetain` and `_Block_isDeallocating` for weak
  references.

**What the port does with it** (`objc-blocks-elf.mm`). The library does not depend on the Blocks
runtime. It looks the Blocks runtime up by name at two moments:

- When an image registers: first in what the whole process sees and then in what that image and
  its dependencies see, so a runtime that arrives with a registering library, even one loaded
  for itself alone, is found before code of that image runs.
- When a block reaches the runtime whose area is still zeroed memory, which is how a Blocks
  runtime looks that came with a library that does not register (C with `-fblocks`, libdispatch,
  a Swift library) after the last one that does: at the first message to such a block, which
  `objc_retain`, `objc_release` and `objc_autorelease` send too, and in `objc_retainBlock`. The
  names are then looked up in the object that holds the area and after that in what the whole
  process sees. The messenger sends a class without a cache to `lookUpImpOrForward`, which
  calls the port first. Functions that read a block's class without a message
  (`class_getName(object_getClass(block))`, `objc_storeWeak`, `objc_setAssociatedObject`) do
  not look, and crash on such a block if none of the above came before.

The areas are made classes under a lock of the port, which a fork takes before the runtime's
own; a thread that looks a method up meanwhile waits for it. The first time a Blocks runtime is
in reach:

- `_NSConcreteStackBlock`, `_NSConcreteMallocBlock` and `_NSConcreteGlobalBlock` become classes
  (`objc_initializeClassPair`, the metaclasses in storage of this library), subclasses of
  `NSBlock`, which this library defines directly below `NSObject` (see “Block class names”
  below). A block is then an object: it can be
  sent messages, kept in a variable of type `id`, passed to a method, referred to weakly, and
  given associated objects.
- `copy` is `_Block_copy`. For a block on the heap `retain` and `release` are `_Block_copy` and
  `_Block_release`, so the count is the one the Blocks runtime keeps, whoever changes it
  (`objc_retain`, a message, `Block_copy`). For a block on the stack or a global one they change
  nothing and `retain` answers the block itself.
- The Blocks runtime is given `objc_retain` and `objc_release` for captured objects and
  `objc_destructInstance` for a block it frees (weak references are cleared, associated objects
  released).

Refused with a message and `abort()`: a second Blocks runtime in reach of a later image or
holding the area of a block that is sent a message, a
Blocks runtime that lacks one of the names above, an area that is not empty, a class already
registered under the name of one of the three classes, and `objc_retainBlock` in a process
without a Blocks runtime.

A program with blocks is compiled with `-fblocks` and linked with the library:

```
clang -target aarch64-nashi-linux-gnu -fobjc-runtime=ios-26.2 -fblocks -I <dir>/include -c a.m
clang -target aarch64-nashi-linux-gnu -fuse-ld=lld a.o <dir>/lib/objcrt.o -L <dir>/lib -lobjc \
      <toolchain>/lib/swift/linux/libBlocksRuntime.so
```

**Block class names (closed).** The ELF port registers the stack, heap and global storage areas
as `__NSStackBlock__`, `__NSMallocBlock__` and `__NSGlobalBlock__`, respectively.
Each inherits directly from `NSBlock`, which inherits from `NSObject`. The simulator
records `__NSMallocBlock__` and its chain for noncapturing and capturing Swift
blocks and for copies of both (N1–N4). The stack and global chains come from
`n9_stack_class_lookup` and `n9_global_class_lookup`. See the
[spec memo](../../../docs/spec/Foundation/BlockClasses.md#observed).
N10 records the heap name before and after copying local and file-scope Swift
block literals. N12 records malloc storage for the local Swift blocks with and
without captures before an explicit copy. N13 records the global chain for
both Dispatch destructor constants and confirms that copying the FREE constant
preserves its identity. N14 records the stack chain on a Swift completion
handler delivered to an Objective-C method and the heap chain on its distinct
copy. The storage symbols retain their `_NSConcrete…Block` names.
The Linux BlockLiterals test checks the dynamic classes and chains of stack
and global Objective-C literals and their copies. The remaining simulator
coverage for Objective-C literals is tracked in the [spec memo](../../../docs/spec/Foundation/BlockClasses.md#dynamic-classes-of-objective-c-literals).

- **The other areas** (`_NSConcreteAutoBlock`, `_NSConcreteFinalizingBlock`,
  `_NSConcreteWeakBlockVariable`) are for garbage collection, which the Blocks runtime never
  turns on here; they stay empty.
- **The count of a block** is the Blocks runtime's: 15 bits, and a block that reaches 32767
  references stays there and is never freed.
- **`Block.h`** is not among the headers `build` installs; it comes with the toolchain
  (`lib/swift/Block/Block.h` of an installed toolchain). Putting `-fblocks`, the header and the
  library on the driver's lines belongs with the link line below.

## Not ported, and open (for ADR-0002)

The means of realization is the first of PROMPT.md §6.1: the objc4 sources themselves, with image
registration and section scanning written anew for ELF. No switch under §6.2 was needed.

- **Old method caches under threads.** Darwin frees a replaced cache once no thread's program
  counter is inside the messenger. Linux shows no thread's program counter to another thread, so
  the port frees them only while the process has a single thread, and keeps them otherwise. The
  memory kept is bounded by what the caches grew through, but is not returned in a process that
  stays multithreaded. Restartable sequences (`rseq`) are the Linux facility that could close this.
- **The link line.** `objcrt.o` and `-fobjc-runtime=ios-<version>` are given by hand; making the
  driver of the Nashi target add them, and making swiftc emit its Objective-C metadata into the
  same sections, belongs to `M2/objc-metadata-elf`.
- **Upstream's tests.** `../test/` is written for Darwin (its harness uses Mach and the malloc
  zones) and has not been run against the port.
- **+load across images** sees fewer images than on Darwin, as said above; images that depend on
  each other in a cycle are registered in the order the loader initializes them.

### `imp_implementationWithBlock`

The ELF port adapts the argument-register layout from Apple's
`runtime/objc-blocktramps-x86_64.s` and `runtime/objc-blocktramps-arm64.s`.
Each live IMP owns one anonymous executable page and one copied block. The
page is writable during setup and read-execute during dispatch. Removing an
IMP unmaps its page and releases the block outside the runtime lock. As with
the upstream implementation, callers must stop using the IMP before removal.
