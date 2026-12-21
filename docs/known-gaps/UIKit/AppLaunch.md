<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/AppLaunch

What the area leaves out. The memo is `docs/spec/UIKit/AppLaunch.md`.

## Types transcribed in part

The area needs a few members of types that are larger than it. These types have `membersTranscribed` false in
`api-docs/UIKit.json`, and the entries stand under the area of the type, which has to complete them. None of these areas, nor
`UIKit/UIResponder`, has an item in the backlog on 2026-12-19. `UIViewController` is transcribed whole by
`UIKit/UIViewController`; its gaps are in `docs/known-gaps/UIKit/UIViewController.md`.

| Type | Entries made here | Left out |
|---|---|---|
| `UIApplication` | `shared`, `delegate`, `applicationState`, `State` (whole), `LaunchOptionsKey`, the two notifications | scenes, background tasks, opening URLs, event and action dispatch, icons, content size, idle timer, remote events, the other notifications and the message types, the deprecated members (`windows`, `keyWindow` and so on), the conformances |
| `UIApplication.LaunchOptionsKey` | the type, `init(rawValue:)`, `rawValue`, the conformances | the deprecated keys |
| `UIApplicationDelegate` | the two launch methods, `applicationDidBecomeActive(_:)`, `window`, `main()` | every other method |
| `UIScreen` | `main`, `bounds`, `scale`, `nativeBounds`, `nativeScale` | coordinate spaces, brightness, modes, overscan, EDR, latency, capture, notifications, `screens`, the conformances |
| `UIWindow` | the two frame initializers, `rootViewController`, `screen`, the key window members, `makeKeyAndVisible()`, inherited `isHidden` and `layoutSubviews()` | `init(windowScene:)`, `windowScene`, `windowLevel` with `Level`, coordinate conversion, `sendEvent(_:)`, the notifications and message types, layout guides, the conformances |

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

## Public probe gaps

- `application_reflected_class` records UIApplication on the oracle, while Nashi's Swift class
  reflects as UIKit.UIApplication (its Objective-C name is UIApplication).

The `UIKit/AppLaunchReentrantPresentation` conformance run reported 110 of 111 passing, with only the reflected-class gap above.
The interrupted first-appearance, superview movement and nested key-transfer cases now pass. The memo's
"Probe coverage" section describes additional root replacement, removal, transfer and window mutations
from lifecycle and key callbacks. Those probes await oracle observations and target verification.

The public application identity probe installs a delegate locally and restores the prior value.
This checks the delegate property in both probe hosts, not the installation of a delegate by an entry point.

The quarantine repair discards the unstable observation and narrows its replacement to first appearance
completion and root attachment after a bounded wait for both appearance callbacks. The public
`root_move_did_replace` probe retains the detailed callback order and hierarchy observation. The
replacement received its oracle golden in commit `c588ec5500`. Under §7.2 item 4 this requires
three exactly agreeing simulator runs. The area's quarantine entry was removed by the discard tool,
and neither quarantine list contains an AppLaunch entry after the oracle run.
