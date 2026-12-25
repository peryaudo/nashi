<!-- SPDX-License-Identifier: Apache-2.0 -->
# toolchain

The Swift fork of Nashi (PROMPT.md §6.1): pins, patches and scripts. The sources and the build
tree of the fork are never in git and never inside a worktree. They lie in `$NASHI_TOOLCHAIN_DIR`
(default `~/.cache/nashi-toolchain`), one checkout shared by the root checkout and every item worktree.

| File | What it is |
| --- | --- |
| `SWIFT_VERSION` | The Swift release the fork is based on (ADR-0003). |
| `PINS.json` | Every source repository of that release, with URL, tag and commit. |
| `fetch` | Checks the pinned repositories out, and verifies a checkout. |
| `patches/<repository>/` | The patch series of the fork: `git format-patch` files, applied in order by `build`. |
| `build` | Applies the series to a copy of the checkout and builds swiftc and the standard library from it, as a background job; installs `objcrt.o`, sets clang up for the target and builds the standard library of the target; keeps the compilers of the last job that ended with status 0. `--without-assertions` makes the second compiler of the Work steps in `build-noassert/` (`harness/build-kinds.md`). |
| `rebase` | Applies the series, made on one Swift release, to another, and says of each patch whether it applied ("Tracking upstream" below). |
| `tests/test_fetch.py` | Tests of `fetch` and `PINS.json`; `make check` runs them. |
| `tests/test_build.py` | Tests of `build`, with stand-ins for the compiler build, the runtime build and the build of the target's library; `make check` runs them, and through this file the tests below it but those of `fetch`. |
| `tests/test_target.py` | Tests of the target, with the compiler that `build` kept of the last good build; sources for them in `tests/target/`. |
| `tests/test_objc4.py` | Tests of the Objective-C runtime of `ThirdParty/objc4`, built with the clang of the build tree; sources in `tests/objc4/`. |
| `tests/test_messengers.py` | The messenger of the runtime and the forward handler of `Sources/ObjCRuntime` of every architecture, assembled for its own triple by the clang of the build tree on a machine of either: the entry points and their unwind information. |
| `tests/test_objc_metadata.py` | Tests of the Objective-C metadata swiftc and clang emit for the target and of how an image registers it, with the compilers `build` kept; sources in `tests/objc_metadata/`. |
| `tests/test_stdlib.py` | Tests of the standard library of the target, with the compilers `build` kept and the triple alone: programs that are compiled, linked and run; sources in `tests/stdlib/`. |
| `tests/test_dispatch.py` | Tests of the Swift overlay of libdispatch on the target, with the compiler `build` kept and the triple alone; the program in `tests/dispatch/`. |
| `tests/test_acceptance.py` | Tests that give the kept compilers to the runner of the acceptance tests of M2. |
| `tests/test_rebase.py` | Tests of `rebase`, on a fixture repository with releases that merge, conflict and hold a patch already. |

## The pins

`PINS.json` (schema 1; `toolchain/fetch --help` states the format) lists the repositories that the
release's own checkout configuration names: the file `utils/update_checkout/update-checkout-config.json`
of `swiftlang/swift` at the tag `swift-<SWIFT_VERSION>-RELEASE`, branch scheme
`release/<SWIFT_VERSION>`. Of that scheme it holds every repository that is hosted by Apple's
official organizations on GitHub (`swiftlang` and `apple`, PROMPT.md §2.1.4 and §2.2.8) and that
upstream checks out on Linux. `swift`, `llvm-project`, `cmark` and `swift-syntax` are what the
compiler itself is built from; the others are what the standard library's companions and the rest
of a release toolchain are built from, kept so that later work does not have to pin again.

Each entry's tag is the release tag where the scheme names the release branch, and the version
tag where the scheme names one. Each commit is what that tag stood for on github.com when the pin
was written (`git ls-remote`, annotated tags peeled); `fetch` fails if the tag ever stands for
another commit.

Left out, on purpose:

- repositories of the scheme that are not Apple's (CMake, Ninja, curl, libxml2, zlib, brotli,
  BoringSSL, wasi-libc, WasmKit, mimalloc): the build tools come from the system, and the others
  serve products that a build of swiftc and the standard library does not include;
- `swift-xcode-playground-support`, which upstream checks out on Darwin only.

To move to another Swift release: change `SWIFT_VERSION` (an ADR, PROMPT.md §3), take the list
from that release's configuration file, resolve each tag with `git ls-remote`, and rewrite
`PINS.json`. `toolchain/fetch --check-pins` and the tests hold the two files together. The patch
series moves with it as "Tracking upstream" below says.

## Fetching and checking

```
toolchain/fetch                 # check out every pinned repository (network)
toolchain/fetch swift cmark     # only those named
toolchain/fetch --check         # verify the checkout: no network, nothing written
toolchain/fetch --check-pins    # verify PINS.json alone
```

`fetch` takes each repository's pinned tag with depth 1 and no other ref, fails unless the tag is
exactly the pinned commit, and checks that commit out into `$NASHI_TOOLCHAIN_DIR/<name>`, the
directory names upstream's build scripts expect. A repository that is already at its pin and
clean is `present` and not fetched again, so a run that was interrupted or that failed for some
repositories is continued by running again. A checkout at another commit, or with a changed or
untracked file, fails and is left as it is: move it away and run again. Only an untracked file
that the checkout's own tracked `.gitignore` files ignore is let through; replacement refs, the
user's git configuration and ignore file, `.git/info/exclude`, and index entries marked
assume-unchanged or skip-worktree do not hide a difference from the pinned commit. The tool never deletes a
checkout, refuses a directory inside a git worktree, and builds nothing.

`--mirror <dir>` fetches `<dir>/<owner>/<name>.git` in place of
`https://github.com/<owner>/<name>.git`; the tests use it with fixture repositories.

Exit status: 0; 1 when a repository or a check failed; 2 for a wrong command line or environment;
3 when the tool could not do its work.

## The architectures

The toolchain is built and judged natively on the machine it runs on (ADR-0060): every job,
test and target is for `<arch>-nashi-linux-gnu` of that machine, and nothing is cross-compiled
or emulated. **x86_64** is ported and judged since 2026-12-06 (`M4/objc4-x86_64`): its jobs end
with status 0 and every test of this directory runs there, each architecture held to its own
triple and its own expected values where the two differ (the relocation a copied variable takes,
the dynamic loader a library needs for its thread-local variables, the entry points of the
Objective-C runtime). **aarch64** is kept: its patches, messenger, forward handler and tests stay,
`tests/test_messengers.py` assembles its assembly on every machine, but no machine has judged it
since main `6f5098f4`, the last whose record was made on aarch64. The official toolchain ADR-0003
pins is the release in the tarball of the machine's architecture.

## The target

Nashi's target is `<arch>-nashi-linux-gnu`, written `aarch64-nashi-linux-gnu` and
`x86_64-nashi-linux-gnu`: Linux with glibc and the vendor `nashi`. LLVM and clang know no such
vendor and treat the triple as the Linux triple it is (ELF, the System V ABI, glibc), so the
target needs no patch outside `swift` (PROMPT.md §6.2). The compiler's own code tells it from
plain Linux in one function, `swift::tripleIsNashi`, and what depends on that is one patch each.

The triples of the target are these, to swiftc (patch 0010): the architecture written
`aarch64`, `arm64` or `x86_64`; the vendor `nashi`; the OS `linux`, alone or with a version;
the environment `gnu`, alone. clang, which knows the target by a configuration file it finds
by the triple (below), takes the same triples but for one kind: an OS version of a single
component (`linux17`). Write the version with its minor component (`linux17.0`).

| Patch | What holds for the target |
| --- | --- |
| 0001 | The platform name is `nashi`: the standard library and the runtime objects of the target are looked for in `lib/swift/nashi`, apart from those of the Linux host in `lib/swift/linux`, whose ABI differs once Objective-C interop is on. |
| 0002 | `#if os(iOS)` is true, with the other `os` values of iOS (`anyAppleOS`); `os(Linux)` is false, as on iOS. |
| 0003 | Objective-C interop is on by default, as it is for Darwin (`_runtime(_ObjC)` is true); `-disable-objc-interop` still turns it off. |
| 0004 | The availability platform is iOS: `@available(iOS ...)` and `#available(iOS ...)` are checked as for an iOS triple, with `anyAppleOS` and, under `-application-extension`, `iOSApplicationExtension`. The deployment version is what an iOS triple with the OS version of the triple deploys to (`<arch>-nashi-linux17.0-gnu`: 17.0), and 26.2 without a version or with major version 0. |
| 0005 | `#if targetEnvironment(simulator)` is true. |
| 0006 | The symbols of an `@objc` class are `OBJC_CLASS_$_<name>` and `OBJC_METACLASS_$_<name>`, as clang names them for ELF, in the list the compiler checks its own output against. |
| 0007 | The clang that imports headers compiles for the Objective-C runtime Nashi ships, `-fobjc-runtime=ios-<version>` with the default version of patch 0004, whatever version the triple carries; `-Xcc -fobjc-runtime=` still names another. |
| 0008 | The driver links `objcrt.o` into every executable and shared library, from `<resource-dir>/nashi/<arch>/` beside `swiftrt.o`, with `-lobjc` behind the inputs, unless `-nostartfiles` is given, and always passes `-z nostart-stop-gc` to the linker. |
| 0009 | The driver passes `--no-default-config` to the clang that links: its link line is complete, and clang's configuration file for the target (below) would add `objcrt.o` a second time. |
| 0010 | The target is the triples above and no other: the architecture and the environment are compared as they are written, because clang finds the configuration file of the target by the triple as it is written. |
| 0011 | The driver compiles for the target with Objective-C interop on, as the frontend does by patch 0003. |
| 0012 | `#available` compiles to the check of the platform iOS. |
| 0013 | The Objective-C interop of the Swift runtime builds for ELF and glibc, and takes the bit of the stable ABI for a Swift class. |
| 0014 | The runtime states the iOS version a process presents, the pinned one, and answers the availability check from it. |
| 0015 | Declarations of the few types of Foundation and CoreFoundation that the runtime names (`stdlib/include/nashi`). |
| 0016 | CMake options that make the Linux SDK of the standard library's build the target: the triple and the platform directory. |
| 0017 | swiftc is its own driver: it hands its command line to no `swift-driver` beside it, which would know none of 0008 to 0011, 0018 and 0023, and does not warn at every call that there is none. |
| 0018 | The driver hands the clang that links the triple without its OS version, with the architecture as it was written: the version is the iOS version the sources deploy to, and clang finds no C library for a Linux triple that carries one. |
| 0019 | `for await` takes `next()` where `next(isolation:)` is not available as a declaration: on the target the runtime that supports it is there at every deployment version (below) and the declaration from iOS 18. |
| 0020 | The overlay of the C library takes the branches of Linux on the target: its sources ask `os(Linux)`, which is false there, for what glibc on Linux declares in its own way. |
| 0021 | Concurrency runs on the libdispatch of Linux on the target: the executors of Linux, no vouchers, and the headers of libdispatch read without `TARGET_OS_MAC`, which the Objective-C runtime of the target sets. |
| 0022 | A CMake option names the iOS version the libraries of the target are built for, and `StdlibDeploymentTarget` is held to it. |
| 0023 | The driver links with lld, the linker of the target's libraries, which lies beside the clang of the toolchain; `-use-ld=` still names another. |
| 0024 | Objective-C metadata for native Swift Bool properties and their accessors uses `B` on the target so KVC selects Boolean conversion. The accessor thunk still passes a byte. |

Every other triple keeps what it had, among them `<arch>-unknown-linux-gnu`,
`<arch>-unknown-linux17.0-gnu`, `<arch>-nashi-linux-musl` and `<arch>-nashi-linux-android`,
and, since patch 0010, `riscv64-nashi-linux-gnu`, `amd64-nashi-linux-gnu` and
`<arch>-nashi-linux-gnu2.31`. Each part is compared as written, the vendor in lower case.

### What the target is held to (for ADR-0002)

The oracle compiles every probe for `<arch>-apple-ios<version>-simulator`, with the version of the
pinned runtime (`oracle/OracleHost/run.py`, `oracle/ORACLE_ENV.json`: 26.2). The Nashi target
without a version gives source the conditions and the availability diagnostics of that triple.
Two decisions follow from it; ADR-0002 is written when the acceptance tests pass, and takes them
from here.

- **Availability and deployment version.** The availability platform is iOS. The deployment
  version is read from the triple, where the OS carries it as it does in an iOS triple:
  `aarch64-nashi-linux17.0-gnu` deploys to iOS 17.0. The compiler takes the version through the
  function it uses for an iOS triple (`llvm::Triple::getiOSVersion`), so the numbers Apple
  skipped mean what they mean there: every 19.x deploys to 26, and 20 to 25 deploy to 27 to 32.
  Whatever version the OS part carries is read this way, a Linux kernel version too
  (`linux5.15.0` deploys to iOS 5.15.0). A triple without a version, or with major version 0
  (`linux0.5`), deploys to the default the compiler carries, 26.2, the pinned runtime; here
  the target differs from an iOS triple, which takes the lowest version it knows.
  `tests/test_target.py` fails when the default and `oracle/ORACLE_ENV.json` differ, so a new
  pin (PROMPT.md §3) means a change to patch 0004, to the declarations of 26.2 and 26.3 in
  `tests/target/Availability.swift`, and to the tests that state 26.2. The version is no part
  of the module triple or of the platform directory: modules made for any version are found
  under `<arch>-nashi-linux-gnu`, and a module made for a later version than the one compiled
  for is refused with the message of iOS. The two versions compared and named there are those
  the triples deploy to, where iOS takes them as the triples write them (a module made for
  `linux20.0` is refused at the default, one made for `ios20.0` is not at `ios26.2`). A module
  made for the triple without a version is therefore refused for every version below 26.2
  unless it was built with library evolution: the standard library and the framework modules
  of the target have to be built for the lowest version Nashi supports, or with library
  evolution, before a version in the triple is of use. Rejected: a default of
  the lowest version (every `@available(iOS n, *)` declaration would need a guard that the
  source the oracle compiled did not need); a flag in place of the triple (iOS has none, and
  the triple is what build systems already pass).
- **`targetEnvironment(simulator)` is true.** PROMPT.md §1 makes the iOS simulator the standard
  of correctness, and source that asks this condition was compiled for the oracle with the
  simulator's branch; with the other branch a probe or an app could not match what was
  recorded. The triple's environment stays `gnu`; only the condition is set. Rejected: false,
  as for a device (what the target was until patch 0005, when nothing had asked the question).

What does not follow the iOS version: which features of the Swift and Objective-C runtimes
exist. On iOS the compiler ties them to the OS that ships the runtime (an opaque result type
needs iOS 13 on x86_64); Nashi ships its own runtimes, so on the target they are available at
every deployment version. At the default version the two differ only for features of a Swift
runtime newer than the one iOS 26.2 ships, for which iOS asks a guard and the target does not.

Not part of the target yet, and left to the backlog items that follow: `canImport(UIKit)` (true
once a module of that name is on the search path), and Foundation. With the availability
platform the compiler also emits a reference to a declaration of another module that is
introduced after the deployment version as a weak one (`extern_weak`), as on iOS; no test covers
that, and whether the ELF linker and loader treat such a symbol as the availability model needs
is open until a module of Nashi declares one. Availability attributes of imported C and
Objective-C declarations go through the same platform, and are not tested until there are
headers that carry them. The standard library of the target, and the run-time answer of
`#available`, are "The standard library of the target" below.

`tests/test_target.py` holds the target to this with the compiler that `build` kept of the last
job that ended with status 0 ("While a job runs" below): the
conditions of both triples and of the triples that must not change, the platform name, the
availability diagnostics (below), an ELF
object file for each architecture, and the `os(iOS)` part of acceptance test 4
(`acceptance/4-ios-conditions/OSCondition.swift`), which passes the type checker for the target
and stops at its `#error` for plain Linux. These tests are of the compiler alone and of both
architectures, and the library of the target is built for the machine's: they compile a module
named `Swift` from `tests/target/MinimalStdlib.swift` and turn off the two modules swiftc
imports by itself, which that stand-in does not have. The tests fail,
and so does `make check`, unless `build/nashi-built.json` says that the compiler it names was built
from the pinned commit and from a series that begins with every patch of this tree: after a
change to `patches/`, and on a machine without a build, run `toolchain/build` to its exit line
with status 0 first. A longer series that was exported as below carries the same patches under other subjects
(`[PATCH 1/4]` for `[PATCH 1/3]`), so the test compares each patch of this tree as
`git format-patch` writes it in a series of the length that was built; a tree whose series is
behind the one that was built is judged with that compiler. The build tree is shared, but a job
in it changes what `make check` says in no worktree before it has ended with status 0: until
then the tests try the compiler of the last good build. The failure of the tests says whether a
job is running (wait for it) or not (start one).

The diagnostics of iOS availability are stated once, in `tests/target/Availability.swift`, as
comments in the form the frontend's `-verify` checks (the form of the Swift project's own tests):
unavailable, introduced, deprecated and obsoleted declarations, used bare and under `#available`,
`#unavailable`, `guard` and `@available`, at the pinned version, at 17.0 and under
`-application-extension`. The test has the compiler check the file for the iOS simulator triple
and for the Nashi triple, and compares the two outputs as text; the same expectations fail for
another version, for macOS and for plain Linux, which reports nothing for the file. The other
tests of availability (the default version, the version in the triple, modules, the runtime
features) state the diagnostics of iOS in the test and run both triples as well.

### Objective-C on the target

The Objective-C runtime of the target is the port of objc4 in `ThirdParty/objc4` (its
`elf/README.md`). Both compilers emit for it the metadata of Apple's non-fragile runtime, into
the ELF sections `ThirdParty/objc4/elf/objcrt.h` lists, and an image hands those sections to the
runtime from `objcrt.o`, an object of the runtime that is linked into the image once.

- **swiftc** does so by patches 0006 to 0009. Its driver looks for `objcrt.o` in
  `<resource-dir>/nashi/<arch>/`, and `build` installs it there: a job that built the compiler
  builds the runtime with the built clang (`ThirdParty/objc4/elf/build`, into
  `$NASHI_TOOLCHAIN_DIR/build/nashi-objc4`) and copies its `lib/objcrt.o` to
  `lib/swift/nashi/<arch>/objcrt.o` of the build tree of swift, from where it goes into the kept
  copy. The runtime build runs as the compiler build does, under `harness/limited` in a
  session of its own, and is ended with every process of it when the job is told to stop, when
  the disk runs low, or after 30 minutes; a job whose runtime build fails or is ended so ends
  with status 1 and keeps nothing. The object is built for the
  architecture of the machine alone, with that architecture's messenger.
- **clang** is built unpatched. For it the triple is a Linux triple: alone it emits the
  metadata of the GNU runtime and links no `objcrt.o`. What it needs is a configuration file,
  `<triple>.cfg` in the directory of its executable, which it reads for `-target <triple>`:
  for the triple as it is written and, when the OS carries a version with a minor component,
  for the triple without the version. `build` writes one per way to write the architecture
  (`aarch64-`, `arm64-` and `x86_64-nashi-linux-gnu.cfg`) beside the clang of the kept copy:

  ```
  -fobjc-runtime=ios-<version>                     # the version of oracle/ORACLE_ENV.json
  $<CFGDIR>/../lib/swift/nashi/<arch>/objcrt.o     # the three `$` lines: at a link only, behind the inputs,
  $-l:libobjc.so                                   # and only for the architecture of the machine
  $-Wl,-z,nostart-stop-gc
  ```

  The kept copy therefore holds, beside swiftc, the built clang and lld under their names and
  clang's resource directory `lib/clang`, and `nashi-built.json` names that clang as `clang`
  (`good_clang` in `build` reads and checks it). `clang -target <arch>-nashi-linux-gnu` of the
  copy compiles Objective-C for the runtime and links an image that registers itself, with the
  linker clang takes by default or with lld; the directory of `libobjc.so` is still named with
  `-L`. swiftc finds that clang beside itself and links with it, and with the lld beside both
  (patch 0023).

What the configuration file cannot do. It is found by name: for a triple whose OS version has
a single component (`aarch64-nashi-linux17-gnu`) clang looks for that name alone, finds no
file, and compiles for the GNU runtime without a word, while swiftc takes the triple for the
target, deploying to iOS 17. And it has no conditions, so every link by clang gets the
three lines. `-nostartfiles` and `-nostdlib` do not take `objcrt.o` out of a link, and a link
line that names `objcrt.o` itself registers the image twice, which the runtime refuses. A
relocatable link (`-r`) gets them as well and must not: its output would hold `objcrt.o`, so
that the image linked from it holds two, and `-lobjc` in such a link is looked for as a static
library, which on a machine with GCC's Objective-C is the GNU runtime. The file therefore
names the library by its file, `-l:libobjc.so`, the shared library alone: both linkers refuse a
shared library in a relocatable link (`attempted static link of dynamic object`), so a
relocatable link by clang for the target fails and leaves no object, where it would have left
one that aborts at start. Link relocatable objects
with `--no-default-config`, which takes the three lines out (and the runtime to compile for,
which a link does not need); the image is then linked from them as from any object. A link
with `-static` is refused the same way: the runtime is a shared library. The clang in the build tree
(`build/nashi/llvm-linux-<arch>/bin/clang`) gets no file: every worktree builds the runtime's
own library and the programs of `tests/test_objc4.py` with it, with link lines of their own,
and the build tree is shared.

For ADR-0002: clang gets a configuration file and no patch. A patch to clang's driver could
honor `-nostartfiles`, `-nostdlib` and `-r` and know the target by the same rule as swiftc,
an OS version of one component included; it
was not chosen because it costs a patched copy and a build tree of llvm-project of their own
(upstream's build script takes only the directory of `swift` by another name, and LLVM is more
than half of the build), while the file costs a copy of clang and lld in each kept copy
(0.3 GiB) and two patches to swiftc (0009, five lines in its driver, and 0010, which narrows
the target to the names a file exists for). The three link flags and the one kind of triple
above are the open cost of the file: `-nostartfiles` and `-nostdlib` still link `objcrt.o`,
`-r` is refused where it should link without it, and the one kind of triple is plain Linux to
clang, until clang's driver is patched.

`tests/test_objc_metadata.py` holds both compilers to this: the sections and class symbols of an
object file of each, for both architectures; the runtime clang plans to compile for, by triple;
the link line of each driver; a program of classes of both compilers that are found with
`objc_getClass` before `main`; a program compiled and linked by clang for the target alone, with
the default linker and with lld collecting sections, and the same link without the
configuration file, which registers nothing; and swiftc's driver linking with the clang beside
it, with lld when no `-use-ld` is given and with the linker one names. It gives a list of triples of the target and of others to both compilers
and holds them to the same answer, states the one kind on which they differ, has a relocatable
link by clang for the target refused by both linkers, and links a program from a relocatable
object made with `--no-default-config`. The test fails, and says to run `toolchain/build`, on a record that names
no clang.

### The standard library of the target

A job of `build` builds the standard library for `<arch>-nashi-linux-gnu` after the compiler and
the Objective-C runtime, with the compilers it has just built, in `build/nashi-stdlib`, and
keeps it with the compiler in `lib/swift/nashi` (the docstring of `build`, "The standard library
of the target", states the configuration option by option). `swiftc -target
<arch>-nashi-linux-gnu` of the kept copy then compiles, links and runs a program with no other
option, and says nothing while it does. What the library holds:

| Module | Library | |
| --- | --- | --- |
| `Swift`, `SwiftOnoneSupport`, `_Builtin_float` | `libswiftCore.so`, `libswiftSwiftOnoneSupport.so`, `libswift_Builtin_float.so` | The core, with Objective-C interop against `libobjc.so` beside it. |
| `Glibc` | `libswiftGlibc.so` | The overlay of the C library, with `glibc.modulemap` and `SwiftGlibc.h` in the directory of the architecture. It declares for the target what it declares for Linux (patch 0020). |
| `_Concurrency` | `libswift_Concurrency.so` | Imported by swiftc itself. Runs its jobs on `libdispatch.so` beside it, each inside an autorelease pool (patch 0021). |
| `_StringProcessing`, `_RegexParser` | `libswift_StringProcessing.so`, `libswift_RegexParser.so` | Imported by swiftc itself: regex literals. |
| `RegexBuilder`, `Synchronization`, `Observation` | `libswiftRegexBuilder.so`, `libswiftSynchronization.so`, `libswiftObservation.so` | Imported by name. |
| `Dispatch` | `libswiftDispatch.so` | Imported by name: the Swift overlay of libdispatch ("The overlay of libdispatch" below), on the `libdispatch.so` beside it. |

Every library is linked with `objcrt.o`, by lld, and loads what it needs from where it lies
(`$ORIGIN`): `libobjc.so`, and `libBlocksRuntime.so` and `libdispatch.so`, which are the files
the build script built for the host, copied. libdispatch is a C library whose objects are no
Objective-C objects, and the Blocks runtime is the one of the Objective-C runtime
(`ThirdParty/objc4/elf/README.md`), so a process holds one of each. The build of the target's
library builds no libdispatch of its own: it finds the host's as a CMake package.

Not built for the target: `Distributed`, `_Differentiation`, `_Volatile`, the `Runtime` module
and the backtracer, the libraries of C++ interop (`Cxx`, `CxxStdlib`), the modules of the Swift
project's tests. The compiler here is built without swift-syntax. The Foundation
framework build supplies the matching official toolchain's external plugin server
for `#Predicate` (ADR-0265), through the client flags in `flags.json`.

**The iOS version of the library.** A process of the target presents the pinned iOS version
(patch 0014), and the libraries are built for that version (patch 0022). What their sources do
only from a release of the standard library on, they write as `#available(StdlibDeploymentTarget
x.y, *)`, which the build holds to the version it builds for; without that, Concurrency of
Swift 6.4 asks for iOS 26.4 at every start of a job, is answered no by a process that presents
26.2, and stops. A side of the same rule, as in upstream's own builds for an older OS: the
public declarations that carry that macro themselves (in `_Concurrency` those of the executors,
in `Swift` `isTriviallyIdentical(to:)` and a few more) are available to a client from 26.2,
where iOS introduces them with 26.4 or 27.0. A source that the oracle compiled does not use
them unguarded, so it compiles the same.

**Earlier deployment versions.** The library is built with library evolution, so a client that
compiles for an earlier iOS version imports it, and `swiftc -target <arch>-nashi-linux17.0-gnu`
compiles, links and runs in one step (patch 0018). The Swift runtime is Nashi's at every
deployment version ("What does not follow the iOS version" above), while the declarations of
the library are introduced with the iOS versions of iOS. Where the compiler chooses between two
declarations by the runtime alone, the two must be asked for both: `for await` (patch 0019).

**The linker.** The driver links a program of the target with lld, with which the libraries
are linked (patch 0023). clang's own choice is the GNU linker of the machine. The compiler
emits a key path, and the conformance of a type to `AsyncSequence`, into a writable section
named `.rodata`; the GNU ld of the measured machine (2.42) makes one segment of it that can be
written and executed and warns of it (`has a LOAD segment with RWX permissions`), so that a
program of any size linked with that one warning. lld makes no such segment. `-use-ld=`
names another linker as for every triple, and the host triple keeps clang's choice and, on
such a machine, the warning.

**Left open.**

- The driver puts `-lobjc` on the link line and not the Blocks runtime. A Swift source that
  hands a closure to Objective-C as a block, or awaits a completion handler, calls
  `_Block_copy` and `_Block_release`, and its link names the library: `-lBlocksRuntime`
  (the tasks program of `tests/test_stdlib.py` does). The driver should name it; the resource
  directories that `tests/test_objc_metadata.py` makes hold no such library, so those tests
  change with it.
- `timespec.init(_: Duration)` and its three companions of the overlay are declared, for the
  target as for Linux, on the type as the module `SwiftOverlayShims` imports it, and a client
  does not find them on `timespec`; this is the compiler's for both triples.
- Foundation is not there: what Concurrency does only with it (an `NSError` handed to a
  completion handler, `CFRunLoop` as the main executor) is not tried. The main executor of
  the target is the main queue of libdispatch, which a run loop of Nashi will have to drain.

### The overlay of libdispatch

`import Dispatch` on the target gives the Swift overlay of swift-corelibs-libdispatch at its pin:
`DispatchQueue`, `DispatchGroup`, `DispatchSemaphore`, `DispatchWorkItem`, `DispatchTime` and the
rest of what the overlay declares for Linux. A job builds it after the standard library of the
target, and it is no second libdispatch: the C library stays the one the build script built for
the host and copied beside the target's libraries.

- The headers of that libdispatch, as its build installed them (`dispatch/*.h`, `os/*.h`), go to
  `lib/swift/dispatch` and `lib/swift/os` of the compiler with the module map of a platform that
  is not Apple's (`dispatch/generic/module.modulemap`): the importer of every client looks in
  `lib/swift`, and finds the C modules `Dispatch` and `CDispatch` there, as in upstream's Linux
  toolchains. They are read without `TARGET_OS_MAC`, so dispatch objects are C structures
  (`OS_OBJECT_USE_OBJC` is 0) although the target has Objective-C interop.
- The Swift sources and shims come from `swift-corelibs-libdispatch-nashi`, a copy of the
  checkout with the series `patches/swift-corelibs-libdispatch/` applied, made and recorded as the
  copy of swift is ("The patch series" below). Patch 0001 makes the shims declare dispatch
  objects as Objective-C objects only where `OS_OBJECT_USE_OBJC` says they are; patch 0002 leaves
  out on the target, as on Linux, the process and file-system object sources, which the
  libdispatch of Linux has no source type for (`os(Linux)` is false on the target); patch 0003
  keeps the wrapper of the main queue in a stored static property, so that every read of
  `DispatchQueue.main` is one object, as on iOS, where upstream makes a new one at each read.
- The compiler of the tree compiles them (`dispatch_command` in `build`) in `build/nashi-dispatch`,
  as upstream's CMake does (Swift 5, `-module-link-name swiftDispatch`, blocks), with library
  evolution as the standard library, and links `libswiftDispatch.so` with the clang and lld of
  the tree against the `libdispatch.so` beside the standard library, loaded from where it lies
  (`$ORIGIN`). The module, its interface and its library are installed beside the other modules.
  `DispatchStubs.m`, which adds protocols to the Objective-C classes of Apple's libdispatch, is
  not built: this libdispatch has none.

A job whose overlay is not built, or leaves a file out, ends with status 1 and keeps nothing.
The re-export of `Dispatch` from `Foundation` is Foundation's, not the toolchain's.

`tests/test_stdlib.py` holds the library to this with the kept compilers and the triple alone.
Programs: one of the core that prints the same for the target and the host; one of Swift and
Objective-C on each other's objects; one of `async` code, regex literals and `import Glibc`,
which compiles and links without a word from the compiler or the linker, for the pinned
version and for 17.0 and 18.2, and prints the same for the host; one of Synchronization,
Observation and RegexBuilder; and one of Concurrency with the Objective-C runtime (the pool of
every job, a completion handler awaited by Swift, an `async` method called by Objective-C).
The libraries: every module with its library and no other, what each loads and from where, the
libdispatch and Blocks runtime of the host and no second ones, the names Concurrency asks
libdispatch for, the interface of `Glibc` equal to the host's, the executors equal to the
host's. The driver: interop on, its own driver and silent, the triple it links for with and
without a version and for every other triple, the linker it takes for the target and names
for no other triple, and `#available` at run time. A program of a key path and one of an
`AsyncSequence` of its own are compiled and linked with the triple alone, at the pinned
version and at 17.0, without a word and into an image with no segment that is both written
and executed.

## The patch series

`patches/swift/` holds the fork's changes to `swiftlang/swift` as `git format-patch` files,
`<nnnn>-<words>.patch`, numbered from 0001 without a gap. Each has one purpose, stated in its
message, and its subject carries its place (`[PATCH 2/3]`). `build` refuses a series that is not
of this form, and a directory for a repository it cannot build patched. Two can be:
`swift`, whose copy upstream's build script builds (it lets the directory of the `swift` sources
be named, and that of no other repository it builds), and `swift-corelibs-libdispatch`, whose
copy only the job's own build of the Swift overlay reads; the build script still builds the C
library from the unpatched checkout. Each needs a series of its own, and the record of a build
names both. `rebase` moves the series of `swift` alone; the three patches of libdispatch are
moved to another release by hand, in the same way.

To change the series of `swift` (the series of libdispatch likewise, in a clone of its checkout),
work in a clone of the pinned `swift` checkout outside every worktree:

```
git clone ~/.cache/nashi-toolchain/swift <dir> && cd <dir>
git am <worktree>/toolchain/patches/swift/*.patch      # the series as it is
...                                                    # one commit per purpose; no `[tag]` at the start of a subject, `git am` drops it
git format-patch --zero-commit --no-signature --full-index --no-stat -o <out> $(git -C ~/.cache/nashi-toolchain/swift rev-parse HEAD)
```

and replace the files of `patches/swift/` with those of `<out>`. Then run `toolchain/build`.
When the series grows from 9 to 10 patches or the like, the tag of every subject grows
(`[PATCH 09/10]`), and git may fold a long subject at another word than before. Keep such a
subject folded as it was, with the new tag: a tree whose series is behind knows the compiler
by the bytes of each patch with only the tag changed (`renumbered` in `build`).

At every start `build` compares the series with the record in the copy
(`swift-nashi/.git/nashi-series.json`: the pinned commit, the name and SHA-256 of every patch,
the commit the series ends at). The same series: the copy is used as it is and the build
continues. Another series, or a copy an earlier start left unfinished and without a record: the
copy is taken back to the pinned commit and the series is applied again with `git am`; files the
change does not touch keep their times, so only what depends on the changed files is built again.
A patch that does not apply is a refusal that names it. A copy with a changed or untracked file,
or at a commit its record does not name, is refused and left as it is, whether or not the series
changed as well: undo the change or move the directory away.
The commits of the copy are the same for the same series on every machine (fixed committer, the
dates of the patches).

A build tree of swift that was configured from another source directory (the unpatched checkout,
before there was a series) is removed by the job, which the log says; LLVM and cmark are built
from the checkout and are kept.

## Tracking upstream

The series is made on the pinned release. `rebase` says, with git alone and in under a minute,
what becomes of it on another one (PROMPT.md §6.1; acceptance test 6 of M2):

```
toolchain/rebase <from-tag> <to-tag>                 # the series of patches/, made on <from-tag>, tried on <to-tag>
toolchain/rebase <from-tag> <to-tag> --out <dir>     # and written to <dir>/swift/ when no patch conflicts
```

The tags are tags of `swiftlang/swift`. The tool asks the remote at every run which commit each
tag stands for and fetches it with depth 1 into `$NASHI_TOOLCHAIN_DIR/swift-rebase` (a
repository and a work tree of its own, 0.35 GiB; the checkout of `fetch` and the copy of `build`
are not touched) unless it holds the tag as that commit: a tag an earlier run fetched from a
mirror, or one the remote has moved since, is never judged in its place, and a run that cannot
reach the remote judges nothing. It applies the series to `<from-tag>`
exactly, as `build` does, and refuses a series that does not apply there. On `<to-tag>` it gives
each patch to `git am --3way` and prints one line for it: `applied`; `dropped`, when the release
holds the change already and the series becomes one patch shorter; or `conflict` with the files
git could not merge. A patch that conflicts is left out and the following ones are tried without
it, so the first conflict is the one to resolve; a later one may only follow from it. Exit
status: 0 when no patch conflicts; 1 when one does; 2 for a wrong command line; 3 when the tool
could not do its work; 4 for a refusal, when nothing was judged (`rebase --help` lists them).
`--patches <dir>` names another series than that of the tree, and `--out` writes one in the
same layout, exported with the options of "The patch series" above.

`applied` means that the text merged, and no more. Whether the series still builds and holds
the target to what this file states is judged by `build` and the tests.

### Moving the fork to a new release

1. `toolchain/rebase swift-<pinned>-RELEASE swift-<new>-RELEASE --out <dir>`, outside every
   worktree.
2. Exit status 0: go to step 4 with `<dir>/swift`.
3. Exit status 1: take the first patch that conflicts. In a clone of `swiftlang/swift` at the
   new tag, outside every worktree, apply the patches before it and then that one with
   `git am --3way`, resolve the files it names by hand, `git am --continue`, and go on with the
   rest of the series the same way. Export the commits as "The patch series" says. A patch
   whose purpose the new release serves itself is left out.
4. Change `SWIFT_VERSION` and `PINS.json` ("The pins" above), replace the files of
   `patches/swift/` with the new ones, and run `toolchain/fetch`, `toolchain/build` and
   `make check`. PROMPT.md §3 allows the move only at the completion of a milestone and only
   if `make check` passes.

The export names each file and folds each subject as git does for a series of that length, so
after a move the names of some files differ from those of the tree before it; all files are
replaced together.

### Measured (acceptance test 6)

The tree holds no series made on an earlier release: the fork began on 6.4.3. The series of
the previous release was therefore made by the tool itself, in the other direction, and the
test is the way back. On 2026-11-28, with the series of 23 patches:

| Run | Result |
| --- | --- |
| `rebase swift-6.4.3-RELEASE swift-6.4.2-RELEASE --out <a>` | 23 of 23 applied (exit 0). |
| `rebase swift-6.4.2-RELEASE swift-6.4.3-RELEASE --patches <a> --out <b>` | 23 of 23 applied (exit 0), in 5 s with both tags fetched. `<b>` is the series of the tree: every patch has the same bytes once the lines of a folded subject are joined (the tree keeps the folding of shorter series, "The patch series" above). |
| `rebase swift-6.4.3-RELEASE swift-6.3.3-RELEASE` | 20 of 23 applied, 3 conflicting (exit 1): 0004 in `lib/AST/PlatformKindUtils.cpp` and `lib/Basic/Platform.cpp`; 0021 in four files of `stdlib/public/Concurrency`; 0022 in `stdlib/cmake/modules/AddSwiftStdlib.cmake`. |

What this shows and what it does not. Between 6.4.2 and 6.4.3 upstream changed no file the
series changes (the series written for 6.4.2 has the bytes of the tree's), so the run from the
previous release to the pinned one passes without a merge having had anything to decide. The
third run is the measure of a larger step: over a minor release, 20 patches merge by
themselves and three need a hand, in the availability tables, in the executors of Concurrency
and in the CMake module of the standard library, which are the places to expect it again. It
runs backwards because there is no series made on 6.3.3 to run forwards; none of the runs
built a compiler.

## Building

```
. harness/env.sh              # the official toolchain on PATH: it compiles the compiler's Swift sources
toolchain/build               # start the build as a background job; returns at once
toolchain/build --status      # one line: running (exit 4), the exit line of the last job, or interrupted
```

`build` needs a checkout that passes `toolchain/fetch --check` and never writes to it. It makes
`$NASHI_TOOLCHAIN_DIR/swift-nashi`, a copy of the `swift` checkout with the patch series applied
(below), runs upstream's `utils/build-script` of that copy with the other repositories taken from
the checkout, and leaves the build tree in `$NASHI_TOOLCHAIN_DIR/build`, shared by the root checkout and
every item worktree like the checkout. What is built:
cmark, LLVM with clang and lld for AArch64 and X86, and swiftc with the standard library of the
Linux host, then the Objective-C runtime and the standard library of the target ("The standard
library of the target" above), as a release build with assertions in the compiler; no tests are run, and no early
swift-driver, benchmarks, compiler-rt, clang-tools-extra or embedded standard library are built.
The compiler is `$NASHI_TOOLCHAIN_DIR/build/nashi/swift-linux-<arch>/bin/swiftc`. Its driver is
the one built into the compiler (patch 0017); no swift-driver is built.

The job runs under `harness/limited` in a cgroup that bounds its memory to nine tenths of the
machine and no CPU, with one compile job for each core (`--jobs <n>` sets another number) and
one link job at a time. It writes everything to
`$NASHI_TOOLCHAIN_DIR/build/nashi-build.log`, and the last line of the log is its exit line:

```
toolchain/build: exit <status> after <seconds> s, build tree <bytes> bytes: <what happened>
```

Status 0 means that the compiler was built, that a hello-world compiled with it ran and printed
what it should, that the Objective-C runtime and the standard library of the target were built,
and that the copy the job kept of the compiler (below) did the same, for the host and for the
target; the job then
writes `build/nashi-built.json` with the copy and the series it was built from. `kill <pid>` stops
a job together with its build (exit line with status 1). A job that was stopped or killed, or a machine that went down, leaves the tree as it was:
`toolchain/build` again continues with what is not built yet. A second job on the same tree is
refused while any process of the first is alive. `--status` takes no lock, so it can be polled
beside other calls and beside a start.

### While a job runs

A job builds in place: from its start to its end the compiler in the build tree
(`build/nashi/swift-linux-<arch>/bin/swiftc`) is not one that any series is known to have built,
and nothing should run it. What can be used at every moment is the compiler of the last job that
ended with status 0:

- Such a job copies the compiler out of the tree, to `build/nashi-kept/<n>/`: the program under
  every name it has in `bin` (`swiftc`, `swift`, `swift-frontend`, ...) and `lib/swift` with its
  links followed, so that the copy needs nothing of the tree; and with it the clang of the
  target ("Objective-C on the target" above). It compiles and runs the
  hello-world with the copy, and then replaces `build/nashi-built.json` in one step. The record
  (schema 1) holds `kept`, the `swiftc` of the copy; `clang`, the clang beside it; `sources`,
  the pinned commit and the series it was built from; and `compiler`, where in the tree it was
  built.
- While a job runs, and after a job that failed, was stopped or was killed, the record and the
  copy are those of the last job that ended with status 0. `tests/test_target.py`, and so
  `make check` in every worktree, keeps judging with that compiler and gives the same answer as
  before the job. A job for a changed series therefore turns the tests of the trees that carry
  the change from failing to passing only when it has ended with status 0.
- When there has never been such a job, there is no record, and the tests fail and say so.
- A job that begins removes from `build/nashi-kept` everything but the copy the record names, so
  the tree holds at most two copies (0.8 GiB each), and whoever took the path of a compiler from
  the record keeps that compiler until the job after the next one begins.
- A record without `kept` is of the tool before it kept copies, when a job removed the record as
  it began; it stands for the compiler in the tree. The first job that begins on it keeps a copy
  of that compiler before the build changes it and adds `kept` to the record. When that copy
  cannot be made (exit line with status 3) or does not compile and run the hello-world (status
  1), the job ends there and builds nothing: the record and the compiler in the tree stay as
  they were, `make check` says what it said before, and the exit line names what to clear
  before `toolchain/build` is run again. What the job left of the copy is removed by the next
  job as it begins. The copy made so holds the compiler alone, and its record names no clang.
- A record that names no compiler that is there, with which the tests fail already, is removed
  by the job that begins, which the log says.

Take the compiler from the record (`good_compiler` in `build` reads and checks it), never from
its place in the tree.

Disk (PROMPT.md §4.5): a start is refused when the growth of the build tree to its full size
(`TREE_BYTES` in `build`) would leave less than 10% of the file system available, and a running
build is stopped when less than 10% is available. The patched copy of swift lies outside the
build tree and takes what the `swift` checkout takes (0.4 GiB).

Exit status of `build`: 0; 1 for a refusal; 2 for a wrong command line or environment; 3 when the
tool could not do its work; `--status` gives 0 only for an exit line with status 0, and 4 while a
job runs.

### Measured

The first build of the pinned release (Swift 6.4.3), on Ubuntu 24.04 aarch64 with 6 cores and
15 GiB of memory, 5 compile jobs and one link job, host compiler the official 6.4.3 toolchain:

| Job | Wall time | What it did |
| --- | --- | --- |
| 1 | 2572 s | cmark, then LLVM with clang and lld (4598 steps); stopped where Swift is configured, because the host had no `uuid/uuid.h` (below). The tests of `build` ran on the machine for about a quarter of that time. |
| 2 | 2325 s | continued: LLVM was not built again (24 s); swiftc and the standard library (1720 steps); the hello-world compiled, ran and printed its line. |
| Sum | 4897 s (1 h 22 min) | |

The first build with the patch series (three patches to `swift`), on the same machine: one job of
2053 s (34 min). The build tree of swift was removed, because it had been configured from the
unpatched checkout, and swiftc and the standard library were built again (1720 steps); LLVM and
cmark were kept. The tree then takes 7,918,157,824 bytes.

The build with five patches (0004 changes `Platform.h`, which most of the compiler includes): one
job of 1660 s (28 min), 1022 steps for the compiler and the standard library again. With two kept
copies the tree takes 8,928,485,376 bytes. The build after the change of patch 0004 to the
deployment version (`Platform.h` again): one job of 2492 s (42 min), with other work on the
machine; the tree takes 8,931,848,192 bytes.

The build with nine patches, by the tool that sets clang up for the target: one job of 1896 s
(32 min), 1022 steps for the compiler and the standard library again (the series is applied from
the pinned commit, so every patched file is new), then the runtime (18 s when built alone) and
the copy. A kept copy with the clang of the target takes 812,150,784 bytes: 187 MB more for
clang, 106 MB for lld, 15 MB for clang's resource directory. With that copy and one of the tool
before, the tree takes 9,249,374,208 bytes.

The build with 22 patches, by the tool that builds the whole library of the target: one job of
2344 s (39 min), 985 steps for the compiler and the host's library again (0017 to 0019 change
the compiler), then the runtime and the library of the target (271 steps for its ten
modules). In a kept copy the library of the target takes 83,790,495 bytes
(66,948,853 with the core alone) and the copy 893,498,602; the build tree of the library takes
107,085,192. With that copy and one of the tool before, the tree takes 9,899,925,504 bytes.

The build with 23 patches (0023 changes the driver, and the series is applied from the pinned
commit): one job of 2272 s (38 min), 1189 steps for the compiler and the host's library
again, then the runtime and the library of the target. With two kept copies the tree takes
9,910,546,432 bytes.

The build tree of the unpatched build takes 7,917,219,840 bytes (7.4 GiB by `du`): 4.8 GiB for LLVM, 2.6 GiB for
Swift, the rest for cmark. A kept copy of the compiler of the patched build takes 503,472,128
bytes (0.24 GiB for `swift-frontend`, the rest for `lib/swift`), and the tree holds at most two.
`TREE_BYTES` is the tree with two copies that hold clang (9,542,471,680 bytes), rounded up to
10 GiB. `toolchain/fetch --check` still passes after the build: nothing is written into the checkout.

### What the host must have

cmake, ninja, the official toolchain, and the development files of libuuid (`uuid/uuid.h` and
`libuuid.so`; Ubuntu: `uuid-dev`), which Swift's configuration requires. `build` refuses to start
(exit 1) unless clang compiles and links a program against libuuid. Where the files are not
installed in the system, name their directories at every start in `CMAKE_INCLUDE_PATH` and
`CMAKE_LIBRARY_PATH`: the check and the build's CMake both read them.

The measured machine had no `uuid-dev` when the builds above were made, and job 1 predates the
check. Job 2 and the build with the patch series were started with the two variables naming
`usr/include` and `usr/lib/aarch64-linux-gnu` of the package unpacked below
`~/.cache/nashi-toolchain-host/uuid-dev`. Since 2026-11-26 `uuid-dev` is installed in the system
(`dpkg -s uuid-dev`), and a start needs neither variable.
