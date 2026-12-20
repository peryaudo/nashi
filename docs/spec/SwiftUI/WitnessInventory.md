<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/WitnessInventory

Spec memo for the public members by which the SwiftUI types of
[SwiftUI/FirstAppInventory](FirstAppInventory.md) meet protocol requirements: `body`, `==(_:_:)`,
`hash(into:)`, `description`, `debugDescription`, `customMirror`, `path(in:)` and `inset(by:)`. The
67 names are those of ADR-0261's amendment of 2026-12-20 (fourth on `SwiftUI/FirstAppDeclarations`).
It is a baseline item (PROMPT.md §7.6): it records declarations and their compile probes, writes nothing
under `Sources/`, and specifies no behavior.

Initial documentation result: the documentation supports all 67 names. They had 69 entries, since `Group.body` has one for each
of its three conditional conformances. Seven names have a page of their own; the other 60 are entered
with the page of the requirement (PROMPT.md §7.5 rule 5).

## Sources

Fetched 2026-12-19 from developer.apple.com (reference pages in their JSON form), at most one per second.

| Tag | Page |
|---|---|
| [index] | https://developer.apple.com/documentation/swiftui (navigation index, to look for members' own pages) |
| [type] | the page of each conforming type, which is the URL of the type's entry; for the two standard library types https://developer.apple.com/documentation/swift/never and https://developer.apple.com/documentation/swift/optional |
| [View.body] | https://developer.apple.com/documentation/swiftui/view/body-8kl5o |
| [Scene.body] | https://developer.apple.com/documentation/swiftui/scene/body-swift.property |
| [TC.body] | https://developer.apple.com/documentation/swiftui/toolbarcontent/body-swift.property |
| [path] | https://developer.apple.com/documentation/swiftui/shape/path(in:) |
| [inset] | https://developer.apple.com/documentation/swiftui/insettableshape/inset(by:) |
| [InsetShape] | https://developer.apple.com/documentation/swiftui/insettableshape/insetshape |
| [==] | https://developer.apple.com/documentation/swift/equatable/==(_:_:) |
| [hash] | https://developer.apple.com/documentation/swift/hashable/hash(into:) |
| [desc] | https://developer.apple.com/documentation/swift/customstringconvertible/description |
| [debug] | https://developer.apple.com/documentation/swift/customdebugstringconvertible/debugdescription |
| [mirror] | https://developer.apple.com/documentation/swift/customreflectable/custommirror |
| [Color==] | https://developer.apple.com/documentation/swiftui/color/==(_:_:) |
| [Color.hash] | https://developer.apple.com/documentation/swiftui/color/hash(into:) |
| [Color.desc] | https://developer.apple.com/documentation/swiftui/color/description |
| [Path.desc] | https://developer.apple.com/documentation/swiftui/path/description |
| [EV.desc] | https://developer.apple.com/documentation/swiftui/environmentvalues/description |
| [List.body] | https://developer.apple.com/documentation/swiftui/list/body |
| [Shape.body] | https://developer.apple.com/documentation/swiftui/view/body-44706 |
| [SS.body] | https://developer.apple.com/documentation/swiftui/shapestyle/body |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2). Where a page and the pinned
compiler disagree, the compiler is right and the entry is corrected from its diagnostic.

## The conformances

Each conformance below is in the conformance list of the type's own page [type]. `Shape` is a protocol;
its page lists `View` among the protocols it inherits from.

| Requirement | Conforming types |
|---|---|
| `View.body` | `AnyView`, `Button`, `Color`, `Divider`, `EmptyView`, `EquatableView`, `ForEach`, `GeometryReader`, `Group`, `HStack`, `Image`, `List`, `ModifiedContent`, `NavigationLink`, `NavigationStack`, `Never`, `Optional`, `Path`, `Picker`, `ProgressView`, `Rectangle`, `RoundedRectangle`, `Section`, `Shape`, `Slider`, `Spacer`, `Text`, `Toggle`, `TupleView`, `VStack`, `ZStack` |
| `Scene.body` | `Group`, `WindowGroup` |
| `ToolbarContent.body` | `Group`, `ToolbarItem` |
| `Equatable.==(_:_:)` | `Alignment`, `Animation`, `Color`, `Edge`, `Edge.Set`, `EdgeInsets`, `FillStyle`, `Font`, `Font.Weight`, `HorizontalAlignment`, `Image`, `LocalizedStringKey`, `NavigationPath`, `Path`, `SafeAreaRegions`, `StrokeStyle`, `Text`, `VerticalAlignment` |
| `Hashable.hash(into:)` | `Animation`, `Color`, `Edge`, `Font`, `Font.Weight` |
| `CustomStringConvertible.description` | `Animation`, `Color`, `EnvironmentValues`, `Path` |
| `CustomDebugStringConvertible.debugDescription` | `Animation` |
| `CustomReflectable.customMirror` | `Animation` |
| `Shape.path(in:)` | `Path`, `Rectangle`, `RoundedRectangle` |
| `InsettableShape.inset(by:)` | `Rectangle`, `RoundedRectangle` |

`Never` also lists `Scene` and `ToolbarContent`. `Never.body` has one entry, for `View`: the conformances are
unconditional, so one property can meet all three requirements. `Optional` also lists `ToolbarContent`, a
conformance that has no entry in `api-docs/SwiftUI.json`; `Optional.body` is entered for `View` only.

## How the entries are written

- **Own page.** `Color.==(_:_:)`, `Color.hash(into:)`, `Color.description`, `Path.description`,
  `EnvironmentValues.description`, `List.body` and `Shape.body` carry the declaration and availability of their page.
- **No own page.** For the others neither the type's page nor [index] has a page of the member. Direct
  requests for the addresses of 21 of these 60 members, at least one for each requirement, answered 404. The entry gives the requirement's declaration with `Self` replaced by the
  conforming type, and says so in its `note`.
- **Condition and availability** are those of the conformance's entry, not those of the requirement: the
  standard library protocols are older than SwiftUI. `Group.body` for `Scene` and for `ToolbarContent`
  takes the requirement's availability, since those protocols are newer than `Group`.
- **`body`.** The result is written `<Type>.Body`, because no page gives the type behind it except for `List` and
  `Shape`. The result builder attribute on the requirement is left out. The isolation
  `@MainActor @preconcurrency` is the requirement's and is not known of the member (U2).
- **`==(_:_:)`.** [==] writes `borrowing` on both parameters. The entries leave it out, as [Color==] does.
- **`inset(by:)`.** The result is written `<Type>.InsetShape`, the associated type of [InsetShape], whose
  value for the two shapes no page gives.

## What the pages say of `body`

- `List.body` is an opaque view and nonisolated [List.body].
- `Shape.body` is the default implementation of `View.body` for shapes. It is nonisolated and its result is
  `_ShapeView<Self, ForegroundStyle>` [Shape.body]. `_ShapeView` has no page (404). The pages of `Path`, `Rectangle` and
  `RoundedRectangle` do not say whether these types use the default.
- `ShapeStyle` has a default `body` too, of type `_ShapeView<Rectangle, Self>`, for a style that is also a
  view with that `Body` [SS.body]. `Color` is both a style and a view; its page does not say whether it
  uses this default.
- For every other type of the table nothing is said of the type of `Body`.

## Compile probes

One for each entry, named by its `compileProbe`. It binds the member to a closure of the expected function type,
records `compiles` and runs none of it:

- operators: `(T, T) -> Bool`;
- `hash(into:)`: `(T, inout Hasher) -> Void`;
- `description` and `debugDescription`: `(T) -> String`; `customMirror`: `(T) -> Mirror`;
- `path(in:)`: `(T, CGRect) -> Path`; `inset(by:)`: `(T, CGFloat) -> T.InsetShape`;
- `body`: `@MainActor (T) -> T.Body`, generic over the type's parameters under the condition of the entry.
  `Shape.body` is bound in a generic function over `S : Shape` with result `S.Body`; no probe names `_ShapeView`,
  which is not a documented type (PROMPT.md §2.3a).

Such a probe shows that the member can be used on that type with that signature. It does not show whether the type
declares the member itself or takes a default implementation, as `OptionSet` types may for
`==(_:_:)`.

No probe reads `body` at run time.

The first oracle compilation rejected 15 concrete body witnesses. See the area's known-gaps
file for the diagnostics and the entries removed. The repaired probes for those types access
the protocol requirement generically, and do not establish a public concrete getter. Other
rejected body probes now discard the result within the unused closure to avoid ambiguities
in the spelling of associated types and compiler failures involving opaque result conversions.
The second oracle run also rejected the direct getter for `ForEach`, `Optional` and all three
`Group` conformances with no matching property, after removing the ambiguous result annotation.
Their five entries were removed and the probes repaired to use the respective protocol requirements.
The remaining inventory has 49 entries for 49 distinct witnesses, subject to oracle goldens.

The public probes use separate metatype observations for U1, including each conditional `Group`
conformance, and for U3. U4 records the reflected body type names together for the three supplied
shapes and a probe-defined shape. The original reflected-name observation was quarantined for
inconsistent results and discarded; the replacement uses descriptive type names and a nonprivate
probe-defined shape. U2 has separate compile-only probes so that an isolation diagnostic
does not obscure whether the witness itself has the expected signature on the main actor. A compiler
warning or error about isolation in U2 must be interpreted separately from the witness inventory.

The holdout samples U1 for generic view, scene, toolbar content and shape types with different concrete
specializations from the public probes. The remaining observations use the public probes.

## Unspecified: confirm with a probe

- U1. The type of `Body` for each type of the three `body` rows. The comparison `T.Body.self == Never.self`
  separates the types without a body from the others. The set of types has no rule, so the answer must
  be recorded for every one of them (R68), `Group` with each of its three kinds of content.
- U2. Whether `body` can be read outside the main actor for a type other than `List` and shapes. A nonisolated
  function that reads it compiles only if the member is nonisolated; if the language mode of the probes
  gives a warning instead of an error, the golden cannot tell the two apart, and the point stays open.
- U3. Whether `InsetShape` of `Rectangle` and of `RoundedRectangle` is the shape's own type. Comparing the
  metatype with `Rectangle.self` and `RoundedRectangle.self` answers it.
- U4. Whether `Rectangle.Body`, `RoundedRectangle.Body` and `Path.Body` are the same type as the default's for that
  shape. A program's own shape that declares only `path(in:)` gives the default's type as its `Body`; the
  recorded names of the four types (`String(reflecting:)`) agree up to the shape's name if they do.

## Not probed

These belong to the areas that implement the types:

- which values compare equal, and whether equal values hash alike: pairs built alike and by different initializers, for each type of the
  `==(_:_:)` row;
- the text of `description` and `debugDescription`: `Animation.default`, `Animation.linear(duration:)`, `Color.red`,
  `Color.clear`, an empty and a one-rectangle `Path`, a new `EnvironmentValues`. No rule generates the text of
  each named color or animation, so that domain must be recorded whole (R68);
- the children of `Animation`'s `customMirror`: their labels and count for the same animations;
- the elements of `path(in:)` for `Rectangle`, `RoundedRectangle` and `Path`, also for an empty and a negative rectangle;
- the geometry after `inset(by:)`, also for an amount over half the side and for a negative one;
- what reading `body` of a type whose `Body` is `Never` does.

## Oracle observations used by the declaration implementation

The `body_kind_<Type>` goldens answer U1 with `isNever: false` for `Button`,
`List`, `NavigationLink`, `NavigationStack`, `Path`, `Picker`, `ProgressView`,
`Rectangle`, `RoundedRectangle`, `Slider`, `Toggle`, `WindowGroup`, and the
`Shape` default. The remaining type witnesses record `isNever: true`, including
`body_kind_Group_View`, `body_kind_Group_Scene`, and
`body_kind_Group_ToolbarContent`. The declaration implementation uses opaque
view or scene results for the inventoried non-Never witnesses, except the
shape getters. The target uses `AnyView` around its internal shape layout view
for the default `Shape.body` and the three concrete shape getters because
the target compiler crashed compiling the direct getter probes with opaque
results. The original declaration pass omitted the conformances whose concrete witnesses were
rejected and removed. The first-app build adds those conformances with the protocol
requirement’s constrained default witness.

The U2 `compile_nonisolated_*` goldens record compilation success, which alone
does not distinguish main-actor warnings from truly nonisolated access.

The U3 `inset_kind_Rectangle` and `inset_kind_RoundedRectangle` goldens both
record `sameType: false`. Their target declarations use opaque `InsettableShape`
results. The concrete types of the opaque bodies and inset results are not
established by these boolean comparisons. The corresponding owning areas need
metatype observations of `Button<EmptyView>.Body` and the other non-Never
specializations in the U1 witnesses, and of `Rectangle.InsetShape` and
`RoundedRectangle.InsetShape`, before implementing their returned values.

For U4, `default_shape_type_names` records `_ShapeView<Rectangle, ForegroundStyle>`,
`_ShapeView<RoundedRectangle, ForegroundStyle>`, `_ShapeView<Path, ForegroundStyle>`,
and `_ShapeView<WitnessInventoryDefaultShape, ForegroundStyle>`. The target
cannot expose this undocumented result type. The target uses the documented
`AnyView` result for all four shape witnesses, wrapping the same internal
layout view used to provide their bodies.


The `body_kind_*` public goldens also establish the protocol conformances for
primitive views whose direct getters were rejected. Their `Never` witnesses
are supplied by the protocol requirement's constrained default implementation,
including `Group` for each of its three conditional conformances. These witnesses
trap until their owning areas implement SwiftUI rendering.

## Group associated type lookup follow-up

The original `body_kind_Group_Scene` and `body_kind_Group_ToolbarContent`
oracle goldens establish that direct lookup of `Body` on
`Group<WindowGroup<Text>>` and `Group<ToolbarItem<Void, Text>>` compiles and
records `isNever: true`. The original direct lookup probes are restored.
Separate public probes `body_kind_Group_Scene_generic` and
`body_kind_Group_ToolbarContent_generic` measure `T.Body` through `T: Scene`
and `T: ToolbarContent`, respectively, with the same specializations. The
previous oracle answers for the generic forms also recorded `isNever: true`.
The existing protocol associated type entries are `Scene.Body` and
`ToolbarContent.Body` in `api-docs/SwiftUI.json`. Both forms require fresh
oracle answers after this repair.
