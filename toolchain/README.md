<!-- SPDX-License-Identifier: Apache-2.0 -->
# toolchain

The Swift fork of Nashi (PROMPT.md §6.1): pins, patches and scripts. The sources and the build
tree of the fork are never in git and never inside a worktree. They lie in `$NASHI_TOOLCHAIN_DIR`
(default `~/.cache/nashi-toolchain`), one checkout shared by main and every shard.

| File | What it is |
| --- | --- |
| `SWIFT_VERSION` | The Swift release the fork is based on (ADR-0003). |
| `PINS.json` | Every source repository of that release, with URL, tag and commit. |
| `fetch` | Checks the pinned repositories out, and verifies a checkout. |
| `build` | Builds swiftc and the standard library from the checkout, as a background job. |
| `tests/test_fetch.py` | Tests of `fetch` and `PINS.json`; `make check` runs them. |
| `tests/test_build.py` | Tests of `build`, with a stand-in for the compiler build; `make check` runs them. |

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
`PINS.json`. `toolchain/fetch --check-pins` and the tests hold the two files together.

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

## Building

```
. harness/env.sh              # the official toolchain on PATH: it compiles the compiler's Swift sources
toolchain/build               # start the build as a background job; returns at once
toolchain/build --status      # one line: running (exit 4), the exit line of the last job, or interrupted
```

`build` runs upstream's `swift/utils/build-script` on the checkout, which must pass
`toolchain/fetch --check` (no patch is applied), and leaves the build tree in
`$NASHI_TOOLCHAIN_DIR/build`, shared by main and every shard like the checkout. What is built:
cmark, LLVM with clang and lld for AArch64 and X86, and swiftc with the standard library of the
Linux host, as a release build with assertions in the compiler; no tests are run, and no early
swift-driver, benchmarks, compiler-rt, clang-tools-extra or embedded standard library are built.
The compiler is `$NASHI_TOOLCHAIN_DIR/build/nashi/swift-linux-<arch>/bin/swiftc`. Without a
swift-driver beside it, it uses the driver built into the compiler and says so in a warning.

The job runs under `harness/limited` in a cgroup that bounds its memory to all but 2 GiB of the
machine, with one compile job per 3 GiB of memory (at most the number of cores; `--jobs <n>` sets
another number) and one link job at a time. It writes everything to
`$NASHI_TOOLCHAIN_DIR/build/nashi-build.log`, and the last line of the log is its exit line:

```
toolchain/build: exit <status> after <seconds> s, build tree <bytes> bytes: <what happened>
```

Status 0 means that the compiler was built and that a hello-world compiled with it ran and
printed what it should. `kill <pid>` stops a job together with its build (exit line with status
1). A job that was stopped or killed, or a machine that went down, leaves the tree as it was:
`toolchain/build` again continues with what is not built yet. A second job on the same tree is
refused while any process of the first is alive. `--status` takes no lock, so it can be polled
beside other calls and beside a start.

Disk (PROMPT.md §4.5): a start is refused when the growth of the build tree to its full size
(`TREE_BYTES` in `build`) would leave less than 10% of the file system available, and a running
build is stopped when less than 10% is available.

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

The build tree then takes 7,917,219,840 bytes (7.4 GiB by `du`): 4.8 GiB for LLVM, 2.6 GiB for
Swift, the rest for cmark. `TREE_BYTES` is that, rounded up to 10 GiB. `toolchain/fetch --check`
still passes after the build: nothing is written into the checkout.

### What the host must have

cmake, ninja, the official toolchain, and the development files of libuuid (`uuid/uuid.h` and
`libuuid.so`; Ubuntu: `uuid-dev`), which Swift's configuration requires. `build` refuses to start
(exit 1) unless clang compiles and links a program against libuuid. Where the files are not
installed in the system, name their directories at every start in `CMAKE_INCLUDE_PATH` and
`CMAKE_LIBRARY_PATH`: the check and the build's CMake both read them.

The measured machine has no `uuid-dev`, and job 1 predates the check. Job 2 was started with the
two variables naming `usr/include` and `usr/lib/aarch64-linux-gnu` of the package unpacked below
`~/.cache/nashi-toolchain-host/uuid-dev` (`apt-get download uuid-dev`, `dpkg -x`, and its
`libuuid.so` link pointed at the system's `libuuid.so.1`).
