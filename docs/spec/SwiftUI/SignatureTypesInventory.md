<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/SignatureTypesInventory

Spec memo for the types that the declarations of the first app's SwiftUI symbols name and that had no
entry in `api-docs/SwiftUI.json` after [SwiftUI/FirstAppInventory](FirstAppInventory.md), and for
`Binding`'s `formIndex(after:)`. It is a baseline item (PROMPT.md §7.6): nothing is written under
`Sources/`, and no behavior is specified.

Result: four such types exist, and none of them has a documentation page. This baseline
adds no entries for those types and adds the `Binding.formIndex(after:)` requirement.
The earlier FirstAppInventory entries and compile witnesses remain in the branch. The
target signature differences are recorded in the FirstAppInventory known-gaps document.

## Sources

Fetched 2026-12-19 from developer.apple.com (reference pages in their JSON form), more than one second apart.

| Tag | Page |
|---|---|
| [index] | https://developer.apple.com/documentation/swiftui (navigation index, 11210 nodes) |
| [first] | https://developer.apple.com/documentation/swiftui/viewbuilder/buildeither(first:) |
| [second] | https://developer.apple.com/documentation/swiftui/viewbuilder/buildeither(second:) |
| [Content] | https://developer.apple.com/documentation/swiftui/viewmodifier/content |
| [body] | https://developer.apple.com/documentation/swiftui/viewmodifier/body(content:) |
| [append] | https://developer.apple.com/documentation/swiftui/localizedstringkey/stringinterpolation/appendinterpolation(_:)-378v9 |
| [PP] | https://developer.apple.com/documentation/swiftui/previewprovider |
| [Binding] | https://developer.apple.com/documentation/swiftui/binding |
| [formIndex] | https://developer.apple.com/documentation/swift/collection/formindex(after:) |
| [Index] | https://developer.apple.com/documentation/swift/collection/index |
| [WWDC21] | https://developer.apple.com/videos/play/wwdc2021/10022/ ("Demystify SwiftUI", transcript) |

## How the types were found

Every type name in `declaration` and `where` of the 532 entries was compared with the types that have an
entry in any `api-docs` file. The titles of the entries' pages in [index] were compared with the entries
too, where the index has the page; they name no type that the entry leaves out. What remained falls into three groups:

- generic parameters and associated types of the declaration itself;
- types and protocols of the Swift standard library and concurrency library, which the official Swift
  toolchain supplies (PROMPT.md §2.2.8) and which need no entry;
- the underscored names `_ConditionalContent`, `_FormatSpecifiable` and `_PreviewProvider`.

The fourth name, `_ViewModifier_Content`, is in no entry and on no page fetched here. It comes from the goal of this item,
as the type behind `ViewModifier.Content`.

Types of other modules (`CGFloat`, `CGLineCap`, `Bundle`, `Locale`, `UIImage`, `UIColor`, `NSCoder`,
`Publisher`, `ModelContainer` and the like) have their entries in those modules' files.

## The types without a page

For each, the address `https://developer.apple.com/documentation/swiftui/<name in lower case>` answers 404
and [index] has no node for the type. They are listed in
[the gaps file](../../known-gaps/SwiftUI/SignatureTypesInventory.md).

### `_ConditionalContent`

- Named as the result type of both `ViewBuilder.buildEither` methods [first] [second], with two generic
  arguments: the type of the true branch, then that of the false branch. The method for the true branch
  takes a value of the first, the other a value of the second. [index] shows the same name as the result of
  `buildEither` in the builders for tabs, commands, table rows, slider ticks, the compositor and
  text formatting definitions, none of which the first app uses. So the type is not limited to views.
- [first] and [second] show no constraint on the two parameters and no link from the type's name.
- [WWDC21] says that an `if` in a view builder becomes a view of this type, generic over its true and
  false content.
- No source here gives its kind, its constraints, its members, or a conformance list.

### `_ViewModifier_Content`

- [Content] declares `ViewModifier.Content` as a type alias and shows no underlying type. [body] uses
  it as the parameter of `body(content:)` and describes the value as standing for the view the modifier is applied to.
- No page fetched names `_ViewModifier_Content`: neither [Content] nor [body], nor those of `View`,
  `ViewModifier` and `ModifiedContent`. Its generic parameters, kind, members and conformances are not documented.

### `_FormatSpecifiable`

- Named as the constraint on the generic parameter of one `appendInterpolation(_:)` of
  `LocalizedStringKey.StringInterpolation` [append]. The page says nothing of its requirements,
  what it refines, or which types conform.

### `_PreviewProvider`

- Named as the protocol that `PreviewProvider` refines [PP]. The page says nothing of its
  requirements.

## `Binding.formIndex(after:)`

[Binding] lists the conformance to `Collection`, but neither it nor [index] has a page for this member.
Its page is that of the `Collection` requirement [formIndex]: a nonmutating method whose one parameter,
labelled `after`, is an `inout` index of the collection, with no result. The entry replaces `Self` by
`Binding<Value>`, as entries for other protocol members do. [formIndex] also lists a default implementation in
the standard library, so the documentation does not show whether SwiftUI has its own.

`where` and the availability are those of the entry `Binding:Collection`, not of [formIndex], whose versions
are the protocol's. The golden `SwiftUI/FirstAppInventory/compile_constraints_Binding_Collection`
confirms the condition `Value : MutableCollection` for the conformance. [Index] says only that the index is
`Comparable`; no page says which type `Binding`'s is.

## Compile probes

`compile_Binding_formIndex_after`: in a generic function over `Value : MutableCollection`, and for a
concrete array, bind `formIndex(after:)` to a closure of type
`(Binding<Value>, inout Binding<Value>.Index) -> Void`. It records `compiles` and runs none of it.

`compile_Binding_formIndex_dictionary_values` checks the concrete signature for
`Dictionary<String, Int>.Values`, a mutable collection with a non-integer index.

`compile_Binding_Index_identity` compares index metatypes through a generic function over
`MutableCollection`, instantiated with an array and dictionary values. It also compares the
dictionary binding's index metatype with `Int.self`. These are declaration observations, and
record the answers even if the hypothesized same-type relationship does not hold.

The holdout covers the generic and concrete method signatures with a different mutable
collection type.

This baseline adds no probe of the four types without a page: a probe never calls a non-public API
(PROMPT.md §2.3a).

## Unspecified: confirm with a probe

- U1. Settled by `compile_Binding_formIndex_after` and
  `compile_Binding_formIndex_dictionary_values`: the generic mutable collection and the concrete
  dictionary values signatures compile.
- U2. Settled by `compile_Binding_Index_identity`: the index equals `Value.Index` for arrays and
  dictionary values, and the dictionary values index does not equal `Int`.

## Not probed

- What `formIndex(after:)` does to the index, also at or past the end: a constant binding of an array of
  three elements, the index recorded after each step from `startIndex`. This belongs to `SwiftUI/ViewCore`.
- The concrete types behind the undocumented names. Public API alone reaches a value of two of them:
  the result of `ViewBuilder.buildEither(first:)` for a `Text` and an `Image` branch, and `Content.self` inside a
  `ViewModifier`. `String(reflecting:)` of their types would show the name and the generic arguments.
  It would not show constraints or members.
- Which constraints `buildEither` puts on its parameters: a call in a generic function with unconstrained
  parameters either compiles or is rejected with the missing conformance.

## Target declaration check

The target declares `Binding.formIndex(after:)` explicitly with a trapping body, and
registers this area for the target compiler. The public judge reports 3/3 PASS.
