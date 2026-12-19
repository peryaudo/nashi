<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/TouchEvents

Spec memo for the delivery of one touch: finding the view under a point, the touch and event objects, the responder
chain, and the tap recognizer with its action. "Documented behavior" holds own-words summaries of the cited pages.
No oracle observation exists yet for this area; every question below is open until a golden is cited for it.

## Sources

Read 2026-12-19, one page at a time, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`.
`U` stands for `https://developer.apple.com/documentation/uikit`.

| Tag | Page |
|---|---|
| [Resp] | U/uiresponder |
| [next] | U/uiresponder/next |
| [touches] | U/uiresponder/touchesbegan(_:with:), /touchesmoved(_:with:), /touchesended(_:with:), /touchescancelled(_:with:) |
| [chain] | U/using-responders-and-the-responder-chain-to-handle-events |
| [handling] | U/handling-touches-in-your-view |
| [hit] | U/uiview/hittest(_:with:) |
| [inside] | U/uiview/point(inside:with:) |
| [enabled] | U/uiview/isuserinteractionenabled |
| [multi] | U/uiview/ismultipletouchenabled, U/uiview/isexclusivetouch |
| [viewRec] | U/uiview/gesturerecognizers, /addgesturerecognizer(_:), /removegesturerecognizer(_:), /gesturerecognizershouldbegin(_:) |
| [Touch] | U/uitouch, with the pages of the members listed in `api-docs`, /phase-swift.enum, /touchtype |
| [Event] | U/uievent, with the pages of the members listed in `api-docs`, /eventtype, /eventsubtype, /buttonmask-swift.struct |
| [Rec] | U/uigesturerecognizer, with the pages of the members listed in `api-docs` |
| [State] | U/uigesturerecognizer/state-swift.enum and its cases |
| [prevent] | U/uigesturerecognizer/canprevent(_:), /canbeprevented(by:) |
| [Tap] | U/uitapgesturerecognizer and its members |
| [tapGuide] | U/handling-tap-gestures |
| [gestures] | U/handling-uikit-gestures, U/coordinating-multiple-gesture-recognizers, U/preferring-one-gesture-over-another |
| [Del] | U/uigesturerecognizerdelegate and its methods |
| [appSend] | U/uiapplication/sendevent(_:), U/uiapplication/sendaction(_:to:from:for:) |
| [winSend] | U/uiwindow/sendevent(_:) |
| [coord] | https://developer.apple.com/documentation/xcuiautomation/xcuicoordinate and its /tap() |

## Scope

- The entries of `api-docs/UIKit.json` whose `compileProbe` is under `UIKit/TouchEvents`, and, entered by `UIKit/UIView` with
  compile probes there, the `UIView` members `hitTest(_:with:)`, `point(inside:with:)`, `isUserInteractionEnabled`,
  `gestureRecognizers`, `addGestureRecognizer(_:)`, `removeGestureRecognizer(_:)` and `gestureRecognizerShouldBegin(_:)`.
- `UITapGestureRecognizer` is owned by `UIKit/TouchEvents` and transcribed whole. The other entries stand under the area
  of their type (ADR-0186, decision 2), and their classes are transcribed in part.
- One finger, one window, no scene. What is left out is in `docs/known-gaps/UIKit/TouchEvents.md`.

## Declarations

- `UIResponder`, `UITouch`, `UIEvent`, `UIGestureRecognizer`, `UITapGestureRecognizer` and the delegate protocol are isolated
  to the main actor. Their nested enumerations and `ButtonMask` are not.
- No page gives the raw numbers of the nested enumerations, so they are declared without them: `init(rawValue:)` and
  `rawValue` are unimplemented until Q1 is recorded. After that they can be ordinary `Int` enumerations.
- `State.recognized` and `TouchType.stylus` are static properties, not cases. `recognized` is another name of `ended` [Rec];
  `stylus` is deprecated in favor of `pencil` [Touch].
- `UIEvent.touches(for:)` has three overloads, by view, window and recognizer. They share one name and are told apart by
  their declarations.
- The delegate's methods are optional, so the protocol is an Objective-C one. Two overloads share the Swift name
  `gestureRecognizer(_:shouldReceive:)`; their selectors, as the Objective-C variants of the pages give them, differ:
  `gestureRecognizer:shouldReceiveTouch:` and `gestureRecognizer:shouldReceiveEvent:`.
- `UIGestureRecognizer.delegate` is a weak property on its page. An unimplemented accessor pair cannot be marked weak, so
  the implementation adds the word together with the storage.
- `UIGestureRecognizer.state` is shown with a setter, which the text reserves for subclasses that import
  `UIKit.UIGestureRecognizerSubclass` [Rec]. The declaration follows the page. See Q2.
- `UITapGestureRecognizer` inherits its three initializers; its page lists none.
- `UITouch()` and `UIEvent()` have no page. They are `NSObject`'s initializer, inherited.

## Documented behavior

Hit-testing

- D1. `point(inside:with:)` takes a point in the receiver's own coordinates and tells whether it is in `bounds` [inside].
- D2. `hitTest(_:with:)` takes a point in the receiver's coordinates and returns the deepest, frontmost view of the receiver's
  subtree that contains it, the receiver included, or nil when the point is outside the receiver [hit].
- D3. It asks `point(inside:with:)` of the views it visits. A view that says no is skipped with its whole branch [hit]. So a
  subview that reaches beyond its superview is not hit there, even when the superview does not clip [hit], [chain].
- D4. A view is skipped when it is hidden, has user interaction off, or has an alpha below 0.01 [hit].
- D5. What the view draws does not matter: a transparent place is hit too [hit].
- D6. The event may be nil when an app calls either method itself [hit], [inside].
- D7. Both methods are there to be overridden; an override of `hitTest(_:with:)` can keep touches from subviews [hit].
- D8. `isUserInteractionEnabled` is true by default; some subclasses have another default [enabled].

Touch and event

- D9. One `UITouch` is made for a finger that comes down. It is the same object, updated, until the finger is lifted [chain],
  [handling]. The same `UIEvent` object too is used again within a sequence [Event].
- D10. A finger that comes down has the phase `began`; one that has changed place `moved`; one that stays `stationary`; a
  lifted one `ended`; one the system gave up `cancelled` [Touch], [handling].
- D11. `view` is the view the touch is delivered to. It stays the same when the finger leaves the view [chain]. Its page says it
  is nil once a recognizer has recognized the touch, since no view receives it then [Touch]. See Q12.
- D12. `window` is the window in which the touch began [Touch].
- D13. `location(in:)` and `previousLocation(in:)` convert to the coordinates of the view given; nil means the window's [Touch].
- D14. `tapCount` counts the taps in the same place within a predefined time [Touch]. The time is not given.
- D15. `timestamp` of touch and event is in seconds since the system started, on the scale of `ProcessInfo.systemUptime` [Touch], [Event].
- D16. `type` of a finger on the screen is `direct` [Touch].
- D17. `gestureRecognizers` of a touch are the recognizers that receive it; without any the page says an empty array [Touch].
- D18. A touch event has the type `touches` and the subtype `none` [Event]. `allTouches` has all its touches; `touches(for:)`
  those that belong to the view, the window or the recognizer [Event].

Delivery and the responder chain

- D19. The application's `sendEvent(_:)` hands an event to the window's `sendEvent(_:)`, which hands the touch to the view in
  which it occurred [appSend], [winSend]. An app may override either and calls super to go on [appSend].
- D20. The view found by hit-testing is the first responder of a touch event [chain]. It gets `touchesBegan`,
  `touchesMoved` when the touch changes, and `touchesEnded` or `touchesCancelled` [touches].
- D21. The default implementations of the four methods send the same message on to the next responder [touches].
- D22. A view gets one touch at a time unless `isMultipleTouchEnabled` is set [multi].
- D23. Cancellation comes when the app becomes inactive or when the view is taken out of its window [touches].
- D24. `next` of a plain `UIResponder` is nil. A view's is its view controller when it is that controller's view,
  otherwise its superview [next].
- D25. The controller's `next` is the superview of its view by the page of `next`; by the guide it is the window, when its view
  is the window's root view, or the controller that presented it [next], [chain]. The two do not agree when a view
  of the system stands between the root view and the window, as `docs/spec/UIKit/AppLaunch.md` (Q12) records. See Q5.
- D26. The window's `next` is its scene, the scene's is the application [next], [chain]. For a window without a scene no page gives an
  answer. See Q5.
- D27. The application's `next` is its delegate, if the delegate is a `UIResponder` that is not a view, a view controller or
  the application itself; otherwise nil [chain]. The page of `next` adds that the delegate must not already
  have been asked for this event [next].
- D28. `next` may be overridden, and the chain then goes where the override says [chain].

Sending actions

- D29. `sendAction(_:to:from:for:)` sends the action to the target, with the sender and the event as the arguments the selector
  takes: none, one or two. For a nil target the first responder is tried and then the chain from it. The result
  tells whether an object handled it [appSend].

Recognizers

- D30. A recognizer belongs to one view and gets the touches hit-tested to that view and to all its subviews. It is not
  in the responder chain [Rec], [viewRec].
- D31. A view holds its recognizers strongly. `gestureRecognizers` is nil at first, and an empty array after the last one
  was removed [viewRec].
- D32. The window gives a touch to the recognizers before it gives it to the view [Rec].
- D33. Defaults: `isEnabled` true, `cancelsTouchesInView` true, `delaysTouchesBegan` false, `delaysTouchesEnded` true [Rec].
- D34. With `cancelsTouchesInView`, a view whose touch was recognized gets `touchesCancelled` for what it was already given, and not
  the rest. Without it, or when nothing is recognized, the view gets the whole sequence [Rec].
- D35. With `delaysTouchesBegan` the view gets nothing of the `began` phase until the recognizer has failed, and nothing at
  all if it recognizes. With `delaysTouchesEnded` the `ended` phase waits for the recognizer: it becomes a cancellation
  on recognition and is delivered on failure [Rec].
- D36. A recognizer starts as `possible`. A discrete one goes to `recognized` (the same as `ended`) or to `failed` [Rec]. The
  action is sent at the next cycle of the run loop after the change of state, and the state goes back to `possible` [State].
- D37. Each target and action pair gets the message once. Adding a pair that is there is ignored [Rec]. `removeTarget`
  takes nil as "any" for either argument [Rec]. The action takes no argument or the recognizer [Rec].
- D38. `isEnabled` false: no touches; set during a recognition it cancels the recognition [Rec].
- D39. `require(toFail:)` holds a recognizer in `possible` until the other one fails; if the other one recognizes, it
  fails [Rec]. The two delegate methods about failure do the same, asked anew at each attempt [Del].
- D40. Delegate: `shouldReceive` with the event is asked once, before `shouldReceive` with the touch, which is asked
  before the recognizer gets the touch; false keeps it away. `gestureRecognizerShouldBegin(_:)` is asked when the
  recognizer is about to leave `possible`; false makes it fail. Simultaneous recognition is off unless one of the two delegates allows it [Del].
- D41. The view the recognizer is attached to is asked the same by its own `gestureRecognizerShouldBegin(_:)`, true by default [viewRec].
- D42. Of two recognizers on one view only one normally recognizes [gestures]. A tap recognizer never prevents another
  with a higher tap count [prevent].

Tap recognizer

- D43. `numberOfTapsRequired` and `numberOfTouchesRequired` are 1 by default [Tap].
- D44. A tap is a short touch whose finger does not move significantly. The action comes only after success [tapGuide]. How short, how
  far, and how long between two taps is not given. (The overview of [Tap] speaks of an action for each state; the guide, and the
  general rule for discrete recognizers of D36, speak of one. See Q13.)
- D45. `location(in:)` is the place of the first tap, for several fingers their middle [Tap]. nil means the window's coordinates [Rec].

## Injecting a tap

No public API makes a `UITouch` with a place and a phase inside the app, and a probe must not use any other (PROMPT.md
§2.3a). What is needed:

- On the oracle: a UI test that runs beside the host app and taps at a coordinate with `XCUICoordinate.tap()`, the public
  call for this [coord]. The host app has to tell it the point, in the window's coordinates, and to wait for it.
- On the target: the host's event injection (PROMPT.md §8 L7), entering at the place where a real event would: one touch
  with `began` and one with `ended` at the point, through `UIApplication.sendEvent(_:)`. It then passes through hit-testing,
  recognizers and the chain like any other, and no probe name or expected receiver is known to it.

Neither is there on 2026-12-19: `oracle/OracleHost` starts no UI test, and ProbeKit has no call for a tap. The questions are
split accordingly. "Without injection" can be probed at once; "with an injected tap" needs one ProbeKit call with the same
meaning on both sides.

## Unspecified: confirm with a probe

Each question names the answers a probe must tell apart. "Log" is an array of names appended by overrides in subclasses
written in the probe, with the values read inside each callback.

Without injection: values and types

- Q1. The raw value of every case of `UITouch.Phase`, `UITouch.TouchType`, `UIEvent.EventType`, `UIEvent.EventSubtype` and
  `UIGestureRecognizer.State`, and of `recognized` and `stylus`. No rule on the pages generates them; record each
  enumeration whole. `init(rawValue:)` for -1 and for the number after the largest: nil or a value without a name. The same for a
  number in a gap, if there is one. `ButtonMask`: the raw values of `primary`, `secondary`, `button(1)`, `button(2)` and
  `button(3)`; `button(0)` and `button(-1)` as independent dangerous probes.
- Q2. Whether `recognizer.state = .failed` compiles with only `import UIKit`. A compile probe of the getter passes either way, so the
  setter needs a probe of its own; its diagnostic settles whether the public declaration keeps the setter.
- Q3. A new `UITapGestureRecognizer()`, and one made with a target and an action: `state`, `view`, `isEnabled`, the three touch flags,
  `numberOfTapsRequired`, `numberOfTouchesRequired`, `buttonMaskRequired`, `numberOfTouches`, `name`, `delegate`, `location(in: nil)`.
  Whether `numberOfTapsRequired = 0` and `-1` are kept. `location(ofTouch: 0, in: nil)` without touches: an independent dangerous probe.
- Q4. `UITouch()` and `UIEvent()`: `phase`, `type`, `tapCount`, `timestamp`, `view`, `window`, `gestureRecognizers` (nil or empty),
  both locations; `type`, `subtype`, `timestamp`, `allTouches` (nil or empty), `touches(for:)`.

Without injection: hit-testing and chain

- Q5. The chain of `next` from a subview of a controller's view to the end, in a shown window without a scene: each public class by
  name and the others counted. In particular whether the controller's `next` is the window or the view between; whether the window's `next`
  is the application, nil or something else; and whether the application's `next` is a delegate that is a `UIResponder`, and one that is not.
  Also the `next` of a view without superview, of a controller whose view is not loaded (and whether asking loads it), of one
  whose view is loaded and not attached, and of a window that was never shown.
- Q6. `point(inside:with:)` on the edges: `bounds` from (0,0) sized (100,100) at (0,0), (100,0), (0,100), (100,100), (99.999,99.999) and
  (-0.001,0): whether the far edges are outside. The same with an origin of `bounds` that is not 0, with an empty `bounds`,
  and with a NaN coordinate.
- Q7. `hitTest(_:with:)` with nil: overlapping siblings (the last of `subviews`, and one raised by `layer.zPosition`); a nested
  subview; a subview outside its superview, with `clipsToBounds` off and on; a scaled and a rotated subview; a superview with a shifted `bounds`.
- Q8. D4 at its limits: alpha 0, 0.005, 0.0099, 0.01, 0.011 and 1, recorded each; a receiver that is itself hidden,
  disabled or transparent (nil, or itself); a disabled or hidden superview with a hittable subview; alpha 0.05 in a superview of alpha
  0.05, where the product is below the limit and neither factor is.
- Q9. The log of `point(inside:with:)` and `hitTest(_:with:)` over a tree of three siblings with children: the order (front to
  back), whether siblings behind the hit are asked, whether hidden ones are asked, how often each is, and the point each gets. Whether
  an override of `point(inside:)` that says true outside `bounds` makes the view hittable, and whether an override of `hitTest` in a
  subview that returns a view elsewhere is passed up unchanged.
- Q10. Forwarding: `touchesBegan(_:with:)` called directly on a subview, with an empty set and with `[UITouch()]`, event nil and
  `UIEvent()`: the log of its superview, the controller, the window, with the identity of set elements and event. Also the other three
  methods, and a `next` that is overridden. This separates one forwarded call at each step from a loop that skips one.
- Q11. `gestureRecognizers` nil, then one, then empty; the same recognizer added twice; added to a second view (moved, or in both); an assigned
  array and an assigned nil; `view` in each case; whether the view keeps the recognizer alive and the recognizer does not keep the view alive.
  Whether a recognizer holds its target strongly. Whether `delegate` becomes nil when the delegate is gone.
  `gestureRecognizerShouldBegin(_:)` called directly.
  `sendAction(_:to:from:for:)`: a target with each of the three selector forms, with the arguments it got; a target that does not
  implement the selector (false, or the process ended: independent dangerous probe); nil with no first responder.

With an injected tap

- Q12. The log of a tap on a plain view without recognizers, over the application's and window's `sendEvent(_:)` where the host allows a
  subclass, hit-testing with the event given or nil, `touchesBegan` and `touchesEnded`, then the forwarded calls. In each callback: `phase`, `tapCount`,
  `type`, `view`, `window`, both locations in the view and in nil, the count of `allTouches` and of each `touches(for:)`,
  `gestureRecognizers` (nil or empty), and whether touch and event are the same objects as before. Whether `touchesMoved` or a
  `stationary` touch appears. How often the window hit-tests for one tap. Timestamps: only their order, and that both lie between two
  readings of `systemUptime`.
- Q13. The log of a tap on a view with a tap recognizer: `shouldReceive` (event, then touch), `touchesBegan`, `gestureRecognizerShouldBegin` of
  delegate and view in their order, the action, `touchesCancelled`. How many action messages, with `state`, `location(in:)` and
  `numberOfTouches` in the action; `state` right after it and after a further turn of the run loop; whether the action comes before or after
  `touchesCancelled`, and whether `touch.view` is nil then.
- Q14. The same with `cancelsTouchesInView` false; with `delaysTouchesBegan` true; with `delaysTouchesEnded` false; with
  `isEnabled` false; with `gestureRecognizerShouldBegin` false in the delegate and, apart from that, in the view; with `shouldReceive` false. In each
  the calls the view gets, so that "delivered late" and "never delivered" can be told apart.
- Q15. A recognizer on the superview, tap on the subview: that it fires, with `view` the superview, and the subview gets
  the touches. Recognizers on both: which fires, and whether both do when a delegate allows it. Two single-tap recognizers on one view: which one.
- Q16. Who receives a tap: beside every view; on a subview outside its superview; on a disabled, a hidden and a transparent view with
  another view behind; on a view of a controller that overrides `touchesBegan`. With two windows, the one behind and the one in front, with and
  without a view that can be hit at the point.
- Q17. Two targets on one recognizer and one pair added twice: the order and number of messages. An action without argument. A target that
  adds or removes a target, removes the recognizer, or takes the view out of its window within the action. A view that takes itself out of its
  window in `touchesBegan`: whether `touchesCancelled` or `touchesEnded` follows, and whether the recognizer still fires.
- Q18. One tap with `numberOfTapsRequired` 2: no action, and how the view's `touchesEnded` comes. Single and double tap on one
  view with `require(toFail:)`, one tap: the single tap comes, and only after a wait. The length of the wait is a question of
  its own: bound it by a few run loop limits, record only which of them it stayed within.

## Not probed

Nothing has been asked of the oracle for this area, so there is no answer to state. The limits of D44 (greatest duration, greatest
movement, time between two taps) also need an injection with a chosen duration, distance and pause; a single `tap()` cannot
settle them. They stay open in the gaps file.

## Advice to the probe author

- Give every window a strong reference and hide it at the end. A shown window covers the host's; its state must not leak
  into the next probe.
- Points and frames in whole numbers, so that no rounding is needed; put views clear of the edges of the screen.
- Intermediate views of the system between root view and window are counted, not named.
- Keep "without injection" probes free of any injected tap, so they can be recorded and judged before the injection exists.
- Do not work around the missing injection by calling `touchesBegan` and reporting it as a tap; Q10 is about forwarding only.

## Probe coverage

The compile probes cover the TouchEvents entries in api-docs, including a separate
check of the state setter (Q2). Public value probes cover the enumeration domains,
button masks, detached touch and event objects, recognizer defaults and property
storage, hit-testing boundaries and traversal, responder links and direct touch
forwarding, recognizer attachment and ownership, and action dispatch.

Q12–Q18 still require the public tap-injection facility described above. The direct
forwarding probes exercise Q10 only and provide no evidence about physical touch
delivery. No oracle results have been recorded yet.

## Holdout coverage

The protected sources under `conformance/holdout/` sample point containment,
overlap ordering, transforms of coordinate origins, protruding descendants,
visibility and opacity eligibility, recognizer construction, required tap counts,
attachment and replacement, and direct responder forwarding. Each has a public
counterpart.
