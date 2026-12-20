<!-- SPDX-License-Identifier: Apache-2.0 -->
# Dispatch/FirstAppInventory

Spec memo for the four members of `Dispatch` that the first app uses. It is a baseline item
(PROMPT.md §7.6): it records declarations and a compile probe for each, and nothing under `Sources/`.
`Dispatch` is the Swift toolchain's module, not one of Nashi's, so there is nothing here for Nashi to
declare or implement.

## Sources

Fetched 2026-12-19 from developer.apple.com (the JSON form of each reference page), more than one second
apart.

| Tag | Page |
|---|---|
| [main] | https://developer.apple.com/documentation/dispatch/dispatchqueue/main |
| [item] | https://developer.apple.com/documentation/dispatch/dispatchqueue/asyncafter(deadline:execute:) |
| [closure] | https://developer.apple.com/documentation/dispatch/dispatchqueue/asyncafter(deadline:qos:flags:execute:) |
| [now] | https://developer.apple.com/documentation/dispatch/dispatchtime/now() |
| [DQ] | https://developer.apple.com/documentation/dispatch/dispatchqueue (list of members) |
| [DT] | https://developer.apple.com/documentation/dispatch/dispatchtime (list of members and the clock) |

## Scope

`api-docs/Dispatch.json` holds four entries, all of the area `Dispatch/FirstAppInventory`:

| Entry | Page | Compile probe |
|---|---|---|
| `DispatchQueue.main` | [main] | `compile_DispatchQueue_main` |
| `DispatchQueue.asyncAfter(deadline:execute:)` | [item] | `compile_DispatchQueue_asyncAfter_workItem` |
| `DispatchQueue.asyncAfter(deadline:qos:flags:execute:)` | [closure] | `compile_DispatchQueue_asyncAfter_closure` |
| `DispatchTime.now()` | [now] | `compile_DispatchTime_now` |

- The area owns no type. `DispatchQueue`, `DispatchTime`, `DispatchWorkItem`, `DispatchQoS` and
  `DispatchWorkItemFlags` have no entry, and no statement is made that their members are transcribed.
- The file is therefore not an inventory of `Dispatch`, and a coverage figure computed from it says
  nothing about the module.
- The members Combine adds to `DispatchQueue` keep their entries in `api-docs/Combine.json`
  ([FoundationIntegration.md](../Combine/FoundationIntegration.md)).
- The area is not listed in `conformance/TARGET_AREAS.txt` by this item.

## What the declarations say

- `DispatchQueue.main` is a read-only class property of type `DispatchQueue`: the queue tied to the
  process's main thread [main].
- Both `asyncAfter` methods take the deadline as a `DispatchTime`, return nothing, and return to the
  caller without waiting for the work [item] [closure].
- The form with a work item has two parameters, `deadline` and `execute`, the second a
  `DispatchWorkItem` [item].
- The form with a closure has four: `deadline`, `qos` (default `.unspecified`), `flags` (default empty)
  and `execute`, an escaping `@Sendable` closure without parameters or result. The method is marked
  `@preconcurrency` [closure]. [DQ] lists no separate member with only a deadline and a closure, so the
  call `asyncAfter(deadline:) { }` is this method with both defaults.
- `DispatchTime.now()` is a static method without parameters that returns a `DispatchTime`, the current
  time [now]. On Apple platforms the type counts on a clock based on Mach absolute time [DT].

Availability: [item] gives iOS, iPadOS and Mac Catalyst 8.0 and macOS 10.10, and names tvOS, visionOS and
watchOS without a version. [main], [closure] and [now] name all seven platforms without a version. An
entry leaves out each platform whose version the page does not give. It does not write null, which would
say that the platform lacks the symbol. None of the four is deprecated.

## Documented behavior, for the area that will test it

- The main queue runs its blocks when the app calls `dispatchMain()`, is started by
  `UIApplicationMain`, or runs a `CFRunLoop` on the main thread; suspending, resuming or setting a context
  on it has no effect [main].
- A deadline of now is allowed but costs more than `async(execute:)`; a deadline of
  `DispatchTime.distantFuture` is undefined, so no probe may use it [item] [closure].

## Compile probes

One for each entry. Each only type-checks its reference and records `compiles`; none has to run the
work, read the clock or record a time.

- `main`: the value is given to a name annotated `DispatchQueue`.
- The work-item form: a call with a `DispatchTime` and a `DispatchWorkItem`, under the labels `deadline`
  and `execute`, in a closure that is never called.
- The closure form: in a closure that is never called, one call with the deadline and a trailing closure
  alone, as the first app writes it, and one with all four arguments, typed `DispatchTime`, `DispatchQoS`,
  `DispatchWorkItemFlags` and `@Sendable () -> Void`.
- `now()`: a closure annotated `() -> DispatchTime` that returns the call's result, never called.

## Unspecified: confirm with a probe

- U1. The pinned SDK accepts each of the four references as typed above. The golden of each probe named
  in "Scope" settles it: `compiles: true`, or a compiler diagnostic that shows the entry to be wrong.

## Not probed

- Whether `qos` and `flags` can each be left out alone: one call with `deadline`, `qos` and a closure, and
  one with `deadline`, `flags` and a closure, would settle it.
- What `@preconcurrency` changes for a caller: passing a closure value not typed `@Sendable`, in Swift 5
  and in Swift 6 language mode, and recording whether each compiles, with a warning or not at all.
- All behavior: whether the block runs on the main thread, not before its deadline, and how late; the
  order of two blocks with equal deadlines; a deadline already past; a work item cancelled before its
  deadline. Each needs a probe that runs the main run loop until the block has run or a bound has passed.
- Arithmetic on a `DispatchTime` (`.now() + 0.5`), which has pages of its own and no entry here.
