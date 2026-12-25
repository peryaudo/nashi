<!-- SPDX-License-Identifier: Apache-2.0 -->
# Which units of the Nashi target a build makes again

Step 2 of `tools/build` (the modules of the Nashi target). The rule is in
`harness/build_units.py`; `harness/tests/test_build_units.py` compares the program of
incremental and full builds.

## Units

Each is made by one step, in this order: the frameworks of `build-frameworks`, `Symbols`,
`CoreImage`, `QuartzCore`, `UIKit`, the other modules of `TARGET_SWIFT_MODULES`, each
executable. ProbeKit, the probe host and the stages are not units: they are made as before.

## Record, version 1

`.build/nashi-target/records/<unit>.json`:

```
{"version": 1, "inputs": <digest>, "read": {<path>: <digest>}, "outputs": {<path>: <digest>}, "interface": <digest>}
{"version": 1, "failed": true}
```

`inputs` covers:

- the content of the unit's sources;
- the command and flags, without the number of compiler threads;
- the tools: `tools/build`, `harness/build_units.py`, `harness/target_modules.py`; the names, sizes
  and times of the files of Nashi's and the official toolchain; `/var/lib/dpkg/status` (system
  headers, libraries and tools); the include and pkg-config variables of the environment;
- for a unit after the frameworks: the sources of the macro plugins, every header and module map
  in the `-I` directories inside the worktree, and the names of the Swift modules there.

`read` holds the Swift modules of the worktree that the compiler loaded
(`-emit-loaded-module-trace`). Libraries are in neither.

## Kept or made

A unit is kept when `inputs` is what the record holds, every module of `read` is as it was, and
every output is whole. A unit made again with the same interface leaves the later ones kept.

It and all after it are made again when its record is missing or unreadable, when a build was
stopped in it (`records/building.json` is left), or when a file of `Sources/`, `ThirdParty/` or
`toolchain/` that no unit claims changed. A compile error is no stopped build: the failed unit is
made again and the later ones are judged by their digests. While `flags.json` is newer than every
source and every record's outputs are whole, nothing is made and nothing is hashed but outputs.

Nothing is shared between worktrees: records name what lies in their own.

## The checks and the nightly

`NASHI_EVERY_UNIT` is `1` in `make check` (`tools/check`), in the landing's build of the tip and
in the nightly. Then no unit is kept: a build either makes nothing, when every unit there was made
after the last change of a source, or makes every unit. `force` makes every unit; the full nightly
runs one such build over what `tools/conform` built.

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

2026-12-24, 32 CPUs shared with other work (load 40 to 80), seconds per unit, a build of everything
(1324 s in all, with the package build beside it):

| unit | s | unit | s |
|---|---|---|---|
| frameworks | 857 | SwiftData | 25 |
| UIKit | 232 | QuartzCore | 18 |
| SwiftUI | 92 | Security | 9 |
| CoreText | 35 | UserNotifications, AVFAudio | 7, 5 |
| Combine | 24 | each of the other eight | under 4 |

After one changed line in a function body, the whole of `tools/build`:

| line in | units made | unit, s | build, s |
|---|---|---|---|
| `SwiftUI` | `SwiftUI` | 78 | 90 |
| `UIKit` | `UIKit` | 212 | 223 |
| `Foundation` | the frameworks | 528 | 547 |

The last one also shows the frameworks writing the same interface twice: nothing after them was
made again. They are one unit; dividing them is another item.

A second build of everything over those records (`NASHI_EVERY_UNIT=force`, 901 s at another load)
made all nineteen units with the same interfaces: the compiler writes each twice alike.

With nothing changed the whole of `tools/build` takes 9 s.
