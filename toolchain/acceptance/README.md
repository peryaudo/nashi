# toolchain/acceptance

The sources of acceptance tests 1-5 of M2 (PROMPT.md §9.1) and the one runner that builds and runs
them with a toolchain. M2 is complete when the runner exits with status 0 for Nashi's toolchain.
Test 6 (rebasing the patch series) is not here; it is `toolchain/rebase`.

```
toolchain/acceptance/run [--toolchain <dir>] [--target <triple>]
    [--swiftc-flag=<flag>]... [--clang-flag=<flag>]... [--link-flag=<flag>]...
    [--timeout <seconds>] [--build-timeout <seconds>] [--suite <dir>]
```

## The tests

| id | name | directory | what must hold |
|---|---|---|---|
| 1 | `selector-perform` | `1-selector-perform/` | an `@objc` method of a Swift subclass of `NSObject` is called through `#selector` with `perform(_:)` and `perform(_:with:)` |
| 2 | `objc-interop` | `2-objc-interop/` | Swift calls a class written in Objective-C, and that class calls a Swift class through the generated header |
| 3 | `bridging` | `3-bridging/` | a `String` becomes an `NSString` and comes back equal; an `Array` of `String` becomes an `NSArray` and comes back equal |
| 4 | `ios-conditions` | `4-ios-conditions/` | the `#if os(iOS)` and `#if canImport(UIKit)` branches are the ones compiled (§6.1); the other branches stop the build with `#error` |
| 5 | `combine-piece` | `5-combine-piece/` | a pure-Swift piece in the shape of M3 (a minimal `PassthroughSubject`, `map`, `sink`, `AnyCancellable`) builds, and its 14 checks pass |

Every test is one program. It prints to standard output, and its directory holds the file that
states what it must print (`expected.txt`). A test passes when it builds, the program exits with
status 0 within the timeout, and its standard output is byte for byte the expected file.

Tests 1-3 say `import Foundation` and test 4 says `import UIKit`: they need Nashi's modules of
those names on the search paths, which the caller gives with `--swiftc-flag`, `--clang-flag` and
`--link-flag`. Test 2 includes `<Foundation/Foundation.h>` from Objective-C. In test 4 the two
conditions are in separate files, so that `OSCondition.swift` can be given to the compiler alone
before a `UIKit` module exists. Test 5 imports nothing.

## The toolchain

`<dir>` is laid out like an official Swift toolchain: the runner uses `<dir>/usr/bin/swiftc` and,
for a test with Objective-C sources, `<dir>/usr/bin/clang`. Without `--toolchain` it is
`$NASHI_TOOLCHAIN_DIR/install`, and `~/.cache/nashi-toolchain/install` when the variable is unset
or empty.

- Nothing at `<dir>/usr/bin/swiftc`: the toolchain is absent, and every test is `not built`.
- Something there that is not an executable file (a link to one counts): every test fails.
- No usable `clang`: the tests with Objective-C sources fail.

`--target <triple>` is passed as `-target <triple>` to `swiftc` and `--target=<triple>` to `clang`.
`--swiftc-flag` goes to every `swiftc` command, `--clang-flag` to every `clang` command, and
`--link-flag` to the `swiftc` commands that link. Write them with `=`, since most begin with `-`.

## Build steps

A test with only Swift sources is one command:

```
swiftc [-target T] [swiftc flags] -module-name <module> <swift sources> -o test [link flags]
```

A test with Objective-C sources or a bridging header is built as an app target is:

```
swiftc [-target T] [swiftc flags] -module-name <module> -c -whole-module-optimization -Onone
    [-import-objc-header <bridging header>] -emit-objc-header -emit-objc-header-path <module>-Swift.h
    <swift sources> -o <module>.o
clang [--target=T] [clang flags] -fobjc-arc -I <build directory> -I <test directory> -c <file>.m -o objc-<n>.o
swiftc [-target T] [swiftc flags] <module>.o objc-<n>.o ... -o test [link flags]
```

Each test is built in a fresh temporary directory, which is removed afterwards. The program runs
in an empty directory, without input, in a session of its own that is killed when the program ends
or the timeout passes (`--timeout`, 60 seconds; `--build-timeout`, 1800 seconds per build command).
Its standard output and its standard error may each grow to 1 MiB.

## Output and exit status

Standard output carries exactly one line per test, in the order 1 to 5, in one of three forms:

```
<id> <name>: pass
<id> <name>: fail: <diagnostic>
<id> <name>: not built
```

The diagnostic is one line of at most 300 characters in which characters that are not printable,
or that the encoding of standard output cannot write, are written as escapes. It is one of:

- the first error line of the compiler, wherever it stands in the compiler's output: the first line
  whose first severity marker (`error:`, `warning:`, `note:`, `remark:` at the start of the line or
  after `: `) is `error:` or `fatal error:`; when there is none, the first line that is not blank;
- how the program ended;
- the first line at which the output differs, with both texts. A side that has no such line is
  `the end of the output`, a line that lacks its newline is quoted with `without a newline at its
  end`, and a line with nothing on it is `an empty line`.

The whole diagnostic (the command, the compiler's output, both outputs) goes to standard error,
each line after `  | `. Of a compiler's output, or of what a program wrote to standard error, the
first 64 KiB, the 64 KiB that begin at the compiler's first error line, and the last 64 KiB are
shown, with a line that counts the bytes left out wherever something in between is left out.

| status | meaning |
|---|---|
| 0 | tests 1-5 all pass |
| 1 | at least one test failed |
| 2 | no verdict: the command line or the suite itself is wrong, `--help` was given, or the runner broke; no test line is printed for a wrong command line, for `--help`, or for a wrong suite |
| 3 | no test failed, and the toolchain is absent (`not built`) |

## The suite (`tests.json`, version 1)

The runner reads the tests from `tests.json` in the suite directory (`--suite`, by default the
directory of the runner). It is an object with exactly two keys, `"version": 1` and `"tests"`, a
list of exactly the five tests with the ids 1 to 5. A test is an object with these keys:

| key | value |
|---|---|
| `id` | 1 to 5, each once |
| `name` | lower-case words joined by `-`; printed on the test's line |
| `dir` | the test's directory, a plain name below the suite |
| `module` | the Swift module name; the generated header is `<module>-Swift.h` |
| `swift` | the Swift sources, at least one, plain file names ending in `.swift` |
| `objc` | optional: the Objective-C sources, ending in `.m` |
| `headers` | optional: the headers, ending in `.h` |
| `bridging_header` | optional: one of `headers`, imported into the Swift sources |
| `expected` | the file with the expected standard output |

A suite that is not of this form (a missing or duplicated id, an unknown or duplicated key, a name
that is not plain, a manifest that is not a regular file) gets no verdict: exit status 2.

A test's directory must be a real directory that holds exactly the files its entry lists, each a
regular file and no symbolic link, and the expected file must state some output and be at most
1 MiB. Anything else (a missing or unlisted file, a link, a FIFO, a directory in a file's place)
fails that test, also when the toolchain is absent. A change to this format that an existing
manifest or caller would not survive raises the version.

## Tests of the runner

`runner-tests/test_run.py` drives the runner as a process. `make check` runs it: the `lint` target
of the `Makefile` has the line `python3 toolchain/acceptance/runner-tests/test_run.py`.

All its classes but one use a stand-in toolchain (scripts in place of `swiftc` and `clang` that
record their command lines and produce a program the test chose). They compile nothing, so they
do not show that the Swift and Objective-C sources here compile: only a run with a real toolchain
does.

The class `OfficialToolchain` gives the runner the pinned official Swift toolchain, the release
that `toolchain/SWIFT_VERSION` names, in the place where `harness/env.sh` looks for it
(`swift-<version>-RELEASE-ubuntu24.04-<machine>` below `$NASHI_TOOLCHAIN_DIR`, or below
`~/.local/toolchains` when the variable is unset or empty). It fails when that toolchain is not
installed. It judges test 5 only, which imports nothing and so needs nothing of Nashi's: the test
must build and pass, and must fail when its expected file or its sources are changed. So
`5-combine-piece/expected.txt` is the output of a real build. The expected files of tests 1-4 are
predictions, written from the sources, until Nashi's toolchain is built, and what the runner says
of those four tests with the official toolchain is not judged.

## Test 5 with Nashi's toolchain

`toolchain/tests/test_acceptance.py` gives the runner the compilers `toolchain/build` kept of its
last job that ended with status 0 (a directory whose `usr` is a link to the kept copy) and
`--target <arch>-nashi-linux-gnu`, with no flag: test 5 imports nothing. `make check` runs it
through `toolchain/tests/test_build.py`, and it fails when there is no such toolchain. It holds
that test 5 is `pass` for the target, unoptimized, optimized and for an earlier iOS version; that
the program needs the standard library and the Objective-C runtime of the target; that sources
added to a copy of the piece see the conditions of the target with `--target` and those of Linux
with the host's triple; and that a copy of the piece with one behavior broken, another expected
file, or a source that does not compile fails. What the runner says there of tests 1-4 is not
judged: they need Nashi's `Foundation` and `UIKit`, and the tests of those modules give the
runner their flags.

When a check of test 5 fails, the program stops itself after its last line, and the runner's line
is how it ended, with the number of failed checks (`Fatal error: 2 checks failed`). The `FAILED`
lines are lost when standard output is a file, as it is under the runner; run the program in a
terminal to read them.
