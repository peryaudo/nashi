<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/TouchEvents

Spec memo for the delivery of one touch: finding the view under a point, the touch and event objects, the responder
chain, and the tap recognizer with its action. "Documented behavior" holds own-words summaries of the cited pages.
Oracle observations for public calls that ended the process are recorded below. Other questions are open until a golden is cited for them.
The area has two halves (ADR-0261, amendment of 2026-12-19): what a probe in the host app
can observe, judged by probes; and the delivery of an injected tap, built after the documentation and shown by unit tests only.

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

## Delivery of an injected tap (target only)

No public API makes a `UITouch` with a place and a phase inside the app, and a probe must not use any other (PROMPT.md
§2.3a). On the oracle a real tap comes only from outside the app, from a UI test with `XCUICoordinate.tap()` [coord]. So no probe
of this area delivers a touch, and none may claim to. `UIKit/TouchDeliveryOnOracle` makes the comparison later, with an app of our own.

On the target the host's event injection (PROMPT.md §8 L7) makes one touch, `began` and then `ended` at one point in the
window's coordinates, and enters where a real event would, at `UIApplication.sendEvent(_:)`. From there it passes through hit-testing,
recognizers and the chain. The injection knows nothing of the expected receiver, and it is not public API of UIKit.

Unit tests written after the documentation show the following, and say in their text that they are not oracle results:

- T1. The event reaches the application's `sendEvent(_:)`, then the window's, then the view of `hitTest(_:with:)` (D19, D20). The window is asked
  with the event. Where no subview can be hit at the point, the view is the window itself.
- T2. That view gets `touchesBegan` and then `touchesEnded`, with a set of the one touch. Both callbacks see the same touch and
  the same event (D9), the phases `began` and `ended` (D10), `view` and `window` (D11, D12), the type `direct` (D16), `tapCount` 1, locations
  converted to the view asked for (D13), and an event of type `touches` that finds the touch by view, window and all (D18).
- T3. Views that do not override the methods pass them up `next`; an override that does not call super ends it (D21, D28).
- T4. A nested subview is hit before its superview, the front sibling before the one behind; hidden, disabled and transparent views are
  passed over for what lies behind (D2 to D5).
- T5. A tap recognizer on the hit view or on a superview of it sends each of its target and action pairs one message, with the
  recognizer as the argument if the selector takes one, at the next turn of the run loop, and is `possible` again afterwards (D30, D36,
  D37, D43). In the action `location(in:)` is the point of the tap (D45).
- T6. With `cancelsTouchesInView` the view gets `touchesCancelled` and no `touchesEnded`; without it, or with a recognizer that is
  disabled or was refused by its delegate, it gets `touchesEnded` (D34, D38, D40). `delaysTouchesBegan` keeps `touchesBegan` from the view (D35).

Where the pages are silent or disagree, a unit test asserts nothing, and the implementation's choice is named in the gaps file.
These points are: the order of the action and `touchesCancelled`, `touch.view` after recognition (D11), the order in which delegate and
view are asked, which of several recognizers wins, and the number of hit tests for one tap.

A tap recognizer that requires more than one tap or more than one finger needs limits that no page gives (D14, D44). Its
properties work; a touch delivered to such a recognizer ends in `nashiUnimplemented("UITapGestureRecognizer.numberOfTapsRequired")` or
`nashiUnimplemented("UITapGestureRecognizer.numberOfTouchesRequired")`, not in an invented time limit. A recognizer that is disabled or
refused by its delegate gets no touch and does not trap.

## Unspecified: confirm with a probe

Each question names the answers a probe must tell apart. "Log" is an array of names appended by overrides in subclasses
written in the probe, with the values read inside each callback.

Without a delivered touch: values and types

- Q1. The raw value of every case of `UITouch.Phase`, `UITouch.TouchType`, `UIEvent.EventType`, `UIEvent.EventSubtype` and
  `UIGestureRecognizer.State`, and of `recognized` and `stylus`. No rule on the pages generates them; record each
  enumeration whole. `init(rawValue:)` for -1 and for the number after the largest: nil or a value without a name. The same for a
  number in a gap, if there is one. `ButtonMask`: the raw values of `primary`, `secondary`, `button(1)`, `button(2)` and
  `button(3)`; `button(0)` and `button(-1)` as independent dangerous probes. Further button numbers are recorded by the
  `button_mask_*` probes on the branch, which stay as they are. The range of supported numbers is not settled in this area
  (ADR-0261, amendments of 2026-12-20): write no further probe of button masks, of integer extremes or of non-finite points.
- Q2. Whether `recognizer.state = .failed` compiles with only `import UIKit`. A compile probe of the getter passes either way, so the
  setter needs a probe of its own; its diagnostic settles whether the public declaration keeps the setter.
- Q3. A new `UITapGestureRecognizer()`, and one made with a target and an action: `state`, `view`, `isEnabled`, the three touch flags,
  `numberOfTapsRequired`, `numberOfTouchesRequired`, `buttonMaskRequired`, `numberOfTouches`, `name`, `delegate`, `location(in: nil)`.
  Whether `numberOfTapsRequired = 0` and `-1` are kept. `location(ofTouch: 0, in: nil)` without touches: an independent dangerous probe.
  Whether attachment, transfer, removal, enabling and disabling, target changes, or a failure requirement change
  the idle state. Whether target changes themselves invoke an action.
- Q4. `UITouch()` and `UIEvent()`: `phase`, `type`, `tapCount`, `timestamp`, `view`, `window`, `gestureRecognizers` (nil or empty),
  both locations; `type`, `subtype`, `timestamp`, `allTouches` (nil or empty), `touches(for:)`.

Without a delivered touch: hit-testing and chain

- Q5. The chain of `next` from a subview of a controller's view to the end, in a shown window without a scene: each public class by
  name and the others counted. In particular whether the controller's `next` is the window or the view between; whether the window's `next`
  is the application, nil or something else; and whether the application's `next` is a delegate that is a `UIResponder`, and one that is not.
  Also the `next` of a view without superview, of a controller whose view is not loaded (and whether asking loads it), of one
  whose view is loaded and not attached, and of a window that was never shown.
- Q6. `point(inside:with:)` on the edges: `bounds` from (0,0) sized (100,100) at (0,0), (100,0), (0,100), (100,100), (99.999,99.999) and
  (-0.001,0): whether the far edges are outside. The same with an origin of `bounds` that is not 0, with an empty `bounds`,
  and with a NaN coordinate. Whether the visibility, interaction and alpha flags affect direct point containment
  as well as hit-testing.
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
  Distinguish a search that reaches an application delegate implementing the selector from no such search, without
  installing a first responder. Also distinguish a search beginning at a responder sender from one
  that ignores the sender: send with nil target from a view whose superview implements the selector, and from a view
  that implements the same selector itself, with no first responder installed. With a first responder installed, distinguish
  priority of its chain from priority of a responder sender’s chain, and whether the sender’s chain is tried when
  the focused chain cannot handle the selector. `application_send_nil_target_focused` uses sibling branches
  and records the focus state, dispatch result and handler call counts for a shared selector and a sender-only selector.

Delivered touches: not for a probe of this area

Q12 to Q18 can be answered only under a real tap. They are kept here for `UIKit/TouchDeliveryOnOracle`; write no probe for them.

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

## Ended the process

Oracle request `001797725034757-9a1a976f` recorded on 2026-12-19 that the process ended in these calls:

- `UIApplication.shared.sendAction(_:to:from:for:)` with an explicit `NSObject` target that does not implement the selector,
  nil sender and nil event, ended the process. An explicit target must handle
  the selector. `application_action_selector_availability` checks selector availability before dispatch and sends the supported
  selector with the same nil arguments. `application_send_nil_target` covers the nil-target case.
- `UITapGestureRecognizer.location(ofTouch:in:)` on a newly initialized recognizer with zero touches, index 0 and nil view,
  ended the process. A touch index must be less than `numberOfTouches`. `recognizer_idle_locations` records the
  count and unindexed locations with and without attachment. No valid touch index exists in an idle recognizer, and a delivered
  touch is outside the probe scope.

The two crashing probes were discarded using `tools/conform --discard`. The replacement probes avoid the calls that ended the process.

## Oracle answers

- Q1. The five `*_raw_values` records show that all the raw initializers preserve unnamed values, including the recorded gaps. Phase and state run from zero in declaration order; recognized is 3, stylus is 2. Event type has values 0, 1, 2, 3, 10, 11, 14; subtype has 0, 1 and 100 through 109. `button_mask_values`, `button_mask_zero` and `button_mask_negative` show masks 1, 2, 4 for buttons 1–3, 1 for zero and 0 for -1.
- Q2. `compile_UIGestureRecognizer_state_setter` compiles with UIKit alone.
- Q3. `tap_defaults`, `tap_target_defaults`, `tap_required_counts`, `tap_touch_required_counts`, `recognizer_idle_locations`, `recognizer_idle_state`, `recognizer_idle_target_changes` and `recognizer_idle_failure_requirement` record possible state, zero touches and locations, primary mask, the documented flags, stored negative and zero counts, and no state change in the recorded idle operations.
- Q4. `touch_initial` and `event_initial` record zero timestamps, nil touch sets and recognizers, zero locations, zero tap count, began/direct and event type -1, subtype none.
- Q5. `responder_next_detached`, `responder_next_window`, `responder_application_delegate` record the controller link without loading a view, two intermediate views between controller and window, one responder between window and application, and the responder delegate link.
- Q5 (compile follow-up). `compile_UIView_next`, `compile_UIWindow_next`, `compile_UIViewController_next` and `compile_UIApplication_next` each record successful compilation of the inherited `next` getter on its receiver. The inventory lists each publicly overridden declaration under its receiver's type, citing [next].
- Q6–Q9. `point_edges`, `point_shifted`, `point_empty`, `point_nan`, `point_eligibility_flags`, `hit_siblings`, `hit_nested_outside`, `hit_transformed`, `hit_shifted_bounds`, `hit_alpha_threshold`, `hit_alpha_ancestors`, `hit_visibility_interaction`, `hit_override_order`, `hit_override_inside`, `hit_override_redirect` record half-open containment independent of flags, traversal in reverse subview order regardless of zPosition, local alpha eligibility with 0.01 excluded (contrary to D4 at equality), and overridable containment and hit results.
- Q10. `responder_forwarding_empty` and `responder_forwarding_chain` show no forwarding of empty sets, refining D21. `responder_forwarding_touch` records all four forwarded messages with the same touch and event through an overridden `next`. `responder_forwarding_chain_touch` records view, controller, window in that order, preserving set size, touch and event identity for both nil and nonnil events.
- Q11. `recognizer_attachment`, `recognizer_array_assignment`, `recognizer_retention`, `recognizer_target_lifetime`, `recognizer_delegate_lifetime`, `recognizer_view_should_begin` show strong view ownership, weak view, target and delegate links, transfer on add, assignment ignoring recognizers attached elsewhere, and true shouldBegin. `application_send_action`, `application_action_selector_availability` and `application_send_nil_target` show the three selector forms and false for the recorded nil-target case with a selector absent from the chain. `application_send_nil_target_delegate` records that the responder delegate is next but receives no action, and dispatch returns false with nil target, sender and event.

- Q1 (boundary follow-up). `button_mask_boundary_minimum`, `button_mask_boundary_63`, `button_mask_boundary_64`, `button_mask_boundary_65` and `button_mask_boundary_maximum` each record a raw mask of zero. This excludes the full-width signed-`Int` shift rule, which produces nonzero masks for 63 and 64. `button_mask_intermediate_values` records each mask from 4 through 62, all equal to 2 raised to the button number minus one. The target gives these recorded masks. The records cover -1, 0 to 65, `Int.min` and `Int.max` only. What the numbers between the observed values give (66 to `Int.max` - 1, and `Int.min` + 1 to -2), and so the supported range as a rule, is not established; the gaps file names it and `UIKit/ButtonMaskRange` takes it.
- Q3 and Q4 (recording follow-up). Fresh goldens for `recognizer_idle_locations`, `tap_defaults`, `tap_target_defaults` and `touch_initial` record the same zero coordinates through arrays of two `Double` values.

- Q11 (responder sender follow-up). `application_send_nil_target_sender` records a successful nil-target dispatch for both responder senders in a shown window. For the plain view the parent receives exactly one action and the other view receives none. For the sender that handles the selector, the sender receives exactly one and the parent receives none. Thus, with no first responder installed, the recorded nil-target search starts with the responder sender itself and follows `next` when needed, supplementing D29. The target currently tries the focused responder of the key window before the responder sender. The new `application_send_nil_target_focused` probe has two independent responder branches and will establish whether this precedence and any fallback to the sender branch match the oracle.

## Not probed

- The button numbers outside the recorded ones (see Q1 above): a recording of their masks would settle them, but not in this area.
- Q12 to Q18: a test app of our own under a tap from outside, with the trees and the logs each question names, would settle them.
- The limits of D44 (greatest duration, greatest movement, time between two taps): taps with a chosen duration, distance and pause,
  stepped across the limit; a single `tap()` cannot settle them.

## Advice to the probe author

- Give every window a strong reference and hide it at the end. A shown window covers the host's; its state must not leak
  into the next probe.
- Points and frames in whole numbers, so that no rounding is needed; put views clear of the edges of the screen.
- Intermediate views of the system between root view and window are counted, not named.
- Write no probe that needs a delivered touch or waits for one (Q12 to Q18).
- Do not call `touchesBegan` and report it as a tap; Q10 is about forwarding only.

## Probe coverage

The compile probes cover the TouchEvents entries in api-docs, including a separate
check of the state setter (Q2). Public value probes cover the enumeration domains,
button masks, detached touch and event objects, recognizer defaults and property
storage, hit-testing boundaries and traversal, responder links and direct touch
forwarding, recognizer attachment and ownership, idle state during configuration changes,
point containment with eligibility flags, and action dispatch.

Q12–Q18 have no probes, by the bounds of the area. The direct forwarding probes
exercise Q10 only and provide no evidence about the delivery of a touch.

## Holdout coverage

The protected sources under `conformance/holdout/` sample point containment,
overlap ordering, transforms of coordinate origins, protruding descendants,
visibility and opacity eligibility, recognizer construction, required tap counts,
attachment and replacement, idle recognizer state during attachment and enabling changes,
and direct responder forwarding. Each has a public counterpart.

## First-responder focus and key input (additional scope)

Public API references for the focus contract are
[UIResponder](https://developer.apple.com/documentation/uikit/uiresponder),
[becomeFirstResponder()](https://developer.apple.com/documentation/uikit/uiresponder/becomefirstresponder()),
[resignFirstResponder()](https://developer.apple.com/documentation/uikit/uiresponder/resignfirstresponder()),
[canBecomeFirstResponder](https://developer.apple.com/documentation/uikit/uiresponder/canbecomefirstresponder),
[canResignFirstResponder](https://developer.apple.com/documentation/uikit/uiresponder/canresignfirstresponder),
[isFirstResponder](https://developer.apple.com/documentation/uikit/uiresponder/isfirstresponder), and
[UIKeyInput](https://developer.apple.com/documentation/uikit/uikeyinput).
The existing responder-chain reference [chain] distinguishes the responder of a touch from the
responder used for other events. The oracle compiler and runtime have confirmed the added public probes. Direct retrieval of the
additional documentation pages was unavailable to the probe author and implementer.

### Oracle answers

The probes use views implementing `UIKeyInput` whose acquisition and resignation eligibility can be
controlled independently. A fresh visible key window contains both, and each probe resigns any acquired
focus and hides its window before returning.

- `focus_acquisition`: an eligible view initially has no focus and can resign. Acquisition and repeated acquisition return true, and the other view remains unfocused.
- `focus_refusal`: a view returning false from `canBecomeFirstResponder` does not acquire focus. `focus_default_responder` records default eligibility false, resignation eligibility true, and false for acquisition and resignation on an unfocused plain view.
- `focus_detached`: a willing view removed from its superview remains eligible, but acquisition returns false and it remains unfocused.
- `focus_resignation`: acquisition and resignation return true, then the view is unfocused and a repeated resignation returns false. `focus_resignation_refused` records that an incumbent refusing resignation returns false and remains focused.
- `focus_transfer`: an eligible new responder acquires focus and the incumbent loses it. `focus_transfer_blocked` and `focus_transfer_candidate_refuses` record false for replacement when the incumbent refuses resignation or the candidate refuses acquisition, with the incumbent retaining focus in each case.

The target holds a weak focused responder per window and a weak association back to that window,
independently of the view's current window membership. `focus_remove_from_window` and
`focus_remove_ancestor` record one resignation call and one eligibility query when a focused view or
its parent is removed and the view permits resignation. After removal and after reattachment the
view is unfocused; no further resignation calls or queries occur. With a refusing incumbent both
probes record two calls and two queries during removal, and the detached view remains focused,
including after reattachment. The target attempts resignation around the window transition and
retains the association if both attempts refuse. The probes establish the counts and resulting
state, not the order of the calls relative to window callbacks. Focus in a hidden or non-key window,
a transfer between different windows, input delivered while a refusing responder is detached, and
reentrant eligibility overrides remain unobserved. Probes could acquire in one window, change the
key window, move a focused view to another window, or perform a nested acquisition during a
resignation override, and record both responders' focus flags and return values.

The nominal `UITextInputTraits` and `UIControl` declarations support the recorded API shapes
`UIKeyInput : UITextInputTraits` and `UITextField : UIControl` in `api-docs/UIKit.json`.
`compile_type_UITextField` confirms that the field also inherits `UIView`; `compile_type_UIKeyInput`
and the behavioral probes confirm the protocol and its methods are available. The inherited types'
other members and direct compile verification are owed by their own areas. No additional traits or
control tracking behavior is declared here.

The public `focus_text_field` probe records a default
[UITextField](https://developer.apple.com/documentation/uikit/uitextfield) as eligible to become
first responder before attachment, in a shown key window, and after removal. It is unfocused
before acquisition and after resignation and removal. Both acquisition and resignation return
true while attached, and resignation eligibility is true while focused. These results establish
the field's eligibility and explicit focus lifecycle. They do not establish which touch callback
acquires focus. The target leaves automatic tap-driven focus undeclared as field-specific behavior
until the relevant control tracking and input behavior is established. A live oracle app can start
with an unfocused text field, deliver a real tap, and record the field's focus flag along with the
touch callback sequence. The minimal scenario uses an app-defined input view with its own explicit
focus action.

### Real typing through XCUITest

The own-source minimal scenario in `harness/tests/minimal_scenario.py` uses an app-defined view
implementing `UIKeyInput`. The app acquires focus after showing the window and changes a public
child view to green on successful acquisition. The launch and tap trees have no byte bars. The
subsequent type step taps the input view and sends `café` through XCUITest. The view appends the
actual received text and displays each UTF-8 byte as a public blue view whose width is the byte
value plus one, in order. The live judge decodes the bars, checks the focus marker and exact text
for each step, then compares all three recorded trees with the target using the existing snapshot
rules. The target routes host text through `UIKeyInput.insertText(_:)` on the key window's focused
responder. The local test verifies this delivery through the app's geometry. The live judge must
establish the interaction match. A separate target test verifies that a real `UITextField` receives
text through the session, but its snapshot returns a diagnostic until its font and accessibility
APIs can be read. It does not report an absent font or omit required observations to make a match.

`key_input_insert`, `key_input_empty_delete` and `key_input_unicode_delete` exercise the documented
[UIKeyInput](https://developer.apple.com/documentation/uikit/uikeyinput) methods on a system text
field through the protocol, recording its [text](https://developer.apple.com/documentation/uikit/uitextfield/text)
and `hasText`. Empty deletion and insertion distinguish an unchanged empty value from nil, and the
multi-scalar emoji distinguishes deletion of a grapheme from deletion of smaller units. `key_input_insert`
records `café` and true for `hasText` after insertion into an explicitly empty field. `key_input_empty_delete`
records an unchanged empty string and false both after deletion and after inserting an empty string.
`key_input_unicode_delete` records `a👩‍💻`, then `a` after one deletion and an empty string after the second;
`hasText` is true after the first and false after the second. The implementation appends text and removes
one extended grapheme cluster. `key_input_nil_text` records an empty string and false `hasText`
on initialization, after assigning nil over a nonempty string, after an empty insertion, and after
resetting to nil and deleting. Inserting `é` after another nil assignment records `é` and true.
The target normalizes nil assignments to empty text. Selection and cursor-relative edits remain
unobserved.
These direct calls do not establish external keyboard delivery; the live scenario addresses that question.

The target comparison passed all 213 public `UIKit/TouchEvents` probes after this implementation.
