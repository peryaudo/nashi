<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/CombineAliases

Spec memo for the two type aliases Foundation's documentation declares for types of Combine,
`Published` and `ObservableObject` (PROMPT.md §7.6 step 2; queued by ADR-0142 Decision 2). Every
statement is an own-words summary of the cited page; nothing is quoted. "Unspecified: confirm
with a probe" marks what the pages leave open; each item is numbered (U1, U2, ...) and names the
inputs and the answers a probe must tell apart. "Oracle results" records only what a cited golden
holds; "Not probed" lists what remains.

## Sources

Fetched 2026-12-13, one page at a time, more than one second apart, read as the page data the
documentation site renders (`https://developer.apple.com/tutorials/data/documentation/<path>.json`
for the page `https://developer.apple.com/documentation/<path>`).

| Tag | Page |
|---|---|
| [FPub] | https://developer.apple.com/documentation/foundation/published |
| [FOO] | https://developer.apple.com/documentation/foundation/observableobject |
| [CPub] | https://developer.apple.com/documentation/combine/published |
| [COO] | https://developer.apple.com/documentation/combine/observableobject |
| [TI] | `docs/spec/Foundation/TypeIndex.md` and its public goldens `Foundation/TypeIndex/compile_Published`, `Foundation/TypeIndex/compile_ObservableObject` |
| [SE0444] | https://github.com/swiftlang/swift-evolution/blob/main/proposals/0444-member-import-visibility.md (Swift project's OSS; its "Introduction", on the rules without the `MemberImportVisibility` feature) |
| [CombineMemo] | `docs/spec/Combine/Published.md`: the behavior of Combine's `Published`, `ObservableObject` and `ObservableObjectPublisher`, with its goldens |

## Scope

- In: the two entries of `api-docs/Foundation.json` of kind `typealias` named `Published` and
  `ObservableObject`, both moved here from `Foundation/TypeIndex`. Their compile probes are to be
  named `Foundation/CombineAliases/compile_typealias_Published` and
  `Foundation/CombineAliases/compile_typealias_ObservableObject` (the names the entries carry).
- Out: the members of `Published` and `ObservableObject` (`init(wrappedValue:)`,
  `projectedValue`, `objectWillChange`, ...). They are Combine's, documented under Combine, and
  are specified by `docs/spec/Combine/Published.md`; ADR-0142 Decision 1 does not count a member
  row of an alias of another module's type as Foundation's. The Observation framework's
  `Observable` and SwiftUI's wrappers are not in this area.

## The aliases

- [FPub] `Published` is a type alias in Foundation whose target is Combine's `Published` (the
  declaration's right-hand side links to the Combine page; its precise identifier names a
  structure of the module `Combine`). The page describes it only as the alias of Combine's type
  that publishes a property marked with an attribute. Available iOS 13.0, iPadOS 13.0, Mac
  Catalyst 13.0, macOS 10.15, tvOS 13.0, visionOS 1.0, watchOS 6.0; not deprecated. The page
  groups it with `ObservableObject` under a "Combine Integration" heading.
- [FOO] `ObservableObject` is a type alias in Foundation whose target is Combine's protocol
  `ObservableObject` (precise identifier names a protocol of `Combine`). The page describes it
  only as the alias of Combine's type for an object whose publisher emits before the object
  changes. Same availability as `Published`; not deprecated.
- [CPub] The target `Published<Value>` is a property-wrapper structure. Marking a stored
  property with it makes a publisher of the property reachable through the `$` prefix; a
  change is published from the property's `willSet`, so a subscriber receives the new value
  while reading the property still gives the old one. The page's example: a subscriber of a
  property set from 20 to 25 is called with 20 on subscription and with 25 after the set.
- [COO] The target `ObservableObject` is a class-bound protocol (it refines `AnyObject`). A
  conforming class that declares no `objectWillChange` gets one synthesized, which emits before
  any of its published properties changes. The page's example: a sink on `objectWillChange`
  that prints the property's value prints the value before the change, then the mutating method
  returns the new value.
- The two pages of Foundation say nothing else; every behavior is the target's, as
  [CombineMemo] specifies it. An alias adds no behavior: the type written through Foundation's
  name is the same type as Combine's, so its metatype, its description, its conformances and its
  members are Combine's.

## What a declaration has to give

- A file that imports `Foundation` and no other module can name `Published` (as a property
  wrapper and as a type) and `ObservableObject` (as a conformance and as an existential), and
  gets the same types as a file that imports `Combine` ([FPub], [FOO], and the oracle results
  below).
- Nashi declares the two aliases in the module Foundation
  (`Sources/Foundation/CombineAliases/CombineAliases.swift`), targeting the types of the module
  Combine. Foundation imports Combine in the alias declaration file and exposes the two public
  aliases. Nashi's Combine imports no Foundation (`Sources/Combine`), so this dependency has no
  cycle. The name lookup results below describe which names are visible.

## Oracle results

- [TI] With only `import Foundation`, a probe that names `Published<Int>.self` builds and runs
  (`Foundation/TypeIndex/compile_Published`, `compiled` = true), and a probe that names
  `(any ObservableObject).self` builds and runs (`Foundation/TypeIndex/compile_ObservableObject`,
  `compiled` = true). These goldens show that the names resolve; they record nothing about which
  type they resolve to.

## Unspecified: confirm with a probe

The pages [FPub] and [FOO] say only that each name is an alias of Combine's type. Each item names
the inputs and the answers a probe tells apart; where a public golden answers it, the answer is
under "Answers from the public goldens".

- U1. Identity of the targets. With only `import Foundation`, record `String(describing:)` and
  `String(reflecting:)` of `Published<Int>.self`, `Published<String>.Publisher.self` and
  `(any ObservableObject).self`; the module shown is `Combine`, `Foundation`, or another
  spelling. With both imports, record `Foundation.Published<Int>.self == Combine.Published<Int>.self`
  and `ObjectIdentifier` equality of the two metatypes (true or false), and the same for
  `ObservableObject` and for the nested `Publisher`.
- U2. Behavior through the Foundation names, only `import Foundation`:
  `final class Model: ObservableObject { @Published var value = 20 }`, a sink on `$value` that
  appends each value, a sink on `objectWillChange` that appends `value` read in the closure; set
  `value = 25`, then `value = 25` again; record both arrays after each set. The pages give
  `[20, 25]` and `[20]` after the first set; after the second, `[20, 25, 25]` or `[20, 25]`, and
  `[20, 25]` or `[20]` (does an equal value publish again).
- U3. With only `import Foundation`, does `ObservableObjectPublisher` resolve (the comparison
  `Model.ObjectWillChangePublisher.self == ObservableObjectPublisher.self` builds or is not in
  scope); with both imports, is the comparison true or false.
- U4. With only `import Foundation`, does each of `AnyCancellable`, `Just`, `PassthroughSubject`,
  `Publisher`, `ObservableObjectPublisher`, `Set<AnyCancellable>` resolve (builds or not in
  scope). The answer decides between re-exporting Combine from Foundation and declaring only the
  two aliases.
- U5. With only `import Foundation`, can `sink(receiveValue:)`, `assign(to:)` and `map` be called
  on `$value`: builds or not.
- U6. With both `Foundation` and `Combine` imported, do the unqualified `@Published` and
  `ObservableObject` build, or are they rejected as ambiguous.
- U7. Does `@Foundation.Published var v = 0` build with only `import Foundation`.

## Names that need import Combine

The oracle's first run of this area (result `001797185761803-dc420f90`, probe sources of commit
aeb8e16b5) did not build seven probes that imported only `Foundation`, each with a "cannot find
... in scope" error for the name: `AnyCancellable` (also inside `Set<AnyCancellable>`), `Just`,
`PassthroughSubject`, `Publisher`, and `ObservableObjectPublisher` (also in the comparison of U3).
This is an oracle run's result, not a golden: a build failure leaves no golden, so the
Foundation-only half of U3 and U4 rests on that run (cited by its result id) and is listed again
under "Not probed". Read so, those names are not visible, Foundation does not re-export Combine,
and Nashi declares only the two aliases. The seven probes now import `Combine` too and record
what each name denotes.

For U5, the probes of an area are compiled as one module, so the `compile_member_*` goldens
alone do not say what a lone file finds; "U5 in a file that imports only Foundation" answers that.

## Answers from the public goldens

- `compile_typealias_Published` and `compile_typealias_ObservableObject` both record
  `compiled = true` with `Foundation` and `ProbeKit` imported in the probe files. They
  exercise the wrapper and its metatype, and the conformance and its existential, respectively.

- U1. `published_type_names` reflects `Combine.Published<Swift.Int>` and
  `Combine.Published<Swift.String>.Publisher`. `observable_object_type_name` reflects
  `Combine.ObservableObject`. `published_same_type_as_combine` and
  `observable_object_same_type_as_combine` record equal metatypes and object identifiers.
  The former also records equal nested publisher metatypes.
- U2. `published_sink_values` records `[20, 25]` after the first set and `[20, 25, 25]`
  after the second. `object_will_change_reads_value` records `[20]` and then `[20, 25]`.
  Setting an equal value emits again on both publishers.
- U3. `compile_objectWillChange_publisher_comparison` and
  `object_publisher_same_type_as_combine` record equal metatypes with both imports. `observable_object_publisher_type_name` reflects `Combine.ObservableObjectPublisher`
  through the associated type using Foundation alone. The first-run diagnostic above covers
  lookup of the publisher by its unqualified name.
- U4. The first-run diagnostics above give the Foundation-only name lookup results.
  With both imports, `compile_name_AnyCancellable`, `compile_name_Just`,
  `compile_name_PassthroughSubject`, `compile_name_Publisher`,
  `compile_name_ObservableObjectPublisher`, and `compile_name_Set_AnyCancellable` record
  the corresponding Combine types, with the last recording `Swift.Set<Combine.AnyCancellable>`.
- U5. `compile_member_sink`, `compile_member_assign_to`, and `compile_member_map` record
  compilation for the Foundation-only probe files in the combined probe module.
- U6. `compile_unqualified_names_both_imports` records compilation of unqualified
  `@Published` and `ObservableObject` with both imports.
- U7. `compile_qualified_attribute` records compilation of `@Foundation.Published`.
- `observable_object_nsobject_subclass` records `[0]` from the change callback when an
  `NSObject` subclass sets its published property from `0` to `1`.
- `observable_object_dynamic_cast` records `[true, false]` for casts of a conforming and
  a nonconforming instance to `any ObservableObject`, in that order.
- `observable_object_instances_independent` records two callbacks for the mutated instance
  and zero for the second instance of the same class.
- `observable_object_without_published` records zero callbacks after setting the plain
  property and one after explicitly calling `objectWillChange.send()`.
- `published_assign_to_published` records a mirrored value of `8` and two change callbacks
  on the destination.
- `published_optional_values` records `["<nil>", "a", "<nil>"]` for the initial nil, a
  string assignment, and the subsequent nil assignment.

## U5 in a file that imports only Foundation

Observed: the `Foundation/CombineMemberLookup` oracle run records member lookup in probe files
that import `Foundation` and `ProbeKit`. Its public goldens record:

- `sink` receives `[3, 8]` from the projected property.
- `assign_to` records the destination values `[4, 9]` after subscription and mutation.
- `map` reflects `Combine.Publishers.Map<Combine.Published<Swift.Int>.Publisher, Swift.Int>`.

That build is not a lone file: it is one module with the host's files
(`oracle/OracleHost/Sources`), and both `main.swift` there and ProbeKit
(`conformance/ProbeKit/Sources/UIKitSnapshot.swift`) import `UIKit`.

Derived, not observed: a lone file that imports only `Foundation` finds the same members.
[SE0444] states that without the `MemberImportVisibility` feature a member is in scope even when
the module that declares it is only imported transitively, for example as a dependency of a
direct dependency. Foundation declares `Published` as an alias of Combine's type ([FPub]), and
`compile_qualified_attribute` names it as `Foundation.Published`, so Combine is a dependency of
Foundation. The other files and their `UIKit` imports are therefore not needed for the lookup,
and no separate compile step of the oracle is needed to answer U5.

For Nashi this means that a file which imports only `Foundation` can call `sink`, `assign(to:)`
and `map` on the projected publisher of an `@Published` property.

## Not probed

- Member lookup with the `MemberImportVisibility` feature enabled. The oracle compiles in Swift 6
  language mode without it (`oracle/OracleHost/run.py`, `swiftc`), and the answer to U5 above
  does not extend to it.
- The Foundation-only half of U3 and U4 as a golden. Inputs: each of the seven names above in a
  file that imports only `Foundation`; answers: builds or not in scope. No golden can record the
  failure, so this stays with the result id `001797185761803-dc420f90` until the harness records
  compile failures.
- U5 in a lone file that imports only `Foundation` (no other file of the module importing `UIKit`
  or `Combine`): `sink`, `assign(to:)` and `map` on `$value`, builds or not. The section above
  derives "builds" from [SE0444]; no golden records it.
