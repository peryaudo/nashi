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
  Combine. Nashi's Combine imports no Foundation (`Sources/Combine`), so Foundation can import
  Combine without a cycle; making Combine visible to Foundation's build is the implementer's.
  Whether more of Combine than the two names becomes visible to a Foundation-only file is U4.

## Oracle results

- [TI] With only `import Foundation`, a probe that names `Published<Int>.self` builds and runs
  (`Foundation/TypeIndex/compile_Published`, `compiled` = true), and a probe that names
  `(any ObservableObject).self` builds and runs (`Foundation/TypeIndex/compile_ObservableObject`,
  `compiled` = true). These goldens show that the names resolve; they record nothing about which
  type they resolve to.

## Names that need import Combine

The oracle's first run of this area (result `001797185761803-dc420f90`, probe sources of commit
aeb8e16b5) did not build seven probes that imported only `Foundation`, each with a "cannot find
... in scope" error for the name: `AnyCancellable` (also inside `Set<AnyCancellable>`), `Just`,
`PassthroughSubject`, `Publisher`, and `ObservableObjectPublisher` (also in the comparison of U3).
This answers the Foundation-only half of U3 and U4: those names are not visible, so Foundation
does not re-export Combine and Nashi declares only the two aliases. A build failure leaves no
golden; the seven probes now import `Combine` too and record what each name denotes.

Caveat for U5: the probes of an area are compiled as one module, and without Swift's member
import visibility rule an extension member can be found through another file's import
(https://github.com/swiftlang/swift-evolution/blob/main/proposals/0444-member-import-visibility.md),
so the `compile_member_*` goldens do not show that a lone Foundation-only file finds those members.

## Unspecified: confirm with a probe

Each item states the inputs; the probe records the values named.

- U1. Identity of the alias targets. In a file importing only `Foundation`: record
  `String(describing: Published<Int>.self)`, `String(reflecting: Published<Int>.self)`,
  `String(reflecting: (any ObservableObject).self)`, and the same for
  `Published<String>.Publisher.self`. Answers to tell apart: the module shown is `Combine`
  (`Combine.Published<Swift.Int>`, `Combine.ObservableObject`), or `Foundation`, or some other
  spelling. A probe importing both `Foundation` and `Combine` records
  `Foundation.Published<Int>.self == Combine.Published<Int>.self` (true or false) and
  `ObjectIdentifier` equality of the two metatypes.
- U2. Behavior through the Foundation name, with only `import Foundation`: a class
  `final class Model: ObservableObject { @Published var value = 20 }`, a sink on `$value` that
  appends every received value to an array, and a sink on `objectWillChange` that appends the
  value of `value` read inside the closure; then set `value = 25`, then `value = 25` again.
  Record both arrays after the first set and again after the second. After the first set the
  pages ([CPub], [COO]) give `[20, 25]` for the first sink and `[20]` for the second (the old
  value read in `willSet`); a probe tells whether the simulator matches. The pages do not say
  whether setting an equal value publishes again: after the second set the first array is
  `[20, 25, 25]` or stays `[20, 25]`, and the second is `[20, 25]` or stays `[20]`.
- U3. Whether `Model.ObjectWillChangePublisher.self == ObservableObjectPublisher.self` can be
  written with only `import Foundation` (does the name `ObservableObjectPublisher` resolve:
  builds or not in scope), and, in a probe importing Combine too, whether the comparison is true.
- U4. Which other names of Combine resolve with only `import Foundation`, each as its own compile
  probe that names the type and records `compiled` = true: `AnyCancellable`, `Just`,
  `PassthroughSubject`, `Publisher`, `ObservableObjectPublisher`, `Set<AnyCancellable>`. Answers:
  the probe builds (the name is visible) or the build fails (not in scope). Apps commonly keep
  `Set<AnyCancellable>` in files that import only Foundation, so the answer decides whether Nashi
  re-exports Combine from Foundation or declares only the two aliases.
- U5. Whether the members of the target that are declared in extensions of Combine's
  `Publisher` (`sink(receiveValue:)`, `assign(to:)`, `map`) can be called on `$value` in a file
  importing only Foundation: builds or not. U2 needs `sink`; if this fails the behavior probes of
  U2 must import Combine for the subscription and only declare the model in a Foundation-only
  file.
- U6. Whether a file that imports both `Foundation` and `Combine` can write the unqualified
  names `@Published` and `ObservableObject`: builds, or the compiler rejects the name as
  ambiguous. Nashi's declaration must match: two declarations of one name that name the same
  type must not make the name ambiguous if the simulator accepts it.
- U7. Whether a property marked `@Foundation.Published` (the attribute spelled with the module)
  builds with only `import Foundation`.

## Not probed

- Every item above; no golden of this area exists yet. The oracle records no compiler
  diagnostic, so a failed compile probe answers only "does not build", not why.
- The `ObservableObject` conformance of a class that descends from `NSObject` with a
  `@Published` property, written through the Foundation names (inputs: `class M: NSObject,
  ObservableObject { @Published var v = 0 }`, sink on `objectWillChange`, set `v = 1`; record the
  calls). `docs/spec/Combine/Published.md` left this case to M4.
