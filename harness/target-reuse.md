<!-- SPDX-License-Identifier: Apache-2.0 -->
# Which units of the Nashi target a build makes again

Step 2 of `tools/build` (the modules of the Nashi target). The rule is in
`harness/build_units.py`; `harness/tests/test_build_units.py` compares the program of
incremental and full builds.

## Units

Each is made by one step, in this order: the units of `build-frameworks` (below), `Symbols`,
`CoreImage`, `QuartzCore`, `NashiPublicSuffixes`, `UIKit`, the other modules of `TARGET_SWIFT_MODULES`, each
executable. ProbeKit, the probe host and the stages are not units: they are made as before.

`NashiPublicSuffixes` is the list of domain suffixes of `ThirdParty/effective-tld-names` (MPL-2.0,
unmodified) and `Sources/UIKit/PublicSuffixes`, compiled without optimization into a static library
that `UIKit` links and does not export (`Sources/UIKit/build-module`). It is made when its sources,
the script or what it reads changes; `UIKit` claims the same sources, since it links them.

## The units of the frameworks

`UNIT_NAMES` of `Sources/ObjCRuntime/build-frameworks` names them, in the order they are made:
`headers`, `host-plugins`, `runtime` (objc4), `c-interfaces` (PSL, curl, crypto, Markdown), `audio-backend`,
`locale-data`, `NashiRuntime`, `ObjectiveC`, `Combine`, `NashiSwiftDataSupport`,
`FoundationCollections` (with the C modules and ICU), `FoundationEssentials`,
`FoundationInternationalization`, `CoreGraphics` (with its Clipper2 archive), `Foundation`,
`NashiFontBackend`, `ImageIO` (with the codec test program) and `CoreFoundation`, each name after
`frameworks.`. The C parts come first, so that no module is one they are offered. `ImageIO` and
`CoreFoundation` import `Foundation` and so come after it; they read nothing of the font backend,
and the trace shows it: a change of the font backend keeps them.

`tools/build` passes `--reuse <request>` (`harness/build_units.py`, `make_units`) and takes back the
units made, kept and differing. Run with `--out` alone, the script makes everything.

The version 1 reuse request carries `aac` from `harness/aac_library.py` as a JSON object with
`key` (the host prefix, flags and input digests), `flags` (C and linker arguments, empty when
disabled) and `rejection` (a one-line explanation or the empty string). The audio unit alone
keys on this object’s inputs and writes their digest to `frameworks/aac-input`. The outer
build checks that digest before using the fast path. The AVFAudio unit keys on the resulting
`libNashiAudio.so` it links. See [optional codecs](../docs/spec/toolchain/optional-codecs.md).

`include/` and `lib/` are shared. A unit names what it makes there (`outputs`) and its record lists
those files; made again, it removes them and no other, also one it no longer declares. Before the
first unit, a file there that no unit declares is removed, since a failed or stopped build leaves
no list of it. A file a unit made there without declaring it fails the build. While a unit is made, what later units made earlier lies aside (`.hidden/`), so that it is
offered what a build of everything offers (`canImport` of a later module is false). Its digests
leave out its own outputs and those of later units.

A unit's `inputs` also hold the content of its sources and headers outside `include/`, its
commands without numbers of threads, the archives and objects linked into it (`objcrt.o` into
every Swift library, the harfbuzz archive, the locale data), the sources of the macro plugins,
and every file of the frameworks' sources that no unit claims. Every file of `toolchain/` is one of
those, and so is the script itself.

Units are made one after another. The script before them ran only the C compilers side by side
with one another, since a Swift compiler holds every thread: a full build of it took 226 s and of
the units 222 s at the same load (below), so side by side saves nothing near the 10 % it would
take. The C compilers of one unit still run at once.

## Record, version 1

`.build/nashi-target/records/<unit>.json`:

```
{"version": 1, "inputs": <digest>, "read": {<path>: <digest>}, "outputs": {<path>: <digest>}, "interface": <digest>}
{"version": 1, "failed": true}
```

`inputs` covers, with the worktree's path written the same for every worktree:

- the content of the unit's sources;
- the command and flags, without the number of compiler threads;
- the tools: `tools/build`, `harness/build_units.py`, `harness/target_modules.py`,
  `harness/relocation.py`; the names, sizes
  and times of the files of Nashi's and the official toolchain; `/var/lib/dpkg/status` (system
  headers, libraries and tools); the include and pkg-config variables of the environment;
- the sources of the macro plugins, every header and module map in the `-I` directories inside the
  worktree, and the names of the Swift modules there.

`read` holds the Swift modules of the worktree that the compiler loaded, directly or through another
module (`-emit-loaded-module-trace`); a unit without a Swift compile is offered none.

## Kept or made

A unit is kept when `inputs` is what the record holds, every module of `read` is as it was, and
every output is whole. A unit made again with the same interface leaves the later ones kept.

It and all after it are made again when its record is missing or unreadable, when a build was
stopped in it (`records/building.json` is left), or when a file of `Sources/`, `ThirdParty/` or
`toolchain/` that no unit claims changed. A compile error is no stopped build: the failed unit is
made again and the later ones are judged by their digests. While `flags.json` is newer than every
source and every record's outputs are whole, nothing is made and nothing is hashed but outputs.

Records name what lies in their own worktree. A fresh worktree may start from the
kept build of its kind ([first-build.md](first-build.md)).

## At another path

What a unit links holds no path of its worktree (`harness/relocation.py`):

- every runtime search path below the worktree is written from the binary
  (`$ORIGIN/...`), the compiler's own one for the resource directory included;
- each library has its file name as soname;
- C, C++ and Objective-C sources are compiled with `-ffile-prefix-map`, so that
  `__FILE__` and debug information are relative;
- links within the output directory are relative.

Two kinds of file keep the path. `flags.json` and the symbol graphs are text, which
a copy to another worktree writes anew. A `.swiftsourceinfo` records the absolute
path of each source in a binary form that no option of the compiler changes
(`-file-prefix-map` does not); it is left out of a kept build. A compile against
such a module makes the same and only lacks the notes that point at declarations.

A linked library differs between two compiles even at one path, in the names of the
compiler's temporary objects in its symbol table and in `.swift_modhash`.

## The checks and the nightly

`NASHI_EVERY_UNIT` is `1` in `make check` (`tools/check`), in the landing's build of the tip and
in the nightly. Then no unit is kept: a build either makes nothing, when every unit there was made
after the last change of a source, or makes every unit. `force` makes every unit; the full nightly
runs one such build over what `tools/conform` built. The check of a landing may instead take main's
kept full build whole, when everything the build reads is what it was made from
([first-build.md](first-build.md), "A check that takes the kept build").

A unit made from the inputs and read modules of its record whose interface differs is a defect of
this rule. `tools/build` names it (`interface_differences`; `tools/build: interface differs:`),
`make check` prints the line; `harness/land` answers `interface_differences`
([land-result.md](land-result.md)), which the flow hands to the planner; the nightly reports it in
its JSON answer. It fails no build.

## What the compiler writes twice

Measured with Nashi's compiler, a module built with library evolution:

- `.swiftmodule` is the same from two builds of the same sources, and after a changed function
  body, private closure or comment. It changes with an `@inlinable` body, a new internal, `package`
  or public declaration, and the initial value of a stored property.
- `.swiftdoc` changes with documentation comments, `.swiftsourceinfo` even between two builds of
  the same sources. Neither is part of an interface:
  `test_the_documentation_and_source_locations_of_a_module_are_not_read` shows that a dependent
  compiles to the same module with both changed or removed. A dependent does open a `.swiftdoc`
  that is there and refuses a damaged one; outputs that are not whole are made again.

## Times

2026-12-25, 32 CPUs shared with other work.

### The frameworks before they were units

Wall / processor seconds of each step of the script as it was, by a wrapper that took the time
of every process (load 50, 31, 42 and 51). Its steps side by side make the rows add up to more
than the whole. Each line meant the whole step.

| step | full | `CoreGraphics` line | `Foundation` line | `ObjCRuntime` line |
|---|---|---|---|---|
| host plugins | 6 / 3 | 5 / 3 | 3 / 3 | 6 / 3 |
| runtime (objc4) | 18 / 49 | 16 / 49 | 11 / 47 | 20 / 49 |
| harfbuzz archive (cached later) | 64 / 36 | 0 / 0 | 0 / 0 | 0 / 0 |
| `NashiRuntime` | 12 / 17 | 7 / 16 | 3 / 10 | 10 / 16 |
| `ObjectiveC` | 2 / 1 | 0 / 1 | 0 / 0 | 1 / 1 |
| `Combine` | 52 / 36 | 21 / 20 | 19 / 19 | 40 / 32 |
| `_FoundationCollections` | 46 / 48 | 20 / 33 | 21 / 35 | 40 / 46 |
| `FoundationEssentials` | 295 / 274 | 125 / 187 | 104 / 175 | 269 / 262 |
| `FoundationInternationalization` | 80 / 84 | 34 / 51 | 36 / 55 | 92 / 85 |
| `CoreGraphics`, Clipper2 | 31 / 108 | 13 / 76 | 16 / 88 | 34 / 106 |
| C interfaces | 38 / 24 | 12 / 13 | 14 / 14 | 31 / 23 |
| locale data | 2 / 1 | 1 / 1 | 1 / 1 | 2 / 1 |
| `Foundation` | 44 / 437 | 25 / 396 | 32 / 406 | 43 / 429 |
| `NashiFontBackend` | 12 / 16 | 9 / 12 | 12 / 16 | 10 / 16 |
| `ImageIO` | 19 / 42 | 14 / 40 | 19 / 42 | 14 / 42 |
| `CoreFoundation` | 1 / 1 | 1 / 1 | 2 / 1 | 2 / 1 |
| the whole script | 709 / 1177 | 298 / 899 | 289 / 913 | 602 / 1111 |

### After one changed line in a function body

The whole of `tools/build`, before and after (before: the step's 528 of 547 s of 2026-12-24;
after: load 6 to 15):

| line in | units made before | build before, s | units made after | unit, s | build after, s |
|---|---|---|---|---|---|
| `CoreGraphics` | the frameworks | the script alone 298 | `frameworks.CoreGraphics` | 11 | 17 |
| `Foundation` | the frameworks | 547 | `frameworks.Foundation` | 16 | 22 |
| `ObjCRuntime` | the frameworks | the script alone 602 | `frameworks.ObjectiveC` | 0.4 | 6 |

`Foundation` takes 16 of the 22 s by itself. Of a build of every unit of the frameworks (222 s of
the script, 795 processor seconds, load 12; the script before them 226 s and 822 s)
`FoundationEssentials` takes about 95 s by itself and `FoundationInternationalization` 31 s: a
change that reaches the interface of `FoundationEssentials` still costs most of the step.

With nothing changed the whole of `tools/build` takes 2 to 9 s. A build of every unit
(`NASHI_EVERY_UNIT=force`) over the records of an incremental one found no interface that differs.

### `UIKit`

2026-12-24: one changed line cost 212 s. 2026-12-25 at load 14, its compiler alone took 119 s:
85 frontend jobs, one after another (`build-module` passes no `-j`), 115 s in all. By the
compiler's statistics (`-stats-output-dir`, `-driver-time-compilation`), summed over the jobs:

| phase | s |
|---|---|
| parsing and import resolution | 6 |
| type checking and semantic analysis | 10 |
| SIL generation | 8 |
| SIL optimization, with 2 s of mandatory passes | 68 |
| LLVM and code generation (IRGen 2 s) | 22 |
| serialization and symbol graph | 4 |
| linking | 0.1 |

`EffectiveTLDNames.swift` alone takes 19 s and `UIView.swift` 10 s.

### `UIKit` with jobs side by side and the suffix list apart

`build-module` gives the compiler `-j` with the number of `harness/compiler_threads.py`: the rule
`build-frameworks` has, one thread per GiB of the memory limit among its bounds, so 30 jobs under
the 30 GiB of `harness/limited` and 32 here without a limit. One thread is the serial build.

2026-12-25, 32 CPUs shared with other work, the full build's compiler (`-O`), load as noted
(1-minute, start to end). Wall and processor seconds; memory is the highest sum of the
proportional set sizes of all processes of the command, sampled every 0.2 s. The load moved far
during these runs, so only pairs at similar load compare.

The jobs first, `build-module` alone for `UIKit`, the list still a source of `UIKit`:

| jobs | wall, s | processor, s | memory, GiB | load |
|---|---|---|---|---|
| 1 | 182 | 172 | 0.50 | 68 to 34 |
| 32 | 88 | 225 | 1.67 | 73 to 70 |

Then the list apart. The file alone takes 26 s with `-O` and 2 s with `-Onone`. With 32 jobs,
one after the other at load 32 to 39: 42 s with the list in `UIKit`, 23 s without it, so apart
it saves 42 - 23 - 2 = 17 s of a full build of `UIKit`, above the 5 s it had to. Nothing was
repeated: no run could bring 17 s near 5 s.

One job and 32 of the script as it is (load 46 to 89, then 89 to 83: 446 s and 60 s) gave the same
`UIKit.swiftmodule`, the same exported symbols, which are those from before, and the same public
declarations of `UIKit` in the symbol graph. The graph's entries for C types of the system differ
between two builds in any case, also two with one number of jobs.

The whole of `tools/build`, once before and once after:

| build | wall, s | processor, s | memory, GiB | load | `UIKit` unit, s |
|---|---|---|---|---|---|
| every unit, before | 1024 | 1389 | 1.81 | 20 to 79 | 378 |
| every unit, after | 993 | 1552 | 1.86 | 60 to 37 | 38 (and 3 for the list) |
| one line in a body of `UIKit`, before | 177 | 166 | 0.52 | 41 to 43 | |
| one line in a body of `UIKit`, after | 32 | 176 | 1.76 | 39 to 37 | |

The two full builds do not compare as a whole: the frameworks, which nothing here changes, ran
far slower in the second (`FoundationEssentials` 251 s against 158 s). A Work step's build
(`-Onone`) made `UIKit` in 36 s before and 7 s after (one run each).

### The units after the frameworks

2026-12-24, load 40 to 80, seconds per unit of a build of everything: `UIKit` 232, `SwiftUI` 92,
`CoreText` 35, `SwiftData` 25, `Combine` 24, `QuartzCore` 18, `Security` 9, `UserNotifications` 7,
`AVFAudio` 5, each of the other eight under 4. After one changed line in a function body:
`SwiftUI` 78 s of a 90 s build, `UIKit` 212 of 223.
