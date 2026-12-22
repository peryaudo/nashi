<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/AppScene

Spec memo for the start of a SwiftUI app: `@main` on an `App`, a `WindowGroup` whose content is shown in the key window, and
`@UIApplicationDelegateAdaptor`. Statements under "Documented behavior" are own-words summaries of the cited pages. The public host probes have oracle records. What is left out, and what cannot be verified, is in
[the gaps file](../../known-gaps/SwiftUI/AppScene.md).

## Sources

Read 2026-12-20, one page at a time, more than one second apart, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`. `S` stands for `https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [App] [App.body] | S/app, S/app/body-swift.property |
| [App.init] [main] | S/app/init(), S/app/main() |
| [Scene] [Scene.body] | S/scene, S/scene/body-swift.property |
| [SB] | S/scenebuilder, with /buildblock(_:), /buildexpression(_:), /buildoptional(_:), /buildlimitedavailability(_:) |
| [WG] | S/windowgroup, with /init(makecontent:), /init(content:) |
| [Ad] | S/uiapplicationdelegateadaptor, with /wrappedvalue, /projectedvalue |
| [Ad.init] | S/uiapplicationdelegateadaptor/init(_:)-59sfu |
| [Ad.obs] | S/uiapplicationdelegateadaptor/init(_:)-8vsx1 (`ObservableObject`), /init(_:) (`Observable`, iOS 17.0) |
| [Phase] | S/scenephase, S/environmentvalues/scenephase |
| [HSD] | S/uihostingscenedelegate |
| [Migr] | S/migrating-to-the-swiftui-life-cycle |
| [Org] | S/app-organization |
| [WWDC] | https://developer.apple.com/videos/play/wwdc2020/10037/ |
| [UIKitScene] | [UIKit/SceneLifecycle](../UIKit/SceneLifecycle.md), whose D and Q numbers are cited with the prefix `SL-` |

## Scope

- One launch, direct, with one scene of the role `windowApplication`.
- An `App` whose body is a `WindowGroup`, or a scene of the app's own or a `Group` that leads to one.
- A delegate class given to the adaptor that is an `NSObject` and a `UIApplicationDelegate`, and a scene delegate class that it
  returns from `application(_:configurationForConnecting:options:)`.

### Which area the entries are under

`App` is transcribed whole: its four members and the type are under `SwiftUI/AppScene`, as is the conformance `Never: Scene`.
`Scene`, `SceneBuilder`, `WindowGroup` and `UIApplicationDelegateAdaptor` are transcribed in part, so their entries are under
`SwiftUI/Scene`, `SwiftUI/SceneBuilder`, `SwiftUI/WindowGroup` and `SwiftUI/UIApplicationDelegateAdaptor`. These are not target
areas, and the type entries keep `membersTranscribed` false. The behavior of the members that have an entry stays with this area.

## Declarations

The first app inventories declared the principal types and members. The scene initializer of `Group` is witnessed by `group_scene` and is filed under `SwiftUI/Group`.

- `App`, `Scene` and the adaptor are isolated to the main actor; `WindowGroup` and its initializers are `nonisolated`.
- The current pages write the builder of the two `WindowGroup` initializers as `ContentBuilder` [WG]. The pinned compiler knows
  `ViewBuilder` only ([FirstAppInventory](FirstAppInventory.md)).
- `init(makeContent:)` keeps its closure, which is escaping. `init(content:)`, deprecated from iOS 18.0, takes one that is not,
  so it has to call it before it returns. A plain `WindowGroup { }` has to take the first form.
- `WindowGroup.Body` is not `Never` (golden `SwiftUI/WitnessInventory/body_kind_WindowGroup`). What its `body` gives is not
  documented, and no code of an app reads it.
- The target accepts an observable delegate class through [Ad.init], because the two forms of [Ad.obs] have no declaration.

## Documented behavior

Entry point

- D1. A type marked `@main` that conforms to `App` is the entry point; an app has exactly one. The system calls its static
  `main()`, for which SwiftUI has a default implementation that makes the app value and runs the app [App], [main], [WWDC].
- D2. `init()` makes the app value; a structure normally has the synthesized one [App.init].
- D3. `body` states the scenes. It is computed, and the type of the scene follows from it [App.body].
- D4. An app can hold state, shared by all its scenes [App].

Scenes

- D5. A scene holds a hierarchy of views; the system decides when and how it is shown [Scene]. A scene of the app's own is a
  type whose `body` is made of other scenes [Scene.body].
- D6. `SceneBuilder` combines several scenes into one. Its only condition is an availability check, without `else` [SB].
- D7. A `WindowGroup` uses its content as the template of each window that is made from it. State inside is stored
  for each window separately [WG]. On iOS an app normally has one window, over the entire screen [WWDC].

Delegates

- D8. SwiftUI makes the delegate object from the class given to the adaptor, manages its lifetime and calls its methods on the
  events of the life cycle [Ad], [Ad.init]. `wrappedValue` is that object [Ad].
- D9. The adaptor belongs in the declaration of the `App`, once. More than one is an error at run time [Ad].
- D10. A SwiftUI app lives by scenes: its application delegate no longer hears of the changes of state [Migr]. With SL-D15 this means that
  `applicationDidBecomeActive(_:)` is not called.
- D11. The delegate's `application(_:configurationForConnecting:options:)` can name a scene delegate. `delegateClass` is all it has to
  set: neither scene class nor storyboard. SwiftUI makes that object too, manages it and passes it the callbacks
  that concern it [Ad].
- D12. Such a scene delegate goes on being called without any entry of a storyboard in the Info.plist. An app that moves to SwiftUI
  removes from `scene(_:willConnectTo:options:)` what started its interface, and no longer sets a root view controller in
  `application(_:didFinishLaunchingWithOptions:)` [Migr]. So the window comes from SwiftUI, not from either delegate.
- D13. A delegate that is observable is put into the environment [Ad.obs]. Left out; see the gaps file.

## The order a launch has to have

This follows from D1, D8, D10 and D11 with the steps under "The order a scene-based launch has to have" of [UIKitScene].
Where the pages do not order two entries, the choice is under "Choices of the target".

1. `main()` makes the app value, `init()`, the adaptor among its properties
2. the application object; the delegate object exists at the latest here
3. `application(_:willFinishLaunchingWithOptions:)`, options nil
4. `application(_:didFinishLaunchingWithOptions:)`, options nil
5. `application(_:configurationForConnecting:options:)`
6. the scene; the app's scene delegate, if a class was named; `scene(_:willConnectTo:options:)`
7. `sceneWillEnterForeground(_:)`
8. `sceneDidBecomeActive(_:)`

The root view appears, with its `onReceive` subscriptions, before step 8: it receives `UIScene.didActivateNotification`
([LaunchOrderApp's log](SearchableField.md#the-launch-of-a-list-that-is-loaded-written-and-then-queried)).

The app's `body` is evaluated after step 1 and before the window has content. The window is made for the scene of step 6.

## Oracle records that exist already

They come from other work, and only what they hold is stated.

- `apps/clean-architecture-swiftui/recorded-trees.json`, step `launch`: the key window of the first app, a SwiftUI app launched
  on its own on the oracle. The window's recorded class is `UIWindow`, its frame and bounds are the screen's (0, 0, 402, 874), it is not
  hidden and has no background. It has one subview, that has one subview, and that has one again, all with the frame of the
  screen. The first two have private classes and no background. The third has a private class and an opaque white background, and the views of the
  app's interface are below it.
- `UIKit/AppLaunch/root_key_hierarchy`: the same two views stand between a window and the view of a root controller in a UIKit app.
- `SwiftUI/ViewCore/hosting_background`: the view of a `UIHostingController` is opaque white with the frame of the screen. So the recorded tree
  agrees with a window whose root controller shows its content as a hosting controller does. The tree does not say which class
  the root controller has.

## Choices of the target

None of these is an oracle answer. They hold until a record contradicts them.

- C1. A SwiftUI app always takes the scene-based path, with or without a scene manifest and with or without an adaptor (D10).
- C2. There is one delegate object for the registered class. Every read of `wrappedValue`, in the app's `init()`, in `body` or later, gives it, and it
  gets the callbacks. It is made lazily on first read or before launch callbacks. Outside launch, Q3–Q5 establish lazy shared identity and the latest class; replacement of an already-read delegate by registration of another class is a target choice.
- C3. `UIApplication.shared.delegate` is that same object. The scene's `delegate` is the object of the class the app named.
- C4. The window exists, with its root controller, before the app's scene delegate gets `scene(_:willConnectTo:options:)`, and is
  key and visible before `sceneDidBecomeActive(_:)`.
- C5. The window is a `UIWindow` made for the scene, with a `UIHostingController` as root. Its frame is the screen's.
- C6. With several window groups in `body`, the first in source order gives the window.
- C7. At launch, two adaptors, or a scene of a kind that has no implementation, end the process with a message. They never start
  an app without a window.
- C8. The running app and each custom scene on the selected window path mount their dynamic properties on persistent, distinct nodes sharing the hosting view's engine. State read in a body or the content factory invalidates its reader and owner. Invalidation of a node on this path reevaluates the path and refreshes the existing hosting controller's root content, preserving mounted state on the path and in the view hierarchy. State read only through a mounted child binding can invalidate the child directly (D4 and [ViewCore](ViewCore.md)). The target installs the same root locale as the mounted hosting view (ViewCore E5) from the first app and scene evaluation. These evaluation and environment choices for apps and scenes are not oracle observations.

Unit tests hold the target to the order above, C1 to C6 and C8. The launched-state tests write through child bindings and app and scene closures, read those values back, and check the updated content and rendered layer in the key window. The custom-scene test also checks independent state in two nested scenes and their mounted locale. They are no record of the oracle.

## Questions for the oracle

Each question names the answers a probe must tell apart. The recorded answers to Q1–Q7 are below.

In the probe host, without a launch

- Q1. `WindowGroup(makeContent:)` through a plain trailing closure, with a counter in the closure: calls after the initializer returned, and
  after further turns of the run loop: 0, 1 or more. For the deprecated form see "Declarations".
- Q2. An `App` value made by its `init()` and never run: how often `init()` of the app and its `body` have run after the value is made, after one
  read of `body` and after two: whether reading caches, and whether making the value evaluates `body`.
- Q3. An adaptor made outside an `App`, as a local value: how many delegate objects exist after its initializer (0 or 1), after the first
  read of `wrappedValue`, and after the second; whether both reads give one object; whether `UIApplication.shared.delegate` is
  still the host's. Reading may end the process: a probe for the initializer alone, another for the reads.
- Q4. The same as a property of an `App` value that is never run, read from inside `init()` and from `body`. Also two such values: one
  delegate object, or one each.
- Q5. Two adaptors, of one class and of two classes, in one probe each: where the run-time error of D9 comes, if it comes without a
  launch: at the initializer, at a read, or not at all.
- Q6. `SceneBuilder` with one group, with two, and through a `Group` and a scene of the app's own: that each is accepted and that the value of one
  scene comes back with its own type. A type that the builder makes itself is recorded only as equal or not equal to a public type.
- Q7. A window made for the host's scene with a `UIHostingController` as root and made key: the chain of subviews from the window to the hosting
  view, with the count, the frame, the background and the class where it is public; to be compared with the recorded tree above. Also
  `rootViewController`, `isKeyWindow`, and `windowScene === scene`. Use `EmptyView` or `Color.clear`, whose views exist on the target.

A second launch in one process

- Q8. `main()` of an `App` called in the probe host, which already has its application object: the process ends, or the call returns, or a
  window appears. If it does not end the process: the log of Q9 as far as it goes. The goal allows such a probe only in the first review round.
  Its answer says nothing about the order at an ordinary launch.

A launch of its own only

- Q9. The log of one launch: `init()` of the app, of the delegate and of the scene delegate, `body`, the content closure, the body of the root view, and the callbacks
  of steps 3 to 8, with the notifications of SL-Q15 among them. In particular: the delegate made during the app's `init()` or after it; `body`
  before or after step 4; the content evaluated before or after step 6 and step 8.
- Q10. In the same log, at each callback: whether `UIApplication.shared.delegate` is the adaptor's object, and whether `scene.delegate` is the app's scene
  delegate, or in each case an object of SwiftUI that passes the calls on; whether the scene has a window, a key window and a visible one;
  whether the `window` property of the app's scene delegate, if it has one, was set.
- Q11. The launch options in steps 3 and 4: nil, as SL-D8 says, or a dictionary. Whether `applicationDidBecomeActive(_:)` is called.
- Q12. The launch without a scene manifest in the Info.plist, and with one: the same log or not; without an adaptor: the class of the scene's delegate, nil or private.
- Q13. The class of the window's root controller: `UIHostingController` of the content, a subclass of it, or another.
- Q14. Two window groups: the first, the last, or both get a window.

## Advice to the probe author

- A probe that calls the delegate's methods itself shows its own order only. Do not write one for the order of the callbacks.
- The host is a UIKit app that has launched. Put back `UIApplication.shared.delegate` if a step changes it, hide each window and take
  its root controller away.
- Ask for Q3 to Q5 and Q8 in files of their own, since each may end the process. Of such an end record only that the process ended.
- `Text` and the stacks belong to areas that are not implemented. Content that is evaluated has to be `EmptyView`, `Color.clear` or a view of the
  probe made of them.
- Do not read `body` of a `WindowGroup`.

## Not probed

- Outside launch, registration of a different delegate class after the first delegate has already been read, then reading the new adaptor and the old adaptor. The target replaces the registered class and its cached instance.

- Q8: the probe host has already launched. A second entry-point invocation cannot be bounded to a run-loop turn or restore the host's launch state. It is outside the ordinary launch scope.
- Q9 to Q14: the log of an app of Nashi's own, launched by itself, as `harness/oracle-app-launch-log` in the backlog describes. The app:
  an `App` with an adaptor whose delegate logs its `init()` and the callbacks of the order above, names a scene delegate that logs the same way, and a `WindowGroup`
  whose root view logs its `body`. Q12 and Q14 each need a variant.
- The chain of views of Q7 for a window that SwiftUI makes itself, with content of one known view: the app-tree request of `oracle/README.md`, which records
  the key window of a single-file app.

## Ended the process

- Q5, `adaptor_distinct_classes`: reading the first adaptor's `wrappedValue` on an unlaunched `App` value with two adaptors of distinct `NSObject` delegate classes ended the oracle process. The diagnostic reported a failed cast from the second delegate class to the first. The documented precondition is one adaptor in an app (D9). The initializer-only case `adaptor_distinct_init` returned normally with the host delegate unchanged. The repaired probe reads only the second adaptor, twice, to observe the nearest other input. The same-class duplicate probe returned normally and recorded one shared object.

## Public probe answers

- The compile witness connects the `App` entry point, adaptor, window group and application and scene delegate signatures. It does not invoke the entry point or callbacks.
- The public host probes cover Q1 to Q7: the eager and escaping initializers, repeated app body reads, single and multiple scenes including a custom scene and group, adaptor construction and identity in local and app values, duplicate adaptor initialization and reads, and the hierarchy of a key window with a hosting controller. The duplicate cases have initializer-only witnesses to distinguish failures during construction from failures during reads.
- Q1: the escaping initializer and trailing closure call content zero times through subsequent turns; two factories remain independent. The eager initializer calls it once (`window_group_explicit_factory`, `window_group_trailing_closure`, `window_group_two_factories`, `window_group_eager_content`).
- Q2: creation evaluates no body; every explicit read evaluates it afresh (`app_body_reads`, `app_two_values`).
- Q3: a local adaptor constructs nothing until its first read, which constructs one delegate; subsequent reads return the same object and the host delegate stays unchanged (`adaptor_local_init`, `adaptor_local_reads`).
- Q4: app property initialization is also lazy; reads in init and body return one object. Two app values share that delegate (`adaptor_app_init`, `adaptor_app_reads`, `adaptor_two_apps`).
- Q5: duplicate registration without launch returns normally. Same-class adaptors share one object; the last of distinct classes is readable and stable (`adaptor_duplicate_init`, `adaptor_duplicate_class`, `adaptor_distinct_init`, `adaptor_distinct_classes`). The earlier failed cast is described above.
- Q6: one scene keeps its type through expression and block; a pair has a distinct type that matches the custom scene body. Group construction preserves its public type (`scene_builder_single`, `scene_builder_pair`, `group_scene`).
- Q7: `hosting_window_hierarchy` records the host scene's key window with a hosting root and the three-level subview chain described above.
