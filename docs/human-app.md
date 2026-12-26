<!-- SPDX-License-Identifier: Apache-2.0 -->
# What Nashi lacks for target app 21

A survey of `peryaudo/fizzlemo-ios` against Nashi on `main` at `ec1c13e192`, with the source
that `tools/clone-apps fizzlemo-ios` fetches (the commit is in `apps/PINS.json`). The app's
repository is private: this file names Apple's API, public formats and counts only.

## How the figures were taken

Each figure below carries one of these marks.

- **B, build**: `nashi build` on the app, or one function of `nashi` run on one of its resources.
- **T, type-check**: a use of a framework, written again as one function of generic code and
  type-checked against Nashi's modules for the target with Nashi's compiler. One check is one form
  of use (a type, a member, or a few members written together), not one symbol. A failed check says
  that something in it is not declared; the text below names what.
- **C, counted**: counted from the app's source, for modules that Nashi does not have.
- **R, run**: executed on the target. This covers the local package and the app's model types.
- **S, source**: read in `Sources/` or in `nashi`, not executed.

A type-check of the whole app, with stand-ins for the missing modules, stops after a few
diagnostics, so its error count is not used.

## What stops `nashi build`

In the order the build would meet them:

1. **Project description** (B). The app is described by an XcodeGen `project.yml` and has no
   `.xcodeproj`. `nashi build` then asks for a `Package.swift` and stops.
2. **Settings** (S). The description names `.xcconfig` files, which the Xcode project reader
   refuses. They use an optional include and settings conditioned on the configuration. The
   Info.plist and the entitlements are generated from properties in the description. A UI test
   target has to be left out, and `DEBUG` has to come from the configuration.
3. **Local package** (S). The app's one dependency is a package given by path. `nashi` compiles
   only package products that have a repository URL and a pin.
4. **Resources** (B). 6 of 8 image sets have a variant without a `scale`, which is refused as an
   unsupported variant; 2 image sets and the app icon compile. Both bundled `.json` files are
   refused as an unsupported resource kind. The description also names an optional folder
   reference that the repository does not hold.
5. **Modules** (T). 5 modules are imported that Nashi does not have: `AVFoundation`, `CryptoKit`,
   `DeviceCheck`, `Network` and `Security`.
6. **Macros** (T). `@Observable`, `@Model`, `#Predicate` and `@Query` without arguments expand.
   `@Query` with a sort argument does not.
7. **Declarations** (T). 131 of 235 checks fail, listed below.

The local package compiles for the target without a diagnostic (T). Its decoding of the two
bundled files, its playing of every scene, its scheduling and its request coding run (R).

## What is not declared

| Module | Failed checks | Checks |
| --- | ---: | ---: |
| SwiftUI | 122 | 181 |
| UIKit | 5 | 9 |
| UserNotifications | 2 | 8 |
| SwiftData | 1 | 16 |
| Foundation | 1 | 18 |
| Dispatch and the standard library | 0 | 3 |

The sections follow the order in which the app reaches a use from its launch through its screens.
A use stands only where it is first reached. All of this section is T unless marked.

### Launch and the root view (15 of 47)

| Type | Not declared |
| --- | --- |
| `ScenePhase` | the type, `EnvironmentValues.scenePhase` |
| `View` | `environment(_:)` of an observable object, `preferredColorScheme(_:)`, `fullScreenCover`, `transition(_:)` |
| `Environment` | the initializer from an observable type |
| `Bindable` | the type |
| `TabView`, `Tab` | the types, `TabView(selection:)`, `Tab(_:image:value:)`, `badge(_:)` |
| `ContentUnavailableView` | the type |
| UIKit | `UIInterfaceOrientationMask`, the delegate's supported orientations method |

Modules missing at launch (C): `Network` (`NWPathMonitor` with 3 members, `NWPath.status` and one
status case) and `Security` (3 `SecItem` functions, 10 `kSec` keys, `errSecSuccess`, `OSStatus`).
The app reads the keychain at launch unless its own UI-test arguments are given.

### The start screen (38 of 70)

| Type | Not declared |
| --- | --- |
| `Image` | the initializer from an asset name, `scaledToFit()`, `scaledToFill()` |
| `View`, visual | `clipped`, `shadow`, `scaleEffect`, `allowsHitTesting`, `overlay` with a content closure, `background(_:in:)`, `contentShape` with kinds, `animation(_:value:)` |
| `View`, accessibility | `accessibilityIdentifier`, `Label`, `Value`, `AddTraits`, `Element(children:)`, `Hidden` |
| `Color` | the component initializers, `mix(with:by:)`; `opacity(_:)` returns a view, not a `Color` |
| `Font` | `custom(_:size:relativeTo:)`, `TextStyle`, `monospacedDigit()` |
| Shapes and styles | `Circle`, `Capsule`, `LinearGradient`, `UnitPoint`, `Path(ellipseIn:)`, `strokeBorder`, `stroke(_:lineWidth:)` |
| `Animation` | `easeInOut` and `easeOut` with a duration, `spring`, `repeatForever`, `withAnimation` with them |
| `TimelineView`, `Canvas`, `GraphicsContext` | the types |
| `EnvironmentValues` | `accessibilityReduceMotion` |
| Foundation | `NSCache.totalCostLimit` |

Module missing (C): `AVFoundation`. `AVAudioPlayer`: 9 members (creation from a URL, loops,
volume, fade, preparation, play, pause, stop, `isPlaying`). `AVAudioSession`: the shared session,
category, mode, activation, the interruption and media services reset notifications, the
interruption type and reason, 2 `userInfo` keys.

### First run (7 of 11)

`ScrollView`; `TextField` with `textFieldStyle` and `submitLabel`; `Button(_:action:)`; the
protocol `ButtonStyle`; `EnvironmentValues.openURL`.

### The first list (16 of 20)

`Image(systemName:)`, `Label`; `Section` with a footer; the list row modifiers (insets,
background, separator, separator tint); `scrollContentBackground`, `contentMargins`,
`safeAreaInset`, `toolbar(_:for:)`, `fixedSize`, `textCase`, `lineLimit`, `buttonStyle`.

### The full-screen reader (24 of 31)

| Type | Not declared |
| --- | --- |
| `View` | `clipShape`, `statusBarHidden`, `persistentSystemOverlays`, `buttonStyle` (bordered forms), `controlSize`, `position`, `zIndex`, `lineSpacing`, `minimumScaleFactor`, `brightness`, `saturation`, `navigationBarTitleDisplayMode` |
| Containers | `Menu`, `LazyVStack`, `ScrollViewReader` with `scrollTo` |
| Others | `AnyShapeStyle`, `@Bindable` on a view, `TimelineView.periodic`, `EnvironmentValues.dismiss`, `ToolbarItemPlacement.confirmationAction`, a public `Transaction` initializer, `Transaction.disablesAnimations`, `withTransaction(_:_:)` |
| UIKit | `UIApplication.isIdleTimerDisabled`, `UIWindowScene.requestGeometryUpdate` |

### The conversation list (4 of 8)

`LazyVGrid` with `GridItem`, `sheet(item:)`, `presentationDetents`, `Text(_:format:)` with a date.

### A conversation (16 of 26)

`ScrollPosition` with `scrollPosition`, `defaultScrollAnchor`, `onScrollGeometryChange`,
`onScrollPhaseChange`, `scrollDismissesKeyboard`; the horizontal `ScrollView`; `@FocusState`,
`onSubmit`; `toolbarBackground`, the principal placement; `confirmationDialog`, `alert`,
`contextMenu`, `ButtonRole` and buttons with a role; `UnevenRoundedRectangle`, `textSelection`.

Modules missing at the first request (C): `CryptoKit` (`SHA256.hash(data:)` and its digest) and
`DeviceCheck` (`DCAppAttestService`: `shared`, `isSupported` and 3 asynchronous methods).

### The profile sheet (2 of 3)

`LabeledContent`; `VerticalAlignment.firstTextBaseline`.

### Settings (6 of 11)

`@AppStorage`, `Form`, `Toggle(_:isOn:)`, `onDelete` on `ForEach`, `Text` interpolation with a
format, and `@Query(sort:)` (SwiftData).

### Background and notifications (3 of 8)

`UIBackgroundTaskIdentifier` with `beginBackgroundTask` and `endBackgroundTask`;
`UNMutableNotificationContent` with `UNNotificationSound`; `UNCalendarNotificationTrigger`; the
initializer of `UNNotificationRequest`, so that no request can be made for `add(_:)`.

## What is declared and traps

Members that pass the type-check and stop the app when it reaches them, in the order reached.

| Where | Member | How known |
| --- | --- | --- |
| First tinted container | `View.tint(_:)`: a navigation stack, navigation link, toggle, slider, picker, progress view, search field or a shape in a button label traps under a tint; the app tints its root view | S |
| Reader | `UIViewController.setNeedsUpdateOfSupportedInterfaceOrientations()` | S |
| Reader | `LocalizedStringKey.StringInterpolation.appendInterpolation(_:)` given a `Text` | S |
| Reader | `ShapeStyle.secondary` on a `Text` inside a view with a color foreground style (only the first level of a color is drawn) | S |
| After the first reply | `UNUserNotificationCenter.requestAuthorization` with options other than alert and sound | S |
| Settings | `ModelContext.delete(model:where:includeSubclasses:)` | R |
| Background | `UNUserNotificationCenter.add(_:)`, `removePendingNotificationRequests`, `removeDeliveredNotifications` | S |
| Notification fires while the app is open | `UNNotificationPresentationOptions.init(rawValue:)`, reached by the empty literal the delegate passes to its completion handler | S |
| Notification tapped | `UNNotificationResponse.notification`, `UNNotification.request`, `UNNotificationRequest.content`, `UNNotificationContent.userInfo` | S |

The rest of the SwiftData use runs (R): a container on disk and in memory for the app's 6 model
types, fetches with sort descriptors and predicates, insert, save and delete of an object.

## Differences a type-check does not show

- **A font of iOS by name** (S). Headings and buttons ask for Hiragino Maru Gothic by its
  PostScript name. Nashi has no substitute with its metrics, so the trees cannot match where that
  font sets a size. Apple's font must not be copied (PROMPT.md §2.1.8).
- **Symbols** (S). Of 22 system symbol names, 5 are not in the icon table: `sparkle`,
  `text.justify.left`, `arrow.clockwise.circle.fill`, `hand.thumbsup.fill`,
  `hand.thumbsdown.fill`.
- **Markdown** in a literal `Text` is not styled (S, `docs/known-gaps/SwiftUI/Text.md`).
- **Orientation** (S). The target's screen is portrait only. No run rotates it.

## What each screen needs besides

| Screen | Needs | Can it be had here |
| --- | --- | --- |
| Launch | a SwiftData store | Yes, it runs (R). |
| Launch | 2 bundled `.json` files | Yes, they are in the repository; the build has to copy them. |
| Launch | the keychain and the network path | Needs `Security` and `Network`. |
| Start screen, reader, profile, faces | art in HEIC, built by the app's own tool | No. The tool needs source material that is in no repository, and a macOS image converter. Without the files the app shows its own fallbacks. Nashi reads PNG and JPEG, not HEIC. |
| Start screen, reader | music and sounds in AAC (`.m4a`), from the same tool | No, for the same reason. ADR-0313's `miniaudio` does not decode AAC, so having the files would not be enough: an optional system decoder is needed (§2.2.5). The app is silent without the files. |
| First run | portrait; two web pages opened on request | Opening a URL needs `openURL`; the pages are outside a test. |
| Reader | landscape | Needs orientation in the host, the oracle scenario and the comparison. |
| Conversation list, conversation | stored consent; a server's answers to JSON `POST` requests | Tests: fixtures, or in a debug build the app's own stand-in backend, chosen by launch arguments (`nashi run --arg`). Live: the server's development deployment and its secret, which only the human has; the deployment the sources name refuses a device without App Attest. |
| Conversation | device registration | `DCAppAttestService.isSupported` is false on the simulator, so the app takes its development path. |
| After the first reply | the notification permission | Needs a way to answer the request in a session; the app does not ask under its UI-test arguments. |
| Settings | the store, the server's delete request | As above. |
| Sound that can be heard | a sound device | Not on a headless machine; the human's. |
| The window of a live run | GTK 4 development files | Installed on 2026-12-24 (`libgtk-4-dev` 4.14.5, ADR-0313); `nashi view` and `nashi run --window` compile the viewer with them at first use (ADR-0375). |

For the oracle, the app's trees are recorded on the Mac, whose app scenario takes an Xcode project
and no launch arguments (`oracle/README.md`). XcodeGen cannot be installed there (PROMPT.md §2.4.2),
so the project has to be produced here.

## Ordered list of work

Each line is meant as a few hours of one agent's work. "Held" means `BACKLOG.md` has the id on
`main` at the commit above. An area takes only what the app uses first; the rest of its types
stays for later items. The order is build, then launch, then the screens, then the judgement.

| # | Id | True when it lands | Held |
| ---: | --- | --- | --- |
| 1 | `harness/private-app-records` | Nothing recorded from the app can enter git. | yes |
| 2 | `nashi/XcodeGenProject` | `nashi build` reads the description, its `.xcconfig` files, the generated Info.plist and the local package. | yes |
| 3 | `nashi/ResourceKinds` | Image sets without a scale and plain files such as `.json` are bundled and read; an absent optional folder is skipped. | no |
| 4 | `harness/system-modules` | The 5 missing modules exist and build. | yes |
| 5 | `Security/GenericPasswords` | The 3 `SecItem` functions keep generic passwords per app, with the oracle's status codes. | no |
| 6 | `Network/PathMonitor` | `NWPathMonitor` reports the session's path to its handler. | no |
| 7 | `SwiftUI/ObservableEnvironment` | `@Bindable`, `environment(_:)` and `@Environment(Type.self)` work with observable objects. | no |
| 8 | `SwiftUI/EnvironmentActions` | `scenePhase`, `dismiss`, `openURL`, reduce motion and `preferredColorScheme` work. | no |
| 9 | `SwiftUI/Color` | The component initializers, `mix` and `opacity` as a `Color` and as a style work. | yes |
| 10 | `SwiftUI/Tint` | The drawings that trap under a tint draw with it, and `secondary` over a color foreground style draws. | no |
| 11 | `SwiftUI/AssetImages` | `Image` by asset name, `scaledToFit`, `scaledToFill` and template images work. | no |
| 12 | `SwiftUI/ShapeKinds` | `Circle`, `Capsule`, `UnevenRoundedRectangle`, ellipse paths, stroke widths, `strokeBorder`, `LinearGradient`, `AnyShapeStyle` and `clipShape` work. | no |
| 13 | `SwiftUI/ViewEffects` | The visual modifiers of the start screen and the reader work, overlays and backgrounds in all their forms. | no |
| 14 | `SwiftUI/AccessibilityModifiers` | The 6 accessibility modifiers reach the tree. | no |
| 15 | `SwiftUI/CustomFonts` | `custom(_:size:relativeTo:)`, `TextStyle`, `monospacedDigit` and `firstTextBaseline` alignment work. | no |
| 16 | `SwiftUI/NamedSystemFonts` | A font of iOS asked for by name measures as the oracle records, drawn with an OFL font. | no |
| 17 | `SwiftUI/Animations` | Timing curves, springs, delay, repetition, transitions, `animation(_:value:)`, `withTransaction` and `Transaction` with `disablesAnimations` work on the virtual clock. | no |
| 18 | `SwiftUI/TimelineCanvas` | `TimelineView` and `Canvas` draw by the virtual clock. | no |
| 19 | `Foundation/NSCacheLimits` | `totalCostLimit` and cost are kept. | no |
| 20 | `UIKit/SymbolImages` | System icons by name in UIKit. | yes |
| 21 | `UIKit/SymbolNames` | The icon table holds the app's 22 names, or a gap file lists what it cannot. | yes |
| 22 | `SwiftUI/SymbolImages` | `Image(systemName:)` and `Label` work. | yes |
| 23 | `SwiftUI/Buttons` | `Button(_:action:)`, roles, `ButtonStyle`, the built-in styles and `controlSize` work. | no |
| 24 | `SwiftUI/TextFields` | `TextField`, its style, submit label, `onSubmit` and `@FocusState` work with the keyboard. | no |
| 25 | `SwiftUI/ScrollContainers` | `ScrollView`, `LazyVStack`, `LazyVGrid`, `ScrollViewReader` work. | no |
| 26 | `SwiftUI/ListStyling` | Footers, row modifiers, content margins and background, `safeAreaInset` and `onDelete` work. | no |
| 27 | `SwiftUI/Toolbars` | Toolbar visibility and background, the placements and the title display mode work. | no |
| 28 | `SwiftUI/TabView` | `TabView` with `Tab`, image labels and badges works. | no |
| 29 | `SwiftUI/TextModifiers` | Line limit and spacing, scale factor, case, selection, formats, `Text` inside `Text` and Markdown work. | no |
| 30 | `SwiftUI/Covers` | `fullScreenCover`, `sheet(item:)` and detents work. | no |
| 31 | `SwiftUI/Dialogs` | `alert`, `confirmationDialog`, `contextMenu` and `Menu` work. | no |
| 32 | `NashiHost/Orientation` | A session rotates; the mask, the delegate method and the geometry request work; the status bar can be hidden. | no |
| 33 | `UIKit/UIApplication` | The idle timer, background tasks, life cycle calls and `open` work. | yes |
| 34 | `SwiftUI/ScrollPosition` | Scroll position, anchors, geometry and phase changes and keyboard dismissal work. | no |
| 35 | `SwiftUI/FormParts` | `Form`, `@AppStorage`, `LabeledContent`, the titled `Toggle` and `ContentUnavailableView` work. | no |
| 36 | `SwiftData/ContainersAndQueries` | `@Query` with a sort argument and the other ordinary forms work. | yes |
| 37 | `SwiftData/BatchDelete` | `delete(model:)` removes the objects as the oracle records. | no |
| 38 | `CryptoKit/SHA256` | `SHA256` gives the digests, by Apple's `swift-crypto`. | no |
| 39 | `DeviceCheck/AppAttest` | `DCAppAttestService` answers as on the simulator. | no |
| 40 | `UserNotifications/LocalNotifications` | Content with its sound, calendar triggers, the request initializer, add and remove, permission with badge and an answer in a session, delivery by the virtual clock, and the tap and foreground presentation callbacks: the response, its notification, request, content with `userInfo`, and the presentation options. | no |
| 41 | `harness/scenario-rotation` | The oracle records an app described by XcodeGen, with launch arguments and rotation. | no |
| 42 | `app/Fizzlemo/Scenario` | The trees of a scenario through every screen match the oracle's, with stand-in answers. | no |
| 43 | `harness/network-audio-libraries` | `libcurl` and `miniaudio` are in the target's build. | yes |
| 44 | `Foundation/URLSessionLive` | `nashi run --network live` reaches the server. | yes |
| 45 | `AVFAudio/AVAudioSession` | The session works as a value. | yes |
| 46 | `AVFAudio/AVAudioPlayer` | MP3 and WAV play by the session's clock and on a device. | yes |
| 47 | `AVFAudio/AACDecoding` | `.m4a` plays through an optional system decoder, and traps by name without it. | no |
| 48 | `ImageIO/HEIC` | HEIC images are read through an optional system decoder. | no |
| 49 | `NashiHost/LiveSession` | A client gets pictures and sends touches. | yes |
| 50 | `NashiHost/RealtimeClock` | A running session follows the machine's clock. | yes |
| 51 | `nashi/ViewerGTK` | The human can use the app in a window. | yes |

The audio lines 45 and 46 are needed before line 42 can run the app past its start screen, since the
app creates the session there; the planner may move them and line 43 ahead of it.

"Fully" (PROMPT.md §9) also needs what only the human can give: the built art and sounds, the
development server's address and secret, and a sound device.

## Not measured

- Traps inside SwiftUI members that pass the type-check were found by reading, for the members the
  app uses, not by running its views: the app does not build. Items that make it build will meet
  more, above all in layout.
- Whether a member that is declared and does not trap behaves as on the simulator.
- How `UIImage(contentsOfFile:)` answers a HEIC file on the target.
- What the app's server answers.
