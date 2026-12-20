<!-- SPDX-License-Identifier: Apache-2.0 -->
# First app ownership observations

The first app report is a source-reference inventory for CountriesSwiftUI and its
EnvironmentOverrides dependency. The planning notes in `docs/first-app-ownership.json`
were provisional before the public compile oracle run. The report now uses
`docs/first-app-compile-probes.json` to associate the public probes with the written
references, including the explicit receiver spelling used in a member witness.

## Oracle answers

The 245 public ownership probes under `FirstAppInventory` in SwiftUI, SwiftData, UIKit,
UserNotifications, Dispatch, Foundation and Combine, plus two target-area Foundation
witnesses (247 total), each have a current
oracle golden recording `compiles = true`. The mapping file names each probe, and the
report checks the golden against the source hash before using it.

- Qualified type availability is observed by the `compile_ownership_type_*` probes.
  For example `SwiftUI/FirstAppInventory/compile_ownership_type_View`,
  `SwiftData/FirstAppInventory/compile_ownership_type_ModelContainer`,
  `UIKit/FirstAppInventory/compile_ownership_type_UIScene`, and
  `UserNotifications/FirstAppInventory/compile_ownership_type_UNUserNotificationCenter`
  compile those public qualified names. The follow-up 39 witnesses add the remaining
  named SwiftUI types and initializers, `SwiftData/FirstAppInventory/compile_ownership_type_PersistentModel`,
  the `UIBackgroundFetchResult`, `UIOpenURLContext` and `UISceneSession` type witnesses,
  and the seven additional UserNotifications type and protocol witnesses. Their
  individual IDs are in the mapping file. The `compile_ownership_macro_*` probes in
  SwiftData compile the given macro applications, and UIKit's
  `compile_ownership_function_UIImageWriteToSavedPhotosAlbum` compiles a reference
  to that function.
- Member availability is observed for the receiver and written argument form in each
  `compile_ownership_member_*` probe. For instance
  `SwiftUI/FirstAppInventory/compile_ownership_member_padding_edges` compiles
  `Text.padding(.horizontal)`, the `frame_*` probes compile the indicated argument
  combinations on `Text`, and
  `UserNotifications/FirstAppInventory/compile_ownership_member_notificationSettings`
  compiles an awaited call on a `UNUserNotificationCenter`. The follow-up
  `SwiftUI/FirstAppInventory/compile_ownership_member_Path_init_rect` and
  `SwiftUI/FirstAppInventory/compile_ownership_member_Path_init_cgPath` compile
  `Path(rect)` and `Path(path)` with a `CGRect` and `CGPath`, respectively. Both
  witness the written initializer spelling `Path.init(_:)`, without identifying
  which overload the source expression selects.
- The further 17 witnesses compile the @Entry application to `EnvironmentValues`,
  `#Preview` with a `Text` and a preview with fixed-layout traits, `withAnimation`
  and `Animation.easeInOut(duration:)`, the typed `Text.font` and `Text.fontWeight`
  calls, the `Rectangle.fill` and `Rectangle.stroke` calls, and the view's
  `modelContainer(_:)` call with a `SwiftData.ModelContainer`. The Dispatch witnesses
  compile `DispatchQueue`, `DispatchTime`, `DispatchQueue.main` and `DispatchTime.now()`.
  `Foundation/FirstAppInventory/compile_ownership_constant_NSUserCancelledError`
  compiles an `Int` reference to that constant. Both the Foundation and Combine
  `compile_ownership_type_ObservableObject` goldens record `compiles = true`.
  The follow-up `Foundation/CombineAliases/compile_ownership_type_ObservableObject`
  and `Foundation/NSError/compile_ownership_constant_NSUserCancelledError` also
  record `compiles = true` for those same qualified public references.
  [FOO] and U1 of `docs/spec/Foundation/CombineAliases.md` establish that these
  spellings refer to the same underlying Combine protocol, based on the documentation
  and the `Foundation/CombineAliases/observable_object_same_type_as_combine` and
  `observable_object_type_name` oracle records. The report therefore counts an
  unqualified reference once under Combine, retaining the Foundation alias evidence.
- The observations establish availability of these public references on the oracle.
  They do not establish overload identity, underlying declaring extension, behavior,
  or availability on the Linux target. The public passing list supplies the separate
  Linux compile verdict. The source collector still cannot resolve every receiver;
  the report marks member witnesses on unresolved receivers as candidates.

The 28 follow-up `compile_ownership_member_*` goldens in SwiftData, SwiftUI and
UIKit record `compiles = true` for these additional call and property shapes.
In SwiftData, `ModelActor_modelContext` and `ModelActor_modelContainer` compile
access to the two properties in an actor annotated with `@SwiftData.ModelActor`.
The collector retains the actor attribute on cross-file extensions, and the
report uses the qualified property witness before assigning its receiver chain.
`ModelContext_fetch` and `ModelContext_insert` compile calls with a minimal
`@Model` entity and its `FetchDescriptor`. SwiftUI witnesses compile the Text
modifiers overlay, opacity, offset, onDisappear, disabled, animation,
colorScheme and flipsForRightToLeftLayoutDirection, including both recorded overlay
argument forms. Qualified Font, Alignment, Edge.Set, ContentMode, PreviewLayout
and LayoutDirection member witnesses establish the spellings listed in the mapping.
UIKit's `UIWindow_windowLevel` and `UIWindow_drawHierarchy` witnesses compile the
property and the call with a CGRect and `false`. These results establish public
reference availability in the recorded contexts. Intermediate expression types
and overload identities still require source-type evidence.

The six later witnesses record `compiles = true` for `Path.addRoundedRect(in:cornerSize:)`
with a CGRect and CGSize, Text's `onPreferenceChange` with a minimal PreferenceKey
and trailing closure, `UNAuthorizationOptions.alert` and `.sound`,
`UNNotificationRequest.content`, and `UNNotificationContent.userInfo`. Their probe
IDs and written spellings are in the compile mapping. A longer receiver chain root
can help distinguish a same-spelled app member when a matching module witness exists.

The seven further public compile goldens record `compiles = true` for both
written Dispatch `asyncAfter` call spellings (the explicit `execute:` witness
uses a `DispatchWorkItem`, the trailing-closure witness an empty closure),
`Color.clear.preference(key:value:)` with a minimal `PreferenceKey` and an Int,
and the read and nil assignment of `UNUserNotificationCenter.current().delegate`.
The `NSValue_cgRectValue` witnesses compile the property on `Foundation.NSValue`
both with Foundation alone and with UIKit imported. The report attributes the
reference to Foundation based on the Foundation-only availability and the
written NSValue receiver; the UIKit witness also establishes visibility in that
import configuration.

The ten EnvironmentValues property witnesses independently compile a read and a
write of each of `locale`, `colorScheme`, `layoutDirection`, `sizeCategory`, and
`accessibilityEnabled`. Their public goldens record `compiles = true`; the probe
sources use the explicit result and assignment types `Foundation.Locale`,
`SwiftUI.ColorScheme`, `SwiftUI.LayoutDirection`, `SwiftUI.ContentSizeCategory`,
and `Bool`, respectively. The report uses these witnesses on both the directly
written EnvironmentValues receiver and the dependency's constructor-origin
receiver, distinguishing the same-spelled declarations on unrelated app types.
The compile probes do not establish runtime values or defaults.

The ten further qualified witnesses record `compiles = true` for the typed
`UNNotificationResponse.notification` and `UNNotification.request` reads returning
`UNNotification` and `UNNotificationRequest`, respectively. The other eight
witnesses compile the qualified SwiftUI values `HorizontalAlignment.leading`,
`Alignment.leading`, `Edge.Set.leading`, `LayoutDirection.leftToRight`,
`ColorScheme.light`, `ColorScheme.dark`, `Font.Weight.light`, and
`TextAlignment.center`. The report lists multiple same-module receiver candidates
for the implicit `.leading` and `.light` spellings where the syntax does not
identify the precise receiving type. The compile goldens establish availability
of these references independently of the Linux target verdicts.

## Source receiver evidence

The source-only collector retains roots from explicit type annotations, constructor
expressions, casts, conditional bindings, declared app properties across member
blocks, extensions, and typed implicit-member contexts. The report uses a
unique known module for that root as a source-derived ownership candidate, preserving
the written receiver root in the report. An unresolved intermediate origin requires a matching public member witness or
inventory evidence before entering module counts. Each intermediate property in a written chain is retained. A receiver root can
be established by following documented property results and source-declared app
property types for the entire chain. In the app, the documented
`NotificationCenter.default` result and written `keyboardHeightPublisher` type
lead to `AnyPublisher`, while the documented `UIScreen.main.bounds` result leads
to `CGRect`. The unknown `windows` intermediate leaves the array operation
unresolved. An inventoried constructor without member
evidence remains unresolved, since its result may be optional. A constructor of
an uninventoried type with a qualified module or an oracle type witness supplies
a provisional source candidate. App member name ambiguity is retained on the directly written receiver itself
and when an intermediate result is unresolved. A directly typed receiver whose
member is declared by the app only on another type supplies a module candidate
even before its framework inventory is complete. A written generic specialization
keeps the app-member ambiguity without evidence on that receiver itself: the source
uses `Binding<Routing>.detailsSheet`, where `detailsSheet` belongs to the app's
Routing value. A single module among inventory suffix candidates for a receiver-less call supplies
a candidate when no app declaration matches and no reliable written receiver
contradicts that module. A written array or dictionary type preserves collection
receiver evidence, including when reached through a documented property result.
Untyped implicit members, bare properties and initializer spellings still need
receiver or oracle evidence. A root does not establish the exact declaring extension or overload. Public compile witnesses
and declarations remain separate evidence for compile and target declaration status.
For right-hand implicit members, the source tally retains the assigned property path,
not just the owning object's type. The documented result of
`URLSessionConfiguration.requestCachePolicy` is `NSURLRequest.CachePolicy`;
`URLSessionConfiguration.urlCache` supplies `URLCache` after stripping its optional.
The report therefore uses the existing Foundation inventory and compile probes for
`returnCacheDataElseLoad` and `shared` on those types. A direct implicit initializer
returned from a function uses its written result or the extended type for `Self`.
The three assignments to `_countriesState`, `_details` and `_image` in the app
refer to backing storage of properties with the written `@State` attribute.
The `State` type witness establishes the SwiftUI type candidate, so the report
attributes the three implicit `init(initialValue:)` calls to that type and omits
the app-specific storage names. The oracle golden for `SwiftUI/FirstAppInventory/compile_ownership_member_State_init_initialValue`
records successful compilation of `SwiftUI.State<Int>(initialValue: 1)`.
The documented single `withAllowedCharacters:` parameter of
`addingPercentEncoding` supplies `CharacterSet` for `.urlQueryAllowed`.
The `SwiftData/FirstAppInventory/compile_ownership_macro_Attribute` source explicitly
compiles `@Attribute(.unique)`. Its related contextual reference supplies the
SwiftData candidate for this argument without attributing a nominal `Attribute`
member declaration to the macro.

The bare property references in the app's `ProcessInfo` and `Notification`
extensions match `ProcessInfo.environment` and `Notification.userInfo` in the
Foundation inventory. The directly written `Error` receiver matches the
inventory entry `Error.localizedDescription`, independently of app declarations
of that spelling on other types. The source declaration of `Store.updates(for:)`
returns `AnyPublisher`, and the documented `NotificationCenter.publisher(for:object:)`
returns `NotificationCenter.Publisher`. Both types have documented `Publisher`
conformances in the inventories. These result paths allow the report to attribute
three subsequent `map` calls to Combine's `Publisher` member candidates. The app's
`.font(.title)` argument now has two successful oracle witnesses: the qualified
`Font.title` expression in `SwiftUI/FirstAppInventory/compile_ownership_member_Font_title`
and the typed `Text.font(.title)` call in `SwiftUI/FirstAppInventory/compile_ownership_member_Text_font_title`.
The latter supplies the exact contextual argument key for both app references.

The app declares `Store<State> = CurrentValueSubject<State, Never>` in
Utilities/Store.swift. Written alias targets now resolve the two explicit
constructor calls, the default-argument initializer in DependencyInjection/DIContainer.swift,
and the alias's value reads and writes (including the bare subscript getter).
The Combine inventory entries for `CurrentValueSubject.init(_:)`,
`CurrentValueSubject.value` and the `Publisher` conformance establish the
corresponding declaration and compile evidence. App-defined alias extension
members retain their app ownership.
The written `Set<UIOpenURLContext>` parameter supplies the element type for
`urlContexts.first?.url`. The receiver is a UIKit type established by the
`compile_ownership_type_UIOpenURLContext` oracle witness, and the typed getter witness
`UIKit/FirstAppInventory/compile_ownership_member_UIOpenURLContext_url` records
successful oracle compilation with Foundation.URL as the result. Foundation's documented optional
`[URLQueryItem]` result from `URLComponents.queryItems` supplies the element
for the `first(where:)` predicate and its bound result. The existing
`URLQueryItem.name` and `URLQueryItem.value` entries and public compile probes
establish those members' declaration and compile status.

The matching written `Schema.Version` annotation in the app's `extension Schema`
qualifies the `Version(1, 0, 0)` constructor. The SwiftData `compile_ownership_member_Schema_Version_init`
golden records successful compilation of that initializer. The SwiftUI
`compile_ownership_member_GeometryReader_init_content_typed` and
`compile_ownership_member_GeometryProxy_size` goldens establish the typed
GeometryProxy closure parameter and CGSize property result. The latter allows
`proxy.size.width` to use the existing CoreGraphics `CGSize.width` inventory and
target compile probe. `compile_ownership_member_Animation_linear_duration_typed`
and `compile_ownership_member_Animation_delay` establish the Animation result
of the factory and delay call.

The UIKit `compile_ownership_member_UIApplication_windows`,
`compile_ownership_member_UIWindow_windowLevel_typed` and
`compile_ownership_member_UIWindow_Level_rawValue` goldens establish a UIWindow
collection, the UIWindow.Level result, and its CGFloat raw value. The typed
`compile_ownership_member_UIWindow_frame` witness establishes the window frame
reference. `docs/spec/UIKit/UIView.md` specifies UIWindow's UIView superclass;
`UIKit/UIView/compile_UIView_frame` passes on the target and supplies the inherited
UIView.frame declaration and compile evidence. The separate UIKit ownership
witness fails in the Linux build that lacks the UIKit module.
The qualified feedback enum case witnesses and typed constructor or notification
feedback calls in `UIKit/FirstAppInventory` all compiled on the oracle. Their
contextual entries distinguish the `.medium`, `.success` and `.error` arguments
from other same-spelled members in the app.

The app's `extension ModelContainer` reads the bare property in
`configurations.first?.name`. The `compile_ownership_type_ModelContainer`
witness establishes the receiver type. The new
`compile_ownership_member_ModelContainer_configurations` and
`compile_ownership_member_ModelConfiguration_name` oracle goldens establish
successful compilation with a `Set<ModelConfiguration>` result and a `String`
name result respectively. The typed collection result allows the report to
follow the path from the bare property to its element's name.

## Not probed

The mapping deliberately distinguishes a type or function reference from a call.
For example the UIKit function witness does not itself call
`UIImageWriteToSavedPhotosAlbum(_:_:_:_:)`, and a type probe alone does not establish
an arbitrary member of that type. The report retains those rows with no entry for a
compile probe. Additional missing inventory names remain in Unresolved until their
public declarations or qualified witnesses supply ownership evidence. An app-defined
nested type such as `EnvironmentValues.Diff` is excluded from the framework inventory.

`Foundation/KVC/g6_rect_bytes` records the CGRect type encoding
`{CGRect={CGPoint=dd}{CGSize=dd}}` and four boxed coordinates through KVC.
The Foundation/NSNumber inventory entry and subsequent oracle observations
establish the typed CGRect result, selector, and coordinates for that encoding
and two same-size non-rectangle encodings. Getter calls with 24-byte and
40-byte encodings ended the process. See `docs/spec/Foundation/NSNumber.md`
for the direct observations and the storage-size precondition.

The app's `localizedStandardContains(_:)` string call is attributed to Foundation
and now has its documented StringProtocol inventory entry in Foundation/String.
The oracle compiled the typed StringProtocol witness. Matching, case-insensitive
matching and Substring search returned true; nonmatching search and empty needle
or receiver returned false. See `docs/spec/Foundation/String.md`.

## Target observations

The filtered Linux conform judges reported `0/180 PASS` for SwiftUI, `0/27 PASS`
for SwiftData, `0/29 PASS` for UIKit, and `0/20 PASS` for UserNotifications. Their
build diagnostics reported missing target modules. These are the missing-module
known gaps for the item. Each probe remains listed in the corresponding
`docs/known-gaps/<Module>/FirstAppInventory.md`; none was in the public passing list.

The earlier filtered judges reported Dispatch `4/4 PASS`, Combine `1/1 PASS`
and Foundation's host-only FirstAppInventory `1/2 PASS`. Their JSON documents had empty
`target_areas`; the Foundation host failure was the qualified `ObservableObject` reference.
Existing public target witnesses
`Combine/FoundationIntegration/compile_dispatch_with_combine_and_dispatch` (qualified
module import and `DispatchQueue.main`) and `Combine/FoundationIntegration/dispatch_now`
(`DispatchTime.now()` and the queue time) are listed in `PASSING.txt` and have current
oracle goldens. They establish the corresponding Dispatch declarations on the target,
independently of the four host compile passes.

The follow-up `Foundation/NSError/nsusercancellederror_value` golden records
`NSUserCancelledError` and `CocoaError.Code.userCancelled.rawValue` both as 3072,
and equality as true. The implementation declares the global as that raw value;
see `docs/spec/Foundation/NSError.md`. Both Foundation FirstAppInventory references
now have declarations under Sources/Foundation, so the item lists that area in
`conformance/TARGET_AREAS.txt` for target judgment as well. This retains every public
probe and oracle golden, and routes the original qualified alias witness through the
Foundation implementation that declares it.

The previous target judges reported Foundation/FirstAppInventory `2/2 PASS`,
Foundation/CombineAliases `29/29 PASS` and Foundation/NSError `526/526 PASS`, including
the compile and value probes of `NSUserCancelledError`. The report overlays these
current public results on the recorded passing list. The formerly failing Foundation
witnesses now pass, so their outstanding probe-placement and inventory notes are resolved.

The Dispatch ownership area is now listed in `conformance/TARGET_AREAS.txt` and
the filtered target judge reported `6/6 PASS`, including both new `asyncAfter`
call spellings. Foundation/FirstAppInventory previously reported `2/3 PASS` with the new
`compile_ownership_member_NSValue_cgRectValue` failing to compile. The inventory
and direct value observations now establish the getter, and the implementation
reuses the existing sized NSValue byte read. The current target judges report
Foundation/NSNumber `472/472 PASS` (including the nine additional rectangle
getter and storage witnesses) and Foundation/FirstAppInventory `3/3 PASS`. Foundation/KVC also reports
`300/300 PASS` and `10/10 PASS` for regression cases.
The generated report uses those current target verdicts, establishing the
Foundation declaration and compile status of `NSValue.cgRectValue`.

The Foundation/String target judge reported `1018/1140 PASS` and `10/10 PASS`
for regression cases. All seven localized standard search probes passed. The 122
failures are the existing general text differences listed in `docs/known-gaps.md`
under Foundation/String, with no failures in the public passing list. The report
now records `StringProtocol.localizedStandardContains(_:)` as declared and passing.
