<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/AppLaunch

Spec memo for the start of a minimal app that has no scenes: the entry point, the application object and
its delegate, the main screen, a window with a root view controller, and the loading and sizing of that
controller's view (PROMPT.md §7.6 step 2). Statements under "Documented behavior" are own-words summaries
of the cited pages. The public probe goldens record the answers listed
below. What only an app's own launch shows is not verified against the oracle; see "Standalone launch".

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
| [hidden] | U/uiview/ishidden |
| [subviewLayout] | U/uiview/layoutsubviews() |
| [objectInit] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/init() |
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
- `UIViewController()` has no page (404). It is `NSObject`'s `init()` [objectInit]; the class overrides it as a convenience
  initializer, since `init(nibName:bundle:)` is the designated one [nib]. The inventory entry uses the inherited documentation
  URL. The `controller_initializers` oracle observation confirms the zero-argument call and its designated initializer path.
- `UIWindow.init()` and `init(frame:)` have pages of their own [Win] and are inherited from `UIView`.
- `UIWindow.isHidden` and `UIWindow.layoutSubviews()` use the inherited `UIView` signatures [hidden], [subviewLayout].
  Inventory entries under `UIKit/UIWindow` cite those superclass pages and have receiver-specific compile probes in AppLaunch.
  The visibility and root sizing probes cover their effects during window presentation and layout.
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
- D10. The launch options are a dictionary of the reasons for the launch. Both pages allow it to have no entries when
  the app was launched directly, and name nil only for an app that supports scenes [will], [did]. So in this
  area, sceneless and launched directly, both methods get an empty dictionary and not nil. See Q4.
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
- Q4 (standalone launch only). For a direct launch: the launch options nil or an empty dictionary, in the `will` and in the `did` method.
- Q5. `NSStringFromClass` and `type(of:)` of `UIApplication.shared`. Standalone launch only: whether `shared` is the object
  passed to the delegate's methods; whether `shared.delegate` is already set in the delegate's `init()`.
- Q6. `LaunchOptionsKey(rawValue:)`: the string comes back unchanged, also when empty; equality and hash follow the
  string; a dictionary with these keys bridges to one with `NSString` keys and back.
- Q7. The `rawValue` of the two notification names. These are data of their own: record each name.

Launch order (standalone launch only; see "Standalone launch")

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
  until the window is shown. Also whether a view assigned beforehand is attached or resized by hidden root assignment,
  and whether replacing an unloaded root while hidden loads either controller.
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
  For an interrupted first presentation, hide the window directly after `makeKeyAndVisible()` returns, from
  `viewWillAppear(_:)`, or from `viewIsAppearing(_:)`, then show it again. Record the ordered load, appearance and
  layout callbacks, visibility and attachment before and after driving the run loop, whether the loaded view is reused,
  and the final hierarchy. This distinguishes a resumed appearance from a restarted or abandoned one.
- Q17. Replacing the root controller of a shown window by another, by nil, and by itself: what remains in the window and whether the
  old view is removed before or after the new one is loaded. (The disappearance callbacks are for `UIKit/UIViewController`.)
  During the root view's first attachment, separately replace the root, clear it, or hide the window from
  `willMove(toSuperview:)` and `didMoveToSuperview()`. Record the movement callback and nested mutation in the ordered
  callback log for both controllers, root identity, load state, visibility, attachment and final hierarchy. This distinguishes
  continuation of the original presentation from cancellation and installation of the replacement.
- Q18. A plain subview added to the window before the root controller is set: removed, as D17 says, or kept, for a hidden and for a
  shown window.
- Q19. Two windows, the second made key: the order of `resignKey()` on the first and `becomeKey()` on the second, and
  `isKeyWindow` of both, read inside each and after. `makeKey()` on a hidden window. `makeKeyAndVisible()` on a window whose
  `canBecomeKey` is false. `isKeyWindow` after the key window is hidden.
  With three visible windows, transfer key status from the first to the second and have the first's `resignKey()` make
  the third key once. Record the entry and exit of each key callback, including the nested `makeKey()` call, the three
  `isKeyWindow` values at every entry and exit, and final key status. The log distinguishes completion of the original
  transfer from the nested transfer superseding it.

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
  installation by the entry point are not observed.
- Q6–Q7: `launch_key_strings` confirms unchanged strings including empty, equality, hashing and lookup;
  `launch_key_bridge` confirms dictionary round trip. `launch_notification_names` gives
  UIApplicationDidFinishLaunchingNotification and UIApplicationDidBecomeActiveNotification.
- The compile goldens `compile_UIViewController_init`, `compile_UIWindow_isHidden` and
  `compile_UIWindow_layoutSubviews` confirm that the inherited members can be used on the corresponding classes.
- Q10–Q11: `window_default`, `window_full_screen`, `window_offset_frame` show the default frame is the
  screen, explicit frames are retained, windows begin hidden, non-key, eligible and rootless.
  `root_assignment_hidden` shows hidden assignment neither loads nor attaches the root.
  `root_assignment_preloaded` shows an already loaded view stays loaded and retains its identity and frame,
  with no superview or window and no window subviews. `root_replacement_hidden` shows that replacing an
  unloaded root while hidden leaves both controllers unloaded, with the new root selected and no window subviews.
- Q12: `root_key_hierarchy` and `root_visible_hierarchy` show one window child, then another intermediate
  view, then the root view, attached in both cases. Only the first window is key.
- Q13–Q14: `root_default_frame`, `root_custom_frame`, `root_zero_frame` show the root's initial frame
  is preserved until showing, then fills the window and follows its resized dimensions.
  `root_full_screen_frame` records both the window bounds and the attached root frame as (0, 0, 402, 874).
  `default_view_properties` gives the screen frame, flexible width and height (18), and nil background.
- Q15–Q16: `appearance_key`, `appearance_visible`, `appearance_repeat_key`,
  `appearance_visible_then_key` show synchronous load, didLoad, willAppear, followed at a run-loop
  turn by isAppearing, willLayout, didLayout, didAppear. The frame already fills the window and
  the view has a superview in willAppear but has no window until later. All appearance arguments
  are false. Repeated key requests do not repeat callbacks.
- Q16, hidden after `makeKeyAndVisible()` has returned: `appearance_hide_after_show` shows the hiding stops nothing.
  At the next run-loop turn isAppearing, willLayout, didLayout and didAppear come although the window is
  hidden. The window is then not key, and its root view stays loaded and attached. Showing it again adds no callback,
  neither before the call returns nor after the run loop has run; the window is key again and the view is the same object.
  So the first appearance is completed while hidden, not abandoned, and not restarted by the second showing.
- Q16, hidden from a callback: `appearance_hide_in_will` and `appearance_hide_in_is_appearing` show the same: each
  callback comes once in the order of an undisturbed showing, and the second showing adds none. In both the view is attached to the
  hidden window. After hiding in willAppear the window is hidden and key; after hiding in isAppearing it is
  hidden and not key.
- Q17–Q18: `root_reassign`, `root_remove`, `root_replace`, `root_replacement_order` show same-root
  assignment preserves the hierarchy, removing or replacing detaches the old root before loading
  the replacement, and the window retains one child even after removal. Contrary to D17,
  `root_removes_hidden_subview` and `root_removes_visible_subview` show existing ordinary subviews remain.
- Q17, changes during the root view's first attachment: the answers are the same from `willMove(toSuperview:)`
  (`root_move_will_*`) and from `didMoveToSuperview()` (`root_move_did_*`), apart from the movement callback's own name. In all six
  the presentation of the original controller goes on: its willAppear comes after the change, and isAppearing,
  willLayout, didLayout and didAppear follow at the run loop, once each.
  - `..._replace`: the replacement loads and gets didLoad and willAppear inside the assignment, before the original's
    willAppear. At the run loop the replacement's isAppearing, willLayout and didLayout come first, then the original's three, then
    the replacement's didAppear, then the original's. The replacement is the root, but both views stay attached: the window has
    two children, the original's chain first.
  - `..._clear`: the root is nil, yet the original's view stays attached and appears. The window again has two
    children; the second chain ends without a root view.
  - `..._hide`: the original stays root and attached, with one window child. The window ends hidden and key.
- Q19: `key_transfer` shows the new key state is installed before resign and become callbacks,
  in that order, and hiding the key window resigns it. `key_hidden_window` confirms hidden windows
  can become key. `key_ineligible_window` confirms ineligible windows can show without becoming key.
  `key_transfer_reentrant_resign` shows that a nested transfer does not cancel the outer one's callbacks. The second window is
  already key when the first's `resignKey()` is entered. The nested `makeKey()` on the third then gives
  the second's resign and the third's become. After the first's resign returns, the second still gets
  `becomeKey()`, with its `isKeyWindow` false. The third stays key, also after the run loop has run.
- Q17, mutation inside loading (`root_load_clear`, `root_load_replace`, `root_did_load_clear`,
  `root_did_load_replace`): the original finishes loading but never appears. Its empty window child
  stays before the new root's child, which is empty for clearing. For replacement, the new view
  attaches and receives willAppear within the mutation, then receives a second pair of attachment
  callbacks before the outer showing returns. It receives only one appearance sequence.
- Q17, mutation inside willAppear (`root_will_appear_clear`, `root_will_appear_replace`): the original
  remains attached and finishes appearing, alongside the replacement if any, with two window children.
  The replacement's layout and didAppear precede their counterparts on the original. This extends the
  movement-callback result above to willAppear itself.
- Q17, mutation during layout (`root_is_appearing_clear`, `root_is_appearing_replace`,
  `root_will_layout_clear`, `root_will_layout_replace`, `root_did_layout_clear`, `root_did_layout_replace`):
  the original gets willDisappear and detaches immediately, while its outstanding layout callbacks
  still run. It gets didDisappear instead of didAppear. The replacement loads, attaches and starts
  appearing within the assignment, lays out after the original's outstanding layout callbacks, and
  completes appearance after the original's didDisappear. Taking the returned snapshot drives these
  layout callbacks before the bounded run-loop wait. `root_did_appear_clear` and `root_did_appear_replace`
  show the corresponding removal or replacement inside didAppear, with didDisappear deferred until
  after the mutation returns (and after the replacement lays out, if any).
- Q17, transfer to another window (`root_will_move_transfer_hidden`, `root_did_move_transfer_hidden`,
  `root_will_appear_transfer_hidden`, `root_is_appearing_transfer_hidden`, `root_did_appear_transfer_hidden`):
  both windows retain the same controller as root, its view remains in the source, and the appearance
  completes once. With an already visible destination (`root_will_move_transfer_visible`,
  `root_did_move_transfer_visible`, `root_will_appear_transfer_visible`, `root_is_appearing_transfer_visible`,
  `root_did_appear_transfer_visible`), both windows still select the original as root. The destination receives the view
  through another pair of attachment callbacks and there is no detachment or disappearance callback.
  During willMove the outer attachment resumes and the final view is in the source, despite the root
  property also being in the destination. In the other four cases the view ends in the destination. During
  the first appearance the already-started callback sequence completes once; transfer during didAppear
  starts an additional appearance sequence in the destination.
- Q16/Q19, nested window changes (`will_appear_*_nested`, `is_appearing_*_nested`,
  `did_appear_*_nested`, `become_key_*_nested`, `resign_key_*_nested`): the outer makeKeyAndVisible
  shows and attaches the root before requesting key status. A nested key request in willAppear can
  precede that outer request, which still runs. The nested layout and didAppear callbacks complete
  for both windows; layout can be driven by the hierarchy snapshot, and didAppear follows later.
  Hiding the newly key window during the previous window's resign callback transfers key status back
  to the first visible window (`resign_key_hide_other_nested`); the second still receives becomeKey
  when the original request resumes. The nested repeat-show and same-key requests do not duplicate
  a callback when the requested visibility or key state is already in effect.
- Q17, root changes from the key callbacks. `root_become_key_replace` shows the original getting isAppearing and
  willDisappear inside the assignment and leaving the window, and the replacement loading and getting willAppear there;
  didDisappear comes after the run loop. In `root_resign_key_clear` it also comes after the run loop, following the
  other window's `becomeKey()`. In `root_resign_key_transfer_visible` the destination takes the view and the
  appearance completes once there.
- Q17, transfer from loading and layout callbacks to a visible window. From `loadView()` and `viewDidLoad()`
  (`root_load_transfer_visible`, `root_did_load_transfer_visible`) the view ends in the first window; from the layout
  callbacks (`root_will_layout_transfer_visible`, `root_did_layout_transfer_visible`) it ends in the destination.
  A transfer from `viewDidLayoutSubviews()` brings a second willLayout and didLayout before didAppear.
- Q17, changes from the disappearance callbacks. A root assigned from `viewWillDisappear(_:)` gets a chain of
  containers of its own beside the one of the outer assignment, and clearing there leaves an empty chain beside it
  (`root_will_disappear_replace`, `root_will_disappear_clear`). Hiding the window there leaves it without children,
  the new root unloaded and the old one getting didDisappear after the run loop (`root_will_disappear_hide_self`).
  Assigning the outgoing controller to a visible window there (`root_will_disappear_transfer_visible`,
  `root_will_disappear_return_visible`) gives it willAppear; the outer assignment then removes its view, and after the
  new root's layout it gets isAppearing and didAppear, with no layout callbacks and no didDisappear.
  From `viewDidDisappear(_:)`, moving the new root before its didAppear (`root_did_disappear_transfer_visible`) brings
  no second willAppear or isAppearing: layout and didAppear complete in the destination.
- Q16/Q19, window changes from loading and layout callbacks
  (`{load,did_load,will_layout,did_layout}_*_nested`): the interrupted presentation still completes with didAppear.
- Q17, clearing an appeared root outside every callback (`root_outside_clear_shown`, `root_outside_clear_hidden`):
  willDisappear and the detachment come before the setter returns and didDisappear after the run loop. Hiding the
  window first brings no callback and keeps the view attached; clearing the root then leaves the window without
  children.
- Q17, replacing an appeared root of a hidden window (`root_outside_replace_hidden`): the old root gets
  willDisappear and leaves the window at once and didDisappear after the run loop; the window has no children and the
  replacement is not loaded until the window is shown. Showing it with `isHidden = false` loads the replacement,
  runs its first appearance and makes the window key again.
- Q19, showing again a window hidden while key (`key_reshow_after_second_hidden`): it becomes key and gets
  `becomeKey()` inside `isHidden = false`, also when a second window was made key and hidden in between.
- Q17, clearing the root from the incoming controller's callbacks (`root_incoming_{load,did_load,will_appear}_clear`):
  the outgoing controller still gets didDisappear after the run loop. Cleared from viewWillAppear, the incoming one
  still gets its layout callbacks, then the outgoing didDisappear, then its own didAppear.
- Q17, a replacement cleared before the run loop (`root_will_appear_replace_clear_returned`, `..._nested`): the original,
  replaced during its willAppear, stays attached and still gets its layout callbacks and didAppear; the replacement
  gets didDisappear between them.
- Q12, views a callback adds to the window (`root_*_add_subview`): one added from `loadView()` or `viewDidLoad()` is
  below the root's containers, one added from `viewWillAppear(_:)` is above them.
- Q17, clearing after a replacement during which `viewWillDisappear(_:)` assigned a third root
  (`root_will_disappear_replace_clear_returned`): the third still gets its layout callbacks and didAppear, before the
  didDisappear of the original and of the replacement.
- Q12, a sublayer the app added to `window.layer` (`root_show_window_sublayer_order`,
  `root_replace_window_sublayer_order`): the root's containers are above it, after a first showing and after a
  replacement made with the sublayer on top.
- Q17, a window taking another's outgoing root (`root_will_disappear_take_outgoing_visible`): the new replacement
  lays out first; then the taking window's old root gets didDisappear, the taken one isAppearing and didAppear without
  layout callbacks, and the replacement didAppear. The same probe's first showing of two windows in one turn shows the
  window shown second laying out first, while didAppear follows showing order.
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
- Q4, Q8, Q9 and the launch part of Q5 cannot be seen from such a probe. They are gaps of this area: write no probe
  for them and ask for no oracle request.
- Give every window a strong reference, hide it at the end of the probe and set its root controller to nil, so that the next probe does
  not find it key. Read `isKeyWindow` only of the probe's own windows.
- Do not record `applicationState` of the host: whether the host is already active when a probe runs is a matter of time.
- Frames of the full screen belong to the device. Record them with `as: .geometry`, and prefer a window of an explicit frame where the
  question is not about the screen.
- For snapshots, classes between the window and the controller's view may be private; §7.1 replaces their names.

## Not probed

- A launch for a URL, an activity, a notification or a shortcut, and the launch options it brings. A standalone app
  launched with a URL would settle the first.
- A main nib file, `UIMainStoryboardFile`, and a nil delegate class without either.
- A principal class that is also the delegate (D3): a standalone app that names one subclass of `UIApplication` for both.
- A delegate or principal class name that does not exist: the same app with such a name; it may end the process.
- Rotation, other devices, a second screen, and assigning `screen`.
- A window never made key, shown while no window of the app is key. The target leaves it not key. A probe would need
  to know that the probe host has no key window then.
- The layout order of two windows whose roots appear in one turn when showing order, creation order and key status
  differ from each other. The target lays out the window shown later first. A probe would show the later-created window
  first, with the earlier one made key or not, and record both controllers' callbacks without a snapshot before the run
  loop.
- Changing a loaded root's view while it is installed. Record the final hierarchy and callback order.
- `init(coder:)` and `encode(with:)` of a view controller: archiving a plain controller and reading it back.

## Probe coverage

The public probes cover screen metrics and identity, application identity, state raw values and
invalid integers, launch option keys and notification names, window construction, hidden root
installation, first showing and repeated showing, controller view sizing and hierarchy, key
transfers, replacement and removal of the root, the lazy-load state transitions, manual assignment,
clearing, direct loading, reentrant loading with one nested access, and returning from load without
assignment. The additional hidden-window probes cover attachment and geometry after assignment of a preloaded
controller, and load state after replacement of an unloaded controller. `root_full_screen_frame` also records the root view
geometry and attachment when the window is constructed from `UIScreen.main.bounds` in the running host. Compile probes cover the entries indexed to this area. The host's application state
and its launch options are not sampled in the running probe process.

The additional public probes record interrupted first presentation (`appearance_hide_after_show`,
`appearance_hide_in_will`, `appearance_hide_in_is_appearing`), root mutation from both superview movement callbacks
(`root_move_will_replace`, `root_move_will_clear`, `root_move_will_hide`, `root_move_did_replace`,
`root_move_did_clear`, `root_move_did_hide`), and a nested key-window transfer (`key_transfer_reentrant_resign`).
The appearance and movement probes record immediate and run-loop-settled state, followed by a structural snapshot
after the callback logs have been recorded, since taking a snapshot can itself drive layout. These earlier probes
do not record disappearance callbacks. Their oracle answers are under Q16, Q17 and Q19 above. All these probes passed
in the first `UIKit/AppLaunchReentrantPresentation` conformance run. Further callback mutations
are covered by the following new probes, with oracle answers under Q16, Q17 and Q19 above.

- Root replacement and removal are separate cases at each of `loadView`, `viewDidLoad`, `viewWillAppear`,
  `viewIsAppearing`, `viewWillLayoutSubviews`, `viewDidLayoutSubviews` and `viewDidAppear`. The load callback
  assigns the controller's view before mutating the root, so inspecting state does not force a recursive load.
- Root transfer assigns the original controller to a second window from either superview attachment callback
  or any of the three first-appearance callbacks. The destination is already visible or still hidden in
  separate cases. Its initial root is nil.
- Window mutations from `becomeKey()`, `resignKey()` and each of the three first-appearance callbacks
  include showing the other hidden window, hiding the first window or the already visible other window,
  making the other window key, making it key and visible, and repeating `makeKeyAndVisible()` on the first.
  There is also a nested transfer back to the resigning window using `makeKey()`. Each callback's mutation
  fires only once to bound recursion. In the resign cases the first window is previously shown, and the
  second is made key to trigger the callback.

The new probes record ordered callbacks including disappearance, superview movement, and, for window
mutations, key callbacks. Each event records visibility, key state, root identity, attachment to each
window, load state and parentage. Mutation entry and exit and the return from the outer call have their
own observations. The returned hierarchy snapshot may drive layout, so the return values are recorded
first and the subsequent callback log is recorded separately before the run loop advances. Settled
state and hierarchy are recorded after the bounded run-loop interval.

The holdout samples the public behaviors of window construction, hidden root installation, root
replacement, showing and hierarchy, first appearance callbacks, view resizing, first access, resetting and assigning the
controller view, and string keys, with other inputs. Hidden root installation also samples the preloaded controller case.
Interrupted first appearance, root mutation from a movement callback, and nested key transfer are sampled with other window sizes.
The new root mutation, transfer, and window mutation cases are also sampled with different window frames.

The probes for the remaining callback changes, answered above, each make their change once and record the
ordered controller, key and superview callbacks with root identity, visibility, key state and attachment,
the child counts and view chains at mutation entry and exit, at return and after the run loop, and take
hierarchy snapshots only after the run loop, so that a snapshot does not drive the layout that triggers a change.

- `root_become_key_*`, `root_resign_key_*`: replacing the root, clearing it, and assigning it to a second window
  that is hidden or visible, from `becomeKey()` and `resignKey()`.
- `root_{load,did_load,will_layout,did_layout}_transfer_{hidden,visible}`: moving the root from loading and
  layout callbacks.
- `{load,did_load,will_layout,did_layout}_{hide_self,show_other,key_other,repeat_show_key}_nested`: window
  changes from the same callbacks.
- `root_{will,did}_disappear_*`, reached by replacing the root of a shown window: replacing the new root,
  clearing it, assigning the new root or the outgoing controller to a hidden or visible second window, hiding
  this window, and showing or keying the other one.

The holdout samples some of these cases with other window frames.

`root_outside_clear_shown` and `root_outside_clear_hidden` set the appeared root to nil outside every callback,
in a shown window and after hiding it, with their answers under Q17. The holdout samples these cases with other
window frames.

`root_outside_replace_hidden` assigns another controller, outside every callback, to a window hidden after its root
completed its appearance. It records both controllers' and views' callbacks, load state, attachment and the window's
child count when the setter returns, after the run loop, and after the window is shown again, with its answers under
Q17. The holdout samples this case with another window frame.

`key_reshow_after_second_hidden` hides a key window, makes a second window key and visible, hides that one, and shows
the first again with `isHidden = false`. It records both windows' `isKeyWindow` after each step and the order of
`resignKey()` and `becomeKey()`, with its answers under Q19. The holdout samples this case with other window frames.

The following probes have their answers under Q17. Each records the callbacks, root identity, load state, attachment, child count and the positions of the view chains
in `window.subviews` when the outer call returns and after the run loop.

- `root_incoming_{load,did_load,will_appear}_clear`: a shown root is replaced and the incoming controller clears
  the root from its own callback. They separate when the outgoing controller gets `viewDidDisappear(_:)`.
- `root_will_appear_replace_clear_returned`, `root_will_appear_replace_clear_nested`: the root is replaced from
  `viewWillAppear(_:)` and the replacement cleared before the run loop advances, after the outer call returns or
  in the same callback. They separate whether the original still gets `viewDidAppear(_:)`.
- `root_{load,did_load,will_appear}_add_subview` and `root_incoming_{load,did_load,will_appear}_add_subview`: the
  callback adds a view to the window, in a first showing or in a replacement on a shown window. They separate where
  the root's containers sit relative to that view.

The holdout samples some of these cases with other window frames.

`root_will_disappear_replace_clear_returned` replaces a shown root, assigns a third controller from the outgoing
root's `viewWillDisappear(_:)`, and sets the root to nil after the outer assignment returns, before the run loop
advances. It records all three controllers' callbacks, with its answer under Q17. The holdout samples this case with
another window frame.

`root_show_window_sublayer_order` and `root_replace_window_sublayer_order` add a sublayer to `window.layer` before a
first showing or a replacement on a shown window. `root_will_disappear_take_outgoing_visible` has the second of two
visible windows replace its root Y by Z while Y's `viewWillDisappear(_:)` makes Y the root of the first. Their answers
are under Q12 and Q17. The holdout samples these cases with other window frames.

`layout_order_two_key_shows` and `layout_order_key_then_visible` show the later-created of two windows first and the
earlier one second in the same turn, the second by `makeKeyAndVisible()` or by `isHidden = false`. They record both
roots' appearance and layout callbacks after the run loop, with no snapshot, to separate showing order from creation
order and key status. They have no oracle answer yet; until then the target's order there is not verified. The holdout
samples one of these cases with other window frames.

## Standalone launch

Probes run in a host that has already launched, so the points here have no golden. They are not verified against the
oracle and no statement below says that the target matches it. `docs/known-gaps/UIKit/AppLaunch.md` names them.
This area asks for no probe or oracle request for these standalone-launch points.

Where the documentation speaks, the target has to follow it:

| Point | Rule |
|---|---|
| Making of the application and the delegate, and setting `delegate` | D1, D4, D5; the delegate exists before the `will` method, D6 |
| Launch options of `will` and `did` (Q4) | an empty dictionary in both, D10 |
| Order of the delegate's callbacks and the launch notification | `will`, `did`, then the notification after `did` has returned, D6, D7 |
| `userInfo` and `object` of the launch notification | no `userInfo`, the application object, D7 |
| Activation | `applicationDidBecomeActive(_:)`, then its notification, both after `did` has returned, D6, D8 |
| `applicationState` in the `will` method | inactive, D9 |
| Window shown in the `did` method | on the screen only after the method has finished, D12 |
| Order of the appearance and layout callbacks among themselves | D28 |

The pages read do not say the following. The target's answer is a choice, not a specification:

- Q5: whether `shared.delegate` is already set while the delegate's `init()` runs.
- Q8: how the launch notification and the activation callbacks interleave with the controller's loading, appearance and
  layout callbacks, and the state at each entry other than that of D9.
- Q9: `isHidden`, `isKeyWindow`, and the loading and attachment of the root view directly after `makeKeyAndVisible()`
  in the `did` method, and which appearance callbacks have come by then. In the running host `makeKeyAndVisible()` loads the
  view and calls `viewWillAppear(_:)` before it returns, and the rest follow at a turn of the run loop (Q15); that a
  launch does the same is an assumption.

The unit test `UIKitAppLaunchTests.testBothApplicationEntryPoints` starts an app by each of the two entry points and
checks the documented order on the target, including a non-nil empty dictionary in both launch methods. It also checks
the target's choice to make the window key and unhidden and attach and size the root view synchronously in the `did`
method. Appearance completion takes place on the run loop. The test imposes no order between activation and appearance.
These assertions describe target behavior; the standalone oracle gaps remain as listed above.
