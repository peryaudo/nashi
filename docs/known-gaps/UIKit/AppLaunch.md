<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/AppLaunch

What the area leaves out. The memo is `docs/spec/UIKit/AppLaunch.md`.

## Types transcribed in part

The area needs a few members of types that are larger than it. These types have `membersTranscribed` false in
`api-docs/UIKit.json`, and the entries stand under the area of the type, which has to complete them. Of these areas only
`UIKit/UIViewController` is in the backlog on 2026-12-19; the other four and `UIKit/UIResponder` have no item.

| Type | Entries made here | Left out |
|---|---|---|
| `UIApplication` | `shared`, `delegate`, `applicationState`, `State` (whole), `LaunchOptionsKey`, the two notifications | scenes, background tasks, opening URLs, event and action dispatch, icons, content size, idle timer, remote events, the other notifications and the message types, the deprecated members (`windows`, `keyWindow` and so on), the conformances |
| `UIApplication.LaunchOptionsKey` | the type, `init(rawValue:)`, `rawValue`, the conformances | the deprecated keys |
| `UIApplicationDelegate` | the two launch methods, `applicationDidBecomeActive(_:)`, `window`, `main()` | every other method |
| `UIScreen` | `main`, `bounds`, `scale`, `nativeBounds`, `nativeScale` | coordinate spaces, brightness, modes, overscan, EDR, latency, capture, notifications, `screens`, the conformances |
| `UIWindow` | the two frame initializers, `rootViewController`, `screen`, the key window members, `makeKeyAndVisible()`, inherited `isHidden` and `layoutSubviews()` | `init(windowScene:)`, `windowScene`, `windowLevel` with `Level`, coordinate conversion, `sendEvent(_:)`, the notifications and message types, layout guides, the conformances |
| `UIViewController` | the three initializers, `view`, `viewIfLoaded`, `isViewLoaded`, `loadView()`, `loadViewIfNeeded()`, `viewDidLoad()`, the appearing and layout callbacks, `NSCoding` | everything else, first `viewWillDisappear(_:)`, `viewDidDisappear(_:)`, containment, presentation, `nibName`, `nibBundle`, `title`, the safe area |

The members of `UIResponder` for touches and the responder chain, `sendEvent(_:)` of the application and the window, and
`sendAction(_:to:from:for:)` are specified by `UIKit/TouchEvents`.

## Without a documentation page

- `UIViewController.init()`: https://developer.apple.com/documentation/uikit/uiviewcontroller/init() answers 404. It is declared as
  the override of `NSObject.init()`. Its inventory entry cites the superclass's documented initializer and its compile probe checks `UIViewController()`.

## Not part of the area

- The attribute `@UIApplicationMain`, which belongs to the compiler. The area is about `@main` and a direct call.
- Nib files and storyboards: `init(nibName:bundle:)` with a name, a main nib, the delegate's `window` for a storyboard.
- Scenes (`UIKit/SceneLifecycle`).
- General autoresizing: the default controller view reports its initial flexible width and
  height mask, while the public mask setter and `autoresizesSubviews` are unimplemented.
  Root views follow the window through its root layout.
- The default argument `= nil` the pages show for the launch options of the delegate's two launch methods, which a requirement written in Swift
  cannot have.

## Not verified against the oracle: a standalone launch

The probes run in a host app that has already launched, so none of them sees a launch, by `UIApplicationMain` or by the
`@main` delegate. The following have no oracle record and must not be reported as matching:

- The launch options passed to the `will` and the `did` method. The pages name nil only for an app with scenes, so the
  target is to pass an empty dictionary for a direct launch.
- The creation of the application and the delegate by the entry point, whether `UIApplication.shared.delegate` is set
  in the delegate's `init()`, and the identity of the application object passed to the delegate's methods.
- The interleaving of the delegate's callbacks, the two notifications, the controller's loading, appearance and
  layout callbacks, and the activation, with `applicationState` at each. The documentation orders the delegate's callbacks and
  notifications among themselves, and the appearance callbacks among themselves, but not the two against each other.
- The state of the window and its controller inside the `did` method, directly after `makeKeyAndVisible()`: `isHidden`,
  `isKeyWindow`, and whether the view is loaded and attached.

"Standalone launch" in the memo says which points the documentation settles and which are the target's choice. The
unit tests of both entry points check the target against the documentation only. This area asks for no probe or oracle
request for these points.

## Changes from inside a presentation, key or appearance callback

A window, its key state or its root controller changed from inside its own callbacks may stay a gap of this area. The probes and goldens
stay unchanged and may fail; `fix UIKit/AppLaunchReentrantPresentation` in the backlog takes them, and no further
probe is added here. The memo gives the full order under Q16, Q17 and Q19.

| Probe | The oracle records | Target result |
|---|---|---|
| `appearance_hide_in_will` | Every first-appearance callback once, finished while hidden; the window ends hidden and key; a second showing adds no callback | Fails: the window is not key on return or after the interrupted appearance settles. |
| `appearance_hide_in_is_appearing` | The same callbacks; the window ends hidden and not key | Passes. |
| `root_move_will_replace` | Both controllers finish appearing and both views stay attached, in two window children; the replacement is the root | Fails: original detaches instead of receiving willAppear, is neither attached nor parented on return, and the settled log has 13 rather than 17 events. |
| `root_move_did_replace` | Same as will-replace | Fails: the original receives didDetach before the replacement loads, and the returned log ends with mutation.end instead of original.willAppear. |
| `root_move_will_clear` | The root is nil, but the original finishes appearing and its view stays attached; two window children | Fails: the original receives willDetach instead of willAppear, is neither attached nor parented on return, and the settled log has 6 rather than 10 events. |
| `root_move_did_clear` | Same as will-clear | Fails: didDetach arrives before mutation.end, the original is neither attached nor parented on return, and the settled log has 6 rather than 10 events. |
| `root_move_will_hide`, `root_move_did_hide` | The original finishes appearing and stays attached; the window ends hidden and key | Both fail: the window is not key on return or after settling. |
| `key_transfer_reentrant_resign` | The third window ends key; the second still gets `becomeKey()` last, while not key | Fails: the returned and settled logs each contain 8 rather than 10 events and state observations. The outer transfer omits the second's become callback. |

`appearance_hide_after_show` hides the window after `makeKeyAndVisible()` has returned. It passes with the first
appearance completing while hidden and no repeated callbacks on the second showing.

## Public probe gaps

- `application_reflected_class` records UIApplication on the oracle, while Nashi's Swift class
  reflects as UIKit.UIApplication (its Objective-C name is UIApplication).

The repaired public geometry, scale and delegate probes, both additional hidden-root probes, the three inherited-member
compile probes and `root_full_screen_frame` pass on the target. The AppLaunch conformance run after the appearance
correction reported 102 of 111 passing, with the eight callback gaps that fail in the table and the reflected-class gap above.

The public application identity probe installs a delegate locally and restores the prior value.
This checks the delegate property in both probe hosts, not the installation of a delegate by an entry point.

The public conformance run for `UIKit/AppLaunchQuarantined` again reported 102 of 111 passing, with the same
nine failures named above. The callback failures await `UIKit/AppLaunchReentrantPresentation`.

The quarantine repair discards the unstable observation and narrows its replacement to first appearance
completion and root attachment after a bounded wait for both appearance callbacks. The public
`root_move_did_replace` probe retains the detailed callback order and hierarchy observation. The
replacement received its oracle golden in commit `c588ec5500`. Under §7.2 item 4 this requires
three exactly agreeing simulator runs. The area's quarantine entry was removed by the discard tool,
and neither quarantine list contains an AppLaunch entry after the oracle run. The remaining public
callback gaps listed above are independent of this quarantine repair.
