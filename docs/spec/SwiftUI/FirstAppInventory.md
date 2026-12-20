<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/FirstAppInventory

Spec memo for the SwiftUI symbols that the first app (CountriesSwiftUI) and its dependency
EnvironmentOverrides use, as `docs/first-app.md` lists them. It is a baseline item (PROMPT.md §7.6): it
records declarations with a compile probe for each. It writes nothing under `Sources/` and states no
behavior beyond what a declaration shows.

## Sources

Fetched 2026-12-19 from developer.apple.com (the JSON form of each reference page), more than one
second apart. Every entry of `api-docs/SwiftUI.json` carries the URL of its page. Pages used for more
than one entry:

| Tag | Page |
|---|---|
| [index] | https://developer.apple.com/documentation/swiftui (navigation index, to find the page of an overload) |
| [View] | https://developer.apple.com/documentation/swiftui/view |
| [VB] | https://developer.apple.com/documentation/swiftui/viewbuilder |
| [CB] | https://developer.apple.com/documentation/swiftui/contentbuilder |
| [EC] | https://developer.apple.com/documentation/swiftui/emptycontent |
| [MC] | https://developer.apple.com/documentation/swiftui/modifiedcontent |
| [Never] | https://developer.apple.com/documentation/swift/never |
| [Optional] | https://developer.apple.com/documentation/swift/optional |
| [CI] | https://developer.apple.com/documentation/swift/caseiterable |
| [PL] | https://developer.apple.com/documentation/developertoolssupport/previewlayout |
| [PT] | https://developer.apple.com/documentation/developertoolssupport/previewtrait |

The pinned oracle is Xcode 26.3 with iOS 26.2 (`oracle/ORACLE_ENV.json`). The pages describe a later SDK:
some give deprecation versions 27.0 and 27.3. Where page and pinned compiler disagree, the compiler is
right and the entry is corrected from its diagnostic.

## Scope

An entry exists for:

1. every type, member, macro and function under "SwiftUI" in `docs/first-app.md`;
2. the other members, types and macros that the probes of this area already name (`Binding.constant(_:)`,
   `Color.red`, `Animation.linear`, `Edge.Set.horizontal`, `UIHostingController`);
3. what a listed declaration cannot be written without: the types its signature names, the members its
   default arguments name (`ToolbarItemPlacement.automatic`, `EdgeInsets.init()`), the requirements a
   program's own type must meet (`View.body`, `PreferenceKey.reduce(value:nextValue:)`), the accessors of
   the property wrappers, and the static methods of the result builders;
4. the remaining cases of a listed enumeration, so that it can be declared whole;
5. the conformances the type's page lists, to the protocols of the Swift standard library and to SwiftUI
   protocols that have an entry here.

Items 3 to 5 are not rows of the report. They are here because `SwiftUI/FirstAppDeclarations` may declare
only what `api-docs` has (PROMPT.md §7.5), and its flow has no spec author.

Left out, and not stated to be absent:

- conformances to `Copyable` and `Escapable`, as in the other modules;
- conformances to protocols without an entry: of Charts, MapKit, RealityKit, CoreTransferable,
  JournalingSuggestions and HomeExtensions, and SwiftUI's `Commands`, `CustomizableToolbarContent`,
  `DynamicViewContent`, `RoundedRectangularShape`, `SceneAccessoryContent`, `VisualEffect` and those for
  tables, tabs, hover effects and accessibility rotors;
- the conformances of `ModifiedContent` other than `View`, which no listed use needs;
- what `UIHostingController` inherits; its page gives `UIViewController` as its superclass, and
  `api-docs/UIKit.json` owns that class;
- protocol requirements that the page shows with a default or that no listed use meets:
  `Shape.sizeThatFits(_:)`, `role` and `layoutDirectionBehavior`, `ShapeStyle.resolve(in:)`,
  `Animatable.animatableData`, the members of `ProgressViewStyle`, `PreviewProvider.platform`;
- overloads of a listed name that take types the app does not pass.

`membersTranscribed` is true only where every member of the type in [index] has an entry and no conformance
was left out. It is false for all others, `View` among them. The area that implements a type transcribes
the rest before it is listed as a target (ADR-0142). For `View`, whose modifiers run to several hundred and
are spread over many areas, this needs a decision of the planner.

## Which area owns what

Every entry is under the area that owns its type, and every member under its type's area, so each
modifier of `View` is in `SwiftUI/View` whichever area implements it. No entry is under this area.
Its probes are: `compileProbe` always names a probe of `SwiftUI/FirstAppInventory`.

| Area | Types |
|---|---|
| `SwiftUI/ViewCore` | `AnyView`, `TupleView`, `State`, `DynamicProperty`, `EnvironmentKey`, `Entry`, `PreferenceKey` |
| `SwiftUI/<Type>`, one unlisted area per type ([ViewCore](ViewCore.md), "Which area the entries are under") | `View`, `ViewModifier`, `ViewBuilder`, `EmptyView`, `ModifiedContent`, `Group`, `ForEach`, `Binding`, `Environment`, `EnvironmentValues`, `GeometryReader`, `GeometryProxy`, `CoordinateSpaceProtocol`, `UIHostingController`; `Alignment`, `HorizontalAlignment`, `VerticalAlignment`, `Edge`, `EdgeInsets`, `Rectangle` ([Layout](Layout.md)) |
| `SwiftUI/Updates` | `EnvironmentalModifier`, `EquatableView` |
| `SwiftUI/Layout` | the stacks, `Spacer`, `Divider`, `ContentMode`, `SafeAreaRegions` |
| `SwiftUI/Text` | `LocalizedStringKey`, `TextAlignment` |
| `SwiftUI/TextType`, `SwiftUI/Font`, `SwiftUI/StringInterpolation`, unlisted ([Text](Text.md), "Which area the entries are under") | `Text`; `Font`; `LocalizedStringKey.StringInterpolation`, `_FormatSpecifiable` |
| `SwiftUI/Controls` | `CircularProgressViewStyle` |
| `SwiftUI/<Type>`, one unlisted area per type ([Controls](Controls.md), "Which area the entries are under") | `Button`, `Image` with its `ResizingMode`, `ProgressView`, `ProgressViewStyle` |
| `SwiftUI/FormControls` | `SegmentedPickerStyle` |
| `SwiftUI/<Type>`, one unlisted area per type ([FormControls](FormControls.md), "Which area the entries are under") | `Picker`, `PickerStyle`, `Slider`, `Toggle` |
| `SwiftUI/List` | `GroupedListStyle` |
| `SwiftUI/ListType`, `SwiftUI/Section`, `SwiftUI/ListStyle`, unlisted ([List](List.md), "Which area the entries are under") | `List`; `Section`; `ListStyle` |
| `SwiftUI/NavigationStack` | `NavigationStack` |
| `SwiftUI/<Type>`, one unlisted area per type ([NavigationStack](NavigationStack.md), "Which area the entries are under") | `NavigationPath`, `NavigationLink`, `NavigationViewStyle`, `StackNavigationViewStyle`, `ToolbarContent` with the conformance of `Never` to it, `ToolbarContentBuilder`, `ToolbarItem`, `ToolbarItemPlacement` |
| `SwiftUI/Searchable` | `SearchFieldPlacement` |
| `SwiftUI/AppScene` | `App`, the conformance of `Never` to `Scene` |
| `SwiftUI/<Type>`, one unlisted area per type ([AppScene](AppScene.md), "Which area the entries are under") | `Scene`, `SceneBuilder`, `WindowGroup`, `UIApplicationDelegateAdaptor` |
| `SwiftUI/EnvironmentTypes` | `ColorScheme`, `LayoutDirection`, `ContentSizeCategory` |
| `SwiftUI/Color` | `Color`, `ShapeStyle` |
| `SwiftUI/Shapes` | `StrokeStyle`, `FillStyle`, `RoundedCornerStyle` |
| `SwiftUI/<Type>`, one unlisted area per type ([Shapes](Shapes.md), "Which area the entries are under") | `Shape`, `InsettableShape`, `RoundedRectangle`, `Path` with its `Element`, `Animatable` |
| `SwiftUI/Animation`, unlisted ([Appearance](Appearance.md), "Declarations") | `Animation`, `withAnimation(_:_:)`, `Transaction` |
| `SwiftUI/Previews` | `PreviewProvider`, the two `Preview` macros, `PreviewLayout`, `PreviewTrait`, `Preview.ViewTraits` |

These four have no line in `BACKLOG.md` (`EnvironmentTypes`, `Color`,
`Animation`, `Previews`); the planner gives them one or merges them.

## How a reference of the report maps to a declaration

The report names the labels a call writes. A trailing closure and a parameter with a default do not show.

| Reference | Entry |
|---|---|
| `.animation(_:)` | the overload without a value, deprecated in iOS 15.0; a second one, for an `Equatable` receiver, has no entry |
| `.background(_:)`, `.background()` | `background(_:alignment:)` for a view, `background(_:ignoresSafeAreaEdges:)` for a shape style; `background(alignment:content:)` for the closure |
| `.frame(maxWidth:alignment:)`, `.frame(maxWidth:maxHeight:alignment:)` | the overload with seven parameters |
| `.onChange(of:initial:_:)`, `.onChange(of:_:)` | `onChange(of:initial:_:)` whose action takes the old and the new value (iOS 17.0); `onChange(of:perform:)` for an action with one parameter (deprecated in iOS 17.0) |
| `.overlay(_:)` | `overlay(_:alignment:)` |
| `.padding()`, `.padding(_:)` | `padding(_:_:)`, whose parameters both have defaults; `padding(_:)` for a length |
| `.navigationTitle(_:)`, `.navigationBarTitle(_:)`, `Picker.init(_:selection:)` | two overloads each: a literal gives `LocalizedStringKey`, a `String` value the generic `StringProtocol` one |
| `.searchable(text:)` | the overload whose prompt is an optional `Text` with default nil |
| `.toolbar()` | the overload whose content is `ToolbarContent` |
| `.bold()`, `.font(_:)`, `.fontWeight(_:)` on a `Text` | the members of `Text`, which return `Text` |
| `.fill(_:)` | `Shape.fill(_:style:)` of iOS 13.0; the page has a second one (iOS 17.0) that returns `_ShapeView`, without an entry |
| `.stroke(_:style:)` | the overload of iOS 13.0; the one with `antialiased` has no entry |
| `Text.init(_:)` | `init(_:tableName:bundle:comment:)` for a literal, `init(_:)` for a string value |
| `NavigationLink.init(value:)`, `NavigationPath.append(_:)` | two overloads each: for a `Hashable` value, and for one that is `Codable` too |
| `WindowGroup.init()` | `init(makeContent:)`; `init(content:)` is deprecated in iOS 18.0 |
| `Color.init(_:)` | the overload for `UIColor` |
| `.modelContainer(_:)` | on [View]; its parameter is SwiftData's, so a caller imports both modules |
| `#Preview(traits:)`, `.fixedLayout(width:height:)`, `.fixed(width:height:)` | `Preview(_:traits:_:body:)`, `PreviewTrait.fixedLayout(width:height:)`, `PreviewLayout.fixed(width:height:)` |

A macro's entry is named by its identifier alone (`Entry`, `Preview`), as `tools/lint-integrity` names it.
The preview types have their pages in DeveloperToolsSupport [PL] [PT]. They are entered here because the
app reaches them through SwiftUI.

## What the declarations say that a caller depends on

- `View`, `ViewModifier`, `App`, `Scene`, `ToolbarContent`, `ProgressViewStyle` and `PreviewProvider` are
  isolated to the main actor; the modifiers of `View` are `nonisolated`, except `modelContainer(_:)`.
- The current pages give `ContentBuilder` as an alias of `ViewBuilder` [CB], and `EmptyContent` of
  `EmptyView` [EC]. The pinned compiler rejects both alias names (oracle result below). The inventory uses
  the older builder spellings and the accepted `EmptyView` result of `ViewBuilder.buildBlock()`.
- `ViewBuilder` has methods for no content, one content, a pack, the two branches of a condition, an
  optional and limited availability, and [index] lists none for an expression [VB].
- `EnvironmentalModifier` refines `ViewModifier` with `Body == Never`; a constrained `body(content:)` covers
  that case, so a program's type writes only `resolve(in:)`. This needs `Never : View` [Never].
- `ContentSizeCategory` has twelve cases and `allCases` comes from `CaseIterable` [CI].
- The setters of `State.wrappedValue` and `Binding.wrappedValue` are nonmutating.
- What iOS 27.x deprecates (`ContentSizeCategory`, `colorScheme(_:)`, `navigationBarTitle(_:)`,
  `StackNavigationViewStyle`, `Section.init(header:content:)`, `PreviewProvider` and more) is current on the
  pinned runtime. The entry says `deprecated` with the version in `deprecatedAt`.

## Generic conformances

Reviewed the generic types and their conformance entries against their type pages. The constraint
on a generic type's own declaration applies to its extensions, including `Button`, `EquatableView`,
`GeometryReader`, the stacks, `List`, `NavigationLink`, `Picker`, `ProgressView`, `Slider`, `Toggle`,
and `WindowGroup`. `Group`, `ForEach`, `Section`, `ModifiedContent` and `Optional` already have
conditional conformance entries. The main-actor declarations of `PreviewTrait` and
`UIApplicationDelegateAdaptor` give their values actor isolation independently of their generic argument.

The [Binding page](https://developer.apple.com/documentation/swiftui/binding) explicitly restricts
its `Sendable` conformance to sendable wrapped values. Its reference for
[`id`](https://developer.apple.com/documentation/swiftui/binding/id) requires `Value : Identifiable`.
The page lists the collection conformances without their conditions. The inventory records
`Value : MutableCollection` for `Sequence` and `Collection`, with `BidirectionalCollection` or
`RandomAccessCollection` additionally required for those traversal conformances. The generic oracle witnesses confirm these conditions (U12 below).

The [State](https://developer.apple.com/documentation/swiftui/state) and
[Environment](https://developer.apple.com/documentation/swiftui/environment) pages list `Sendable`
without a condition. The generic oracle witnesses confirm `Value : Sendable` for both (U13).
`SendableMetatype` is separate from value sendability. The
[ToolbarItem page](https://developer.apple.com/documentation/swiftui/toolbaritem) constrains the
unidentified initializer to `ID == ()` and the identified initializer to `ID == String`.
Its `Identifiable` relationship has no stated condition. The generic oracle witness confirms
`ID : Hashable` (U14). The type declaration already requires `Content : View`.

The goldens `compile_conformances_Binding`, `compile_conformances_State`,
`compile_conformances_Environment` and `compile_conformances_ToolbarItem` each record `compiles: true`.
They establish the conformances only for the concrete arguments in those probes. The memo and
entry notes distinguish documented conditions from those confirmed by the generic oracle witnesses below.

## Compile probes

The original compile probes type-check a reference, run none of it and record `compiles`. 180 were on main with goldens
(`compile_ownership_*`); 166 of these are named by an entry, and the other 14 show a further call shape of
an entry that names another. They are not changed. The new ones, by family:

- `compile_type_<Type>`: the type by name; a protocol as a generic constraint, a generic type with
  arguments that meet its constraints.
- `compile_conformances_<Type>`: the type passed to one generic function per protocol listed in its
  conformance entries. An entry with `where` takes arguments that meet it. `Never` and `Optional` each have
  one for the protocols listed under them.
- `compile_requirements_<Protocol>`: one conforming type that writes every requirement with an entry,
  with the types as the entry gives them, and names each associated type through a generic function.
- `compile_cases_<Type>`: every case with an entry, in a `switch` over the value without a default for an
  enumeration whose cases all have one.
- `compile_<Type>_<member>`: the member with its result annotated and every argument typed. An initializer or
  method with default arguments is called once without and once with all of them. Where two entries share a
  name, the argument's type must select the entry's overload: a `String` variable, not a literal, for the
  `StringProtocol` one; a type that is `Hashable` but not `Codable` for the `Hashable` one.
- The methods of the three result builders are called directly as static methods.

## Unspecified: confirm with a probe

- U1. Settled by the oracle: the pinned SDK reports both `ContentBuilder` and `EmptyContent` out of scope.
  The repaired probes use `ViewBuilder` and `EmptyView` respectively.
- U2. Settled by `compile_ViewBuilder_buildBlock_empty`: the result can be assigned to
  `EmptyView`.
- U3. Settled by `compile_ViewBuilder_buildBlock_pack`: the result for two `Text`
  arguments can be assigned to `TupleView<(Text, Text)>`.
- U4. The two `compile_ViewBuilder_buildEither_*` goldens establish that the two branches
  with `Text` arguments can be passed to the same generic `View` parameter. They do not establish
  the underlying type declaration or its generic constraints. The later
  `compile_ViewBuilder_conditional_type` and `compile_ViewBuilder_conditional_constraint` goldens
  record successful compilation with `_ConditionalContent<A, B>` for generic `A: View, B: View`.
  The target uses `AnyView` under the documented-type restriction in the item goal.
- U5. Settled by `compile_type_PreviewTrait`, `compile_type_Preview_ViewTraits`, and
  `compile_type_Preview`: all three type names are available with `import SwiftUI` alone
  (along with the probe recorder).
- U6. For which arguments `ModifiedContent` is a `View`. Its page states `Content : DynamicViewContent` [MC],
  while `modifier(_:)` returns it for any view. The golden `compile_conformances_ModifiedContent`
  records that `ModifiedContent<Text, M>` compiles as a `View`, so the page's `DynamicViewContent`
  restriction is contradicted for that input. The inventory uses `Content : View`.
  The [documented `View.modifier(_:)`](https://developer.apple.com/documentation/swiftui/view/modifier(_:))
  signature has an unconstrained modifier parameter. The golden
  `compile_View_modifier_unconstrained` records `compiles: true` for an unused generic
  function accepting `V: View` and unconstrained `T` and returning `ModifiedContent<V, T>`
  from `view.modifier(value)`. The target declares that unconstrained signature.
- U7. Settled by `compile_constraints_Optional_View`: the constrained overload is selected for
  generic `Wrapped : View` and `Text`, but not unconstrained `Wrapped` or `Int`. The page omits the
  condition, which the inventory records as `Wrapped : View`.
- U8. The type of `ContentSizeCategory.allCases`: [CI] gives the associated type only. The existing golden shows
  that the member exists, not its type.
- U9. `compile_SceneBuilder_buildBlock_pack` compiles two `WindowGroup<Text>` arguments
  with a result constrained to `Scene`. `compile_ToolbarContentBuilder_buildBlock` compiles a
  `ToolbarItem<Void, Text>` argument with a result constrained to `ToolbarContent`. Neither
  golden establishes a concrete result type.
- U10. Whether the pinned `Binding.init(get:set:)` has the isolation its page shows. The probe passes closures
  typed `@Sendable () -> Int` and `@Sendable (Int) -> Void`, which every spelling accepts.
- U11. Whether the conformances the pages give without a version (an entry then has that of its type) are all
  in the pinned SDK; the type's conformance probe names the missing one in its diagnostic.
- U12. Settled by the four `compile_constraints_Binding_Sequence`,
  `compile_constraints_Binding_Collection`, `compile_constraints_Binding_BidirectionalCollection`
  and `compile_constraints_Binding_RandomAccessCollection` goldens. Sequence and Collection accept
  mutable generic collections; BidirectionalCollection requires both mutable and bidirectional;
  RandomAccessCollection requires both mutable and random-access. All four accept arrays and reject
  ranges, sets, sequence-only values and integers. The entries already record these constraints.
- U13. Settled by `compile_constraints_State_Sendable`, `compile_constraints_Environment_Sendable`
  and `compile_constraints_Binding_Sendable`: `Value : Sendable` and `Int` select the constrained
  overload, and unconstrained Value, Value constrained only to SendableMetatype, and a non-sendable
  reference type do not. The corresponding `_SendableMetatype` witnesses select the constrained
  overload for every tested argument, including unconstrained Value.
- U14. Settled by `compile_constraints_ToolbarItem_Identifiable` and
  `compile_constraints_ToolbarItem_ToolbarContent`: generic `ID : Hashable` and `Int` select
  Identifiable, whereas unconstrained ID and Void do not. All four select ToolbarContent.
- U15. Settled by `compile_constraints_TupleView_View` and `compile_constraints_NavigationStack_View`:
  the View overload is selected for the unconstrained generic argument T or Data respectively, as
  well as each concrete argument tested. No additional constraint is needed.

## Generic constraint witnesses

The `compile_constraints_*` probes record the compiler's static overload choice. A local overload
accepts any metatype and returns false. The more constrained overload requires the protocol under
test and returns true. The compiler resolves the call at the point where the static type and
generic conditions are known. This permits a single successful compile probe to record an
insufficient constraint as false, without an intentionally ill-formed source or a runtime cast.
No SwiftUI value is initialized or used. These are compile witnesses with boolean results, in
addition to the earlier positive `compiles` witnesses.

- U12: `compile_constraints_Binding_Sequence`, `compile_constraints_Binding_Collection`,
  `compile_constraints_Binding_BidirectionalCollection` and
  `compile_constraints_Binding_RandomAccessCollection` record the individual protocol's acceptance
  under unconstrained, sequence, collection, bidirectional, random-access, mutable,
  mutable-bidirectional and mutable-random-access generic conditions. The concrete types are an
  array, range, set, type-erased sequence and integer.
- U13: `compile_constraints_State_Sendable`, `compile_constraints_Environment_Sendable`
  and `compile_constraints_Binding_Sendable` record acceptance under unconstrained,
  sendable and sendable-metatype generic conditions, with concrete integer and mutable reference
  types. The matching `_SendableMetatype` probes test that protocol on its own. The oracle compiles
  these with Swift 6 language mode, which enables strict concurrency checking. The reference class
  has mutable stored state and no sendability declaration. The constrained overloads use ordinary
  imports and have no unchecked or preconcurrency annotations.
- U14: `compile_constraints_ToolbarItem_Identifiable` and
  `compile_constraints_ToolbarItem_ToolbarContent` test unconstrained ID, generic hashable ID,
  concrete Int and Void separately.
- U15: `compile_constraints_TupleView_View` and `compile_constraints_NavigationStack_View`
  test unconstrained generic arguments alongside concrete types. The navigation helper retains
  only the root's documented View constraint.
- U7: `compile_constraints_Optional_View` compares unconstrained and View-constrained generic
  Wrapped as well as Int and Text.

All 15 witnesses now have oracle goldens, which confirm the inventory constraints as stated in
U7 and U12–U15. A false result means the compiler did not select the constrained overload for
that static type.

## Pinned compiler observations

Oracle request `001797744654796-f1a3c6fb` returned six build errors.

- The two current-page aliases `ContentBuilder` and `EmptyContent` are unavailable through SwiftUI.
  Their entries are removed. The declarations use `ViewBuilder` for view content and
  `ToolbarContentBuilder` for toolbar content. The repaired probes exercise the older names.
- The compiler rejects `EmptyView : ToolbarContent` and
  `ForEach<[Int], Int, ToolbarItem<Void, Text>> : ToolbarContent`. Those conformance entries are
  removed from the pinned inventory. The corresponding probes retain the other conformances.
- A generic call of `App.init()` requires main-actor isolation, as the declaration already states.
  The probe's generic helper is explicitly main-actor isolated.
- A `ToolbarContent.body` returning a toolbar item through the inherited builder produces an opaque
  toolbar content result. The diagnostic rejects annotating the body as the concrete item type.
  The repaired conformer uses `some ToolbarContent`.

The subsequent oracle commit `2629f8b0e6` records goldens for the six repaired probes.

## Not probed

- All behavior: sizes, the order of actions, environment values, what a default argument does. Each belongs to
  the area that implements the type.
- U8: the follow-up `compile_ContentSizeCategory_allCases_type` establishes
  `[ContentSizeCategory]`. Recording its elements in order remains work for
  `SwiftUI/EnvironmentTypes`.
- Underscored names the declarations mention and that have no page: see
  [the gaps file](../../known-gaps/SwiftUI/FirstAppInventory.md).
- Generic initializer constraints omitted from their declarations: the inventory witnesses call
  `List` without a selection, `ForEach` with an identifiable element or explicit ID,
  `Group` with view content, `Section` without a footer, `Picker` with a title,
  `Slider` without labels, and `ProgressView` without labels. Annotating the resulting
  types, including `List<Never, Text>`, `Section<Text, Text, EmptyView>`,
  `Picker<Text, Int, Text>`, `Slider<EmptyView, EmptyView>`, and
  `ProgressView<EmptyView, EmptyView>`, would establish the same-type constraints.
  Generic witnesses with non-View arguments to `ForEach.init` and `Group.init`
  would establish their content constraints.
- `ViewBuilder.buildBlock(_:)` and `buildIf(_:)` with a non-View argument, such as
  `Int`, would establish whether their omitted constraints permit such content.
- `PreviewTrait<Int>.fixedLayout(width:height:)` would establish whether the
  fixed-layout member is limited to `Preview.ViewTraits`.
- The generic interpolation overloads with typed Int8, UInt, and other fixed-width
  integer values, and with a user-defined Equatable type, would establish which
  additional arguments satisfy the observed protocol constraint. The follow-up
  numeric witness covers Int, Double and Float.
- Macro runtime behavior belongs to the owning areas. The compile witnesses cover
  a typed environment entry with an initial value and Preview with and without
  layout traits. Additional witnesses could use an inferred entry type, an
  optional entry without an explicit value, and a Preview body supplied as a
  nonliteral closure expression.
- `#colorLiteral`, which the report lists as unresolved: an argument of `Color.init(_:)` there. Compiling
  `Color(#colorLiteral(red: 1, green: 0, blue: 0, alpha: 1))` with `import SwiftUI` alone, and with UIKit too,
  would show what it needs.

## Headless preview macros

The two `Preview` declarations use the documented declaration macro signatures
in the inventory. The Nashi host plugin expands them to an empty declaration
list. The closure and traits have their documented types, and no preview code
is executed by the headless target. The first-app inventory compile witnesses
`compile_ownership_macro_Preview` and `compile_ownership_member_Preview_fixedLayout`
record acceptance of the plain and trait forms on the oracle. Both filtered
public runs currently fail at `import SwiftUI` on the host runner. Route these
witnesses to the target when the Text declaration prerequisite is available,
as recorded in [the Preview gaps file](../../known-gaps/SwiftUI/Previews.md).
The target integration test `testFirstAppMacrosExpandAndCompileOnTarget` compiled and ran
with both macro forms, including a preview body that would trap if executed.

The preview signature needs `View` and `ViewBuilder`. The minimal view-core
witnesses for `EmptyView` and `Never` use `View.body`'s documented requirement.
Their body implementations trap until view-core behavior is implemented. The
conformance goldens for these types do not record `Body`'s exact type.
The new `compile_EmptyView_Body` and `compile_Never_Body` witnesses each assign
the associated type's metatype to `Never.Type`. Both oracle goldens record
`compiles: true`, establishing the two associated types as `Never`. The target
integration test now checks both metatypes and passed. Each public witness
still fails at `import SwiftUI` on the host runner, pending target routing.

## Declaration implementation

The target declarations use this inventory and the compile witnesses above. Their executable
members trap through `nashiUnimplemented`. The type-checking witnesses for protocol conformances
do not exercise the behavior of the protocol members.

The first declaration pass identified missing public witnesses for the collection, raw
representable, option-set, identifiable and string-interpolation conformances, as well as
type declarations needed by the underscored result signatures. The follow-up below
records the observations that addressed these findings and the remaining gaps.

The original declaration pass lacked UIKit's `UIImage`, CoreGraphics' `CGLineCap` and
`CGLineJoin`, and SwiftData's `ModelContainer`. The first-app build adds the two CoreGraphics
stroke types using the signed raw values and open ranges recorded in CoreGraphics/Stroke U41. The external
`Entry` macro declaration also needs host plugin support for its expansion. The two
`Preview` forms have the headless plugin support described above.

## Inventory witness follow-up

The standard-library protocols [Collection](https://developer.apple.com/documentation/swift/collection),
[Sequence](https://developer.apple.com/documentation/swift/sequence),
[Identifiable](https://developer.apple.com/documentation/swift/identifiable),
[RawRepresentable](https://developer.apple.com/documentation/swift/rawrepresentable),
[OptionSet](https://developer.apple.com/documentation/swift/optionset) and
[StringInterpolationProtocol](https://developer.apple.com/documentation/swift/stringinterpolationprotocol)
provide the public requirements of the documented conformances. The added entries use those
requirements and the conditional conformance constraints already established in U12 and U14.
The new probes await the pinned compiler. They are compile witnesses, with metatype names
recorded where the documentation leaves an associated type unspecified.

- `compile_Binding_collection_generic` and `compile_Binding_collection_witnesses` check the
  index, element, traversal and subscript signatures through mutable generic collections and
  through `Binding<[Int]>`. The latter records the concrete `Index`, `Element`, `Iterator` and
  `Indices` metatypes. `compile_Binding_random_access_witness` checks offset and distance.
  The concrete iterator and indices aliases await the oracle result. The documented
  [`Binding.id`](https://developer.apple.com/documentation/swiftui/binding/id) is checked with
  an identifiable wrapped value with a String ID. `compile_ToolbarItem_id_witness` checks
  the String-valued ID of `ToolbarItem<String, Text>`.
- The [Edge](https://developer.apple.com/documentation/swiftui/edge) page lists top, leading,
  bottom and trailing. The four cases now have entries and an exhaustive switch witness.
  That witness records `Edge.AllCases`. The three raw witnesses establish a failable
  `Edge` initializer and nonfailable option-set initializers for `Edge.Set` and
  `SafeAreaRegions`, recording their `RawValue` types. The entries use the associated type
  pending those concrete type observations.
- `compile_StringInterpolation_init` checks the protocol initializer with two Int counts.
  `compile_StringInterpolation_numeric_constraint` uses the generic constraint named in the
  [interpolation overload](https://developer.apple.com/documentation/swiftui/localizedstringkey/stringinterpolation/appendinterpolation(_:)-378v9),
  with Int, Double and Float witnesses. The page names `_FormatSpecifiable` but does not
  document its requirements. A protocol declaration with incomplete membership is entered;
  no additional requirements are inferred.
- `compile_ViewModifier_content_type` records the metatype of the documented `Content`
  alias through a conformer and checks the general `body(content:)` signature. The existing
  `compile_ViewModifier_body_never` checks the constrained signature returning Never.
  The concrete underlying type of the alias awaits the oracle; the
  [Content page](https://developer.apple.com/documentation/swiftui/viewmodifier/content) omits it.
- `compile_ViewBuilder_conditional_type` checks the common two-parameter result type named in
  the [buildEither declaration](https://developer.apple.com/documentation/swiftui/viewbuilder/buildeither(first:)),
  including generic View arguments and a concrete pair of different Views. The result is
  required to conform to View. The documentation names the result but does not give its own
  declaration, so its declaration kind and minimum generic constraints remain unspecified.
  `compile_PreviewProvider_inheritance` checks the base protocol named on the
  [PreviewProvider page](https://developer.apple.com/documentation/swiftui/previewprovider).
  Its own requirements are not described by that page.
- `compile_initializer_result_types` checks the concrete List, ForEach (both initializers),
  Group, Section, Picker, Slider and ProgressView types listed under Not probed.
  `compile_ContentSizeCategory_allCases_type` checks the array type in U8.
  `compile_ForEach_content_constraint`, `compile_Group_content_constraint`,
  `compile_ViewBuilder_buildBlock_unconstrained` and `compile_ViewBuilder_buildIf_unconstrained`
  test the unconstrained forms as printed by the current declaration pages. A rejection
  establishes a missing constraint and calls for correcting the corresponding entry and witness.
  `compile_PreviewTrait_fixedLayout_constraint` checks the documented same-type restriction
  using `Preview.ViewTraits`. The invalid Int specialization cannot be a successful compile
  witness, and the inventory already records the restriction.

These additions do not yet establish the actual associated-type names, generic constraints
omitted by the current pages, or declarations of undocumented requirements. Those facts await
oracle observations. The `Entry` macro plugin and missing target-module types remain separate gaps.

`compile_ViewBuilder_conditional_constraint` additionally checks the unconstrained generic
form printed by the builder page, separately from the positive View-constrained witness.
The associated-type inventory rows for `RawValue`, `AllCases`, `Iterator` and `Indices`
record the public names; their right-hand sides must be filled from the oracle's recorded
metatypes before generating concrete declarations.

### Oracle follow-up for the inventory witnesses

Request `001797747826108-31536f0e` supplied the following new public observations.

- `Binding<[Int]>` has `Index == Int`, `Element == Binding<Int>`,
  `Iterator == IndexingIterator<Binding<Array<Int>>>` and `Indices == Range<Int>`.
  The generic collection, random-access and identifiable witnesses and the String-valued
  toolbar item ID witness compiled. `compile_Binding_indices_generic` now asks whether
  `Indices == Value.Indices` under the generic mutable-collection constraint.
- `Edge.RawValue` and `Edge.Set.RawValue` are Int8; `SafeAreaRegions.RawValue` is UInt.
  The raw initializer signatures compiled, and `Edge.AllCases` is `Array<Edge>`.
- `InventoryContentModifier.Content` is `_ViewModifier_Content<InventoryContentModifier>`.
  The alias entry records the generic substitution through Self. The declaration spelling
  of the underlying type itself remains unspecified by the documentation.
- The positive conditional-result witness compiled for `Text` and `EmptyView` with the
  generic View constraints. The unconstrained witness was rejected with the public
  `buildEither(first:)` signature requiring both generic arguments to conform to View.
- The compiler rejected the unconstrained single `buildBlock` and `buildIf` calls and
  printed a View constraint for each. It rejected the unconstrained ForEach builder
  expression, printing `ViewBuilder.buildExpression` with its View constraint, and also
  rejected the unconstrained Group initializer. The View-content overloads and their
  repaired probes now retain that constraint. The additional direct builder expression
  witness checks the signature printed in the ForEach diagnostic.
- The compiler identified two distinct protocols named `_FormatSpecifiable` in SwiftUI
  and Foundation. The SwiftUI protocol refines Equatable. The numeric witness now
  qualifies the generic parameter with SwiftUI; its Int, Float and Double checks await
  the next oracle run.
- The typed initializer results, array type of `ContentSizeCategory.allCases`,
  PreviewTrait specialization, inherited PreviewProvider protocol and StringInterpolation
  initializer witnesses compiled.

All six probes rejected by the compiler were repaired in place. The declaration inventory
now records the concrete raw types and the compiler-reported constraints. The new and
repaired witnesses require a fresh oracle answer. The own declaration kinds and full
requirements of the types named only through public signatures remain to be established.

### Second oracle repair

Request `001797748039134-e8dc9314` confirms the generic `Binding.Indices == Value.Indices`
relationship, the direct ViewBuilder expression signature, the repaired Group initializer
and the three repaired builder signatures. The ForEach witness needed to explicitly ignore
its single closure argument. The numeric witness failed because the compiler reports the
protocol name ambiguous even with the SwiftUI qualifier. The SwiftUI declaration in the
compiler diagnostic still establishes its Equatable inheritance. The repaired witness
makes typed Int, Double and Float calls to both the original interpolation overload and the
[specifier overload](https://developer.apple.com/documentation/swiftui/localizedstringkey/stringinterpolation/appendinterpolation(_:specifier:)),
whose documented generic constraint is also `_FormatSpecifiable`. The explicit specifier
label selects the constrained numeric API without directly naming the ambiguous protocol.
Its entry is added to the inventory. Both repaired probe sources require a new oracle answer.

### Final oracle follow-up

The goldens of `compile_ForEach_content_constraint` and
`compile_StringInterpolation_numeric_constraint` now record `compiles: true`.
The numeric witness confirms the documented interpolation overloads for Int, Double and
Float, including the explicit specifier argument. The target declares the protocol's
observed Equatable refinement and these three conformances. The oracle has not established
which other types conform or any additional protocol requirements.

`compile_ContentSizeCategory_allCases_type` confirms the array type from U8. The typed
initializer and builder witnesses confirm the constraints used for these declarations.
The target declares the newly recorded raw-value and identifiable witnesses, string
interpolation initializer, and ViewBuilder expression member with trapping bodies.

The new Binding associated-type observations settle the listed type relationships.
A target optimized build with its collection conformance and the entered witnesses
still aborts the Swift SIL memory lifetime verifier in the default
`Collection.formIndex(after:)` witness. The probe-author additions do not include
an explicit formIndex witness. The target declares the available index and traversal
members and leaves the collection conformances and iterator-dependent declarations
pending the missing witness inventory or compiler repair.

The concrete ViewModifier.Content alias is now recorded, but the inventory does not
contain an entry for its underlying generic type, `_ViewModifier_Content`. Likewise the
typed buildEither witnesses confirm its result and constraints, but no type entry
declares `_ConditionalContent`. These signatures await their type declarations.
`PreviewProvider` now refines the entered `_PreviewProvider` protocol.

### Result type and collection witness entries

The two recorded generic result types now have inventory declarations and View conformance
entries, each linked to its existing oracle compile witness. The documented
[`buildEither(first:)`](https://developer.apple.com/documentation/swiftui/viewbuilder/buildeither(first:))
result and request `001797747826108-31536f0e` establish the two generic arguments, the View
constraints of the builder and the result's View conformance. The public
[`ViewModifier.Content`](https://developer.apple.com/documentation/swiftui/viewmodifier/content)
alias and `compile_ViewModifier_content_type` establish the single modifier specialization,
its actual type name and its View conformance through the conformer's body. The entries use
struct declarations to represent these observed interfaces. The oracle witnesses do not
independently establish the declaration kind, attributes, additional conformances or
members. Membership is incomplete for both types.

The public standard-library requirement
[`Collection.formIndex(after:)`](https://developer.apple.com/documentation/swift/collection/formindex(after:))
takes an inout Index. The inventory adds the corresponding `Binding` witness under its
established `Value : MutableCollection` constraint, with `Value.Index` as the index type.
`compile_Binding_formIndex_after` checks the signature for both a generic mutable collection
and `Binding<[Int]>` without running the collection operation. The oracle golden
`compile_Binding_formIndex_after` records `compiles: true`.

### Target declaration review

The target now declares both entered generic View result types, the ViewModifier
alias and its body requirements, and the two buildEither overloads. The target's
representation follows the struct entries above, with executable members trapping.
The oracle does not establish additional members of the result types.

An optimized target compilation with the explicit `Binding.formIndex(after:)` witness
progressed past the original SIL verifier abort and failed in the synthesized
`BidirectionalCollection.formIndex(before:)` witness. The latter is a documented
standard-library requirement
([formIndex(before:)](https://developer.apple.com/documentation/swift/bidirectionalcollection/formindex(before:))).
An explicit trapping witness for both requirements allows optimized compilation and
the documented conditional collection conformances, including Iterator, to be declared.

The CaseIterable conformances of ColorScheme, ContentMode, LayoutDirection and TextAlignment
are established by their public compile witnesses. Their allCases witnesses use the
standard array result for enum CaseIterable conformances and trap. No oracle here
establishes the ordering of those arrays; the respective owning areas need probes
recording the complete arrays before implementing the values.

The SwiftUI macros use a host plugin built alongside the existing Foundation macro
plugin with the official host SwiftSyntax modules. Preview expands its view-building
closure into a private PreviewProvider conformer, so its body is type-checked by
ViewBuilder. Entry expands a named environment property into a private EnvironmentKey
peer and accessors using the documented EnvironmentValues subscript. The framework
operations in these expansions still trap until their areas implement them. This
is Nashi's declaration-only expansion strategy. The public compile witnesses check
the two Preview call forms and the environment property form of Entry.

The review build succeeds and the target-stage public conformance judge records
414/418 PASS (4 FAIL). The four remaining compile errors and their missing signature
types are recorded in the known-gaps document. The macro expansion witnesses,
conditional collection witnesses, and the generic result type witnesses pass.

### Public signature restriction

The item goal and [SignatureTypesInventory](SignatureTypesInventory.md) exclude public
stand-ins for names without their own documentation pages. The target now returns
`AnyView` from both `buildEither` overloads and uses it for `ViewModifier.Content`.
The interpolation overloads omit the `_FormatSpecifiable` constraint and
`PreviewProvider` omits the `_PreviewProvider` refinement. The original compile
witnesses and oracle observations remain as recorded above. The signature differences
and the affected probes are in the known-gaps document. The explicit trapping
`Binding.formIndex(after:)` and `formIndex(before:)` witnesses remain in place.

### Explicit conformance witnesses

The [WitnessInventory baseline](WitnessInventory.md) records explicit protocol
members and the compiler diagnostics for concrete getters that were rejected.
Under the declaration goal, the target declares the inventoried witnesses,
including `EmptyView.body` and `Never.body` whose `Never` metatypes are established
by `compile_EmptyView_Body` and `compile_Never_Body`. The conformances requiring
an unentered concrete witness are omitted, together with initializer signatures
that cannot be expressed without those conformances. The known-gaps document
lists these conformances and their dependent probes.

### Query declaration dependencies

The declaration review adds the following signatures from the Apple reference
pages fetched on 2026-12-20, with compile-only witnesses in this inventory.

- [`Transaction`](https://developer.apple.com/documentation/swiftui/transaction)
  is a frozen struct. `compile_type_Transaction` references its metatype;
  the Query initializer witness already references its optional form.
- [`EnvironmentValues.modelContext`](https://developer.apple.com/documentation/swiftui/environmentvalues/modelcontext)
  is a readable and writable `ModelContext` property. The page gives no actor
  isolation attribute. `compile_EnvironmentValues_modelContext` checks both
  accessors in an uncalled function without a main-actor annotation.
- [`Scene.modelContainer(_:)`](https://developer.apple.com/documentation/swiftui/scene/modelcontainer(_:))
  takes a `ModelContainer` and returns an opaque `Scene`. It is main-actor
  isolated with preconcurrency annotation. `compile_Scene_modelContainer`
  checks the call in a generic function without creating a concrete scene.
- [`View.modelContainer(_:)`](https://developer.apple.com/documentation/swiftui/view/modelcontainer(_:))
  has the existing main-actor signature returning an opaque `View`. The
  additional `compile_View_modelContainer_EmptyView` witness checks the
  modifier with `EmptyView` independently of the original `Text` receiver.
  The original witness remains in the public set. The inventory points to the
  new witness.

The functions that reference the modifier and context APIs are never invoked.
Each of the four SwiftUI witnesses above has an oracle golden recording
`compiles: true`. `Transaction` is declared in SwiftUI. The SwiftData module
extends `EnvironmentValues`, `Scene` and `View` because it builds after
SwiftUI. Their accessors and modifier bodies trap pending Query implementation.

All four new witnesses passed in focused target runs. The full inventory
judge reported 295/425 PASS (130 FAIL), compared with 291/421 PASS before the
four additions. The original Text modifier witness remains a known gap.

The three SwiftData-dependent extension signatures are recorded in
`api-docs/SwiftData.json` under `SwiftData/Query`, with their original Apple
reference URLs and SwiftUI compile witnesses. `Transaction` remains inventoried
in SwiftUI.

## First app build follow-up: NavigationPath emptiness

`CountriesListView.swift` reads `path.isEmpty` in the two-argument `onChange`
closure for `navigationPath`. The public property is `var isEmpty: Bool { get }`
([NavigationPath.isEmpty](https://developer.apple.com/documentation/swiftui/navigationpath/isempty)).
Its entry is under `SwiftUI/NavigationPath`, with availability following `NavigationPath`.
The typed ownership witness binds a `NavigationPath` getter to a function returning
`Bool`. The mapping uses the qualified receiver spelling because the app also
reads `isEmpty` on collections and strings. The two value probes distinguish an
initially empty path from a path containing one appended integer. The oracle
records `true` in `navigation_path_is_empty_initial` and `false` in
`navigation_path_is_empty_after_append` (appending the integer 7). The target
stores appended hashable values and reports whether its storage is empty.

Two additional public value probes exercise the documented append overloads
([Hashable](https://developer.apple.com/documentation/swiftui/navigationpath/append(_:)-64o0f),
[Codable and Hashable](https://developer.apple.com/documentation/swiftui/navigationpath/append(_:))).
`navigation_path_is_empty_after_hashable_append` records `isEmpty` after
appending a custom `Hashable` struct without `Codable` conformance.
`navigation_path_is_empty_after_copy_append` records `originalIsEmpty` and
`copyIsEmpty` after appending an integer to a copy of an initially empty path.
The oracle records `isEmpty: false` for the custom hashable append, and
`originalIsEmpty: true`, `copyIsEmpty: false` for the copy append. Both public
probes pass on the target. The array's value semantics preserve the original
path when its copy is mutated.

Not probed: equality of two paths containing the same or different values.
Equality remains unimplemented.
