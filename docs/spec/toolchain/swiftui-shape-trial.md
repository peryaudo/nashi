<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI-shaped language trial

## Result

The Nashi Swift 6.4.3 release-based compiler (kept build 4) compiled, linked and ran
the trial for `x86_64-nashi-linux-gnu` in Swift 6 language mode. The library
and its independently compiled client succeeded with both `-Onone` and `-O`.
Both executables exited with status 0 after ten value checks. The negative
actor-isolation compilation exited with status 1 and the expected diagnostic.
The trial runner exited with status 0.

The sources are in [tools/swiftui-shape-trial](../../../tools/swiftui-shape-trial).
The experiment imports its own module, `TrialViews`, into its client. The library
emits a Swift module and a shared library with library evolution enabled.
The client links against that library using the target compiler, resource directory,
and linker flags from the worktree's `.build/nashi-target/flags.json`.

## App shapes examined

The pinned target app was restored with `tools/clone-apps clean-architecture-swiftui`
at commit `9eca97b8cfff96a14084b564b1fefd949c93d232`.
The trial's original source uses the following language patterns observed in that
checkout under `CountriesSwiftUI/UI/`.

- `CountriesList/CountriesListView.swift` has state-backed screen content,
  a builder switch over loading states, a conditional item, and chained modifiers.
- `CountryDetails/CountryDetailsView.swift` has a main-actor view, environment
  properties, optional mapped content, nested conditional content, and bindings
  projected from state.
- `CountryDetails/ModalFlagView.swift` takes a binding from its caller.
- `RootViewModifier.swift` has a modifier with its own wrapped properties.

The trial uses a small catalog and detail screen with text rendering. Its
environment is a fixed value record and its state is an ordinary shared cell.
The test result describes Swift language and runtime capabilities. It provides
no oracle observation of SwiftUI's view identity, rendering, state lifetime,
environment propagation, layout, or scheduling behavior.

## Feature coverage

| Feature | Compiled and exercised |
| --- | --- |
| Associated body type and opaque result | `View.Body`, protocol requirement annotated with the builder, and client conformances with `var body: some View` resolve through recursive generic rendering. |
| Builder branching | Four switch alternatives all render, and both arms of an if/else render in the ready state. |
| Optional content | An if without else renders with and without content, and an optional mapped label renders for a present and absent subtitle. |
| Generic modifiers | Two nested applications of a client-defined modifier wrap the underlying content in order, through a library-defined generic modified view. |
| Property wrappers | An immutable catalog view mutates reference-backed state, and its projected binding is passed to the detail view. Toggling the child changes the parent's subsequent rendered value. A modifier also owns state and an environment key path. Toggling the modifier's state changes the output of an existing modified view to include the environment heading. |
| Environment key paths | Two differently typed properties are obtained through generic key-path subscripting of the trial's values record. |
| Parameter packs | The builder's variadic block creates a heterogeneous generic group, stored as a tuple pack and rendered using pack iteration. Explicit empty and three-element groups produce the expected results. |
| Main actor | The view protocol, builder, modifier protocol and wrappers are actor-isolated. The client inherits the view's isolation, and an awaited main-actor task changes state. A separate nonisolated synchronous caller is rejected by the compiler. |

The runtime checks compare complete rendered values for idle, loading, ready,
failed, ready after the detail binding is changed, a missing subtitle, an empty
pack, a three-element pack, and a modified label before and after toggling the
modifier's own state. Each check uses a precondition active in both
optimization modes.

## Reproduce and measurements

From a built item worktree, run `harness/long-run start` using the root checkout's
harness, with the command `python3 tools/swiftui-shape-trial/run.py`, and wait
for it to exit. All trial build products go in a fresh temporary directory under
`.build` and are removed by the runner. Each compile and run uses
`harness/limited`. The table is wall elapsed time including launcher overhead,
from the final run of the trial. These are single observations on a previously
built worktree, with a warm target module cache.

| Operation | -Onone seconds | -O seconds |
| --- | ---: | ---: |
| Library compilation and linking | 0.511 | 0.656 |
| Client compilation and linking | 0.402 | 0.652 |
| Client execution | 0.035 | 0.032 |

The negative actor compilation took 0.085 seconds. Its diagnostic was
`error: call to main actor-isolated instance method 'render()' in a synchronous nonisolated context [#ActorIsolatedCall]`.
The runner checked for the relevant error message and status 1.

## Limits

The limiter reported 32 available CPUs and a memory limit of 32,212,254,720
bytes (30 GiB). It could not create a cgroup scope and reported a fallback to
ulimit for every compilation and execution. No compilation hit that fallback
limit or produced a type-check complexity error. No runtime crash, timeout or
unexpected compiler diagnostic occurred. The deliberately invalid actor call
encountered the actor isolation restriction described above.

This is a small, bounded trial. It establishes feasibility at the tested
generic nesting and pack sizes. Maximum pack arity, deeply nested modifier
chains, compiler memory peaks, full app compile time, arm64 and performance
under a cold cache remain unmeasured. The actual app's dependencies, macros
and SwiftUI semantics require separate work.
