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
| `tests/test_fetch.py` | Tests of `fetch` and `PINS.json`; `make check` runs them. |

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
