<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/AppLaunch

Spec memo for the start of a minimal app that has no scenes: the entry point, the application object and
its delegate, the main screen, a window with a root view controller, and the loading and sizing of that
controller's view (PROMPT.md §7.6 step 2). Statements under "Documented behavior" are own-words summaries
of the cited pages. The public probe goldens record the answers listed below. Standalone launch evidence remains pending.

## Sources

Read 2026-12-19, one page at a time, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`.
`U` stands for `https://developer.apple.com/documentation/uikit`.

| Tag | Page |
|---|---|
| [Main] | U/uiapplicationmain(_:_:_:_:)-1yub7 |
| [App] | U/uiapplication, with /shared, /delegate |
| [state] | U/uiapplication/applicationstate, U/uiapplication/state and its cases |
| [keys] | U/uiapplication/launchoptionskey, /init(rawvalue:) |
| [didFinishNote] | U/uiapplication/didfinishlaunchingnotification |
| [activeNote] | U/uiapplication/didbecomeactivenotification |
| [Del] | U/uiapplicationdelegate |
| [will] | U/uiapplicationdelegate/application(_:willfinishlaunchingwithoptions:) |
| [did] | U/uiapplicationdelegate/application(_:didfinishlaunchingwithoptions:) |
| [active] | U/uiapplicationdelegate/applicationdidbecomeactive(_:) |
| [delWindow] | U/uiapplicationdelegate/window |
| [main()] | U/uiapplicationdelegate/main() |
| [seq] | U/about-the-app-launch-sequence |
| [respond] | U/responding-to-the-launch-of-your-app |
| [TN] | https://developer.apple.com/documentation/technotes/tn3187-migrating-to-the-uikit-scene-based-life-cycle |
| [Scr] | U/uiscreen, with /main, /bounds, /scale, /nativebounds, /nativescale |
| [Win] | U/uiwindow, with /init(), /init(frame:), /screen |
| [root] | U/uiwindow/rootviewcontroller |
| [key] | U/uiwindow/makekeyandvisible(), /makekey(), /becomekey(), /resignkey(), /iskeywindow, /canbecomekey |
| [VC] | U/uiviewcontroller |
| [nib] | U/uiviewcontroller/init(nibname:bundle:), /nibname, /init(coder:) |
| [view] | U/uiviewcontroller/view, /viewifloaded, /isviewloaded |
| [load] | U/uiviewcontroller/loadview(), /loadviewifneeded(), /viewdidload() |
| [appear] | U/uiviewcontroller/viewwillappear(_:), /viewisappearing(_:), /viewdidappear(_:) |
| [layout] | U/uiviewcontroller/viewwilllayoutsubviews(), /viewdidlayoutsubviews() |
| [display] | U/displaying-and-managing-views-with-a-view-controller |

## Scope

- The entries of `api-docs/UIKit.json` whose `compileProbe` is under `UIKit/AppLaunch`. Only
  `UIApplicationMain(_:_:_:_:)` has the area `UIKit/AppLaunch`. The rest stand under the area of the type
  that owns them: `UIKit/UIApplication`, `UIKit/UIApplicationDelegate`, `UIKit/UIScreen`, `UIKit/UIWindow` and
  `UIKit/UIViewController` (ADR-0186, decision 2). Their types are transcribed
  only in part; `docs/known-gaps/UIKit/AppLaunch.md` says what is left out.
- The app is sceneless: its Info.plist has no `UIApplicationSceneManifest`, and its delegate does not give a
  scene configuration. [TN] gives these two as the marks of an app that has not adopted scenes. The pinned
  iOS 26.2 is before the release for which [TN] announces that scenes become required.
- Appearance and layout callbacks are here only for the first showing of the root view controller. Disappearance,
  containment, presentation and insets are for `UIKit/UIViewController`, scenes for `UIKit/SceneLifecycle`.

## Declarations

- `UIApplicationDelegate`, like `UIApplication`, `UIScreen`, `UIWindow` and `UIViewController`, is isolated to
  the main actor. The two launch notifications' names are `nonisolated`. `UIApplicationMain` states no isolation.
- The delegate's methods and `window` are optional requirements, so the protocol is an Objective-C one, and a
  delegate that implements none of them is valid. The Objective-C selectors follow from the Swift names.
- The pages show `= nil` for the launch options of both launch methods. A requirement declared in Swift cannot have a
  default argument, so the declarations leave it out: an app that implements the methods is not affected, a
  call that leaves the argument out does not compile.
- `LaunchOptionsKey` wraps a string. The key has to bridge to `NSString` for the dictionary to appear in an
  Objective-C method; that conformance is a requirement of the language (`_ObjectiveCBridgeable`), not an
  entry of its own.
- `UIViewController()` has no page (404). It is `NSObject`'s `init()`; the class overrides it as a convenience
  initializer, since `init(nibName:bundle:)` is the designated one [nib].
- `UIWindow.init()` and `init(frame:)` have pages of their own [Win] and are inherited from `UIView`.
- `UIApplication.delegate` is `unowned(unsafe)` on its page: the property keeps no reference.

## Documented behavior

Entry point

- D1. `UIApplicationMain` makes the application object from the class named by its third argument, or from
  `UIApplication` for nil; makes the delegate from the class named by the fourth and sets it as the
  application's `delegate`; sets up the main run loop and begins to process events [Main].
- D2. It never returns, whatever its return type says [Main].
- D3. With nil for the delegate's class the delegate is expected from the main nib file [Main]. Where the third
  argument names a subclass of `UIApplication`, the same name may be given as the delegate: the one instance then
  receives the delegate's messages [Main].
- D4. The protocol supplies a static `main()`, so that a delegate class marked `@main` is the entry point of the
  app. The system calls it, an app does not, and there is one entry point [main()]. `main()` leads to
  `UIApplicationMain`, which makes the application object and the delegate [seq].
- D5. There is one application object per app, `UIApplication.shared`, made by `UIApplicationMain` [App].

Launch callbacks

- D6. Order: the delegate is made; `application(_:willFinishLaunchingWithOptions:)`; state restoration;
  `application(_:didFinishLaunchingWithOptions:)`; then the interface is shown; later the delegate hears that the app
  became active [seq], [did].
- D7. The notification `didFinishLaunchingNotification` is posted shortly after
  `application(_:didFinishLaunchingWithOptions:)` returns [did]. For an ordinary launch it has no `userInfo`; the posting
  object is the app [didFinishNote].
- D8. `applicationDidBecomeActive(_:)` is called in an app without scenes, and `didBecomeActiveNotification` is posted
  after it; with scenes only the notification comes [active]. The method is deprecated from iOS 26.0.
- D9. A sceneless app is inactive at launch [state], in particular during the `will` method [will].
- D10. For a direct launch the options "may be empty"; with scenes they are nil [will], [did]. See Q4.
- D11. The methods' results matter only for a URL or an activity the app was opened with [will], [did].
- D12. `makeKeyAndVisible()` during the launch methods does not put the window on the screen at once; UIKit waits for
  the `did` method to finish [will]. See Q9 for what this means for the callbacks and the properties.
- D13. `window` of the delegate is for the storyboard named in the Info.plist [delWindow]. The minimal app has none
  and holds its window itself.

Screen

- D14. `UIScreen.main` is the screen of the device. It is deprecated from iOS 26.0 in favor of the screen of
  the window's scene, and still available [Scr].
- D15. `bounds` is in points, in the current orientation; `nativeBounds` is in pixels, always for portrait; `scale`
  is the factor from points to pixels (1, 2 or 3 by the kind of display); `nativeScale` is the factor of the physical
  screen [Scr]. No page read gives the numbers of the pinned device; see Q1.

Window

- D16. A window has no look of its own; its content is the view of its root view controller [Win].
- D17. `rootViewController` is nil at first. Assigning a controller installs its view as the content of the window,
  and the view then follows the window's size. Views that were in the window are removed first [root].
- D18. `makeKeyAndVisible()` shows the window, in front of the others of its level or lower, and makes it key. Setting
  `isHidden` to false only shows it [key].
- D19. `makeKey()` makes the window key and leaves its visibility; the window that was key resigns [key].
- D20. From iOS 15 a window is key in its scene [key]. `canBecomeKey` is true unless overridden.
- D21. `becomeKey()` and `resignKey()` are called by the system, never by an app, and do nothing by default [key].
- D22. `screen` is the device's main screen unless another is assigned [Win].

View controller

- D23. `view` is nil until it is needed. Reading it then calls `loadView()` and returns the result.
  `isViewLoaded` and `viewIfLoaded` tell whether it is there without loading it; `loadViewIfNeeded()` loads it if it is
  not [view], [load].
- D24. `loadView()` without a nib file makes a plain `UIView` and assigns it to `view`. An override makes the
  view itself, assigns it, and does not call super [load].
- D25. `viewDidLoad()` is called after the view is in memory, however it was made [load].
- D26. A nib file is not loaded at the initializer, but at the first use of `view` [nib]. The minimal app has no nib;
  a controller that names one is outside this area and stays `nashiUnimplemented`.
- D27. The view of a window's root view controller is sized to fill the window [VC].
- D28. The order of a first showing: `viewWillAppear(_:)`; the view enters the hierarchy; its traits and its geometry
  are brought up to date; `viewIsAppearing(_:)`; `viewWillLayoutSubviews()`; the layout; `viewDidLayoutSubviews()`;
  the views are displayed; `viewDidAppear(_:)` [display].
- D29. `viewIsAppearing(_:)` comes once per showing, after the superview laid the view out, so the view has its final
  geometry there but not yet in `viewWillAppear(_:)` [appear]. The argument tells whether the view is shown with an
  animation.
- D30. The two layout callbacks frame each layout pass of the view and can come more than once [display], [layout].
  Their default implementations do nothing.

## Unspecified: confirm with a probe

Each question names the answers a probe must tell apart. "Log" means an array of names appended by overrides in subclasses
written in the probe, with the values read inside each callback.

Screen

- Q1. The numbers of the pinned device: `bounds`, `scale`, `nativeBounds`, `nativeScale`, each recorded whole. Also whether
  `nativeBounds.size` is `bounds.size` times `scale`, and whether `nativeScale` equals `scale`.
- Q2. Whether `UIScreen.main` gives the same object at each read, and whether a new `UIWindow(frame:)` has it as `screen`.

Application object, read from inside a running app

- Q3. The raw values of `UIApplication.State`: `active`, `inactive`, `background`, and `init(rawValue:)` for -1 and 3. The page
  gives no numbers; see the public oracle observations for the raw values.
- Q4. For a direct launch: the launch options nil or an empty dictionary, in the `will` and in the `did` method.
- Q5. `NSStringFromClass` and `type(of:)` of `UIApplication.shared`; whether `shared` is the object passed to the delegate's
  methods; whether `shared.delegate` is already set in the delegate's `init()`.
- Q6. `LaunchOptionsKey(rawValue:)`: the string comes back unchanged, also when empty; equality and hash follow the
  string; a dictionary with these keys bridges to one with `NSString` keys and back.
- Q7. The `rawValue` of the two notification names. These are data of their own: record each name.

Launch order (needs an app of its own; see "Advice to the probe author")

- Q8. The whole log of one launch: delegate `init()`, `will`, `did`, the notification of D7, `applicationDidBecomeActive(_:)` and the
  notification of D8, interleaved with the root controller's log, with `applicationState` at each entry. In particular whether
  the notification of D7 comes before the controller's `viewDidAppear(_:)`, and which of `viewDidAppear(_:)` and
  `applicationDidBecomeActive(_:)` is first.
- Q9. Inside the `did` method, directly after `makeKeyAndVisible()`: is `isHidden` false, is `isKeyWindow` true, is the controller's
  view loaded, is it in the window, and which of the callbacks of D28 came before `makeKeyAndVisible()` returned, against after the
  method returned.

Window, in the running host

- Q10. A new `UIWindow(frame:)`: `isHidden`, `isKeyWindow`, `canBecomeKey`, `rootViewController`, and the frame, for
  `UIScreen.main.bounds` and for a smaller frame with an origin that is not 0. `UIWindow()`: a zero frame or the screen's.
- Q11. Whether assigning `rootViewController` to a hidden window loads the view at once, puts it into the window at once, or waits
  until the window is shown.
- Q12. The hierarchy after `makeKeyAndVisible()`: the chain of superviews from the controller's view to the window, with each class
  that is public and the count of the others; the count of `window.subviews`; what becomes of it in a window that is only shown.
- Q13. The size of the controller's view: for a view made by the default `loadView()`, before it is in a window and after; for a
  `loadView()` that gives a view with another frame, with an origin that is not 0, and with the size 0; after the window's
  `frame` is changed; and for a window smaller than the screen.
- Q14. `autoresizingMask` and `backgroundColor` of the view of the default `loadView()`.
- Q15. The log of a first showing by `makeKeyAndVisible()` and by `isHidden = false`: which callbacks come before the call
  returns and which after a turn of the run loop; the argument of the three appearance callbacks; `view.window`, `view.superview` and
  `view.frame` in each; how often each layout callback comes.
- Q16. `makeKeyAndVisible()` called twice; `isHidden = false` followed by `makeKey()`: does any appearance callback repeat.
- Q17. Replacing the root controller of a shown window by another, by nil, and by itself: what remains in the window and whether the
  old view is removed before or after the new one is loaded. (The disappearance callbacks are for `UIKit/UIViewController`.)
- Q18. A plain subview added to the window before the root controller is set: removed, as D17 says, or kept, for a hidden and for a
  shown window.
- Q19. Two windows, the second made key: the order of `resignKey()` on the first and `becomeKey()` on the second, and
  `isKeyWindow` of both, read inside each and after. `makeKey()` on a hidden window. `makeKeyAndVisible()` on a window whose
  `canBecomeKey` is false. `isKeyWindow` after the key window is hidden.

View controller, in no window

- Q20. The log and the values of the first read of `view`: `isViewLoaded` and `viewIfLoaded` before, inside `loadView()` before and
  after the assignment, inside `viewDidLoad()`, and after. A second read must not call `loadView()` again.
- Q21. Whether reading `isViewLoaded` and `viewIfLoaded` leaves the view unloaded; whether `loadViewIfNeeded()` gives the same log
  as reading `view`, and nothing on a second call.
- Q22. Assigning `view` from outside before it was loaded: is `loadView()` skipped, does `viewDidLoad()` come, and when.
- Q23. Assigning nil to a loaded `view`, then reading it: loaded again with a second `viewDidLoad()`, or not.
- Q24. `loadView()` called directly: is `viewDidLoad()` called, and by the next read of `view`.
- Q25. A `loadView()` that reads `view` before assigning it, and one that returns without assigning it. The first is a recursion
  and may end the process: an independent dangerous probe each. If one ends the process, the memo records only that.
- Q26. `UIViewController()` and `init(nibName: nil, bundle: nil)`: the same values, and which of the two initializers of a subclass
  that overrides both are called by `UIViewController()`.

## Public oracle observations

The following answers are from the public goldens in `conformance/goldens/UIKit/AppLaunch`.

- Q1–Q2: `screen_metrics` gives portrait bounds (0, 0, 402, 874), scale 3,
  native bounds (0, 0, 1206, 2622) and native scale 3. The fresh golden with numeric rectangle
  components and Double scale records confirms these same values and both scale comparisons.
  `screen_identity` confirms singleton identity and the window's screen.
- Q3: `state_raw_values` gives 0, 1 and 2, and preserves -1 and 3 as raw values.
- Q5: `application_identity` gives a singleton with a delegate and Objective-C class UIApplication.
  `application_reflected_class` records UIApplication as the reflected class.
  The repaired probe installs its own delegate in both hosts and restores the previous delegate.
  Its fresh golden records sameShared, hasDelegate and sameDelegate as true. Creation and
  installation by the entry point still need standalone launch evidence.
- Q6–Q7: `launch_key_strings` confirms unchanged strings including empty, equality, hashing and lookup;
  `launch_key_bridge` confirms dictionary round trip. `launch_notification_names` gives
  UIApplicationDidFinishLaunchingNotification and UIApplicationDidBecomeActiveNotification.
- Q10–Q11: `window_default`, `window_full_screen`, `window_offset_frame` show the default frame is the
  screen, explicit frames are retained, windows begin hidden, non-key, eligible and rootless.
  `root_assignment_hidden` shows hidden assignment neither loads nor attaches the root.
- Q12: `root_key_hierarchy` and `root_visible_hierarchy` show one window child, then another intermediate
  view, then the root view, attached in both cases. Only the first window is key.
- Q13–Q14: `root_default_frame`, `root_custom_frame`, `root_zero_frame` show the root's initial frame
  is preserved until showing, then fills the window and follows its resized dimensions.
  `default_view_properties` gives the screen frame, flexible width and height (18), and nil background.
- Q15–Q16: `appearance_key`, `appearance_visible`, `appearance_repeat_key`,
  `appearance_visible_then_key` show synchronous load, didLoad, willAppear, followed at a run-loop
  turn by isAppearing, willLayout, didLayout, didAppear. The frame already fills the window and
  the view has a superview in willAppear but has no window until later. All appearance arguments
  are false. Repeated key requests do not repeat callbacks.
- Q17–Q18: `root_reassign`, `root_remove`, `root_replace`, `root_replacement_order` show same-root
  assignment preserves the hierarchy, removing or replacing detaches the old root before loading
  the replacement, and the window retains one child even after removal. Contrary to D17,
  `root_removes_hidden_subview` and `root_removes_visible_subview` show existing ordinary subviews remain.
- Q19: `key_transfer` shows the new key state is installed before resign and become callbacks,
  in that order, and hiding the key window resigns it. `key_hidden_window` confirms hidden windows
  can become key. `key_ineligible_window` confirms ineligible windows can show without becoming key.
- Q20–Q21: `first_view_read`, `inspect_unloaded_view`, `load_if_needed_twice` confirm lazy loading
  happens once and inspection does not load.
- Q22–Q24: `assign_unloaded_view` and `direct_load_view` show assignment and direct load do not
  call didLoad, including on later access, contrary to the general wording of D25.
  `clear_loaded_view` shows a nil assignment permits a fresh lazy load and didLoad.
- Q25: `recursive_view_read` shows two load calls in a bounded nested access; `load_without_assignment`
  shows a nil result, still unloaded, with load and didLoad called.
- Q26: `controller_initializers` shows both initializers call the subclass designated initializer
  once and produce an initially unloaded controller with a screen-sized view upon access.

## Advice to the probe author

- The probe host `oracle/OracleHost` is itself a sceneless app: its Info.plist has no scene manifest, and probes start
  from the run loop after its `did` method. So a probe cannot call `UIApplicationMain` or `main()`, and cannot see a launch. It
  can read `UIApplication.shared`, make windows and controllers, and run the main run loop for a bounded time.
- For those two functions, the compile probes assign them to a variable of their type without calling them. For `main()`, a delegate
  class in the probe, not marked `@main`.
- Q4, Q8 and Q9 need an app of their own. The `app-tree` request (`oracle/README.md`, "App tree") builds a one-file app, with
  `@main` or with top-level code, and gives back the tree of its key window. An app can put its log into that tree as structure, for
  example one subview per event whose frame encodes the event's number and the state, added after the app became active. Such a
  result is not a golden; until a place for it is settled, it is evidence to be cited by its source and request.
- Give every window a strong reference, hide it at the end of the probe and set its root controller to nil, so that the next probe does
  not find it key. Read `isKeyWindow` only of the probe's own windows.
- Do not record `applicationState` of the host: whether the host is already active when a probe runs is a matter of time.
- Frames of the full screen belong to the device. Record them with `as: .geometry`, and prefer a window of an explicit frame where the
  question is not about the screen.
- For snapshots, classes between the window and the controller's view may be private; §7.1 replaces their names.

## Not probed

- A launch for a URL, an activity, a notification or a shortcut, and the launch options it brings: the app-tree request only launches
  directly. A launch with a URL would settle it.
- A main nib file, `UIMainStoryboardFile`, and a nil delegate class without either.
- A principal class that is also the delegate (D3): an app-tree app that names one subclass of `UIApplication` for both.
- A delegate or principal class name that does not exist: the same app with such a name; it may end the process.
- Rotation, other devices, a second screen, and assigning `screen`.
- A window hidden and shown again after its root appeared, or hidden before the deferred appearance
  callbacks. Record the appearance log and hierarchy after each visibility transition.
- Replacing the controller from inside its own load or appearance callback, and changing a loaded
  root's view while it is installed. Record the final hierarchy and callback order.
- `init(coder:)` and `encode(with:)` of a view controller: archiving a plain controller and reading it back.

## Probe coverage

The public probes cover screen metrics and identity, application identity, state raw values and
invalid integers, launch option keys and notification names, window construction, hidden root
installation, first showing and repeated showing, controller view sizing and hierarchy, key
transfers, replacement and removal of the root, the lazy-load state transitions, manual assignment,
clearing, direct loading, reentrant loading with one nested access, and returning from load without
assignment. Compile probes cover the entries indexed to this area. The host's application state
and its launch options are not sampled in the running probe process.

The holdout samples the public behaviors of window construction, hidden root installation, root
replacement, showing and hierarchy, first appearance callbacks, view resizing, first access, resetting and assigning the
controller view, and string keys, with other inputs.

Q4, Q5 (delegate creation and callback identity), Q8 and Q9 require standalone oracle launches.
The target unit test `UIKitAppLaunchTests.testBothApplicationEntryPoints` now compiles and runs
both entry points, verifies the documented delegate and notification sequence, checks the
appearance sequence and root hierarchy, and requires both activation and appearance to complete.
It does not impose an ordering between the two sequences. The oracle app-tree experiment is
pending and its results must be recorded separately from the probe goldens. The target also has
a regression test for replacement during loading and appearance and for hiding during appearance;
these checks prevent completing stale presentation work, with no claim of additional oracle answers.

A one-file source for the app-tree experiment follows. Each marker's x coordinate is its event
number, its y coordinate is its position in the log, its width is one plus the application state
raw value, and its height is one plus the event-specific flags. A bounded log keeps the experiment
small even if UIKit performs repeated layout passes. The markers are plain views.

```swift
// SPDX-License-Identifier: Apache-2.0
import UIKit

@MainActor
final class LaunchLog {
    static let shared = LaunchLog()
    private var frames: [CGRect] = []
    weak var container: UIView?

    func append(_ event: Int, flags: Int = 0) {
        guard frames.count < 32 else { return }
        let frame = CGRect(x: CGFloat(event), y: CGFloat(frames.count * 2),
                           width: CGFloat(UIApplication.shared.applicationState.rawValue + 1),
                           height: CGFloat(flags + 1))
        frames.append(frame)
        container?.addSubview(UIView(frame: frame))
    }

    func install(in container: UIView) {
        self.container = container
        for frame in frames {
            container.addSubview(UIView(frame: frame))
        }
    }
}

final class LaunchController: UIViewController {
    override func loadView() {
        LaunchLog.shared.append(4)
        view = UIView(frame: .zero)
        let markers = UIView(frame: CGRect(x: 10, y: 20, width: 100, height: 100))
        view.addSubview(markers)
        LaunchLog.shared.install(in: markers)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        LaunchLog.shared.append(5)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        LaunchLog.shared.append(6, flags: animated ? 1 : 0)
    }

    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        LaunchLog.shared.append(7, flags: animated ? 1 : 0)
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        LaunchLog.shared.append(8)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        LaunchLog.shared.append(9)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        LaunchLog.shared.append(10, flags: animated ? 1 : 0)
    }
}

@main
final class LaunchDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    override init() {
        super.init()
        LaunchLog.shared.append(1, flags: UIApplication.shared.delegate == nil ? 0 : 1)
        NotificationCenter.default.addObserver(
            self, selector: #selector(finished(_:)),
            name: UIApplication.didFinishLaunchingNotification, object: nil)
        NotificationCenter.default.addObserver(
            self, selector: #selector(active(_:)),
            name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    private func flags(_ app: UIApplication, _ options: [UIApplication.LaunchOptionsKey: Any]?) -> Int {
        let optionStatus = options == nil ? 0 : (options!.isEmpty ? 1 : 2)
        return optionStatus + (app === UIApplication.shared ? 4 : 0)
            + (app.delegate === self ? 8 : 0)
    }

    func application(_ app: UIApplication, willFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        LaunchLog.shared.append(2, flags: flags(app, options))
        return true
    }

    func application(_ app: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        LaunchLog.shared.append(3, flags: flags(app, options))
        let controller = LaunchController()
        let window = UIWindow(frame: UIScreen.main.bounds)
        self.window = window
        window.rootViewController = controller
        window.makeKeyAndVisible()
        let flags = (window.isHidden ? 1 : 0) + (window.isKeyWindow ? 2 : 0)
            + (controller.isViewLoaded ? 4 : 0)
            + (controller.viewIfLoaded?.window === window ? 8 : 0)
        LaunchLog.shared.append(11, flags: flags)
        return true
    }

    @objc private func finished(_ note: Notification) {
        let flags = (note.userInfo == nil ? 0 : 1)
            + ((note.object as? UIApplication) === UIApplication.shared ? 2 : 0)
        LaunchLog.shared.append(12, flags: flags)
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        let flags = (application === UIApplication.shared ? 1 : 0)
            + (application.delegate === self ? 2 : 0)
        LaunchLog.shared.append(13, flags: flags)
    }

    @objc private func active(_ note: Notification) {
        LaunchLog.shared.append(14)
    }
}
```

Run this source once with the `@main` attribute. For a second app-tree request, remove that
attribute and append the following top-level entry point to the otherwise identical source:

```swift
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil,
                  NSStringFromClass(LaunchDelegate.self))
```

Decode the rows of both returned trees in their recorded order. Events 1, 2 and 3 give delegate
initialization and launch options (flags 0, 1 and 2 for nil, empty and nonempty, plus 4 for shared
application identity and 8 for delegate identity in the two launch methods). Events 4 through 10
give loading, appearance and layout. Event 11 records the immediate result of making the window
key and visible. Events 12 through 14 give the launch notification, activation callback and
activation notification. The marker width records application state throughout. Run both sources
in fresh app containers and retain the two request IDs, source hashes and decoded logs as
public oracle evidence in this memo. The app-tree capture starts once the first key window exists,
so the presence of events 10, 12, 13 and 14 must be verified before treating a log as complete.
If capture precedes any of those events, the capture facility needs a completion condition for
this experiment before Q8 can be settled. The ordinary area-probe request cannot perform either
standalone launch.

## Target standalone observations

The two target entry points were run using the marker source above with a Linux-only capture
at the end of `LaunchLog.append`. Once events 10, 12, 13 and 14 were present, capture checked
that the marker container was in a window and its children's frames matched the recorded
frames, printed the decoded rows, and exited. Each process was bounded to ten seconds.
Both runs exited successfully and printed the same rows (event, application state raw value,
flags), in this order:

| Event | State | Flags |
|---:|---:|---:|
| 1 | 1 | 0 |
| 2 | 1 | 12 |
| 3 | 1 | 12 |
| 4 | 1 | 0 |
| 5 | 1 | 0 |
| 6 | 1 | 0 |
| 11 | 1 | 14 |
| 12 | 1 | 2 |
| 7 | 1 | 0 |
| 8 | 1 | 0 |
| 9 | 1 | 0 |
| 10 | 1 | 0 |
| 13 | 0 | 3 |
| 14 | 0 | 0 |

These are target results only. The flow still needs to capture and decode both standalone
oracle logs before deciding whether the ordering, state and flags match.

## Outstanding oracle comparison

The flow needs two separate app-tree requests for the standalone observations above. Materialize
the first Swift block in "Probe coverage" as `launch-at-main.swift` and the same block with
`@main` removed and the top-level entry point appended as `launch-direct.swift`. From the item
worktree the flow requests each source using the existing app-tree interface:

```sh
harness/oracle-request --kind app-tree --app-source launch-at-main.swift
harness/oracle-request --kind app-tree --app-source launch-direct.swift
```

For each successful result, locate the marker container in the root controller view by its
frame (10, 20, 100, 100). Its direct children's frames are in container coordinates. Read
them in increasing y order, requiring y to start at zero and increase by two. Decode each
frame [x, y, width, height] into the row (x, width minus one, height minus one).
Compare the full ordered list independently to the target table. The required observations are:

- Q4: flags modulo four in rows 2 and 3, distinguishing nil, empty and nonempty launch options.
- Q5: delegate installation in row 1, shared and delegate identity in rows 2, 3 and 13.
- Q8: order of rows 1 through 14, including any repeated layout events, and application
  state at every event.
- Q9: the four window and controller flags in row 11, with the position of that row
  relative to the appearance callbacks.

Retain both request IDs and source hashes with their decoded lists and record each comparison
against the target. The existing ordinary area goldens cannot settle this task because their
host has already launched. These requests must complete through the flow, since the probe
author does not request the oracle. A successful app-tree result that lacks the appearance or
activation events is incomplete evidence for the launch sequence.
