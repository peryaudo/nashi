<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/FirstAppInventory

Spec memo for the `UIKit` symbols that `docs/first-app.md` lists for the first app and its package
dependency. It is a baseline item (PROMPT.md §7.6): `api-docs` entries, a compile probe for each, and
nothing under `Sources/`. Behavior is not probed here; what the pages say of it is kept short, for the
areas that will implement it.

## Sources

Read 2026-12-19, one page at a time and more than one second apart, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/uikit/...`.
`U` stands for `https://developer.apple.com/documentation/uikit`.

| Tag | Page |
|---|---|
| [kbShow] [kbHide] | U/uiresponder/keyboardwillshownotification, /keyboardwillhidenotification |
| [kbFrame] | U/uiresponder/keyboardframeenduserinfokey |
| [settings] | U/uiapplication/opensettingsurlstring |
| [open] | U/uiapplication/open(_:options:completionhandler:) (both declarations) |
| [openKey] | U/uiapplication/openexternalurloptionskey, /universallinksonly, /eventattribution, /init(rawvalue:) |
| [windows] | U/uiapplication/windows |
| [level] | U/uiwindow/windowlevel |
| [Level] | U/uiwindow/level, with /normal, /statusbar, /alert, /init(_:), /init(rawvalue:) |
| [fetch] | U/uibackgroundfetchresult, with its three cases and /init(rawvalue:) |
| [FG] | U/uifeedbackgenerator, /init() |
| [impact] | U/uiimpactfeedbackgenerator, /init(style:), /impactoccurred() |
| [style] | U/uiimpactfeedbackgenerator/feedbackstyle, with its five cases and /init(rawvalue:) |
| [notif] | U/uinotificationfeedbackgenerator, /notificationoccurred(_:) |
| [type] | U/uinotificationfeedbackgenerator/feedbacktype, with its three cases and /init(rawvalue:) |
| [Scene] | U/uiscene |
| [connOpt] | U/uiscene/connectionoptions |
| [config] | U/uisceneconfiguration, /init(name:sessionrole:), /delegateclass |
| [session] | U/uiscenesession, /role-swift.property |
| [Role] | U/uiscenesession/role-swift.struct, /windowapplication, /init(rawvalue:) |
| [sceneDel] | U/uiscenedelegate |
| [winDel] | U/uiwindowscenedelegate |
| [urlCtx] | U/uiopenurlcontext, /url |
| [album] | U/uiimagewritetosavedphotosalbum(_:_:_:_:) |
| [raw] | https://developer.apple.com/documentation/swift/rawrepresentable/rawvalue-swift.property |

## Scope

- The entries of `api-docs/UIKit.json` whose `compileProbe` is under `UIKit/FirstAppInventory`. Each has the
  area of the type that owns it. The one global function, `UIImageWriteToSavedPhotosAlbum`, has no owning
  type and has the area `UIKit/FirstAppInventory`.
- Symbols of the report with an entry from an earlier area keep that entry and its probe: `UIApplication`,
  `UIApplication.LaunchOptionsKey`, `UIApplication.shared`, `UIApplicationDelegate`, `UIResponder`,
  `UIScreen` with `main` and `bounds`, `UIColor` with the three colors, `UIGraphicsImageRenderer` with
  `init(size:)` and `image(actions:)`, `UIImage` with `init(data:)`, and `UIView.frame` and
  `UIView.drawHierarchy(in:afterScreenUpdates:)`, which the app reads on a `UIWindow`.
- Added beyond the report, because an entry's declaration names them: `UIFeedbackGenerator`,
  `UISceneDelegate`, `UISceneSession.Role`, `UIWindow.Level` and `UIApplication.OpenExternalURLOptionsKey`.
  The async form of `open` is there because its page declares both forms.
- `membersTranscribed` is true for the value types transcribed whole: `UIWindow.Level`,
  `UIApplication.OpenExternalURLOptionsKey`, `UIBackgroundFetchResult`, `FeedbackStyle` and `FeedbackType`.
  It is false for every class and protocol here and for `UISceneSession.Role`, whose page lists further
  roles. The delegate methods the app implements are the app's own declarations in the report; their entries
  belong to `UIKit/SceneLifecycle` and to the area that handles remote notifications.

Later: the entries of the feedback generators moved to the area `UIKit/FeedbackGenerators` and were
transcribed whole; see [its memo](FeedbackGenerators.md).

## Which row each entry answers

| Row of the report | Entry |
|---|---|
| `UIApplication.keyboardWillShowNotification`, `...WillHide...` | the same names, and the `UIResponder` members they are inherited from |
| `.open(_:options:completionHandler:)` | `UIApplication.open(_:options:completionHandler:)` |
| `.windowLevel`, `.rawValue` | `UIWindow.windowLevel`, `UIWindow.Level.rawValue` |
| `.noData` | `UIBackgroundFetchResult.noData` |
| `.impactOccurred()`, `.medium` | `UIImpactFeedbackGenerator.impactOccurred()`, `FeedbackStyle.medium` |
| `.error`, `.success` | the cases of `UINotificationFeedbackGenerator.FeedbackType` |
| `UINotificationFeedbackGenerator.init()` | the same name; its page is the superclass's [FG] |
| `.delegateClass`, `.role`, `.url` | `UISceneConfiguration.delegateClass`, `UISceneSession.role`, `UIOpenURLContext.url` |
| `UIImageWriteToSavedPhotosAlbum.init(_:_:_:_:)` | the function: the report writes a call of a capitalized name as an initializer |

## What the declarations say

Superclasses, which the pages give beside the declaration and the entries do not hold:

| Class | Superclass |
|---|---|
| `UIScene` | `UIResponder` [Scene] |
| `UIImpactFeedbackGenerator`, `UINotificationFeedbackGenerator` | `UIFeedbackGenerator` [impact] [notif] |
| `UIFeedbackGenerator`, `UIScene.ConnectionOptions`, `UISceneConfiguration`, `UISceneSession`, `UIOpenURLContext` | `NSObject` |

- All of these classes and both protocols are `@MainActor`. `UIWindowSceneDelegate` refines
  `UISceneDelegate`, which refines `NSObjectProtocol` [winDel] [sceneDel].
- `UIScene.ConnectionOptions` is a class, not a structure [connOpt].
- The three string and notification constants of `UIResponder` and `openSettingsURLString` are
  `nonisolated class let` [kbShow] [kbHide] [kbFrame] [settings].
- `open` has one page with two declarations: one with an optional `@MainActor @Sendable` completion, whose
  default is nil, and an `async` one that returns `Bool`. `options` defaults to an empty dictionary in both
  [open]. The async form is the entry `UIApplication.open(_:options:)`.
- Raw types, from the `init(rawValue:)` pages: `UIWindow.Level` `CGFloat`; `UIBackgroundFetchResult` `UInt`;
  `FeedbackStyle` and `FeedbackType` `Int`; `UISceneSession.Role` and `OpenExternalURLOptionsKey` `String`.
  The initializer is failable for the three enumerations and not for the three structures. `rawValue` has no
  page under the types; its entries cite [raw].
- `UIWindow.Level` is `Comparable` and has a second initializer without a label [Level].
  Its `<` operator is the required witness of `Comparable`, as described in
  [the CGFloat memo](../Foundation/CGFloat.md) and
  https://developer.apple.com/documentation/swift/comparable. The golden for
  `compile_conformances_UIWindow_Level` establishes the conformance, including satisfaction of
  its required witness; comparison values are outside the declaration item.
- The conformances to `Copyable` and `Escapable` that [Level] lists hold for every ordinary type and have no
  entry. The conformances the classes inherit from `NSObject` have none either, since their types are not
  transcribed whole; the app needs `Hashable` of `UIOpenURLContext`, for `Set<UIOpenURLContext>` [urlCtx].
- Deprecated: `UIApplication.windows`, at iOS 15.0, for the window scene's property of that name [windows];
  `UIImpactFeedbackGenerator.init(style:)`, at iOS 27.0, for a form that also takes a view [impact];
  `UIFeedbackGenerator.init()`, at iOS 27.0 [FG]. The entries say `deprecated: true` with the versions, so
  coverage does not count them, and the first app uses all three. The oracle's iOS 26.2 is earlier than 27.0.
- A platform whose version a page does not give is left out of an entry's `availability`; null would say that
  the platform lacks the symbol. The pages of the two keyboard notifications, of `UIWindow.Level`, of
  `OpenExternalURLOptionsKey` and of [album] give no version at all. The feedback generators name no tvOS or
  visionOS, and [album] no tvOS.

## Documented behavior, for the areas that will test it

- B1. `windows` holds the app's windows, shown and hidden, ordered from back to front by level, without the
  windows the system makes [windows]. A window's level starts at `.normal`; a higher level is always in front
  of a lower one, and the order within one level is not promised [level] [Level].
- B2. `open` works asynchronously, calls its completion on the main thread, and gives false when no app takes
  the URL's scheme [open]. A URL made from `openSettingsURLString` opens the app's own page in Settings [settings].
- B3. The two keyboard notifications are posted on the main actor just before the keyboard shows or goes. Since
  iOS 16.1 their object is the `UIScreen` [kbShow] [kbHide]. The end-frame key's value is an `NSValue` with a
  `CGRect` in the screen's coordinates [kbFrame].
- B4. A `UISceneConfiguration` made in code gets its `delegateClass` afterwards. The class must conform to
  `UIWindowSceneDelegate` when the scene class is `UIWindowScene`, otherwise to `UISceneDelegate` [config].
  UIKit makes `ConnectionOptions` and the delegate object, not the app [connOpt] [winDel].
- B5. `UIFeedbackGenerator` is abstract and not for the app to create or subclass [FG]. The generators tell the
  system of an impact or an outcome, and the system decides whether to play a haptic [impact].
- B6. `UIImageWriteToSavedPhotosAlbum` adds the image to the photo album. The target, selector and context may
  all be nil when the caller wants no notice of the end [album].

## Compile probes

One for each `compileProbe` name in the entries; a type's conformances share one. Each only type-checks its
reference and records `compiles`.

- Type: the type is named, and for a class a closure from the class to the superclass of the table above.
- Conformances: the type is passed to generic functions constrained to each listed protocol.
- Property: read in a closure with an annotated result; a settable one is also assigned in it.
- Constants: read in a closure with an annotated result; the `UIApplication` keyboard names are
  written with that receiver, as the app writes them. Enum cases are given to a name annotated with the type.
- Initializers and methods: called in a closure whose parameters and result are annotated. `open` with
  completion once with all three arguments, as the app writes it, and once with the URL alone; the async form
  in an `async` closure annotated to return `Bool`.

No closure is ever called, so that no probe opens a URL, writes to the photo album, or makes a generator or a
scene object. The constant witnesses for `OpenExternalURLOptionsKey`, `UIWindow.Level` and
`UISceneSession.Role.windowApplication` now put the typed reads in uncalled closures. Their refreshed
goldens record only `compiles: true`, leaving the property values unobserved. The async form is tried
only in an `async` context: whether a call there without `await` or with
a completion picks the other form is language overload resolution and is not asked.

## Oracle answers recorded before this item

The `compile_ownership_*` goldens of this area record `compiles: true` for references to most of the types and
some members, as [the ownership memo](../first-app-ownership.md) describes. They show that the spelling exists.
They leave the isolation, the superclass, the settability and the default arguments open.

## Oracle answers from this item

- U1. The 72 declaration witnesses of this area each have a golden recording `compiles: true` on the pinned
  iOS 26.2. The compile probe named by each new API entry establishes that its typed reference is accepted.
- U2. The goldens of `compile_UIApplication_keyboardWillHideNotification`,
  `compile_UIApplication_keyboardWillShowNotification`, `compile_UIApplication_openSettingsURLString`,
  `compile_UIResponder_keyboardWillHideNotification`, `compile_UIResponder_keyboardWillShowNotification`
  and `compile_UIResponder_keyboardFrameEndUserInfoKey` confirm that their nonisolated reads compile.
  `compile_UIApplication_open_options_completionHandler` confirms that calling `open` with an optional
  `@MainActor @Sendable (Bool) -> Void` completion and calling it with the URL alone both compile.
  These witnesses establish acceptance of those calls and reads.

The regenerated first-app report resolves all 50 UIKit rows to inventory entries, including the
initializer-shaped spelling of `UIImageWriteToSavedPhotosAlbum`, which resolves to the global function.
Before the declaration item, the Linux host judge reported all 101 compile witnesses as FAIL because
of missing modules. The declaration item routes this area to the Nashi target in `TARGET_AREAS.txt`.
After correcting the six constant witnesses, the target judge reports all 101 public compile
witnesses passing. The regenerated first-app report counts all 50 UIKit reference rows as declared.
Five rows still have incomplete compile-verdict coverage from the separate UIImage and
UIGraphicsImageRenderer inventories. Runtime behavior remains outside the scope of this
declaration-only item.

## Not probed

- The raw values of the enumerations, levels, roles and option keys, and the text of `openSettingsURLString` and
  of the keyboard names. Each is a fixed table and must be recorded whole by the area that implements the type.
- All of B1 to B6.
- Members left untranscribed, such as `UIScene.ConnectionOptions.urlContexts`, `UISceneConfiguration.name` and
  `UISceneSession.configuration`: their pages were not read.


The first-app oracle run recorded in `apps/clean-architecture-swiftui/recorded-trees.json`
launches the pinned app with its package dependency. The dependency's Swift 5
nonisolated screenshot and haptic helpers call `UIScreen.main`, `UIScreen.bounds`,
`UIApplication.shared`, `UIApplication.windows`, `UIWindow.windowLevel`,
`UIView.frame`, `UIView.drawHierarchy(in:afterScreenUpdates:)` and the haptic
feedback generators. The declarations retain main-actor isolation with
`@preconcurrency` for Swift 5 clients. A dedicated compile probe in Swift 5 and
Swift 6 would distinguish the diagnostics at each call site.
