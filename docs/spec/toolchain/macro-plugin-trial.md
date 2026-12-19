<!-- SPDX-License-Identifier: Apache-2.0 -->
# Compiler plugin trial

This trial exercises three macro roles in an executable module for the Nashi target.
The compiler runs the plugin as a separate host executable. The client imports UIKit using
Nashi's actual target framework build and checks the values of all three expansions at runtime.

## Reproduction

From the item worktree (or a checkout containing the trial), with the pinned release
installed and a kept Nashi compiler available, run:

```sh
tools/build --macro-plugin-trial
```

The option uses the normal `tools/build` lock, environment, `target_modules` build and
`harness/limited` command runner. It refreshes the trial output directory under
`.build/macro-plugin-trial/` each time. The build log prints each compiler invocation and
the client's output. The trial exits with build status 3 on a failed compile or run.

The compiler commands, with the checkout and installed toolchain paths abbreviated, are:

```sh
$HOST_SWIFTC -swift-version 6 -parse-as-library -module-name TrialPlugin \
  -I "$HOST_LIBS" -L "$HOST_LIBS" -Xlinker -rpath -Xlinker "$HOST_LIBS" \
  tools/macro-plugin-trial/Plugin.swift -o .build/macro-plugin-trial/TrialPlugin
$TARGET_SWIFTC -target "$TRIPLE" -swift-version 6 -module-name TrialClient \
  -warnings-as-errors \
  -load-plugin-executable "$PWD/.build/macro-plugin-trial/TrialPlugin#TrialPlugin" \
  <swiftc_flags and link_flags from .build/nashi-target/flags.json> \
  tools/macro-plugin-trial/Client.swift -o .build/macro-plugin-trial/TrialClient
.build/macro-plugin-trial/TrialClient
```

`HOST_SWIFTC` is the pinned official Linux compiler selected by the build environment,
`HOST_LIBS` its `lib/swift/host` directory. `TARGET_SWIFTC` and `TRIPLE` are `swiftc`
and `triple` in the target's flags file. The host binary has a host-library search path
in its executable. The target compile receives the plugin path and module name as one
argument. No SwiftSyntax modules or libraries are added to the target's flags.

The plugin uses the SwiftSyntax macro protocols and the host's `PluginMessage` SPI
because the release ships the message handling module but not the `SwiftCompilerPlugin`
convenience module. The basis for the host transport is the pinned official SwiftSyntax
[source for CompilerPlugin](https://github.com/swiftlang/swift-syntax/blob/050f1a346fbbac0ca2cfb15a95274f7bd1cf0ccf/Sources/SwiftCompilerPlugin/CompilerPlugin.swift)
and [message provider](https://github.com/swiftlang/swift-syntax/blob/050f1a346fbbac0ca2cfb15a95274f7bd1cf0ccf/Sources/SwiftCompilerPluginMessageHandling/CompilerPluginMessageHandler.swift).
This SPI is tied to the pinned release. The trial adds no external package dependency.

## Result on x86_64 Linux

The run used the official Swift 6.4.3 host compiler (`x86_64-unknown-linux-gnu`)
and kept Nashi compiler 4 (Swift 6.4.3), explicitly targeting
`x86_64-nashi-linux-gnu`. The run rebuilt the target frameworks and then built the
host plugin, compiled and linked the target module, and ran it. All commands
ended with status 0. `tools/build` reported `ok (0 errors, 0 warnings)` and the
client printed:

```text
member=6 peer=7 expression=14 UIKit frame=(0.0, 0.0, 0.0, 0.0)
```

| Role | Expansion | Runtime check |
| --- | --- | --- |
| Attached member | Adds `doubled` to `Model`, using its stored `value`. | `Model(value: 3).doubled == 6` |
| Attached peer | Adds `peerValue()` alongside `original()`. | `peerValue() == 7` |
| Freestanding expression | Wraps its argument and increments it. | `#increment(member + peer) == 14` |

There were no compiler or linker changes necessary for these three roles. The
client also instantiated a Nashi `UIView` and checked its frame. The trial ran
with 32 available CPUs and a configured per-command memory limit of 30 GiB
(`harness/limited --limits`). The limiter reported that cgroup scopes were
unavailable and used its `ulimit` fallback on every command. No memory-limit
failure was reported. Repeating with `tools/build --macro-plugin-trial --json`
reused the target framework build, rebuilt the plugin and client in the refreshed
trial directory, and returned status 0, `ok: true`, empty diagnostics and the
same runtime output.

## Scope and limits

- The executable plugin route is established for the native x86_64 host and the
  Nashi x86_64 target. The same commands have yet to be run on aarch64.
- The trial explicitly passes `-load-plugin-executable` and uses the pinned
  release's host message-handling SPI. A production macro module still needs its
  own host build and registration in builds that consume it. Automatic SwiftPM
  macro dependency resolution and plugin discovery were not exercised.
- The three macro declarations and their uses share one executable module. The
  trial has not tested exporting macro declarations in a separate target library,
  expansion through its interface in downstream modules, other macro roles,
  or the implementation of any Apple macro.
