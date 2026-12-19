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
| `UIWindow` | the two frame initializers, `rootViewController`, `screen`, the key window members, `makeKeyAndVisible()` | `init(windowScene:)`, `windowScene`, `windowLevel` with `Level`, coordinate conversion, `sendEvent(_:)`, the notifications and message types, layout guides, the conformances |
| `UIViewController` | the two initializers, `view`, `viewIfLoaded`, `isViewLoaded`, `loadView()`, `loadViewIfNeeded()`, `viewDidLoad()`, the appearing and layout callbacks, `NSCoding` | everything else, first `viewWillDisappear(_:)`, `viewDidDisappear(_:)`, containment, presentation, `nibName`, `nibBundle`, `title`, the safe area |

`UIResponder` stays without members, so the responder chain from the view over its controller to the window and the application
cannot be observed yet.

## Without a documentation page

- `UIViewController.init()`: https://developer.apple.com/documentation/uikit/uiviewcontroller/init() answers 404. It is declared as
  the override of `NSObject.init()`, which has an entry, and has none of its own.

## Not part of the area

- The attribute `@UIApplicationMain`, which belongs to the compiler. The area is about `@main` and a direct call.
- Nib files and storyboards: `init(nibName:bundle:)` with a name, a main nib, the delegate's `window` for a storyboard.
- Scenes (`UIKit/SceneLifecycle`).
- The default argument `= nil` the pages show for the launch options of the delegate's two launch methods, which a requirement written in Swift
  cannot have.

## Evidence that is not a probe

The order of the launch callbacks cannot be recorded by a probe, since the probe host is already launched. It needs the app-tree request,
whose result is no golden. The memo lists the questions (Q4, Q8, Q9).

## Public probe gaps

- `application_reflected_class` records UIApplication on the oracle, while Nashi's Swift class
  reflects as UIKit.UIApplication (its Objective-C name is UIApplication).

## Probe support work

The target conform run reported crashes from recording CoreGraphics rectangles directly in
`appearance_key`, `appearance_repeat_key`, `appearance_visible`, `appearance_visible_then_key`,
`controller_initializers`, `default_view_properties`, `root_custom_frame`, `root_default_frame`,
`root_zero_frame`, `screen_metrics`, `window_default`, `window_full_screen`, and
`window_offset_frame`. These need the explicit numeric rectangle components used by the UIView
probes. `application_identity` also requires the target host to run with an actual application
delegate, as the oracle host does.

The public application identity probe installs a delegate locally and restores the prior value.
This checks the delegate property in both probe hosts. Initial creation and installation of the
delegate by either app entry point still require the two standalone app-tree requests in the memo.
