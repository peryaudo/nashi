<!-- SPDX-License-Identifier: Apache-2.0 -->
# Session requests (version 1)

Nashi's own interface, implementing the observation commands in PROMPT.md §8.
No Apple API behavior is defined here.

The launcher sets NASHI_SESSION_DIRECTORY to the absolute private directory
of the new session. An app can create a SessionRequestServer when launched
in a session and service requests on its UI-owning thread. Its tree provider
returns the complete snapshot JSON document and its screenshot provider returns
a SessionImage. Either provider may return nil when the content is unavailable.

The server and launcher use a Unix stream socket named requests.sock in
that directory. Both can address it through an open directory descriptor
under /proc/self/fd to avoid the Unix address length limit.

Each connection carries one request byte (1 for tree, 2 for screenshot).
The response starts with a status byte (0 for success, 1 for error), then
an unsigned 64-bit big-endian byte count, then exactly that many bytes.
The server closes the connection after the response. The payload is UTF-8
snapshot JSON for tree success, PNG for screenshot success, and a UTF-8
diagnostic for errors.

The image provider supplies positive integer point dimensions and a positive
integer scale. Pixel dimensions are the point dimensions multiplied by scale.
The pixel buffer is straight-alpha RGBA, row-major from the upper left,
with four bytes per pixel and no row padding. Overflow or a mismatched
buffer length produces an error. The shared NashiRuntime encoder uses libpng
without resampling.

The CLI selects the latest session by default or an explicit session ID.
It prints the tree document directly and writes the PNG to the requested
path. An unavailable provider or session request server produces a diagnostic
and a failing exit status. Connection retries allow the app time to start.

The CLI waits up to 600 seconds for the answer to every request that a session has taken, on this socket and on the
notification socket ([LocalNotifications](../UserNotifications/LocalNotifications.md)), since a loaded machine or a
busy main thread can take long over any of them, and a screenshot paints what no earlier one did. A dead session is
told sooner: a socket that no server accepts on within 2 seconds is no request server, and an app that ends while the
command waits closes the connection, which ends the command at once. An answer that never comes ends the command with
status 1 and a message that names the request and the time waited.

## Life cycle requests

Request bytes 9, 10 and 11 (`nashi lifecycle background|foreground|terminate`) carry no payload and succeed with an
empty one. A UIKit app answers them after its launch
([UIApplication](../UIKit/UIApplication.md)); for terminate it announces the end, answers, and exits with status 0.
While the app is off the screen, tap and text requests fail. An explicit host server has no life cycle and answers with
an error. `nashi lifecycle memory-warning` sends nothing and reports the unimplemented delivery.

## Appearance

`nashi run --appearance light|dark` (default light) gives the app the variable `NASHI_APPEARANCE`, which UIKit reads as
the device's appearance; a value other than `light` and `dark` ends the app. Request bytes 15 (light) and 16 (dark),
sent by `nashi set appearance light|dark`, carry no payload and succeed with an empty one; an explicit host server has
no appearance and answers with an error. Any other value of either command is a usage error, exit 2.

The device's appearance is the style of `UIScreen.main.traitCollection`, of every view that neither sets one nor has
a superview that does, of
`UITraitCollection.current` outside callbacks, of the lookup of a catalog image without traits, and so of the picture's
status bar and keyboard and of SwiftUI's `colorScheme`, the content of an open sheet included. What a view gets on a
change is in [UIView](../UIKit/UIView.md#appearance-changes). No golden records a dark device: the probes run light.

## Audio

Request byte 21 (`nashi audio`) carries no payload. A UIKit app answers with a JSON object; an explicit host server
answers with an error. The command waits for the clock to rest, as `tree` does. Answering changes nothing, moves no
clock, opens no sound device, and works while the app is off the screen.

- `session`: `category` and `mode` (their raw values) and `isActive` of `AVAudioSession.sharedInstance()`. No public
  property reports the last: it is what the last `setActive` asked for, and `true` once a player was prepared or played
  since ([prepareToPlay](https://developer.apple.com/documentation/avfaudio/avaudioplayer/preparetoplay()) activates
  the session).
- `players`: every `AVAudioPlayer` the app still holds, in the order of their making. A player has `file` (the last
  component of its URL) or `data: true`, then `isPlaying`, `currentTime`, `duration`, `volume` (during a fade the
  value faded to, as the property reads), `numberOfLoops`, and `reachedEnd`: playback ran to its end and no `play` or
  setting of `currentTime` came since.

A number that is not finite is the string `NaN`, `+Infinity` or `-Infinity`. Without `--json` the command prints the
session on one line, the number of players, and one line for each.

## Network requests

Request bytes 12 and 13 (`nashi network offline|online`) carry no payload and succeed with an empty one. Every app
with a request server answers them ([PathMonitor](../Network/PathMonitor.md), N1 to N4). The answer is sent once the
path monitors' handlers that the change calls have returned, so a command whose handler never runs times out.

## Clock requests

Request bytes 19 and 20 wait for and move the session's clock ([VirtualClock](VirtualClock.md#wire-format)).

## Orientation requests

Request bytes 17 and 18 (`nashi set orientation portrait|landscape`) carry no payload and succeed with an empty
one, whether or not the interface can follow ([Orientation](Orientation.md#nashis-own)). The turn is made before
the answer. They fail before the launch has finished and while the app is off the screen, and an explicit host
server answers them with an error.

## Running UIKit apps

UIApplicationMain installs a request source on the main queue when the launcher
supplies a session directory. A request observes the current key window after
laying it out. The transport and PNG encoder are shared with NashiHost's explicit providers
and built below UIKit without depending on UIKit.

A tree or elements request that finds the tree as the request before it left it brings the app's accessibility client, once. The answer to that
request is the tree without the client; SwiftUI's `accessibilityEnabled` turns true after it
([Sheet](../SwiftUI/Sheet.md#under-an-accessibility-client)).

Two further requests return the same tree as request 1 and leave the client to the requester.
Request byte 7 (`nashi tree --no-client`) does not count as a reading: it never brings the client,
and the rule above does not compare with it. Request byte 8 (`nashi tree --bring-client`) brings the
client, once, whatever the screen; its own answer is the tree without the client. The app scenario
replay uses these two ([oracle/README.md](../../../oracle/README.md), "Linux replay"). An explicit
host server supplies its tree document for both.

Tree responses use the snapshot node schema in conformance/ProbeKit/README.md.
Public view classes are named and other classes are represented by `<private>`.
The rootFrame is the bounds converted into the key window's coordinate system.
Geometry and appearance components are emitted as floating-point numbers.
Non-finite components use the snapshot schema's strings `"NaN"`,
`"+Infinity"`, and `"-Infinity"`, including in derived geometry and appearance.
The `apps/clean-architecture-swiftui/recorded-trees.json` oracle recording
contains `"NaN"` for layer corner radii. The tree response preserves these
values instead of failing the request. Public `UILabel` nodes include a
`text` object with the current string (or null) and font point size, as in
the recorder's snapshot schema. Finite numbers retain their previous
floating-point JSON representation.

The `FirstApp/FirstScreen` replay of `clean-architecture-swiftui` initially
failed with `session tree contains non-finite geometry or appearance`.
The app's `recorded-trees.json` contains `"NaN"` components. After encoding
these components and adding the public label fields, `make build` exited 0
with zero errors and warnings. The command
`tools/clone-apps clean-architecture-swiftui && tools/app-scenario clean-architecture-swiftui --steps 0`
exited 1, with `launch: FAIL: tree[0].children`. The oracle's public node
sequence begins `UIView, UIView, UILabel, UIView, UIView, UIImageView`;
the target begins `UIView, UIView, UIView, UIView, UIImageView`.
Tree capture succeeds, but the first screen's public node hierarchy and
order still differed in that replay.

The subsequent navigation and overlay layout changes preserve the full window
frame while placing the list and bar inside the safe region. Public `UISwitch`,
`UISlider`, and `UISegmentedControl` nodes are named in the session tree. The
first-screen oracle recording also exposes both navigation title labels as
accessibility headers (raw traits 65536, their text as label, null value and
the title frame). A previous implementation emitted analogous fields from
geometry and control type alone. Its build exited 0 (zero errors and warnings)
and the scenario exited 1 at `tree[0].children[2].accessibility.frame[2]`,
expected 155.333333, got 159.0. The window's effective public child sequence
matches; strict title width comparison remains open along with the controls'
geometry. The app's recorded scenario trees also observe public switches
with null labels, their control frame, raw traits 9007199254740993, and
values `"0"` and `"1"` in different states.

The type-based accessibility serialization has been removed. At that stage
the target lacked `UIAccessibilityTraits` and the public accessibility
properties on UIView. After rebasing, the session response reads the actual
public element properties for views whose `isAccessibilityElement` is true.
The oracle's app recording still requires those fields for the title and
switch elements.
After removing the synthesized fields, `make build` again exited 0 with zero
errors and warnings. The requested clone-and-replay command exited 1 at
`tree[0].children[2]`, reporting `key "accessibility" is missing`.
The same clone-and-replay command after rebasing also exited 1 with
`launch: FAIL: tree[0].children[2] UILabel: key "accessibility" is missing`.
The unresolved standalone activation, title metrics and control geometry are
tracked in [AccessibilityBasics](../../known-gaps/UIKit/AccessibilityBasics.md#open),
[SystemFont](../../known-gaps/SwiftUI/SystemFont.md#open-first-screen-title-metrics)
and [FormControls](../../known-gaps/SwiftUI/FormControls.md#open-first-screen-overlay-geometry).
The public `SwiftUI/SystemFont/navigation_title_accessibility_*` probes mount
an expanded title in a list and an inline title pushed from an untitled stack.
Both cases also use a window with a nonzero origin. For every public label
whose text matches the title they record the label's point size and visibility,
its root-relative frame, `isAccessibilityElement`, the label and value,
the raw accessibility traits as an unsigned integer, and the accessibility
frame. The window frame and snapshot distinguish screen-relative accessibility
geometry from the root-relative node geometry, including for a hidden title.

The public `SwiftUI/FormControls/toggle_accessibility_*` probes record the
same element fields for mounted switches, with the model off and on, with
both values disabled, with a SwiftUI text label, and after setting a custom
label on the mounted UISwitch through its public `accessibilityLabel`
property. They record the switch's public `isOn` and `isEnabled` as well.
These observations read the properties even when `isAccessibilityElement`
is false, so the probe host's accessibility state cannot silently omit the
field measurements. Each case also records the mounted hierarchy using
ProbeKit. The new oracle recordings are present. In all four navigation
title cases, including offset windows, each title records false for
`isAccessibilityElement`, nil label and value, raw traits zero, and a
zero accessibility frame. All six switch cases record the same values,
except `toggle_accessibility_custom_label` reads back its explicitly set
label. The enabled property is false in the disabled cases and true in the
others. This differs from the standalone app recording, which contains
accessibility elements with nonzero traits and frames. The difference in
accessibility activation and the rules for enabled, disabled, custom-label,
and offset-window accessibility elements in a standalone app remain unprobed.
The target FormControls judge reports 60/72 passing, including the previously
passing toggle cycle. The six new switch probes fail to compile on the missing
public accessibility properties, `UIAccessibilityTraits`, and `isEnabled`.
SystemFont reports 18/94 passing. All four new title probes fail to compile
on the missing accessibility properties and `UIAccessibilityTraits`. The
existing public entries in the passing list for both areas still pass.
After rebasing onto the UIKit declarations and fixing the hosted switch's
inherited enabled state, FormControls reports 66/72 passing, including all
six accessibility probes. SystemFont reports 34/128 passing, 93 failures
and one quarantined. The four title accessibility probes compile and report
title geometry or back-indicator structure differences. The standalone
activation observations are still needed.

Oracle record `001797679586372-f1a257b6` in
`Tests/NashiBuildTests/fixtures/001797679586372-f1a257b6.json` records the key
window after the minimal app launches. Its screen-sized root view and red child
have the public geometry, appearance and layer attributes captured there. Two
private containers lie between the window and root view. The comparison uses
PROMPT.md §7.3 through the existing snapshot comparator, including the
window-coordinate frame of the public node beneath the containers.

Screenshot responses render the key window's layer tree in its bounds coordinates
using `CALayer.render(in:)` (see [LayerRender](../QuartzCore/LayerRender.md)).
The bitmap dimensions are the window bounds size multiplied by `window.screen.scale`
and rounded up to whole pixels. The context maps the bounds origin to the upper
left and scales each point by the screen scale. The premultiplied bitmap is
converted to straight-alpha RGBA before encoding. A missing key window, invalid
geometry, or bitmap/PNG creation failure produces an error response.
The pinned device scale is recorded by `screen_metrics` in
[AppLaunch](../UIKit/AppLaunch.md). The screenshot integration test checks opaque
red and blue view interiors, their scaled frame edges and adjacent white pixels
in the decoded PNG from a launched minimal app.

Over that rendering UIKit's screenshot draws what the system shows at the edges of
the screen (ADR-0301), and only there: offscreen drawing, the trees and public
values do not change. At the top: the time at the left, the device's black pill,
and fixed marks for signal, Wi-Fi and battery (icons by `SystemIconTable`); at
the bottom the home indicator. The home indicator is black, or white when the
window's effective style is dark. The time is the machine's, hours
and minutes by the current locale and time zone without the day period, read
through `StatusBarClock`, which a test sets. Where the system font lacks a character of
the locale's form, such as its own digits, the same hours show in Latin digits. The pill's place and size, 376 by 110
pixels centred 42 below the top, are measured on the simulator's pictures of the
first app's `launch` and `flag` steps (bucket
`shots/mac/549b181107a6e0b776acf2bdf61b64b39a1ec3e628b39c5e1d201efaa4bcfcd4/apps/clean-architecture-swiftui/24a788323d398db2870891fde41a6849c30b49230aae319a8508fadcff080831/`);
the other places follow them by eye. Those pictures show no home indicator, so its
140 by 5 points, 8 above the bottom, are Nashi's own. The time needs the system
font's bold face, which `nashi build` stages beside an app.

The time and the marks each are black or white by what lies under them. Apple's page of the default style
(https://developer.apple.com/documentation/uikit/uistatusbarstyle/default) says that it picks a light or dark look
by itself and keeps it in contrast with the content below, without saying how. How it does is recorded from the
simulator: `Tests/StatusBarContrastApp` puts tops under the bar step by step, and `recorded-pixels.json` there holds
the pictures' numbers.

- Where the look turns (grays, and indigo, pale yellow, red, green and blue): black ink stays on the grays `0xb0`
  down to `0x70` and turns white on `0x60`, on black, and on indigo, red and blue. White ink stays on grays up to
  `0xb0` and turns black on white, pale yellow and green. Pale yellow and green were reached with white ink only.
  Relative luminance does not order these (red's is above `0x70`'s); the luma of the encoded values does.
- It does not turn back at the same brightness. Content scrolled below the bar shows gray `0x80` with black ink
  after white content and with white ink after black content.
- Time and marks turn apart: over a gradient from black to white, and over a dark or light strip under the time
  alone, they differ. The marks turn together.
- Grays were recorded in both appearances. On `0x40` to `0x90` after white ink, white stays in either. White ink
  turns black on white in either; black ink turning white was recorded in the light appearance only.
- Under a navigation controller's bar the look does not follow the content: in the light appearance it is black
  over an indigo bar and over black content.
- No recorded picture holds a home indicator.

Nashi's rule: the mean Rec. 709 luma of the encoded pixels under the time (64 by 20 points from 43, 23) and, apart
from it, under the marks (74 by 20 from 114 left of the right edge, 23); below 0.4 the ink is white, above 0.7
black, and between the two it stays as the last picture had it, the first picture taking the appearance's ink (black
in light, white in dark). A rectangle of which the picture holds nothing, under a key window that does not reach it,
keeps that ink too; one the window covers in part is read from that part. The two bounds are round values inside
what the recordings leave open (the first between the lumas of indigo and `0x70`, the second between `0xb0` and
green). Where the deciding view controller is a navigation controller that shows its bar, both take the appearance's
ink. The look is kept from picture to picture, so it follows the pictures drawn (screenshots and the live stream),
not every frame.

Not probed: the exact bounds (grays between `0x60` and `0x70` from black ink, and between `0xb0` and white from
white ink); whether the second bound differs between the appearances; the ink of the first picture on a gray
between the bounds; a change of appearance over such a gray; a navigation bar in the dark appearance, a hidden
one, or one inside a tab bar controller or SwiftUI's `NavigationStack`; and the home indicator, which would need a
picture that holds it (Nashi's follows the window's style).

## Live stream (version 1 additive extension)

Request byte 14 keeps its connection open as a live client. A UIKit app answers it; an explicit host server answers
with an error response (`session provides no live stream`), with the header above. Otherwise nothing precedes the
messages below. All numbers are big-endian; a `f64` is the eight bytes of an IEEE 754 double. Several clients may be
connected. The app never waits for a client: what of a picture the socket does not take at once is written on a thread of
that client's own, so that it arrives while the app draws the next frames.

Messages to the client start with a type byte:

| Type | Follows | Meaning |
|---|---|---|
| 1 | `u32` pixel width, `u32` pixel height, `u32` screen scale, `f64` x, `f64` y, then width × height × 4 bytes | A picture: straight-alpha RGBA, row-major from the upper left, without padding. It is what `nashi screenshot` writes. x and y are the screen point of the upper left pixel, so a pixel (px, py) lies at the screen point (x + px / scale, y + py / scale). |
| 2 | `u32` byte count, UTF-8 diagnostic | The last message; the server closes the connection. |

A client gets the picture when it connects, or as soon as there is a key window. After a picture it gets no other
until it sends `ready`; then it gets one when the picture differs from the last one it got. Pictures between are not
kept, so a client that reads slowly sees the latest and costs the app no rendering meanwhile. The server looks for a
change after the layer tree was committed, after input of a client and when a client connects or goes away. A picture it
draws at such a look goes to every client, at once to one that has sent `ready` and later to one that has not, so a
client gets without asking what another one's arrival shows. What changes only the status bar's time waits for the next
such look. A diagnostic is left out, and the connection only closed, when it would cut into a picture still being
sent.

Messages from the client:

| Type | Follows | Meaning |
|---|---|---|
| 1 | nothing | `ready`: send the next changed picture. |
| 2 | `u8` phase (1 began, 2 moved, 3 ended, 4 cancelled), `u8` finger, `f64` x, `f64` y | A finger at a screen point. The finger's number is the client's own; it is down from `began` until `ended` or `cancelled`. |
| 3 | `u8` action (1 down, 2 up), `u16` byte count of 1 to 1024, UTF-8 text | A key. |
| 4 | `u8` phase, `u8` finger, `f64` x, `f64` y, `f64` time | As type 2, with the time at which the finger did it: seconds on the client's own clock, from an origin of its choosing. |

The server closes the client with a diagnostic on a type or phase or action it does not know, a `began` of a finger
that is down, another phase of one that is not, a coordinate or a time that is not finite or beyond 1,000,000 in size, and a key
payload that is empty, too long or not UTF-8. When a client goes away, however it does, each of its fingers that is down
is cancelled where it was last. Moving the app to the background (request byte 9) cancels every finger; the client's
further messages for those fingers are accepted and do nothing until it lifts them.

### Touch times

The app reads messages when its main thread is free, so the time of reading says nothing about what a finger did. A
client that means its gestures sends type 4. The app lays the client's clock on the session's (the scale of
`systemUptime`) when the client's first such finger comes down, and keeps it: every later `timestamp` of this client
differs from that one as the client's times do, within one finger and from one finger to the next, however late the
app reads them. A held row, a swipe, a drag and one or two taps are told apart by these timestamps alone. A time never
runs backward: one before the client's latest counts as the latest. So a client's times come from a clock that does not
stop or jump back, and a timestamp may lie before or after the moment the app reads it. A finger that rests makes no
message and takes no decision; what the app itself does meanwhile (its timers) follows the session's clock. A message
of type 2, like the cancel that the app makes itself, has the time at which it is read, and a finger's timestamp does
not run backward by it either. Taps of two clients are on clocks of their own; one whose timestamp lies before the
last tap's starts a new count.

The session's clock is the [virtual clock](VirtualClock.md): under `settled` it runs with the machine's while a finger is
down, so the time between two messages of a finger passes on it. Under `manual` it stands still, and only the times a
client sends differ.

The fingers of all clients that are down are one multi-finger sequence: one `UIEvent` holds their touches. A `began`
goes where a tap at that point would ([TouchEvents](../UIKit/TouchEvents.md)); it does nothing off the screen, while the
app is not in the foreground, or on a view that already has a finger and whose `isMultipleTouchEnabled` is false. A drag of 10 points or more
scrolls ([UIScrollView](../UIKit/UIScrollView.md#dragging)).

A key going down types its text into the key window's focused `UIKeyInput` with `insertText(_:)`, as `nashi type`
does; the text of the one character U+0008 calls `deleteBackward()` instead. A key going up does nothing, and so does a key while
nothing is focused. In a one-line SwiftUI field a newline is the return key ([TextFields](../SwiftUI/TextFields.md)). `UIPress` events are not delivered ([gaps](../../known-gaps/NashiHost/LiveSession.md)).

### Swipe

`nashi swipe <x1>,<y1> <x2>,<y2> [--duration <seconds>] [--hold <seconds>]` (PROMPT.md §8.1) drags one finger
between two screen points. First each point goes with request byte 24 and the payload and response of a tap: it
touches nothing, and fails while the app is off the screen or where the point lies outside the screen; an explicit
host server answers it with `session provides no live stream`. Then the command is a live client of its own. Its
finger 0 comes down at the start, moves along the straight way in equal steps, 20 a second, over `--duration`
(default 0.5), rests for `--hold` (default 0, when it lifts at the time of its last move) and ends at the second
point, all in messages of type 4 sent as their times come. Each time is at most 60 seconds. The command then
closes its sending side and returns when the app has closed the connection, which it does after reading every
message before; a diagnostic of the app, or no end within 120 seconds, fails the command.

## Input requests (version 1 additive extension)

Request bytes 3 (tap) and 4 (type) are followed by a four-byte unsigned
big-endian payload length and that many UTF-8 bytes. Payloads must contain
1 through 1,048,576 bytes. Tap payloads contain two finite decimal point
coordinates separated by a comma, in screen coordinates. Text payloads
contain the text to deliver to the focused input. A successful input response
has an empty payload. An invalid payload, unavailable provider or rejected
input returns a failure diagnostic using the same response header.

`nashi tap x,y` and `nashi type text` select the session as observation commands
do. The explicit NashiHost server can supply tap and text providers returning
whether delivery succeeded. `x,y` are points of the screen, whichever window is key: a tap makes
the window it hits key, and the next one still reaches any shown window. UIKit gives a tap to the
frontmost shown window it hits, rejects a point outside the screen, takes `systemUptime` as the
touch's time, and delivers through its existing touch injection path (docs/spec/UIKit/TouchEvents.md). UIKit delivers text to the key window’s focused `UIKeyInput` via `insertText(_:)`.
Without such a provider it rejects the request with `session has no text input provider`.
Focus and direct editing observations are in `docs/spec/UIKit/TextInput.md`.

The live minimal-app scenario records the launch through XCUITest and compares
its tree with the Linux target. The explicit NashiHost provider replay test
checks that the tap and Unicode text requests reach a running host app. The
UIKit launch fixture test checks that a text request fails with the diagnostic
above. External keyboard delivery on the oracle still requires scenario verification.

Request byte 5 (elements) has no payload. It returns a tree for selector
resolution, using the same node geometry as request 1. UIKit includes concrete
class names and, for labels and text fields, the current text string. An explicit
host server supplies its tree document for both requests. Request byte 6 (focus)
uses the same point payload as tap. UIKit hit-tests the point in the frontmost shown window
that has a view there, looks for a key-input view along its ancestor chain, makes its window key,
requests first-responder focus, and
checks that it acquired focus. Explicit host servers use their tap provider to
handle focus requests.

For element selectors, the launcher reads request 5, visits visible nodes in
preorder, matches the selector exactly and uses the center of the matching
rootFrame, moved by the origin of the document root's `frame` when it has one (the key window's
place on the screen). Ambiguity produces a diagnostic listing candidate centers. `--nth`
selects a one-based candidate. The launcher accepts `--count` with a positive
integer, `--long` with finite positive seconds, and `type --submit`. Counts
above one and submission report unimplemented (exit 4) before
sending any input until the corresponding delivery paths exist.

A long tap (`--long <seconds>`, at most 366 days) holds a finger down at the
point for that long on the session's clock. Request bytes 22 (finger down) and
23 (finger up) have the payload and the response of a tap; the finger is one of
its own beside those of the live clients, and goes where a `began` of theirs
would. Between the two the launcher moves the clock by the duration (request
20), so the held time passes on the virtual clock in every mode; under `settled`
and `realtime` the time the commands themselves take is added to it. The
finger is lifted also when the advance fails. A down while this finger is down
does nothing, and so does an up while it is not. Explicit host servers answer
both with `session provides no held touch`.
`type --into` requests focus before sending text. A failed focus request
prevents text delivery. The regular tree response retains the oracle snapshot
schema.

The minimal-app integration test delivers a coordinate tap and class-selected
taps to a recognizer, reads the resulting background color in the tree, and
enters Unicode text into a focused field. It resolves the field by its text
after insertion and tests explicit focus selection. These are target-side
delivery checks using the public input APIs described in the UIKit memos.

The launch recording for `clean-architecture-swiftui` identifies its mounted
form controls as public `UISwitch`, `UISegmentedControl` and `UISlider`
nodes. A regular tree response preserves these exact public classes, even
when nested in private containers; subclasses without a documented public
name remain private. The independent session form-control test checks the
class sequence, root frames and retained children through the `nashi tree`
entry point. This follows the public class observations cited in
[FormControls](../SwiftUI/FormControls.md) and the app's recorded launch tree.

### Standalone accessibility fixture for the first-screen finding

The ten public goldens in `SwiftUI/FormControls` and `SwiftUI/SystemFont`
record the same inactive accessibility state, including zero traits and
frames, even when the probe creates a visible key window. The first-app
recording uses a different launch path. `oracle/README.md`, "App scenario
(version 1)", describes the XCUITest-driven standalone app and in-process
snapshot, and `docs/spec/UIKit/AppLaunch.md`, "Standalone launch", describes
why an already-running probe host cannot reproduce standalone launch. The
observed difference is between those two contexts; these recordings do not
identify what activates accessibility or establish which properties change
when it is activated.

The app-scenario runner already accepts generated own-source fixtures under
`.build/app-scenarios/<name>` (`--fixture`). The probe repair flow, however,
only requests `harness/oracle-request --area <Module>/<Area>` for the returned
areas (`harness/flows/fix.py`). That request launches the probe host, never
an app-scenario fixture. A standalone recording requires the flow or console
to submit an app-scenario request. The probe author cannot submit that
request or change the flow. Re-recording the ten existing goldens through an
area request would repeat the wrong context. Their inactive observations
remain evidence for that context.

The following standalone fixture is the capture input for the four cases.
It creates a titled SwiftUI list in a standalone scene window, containing
unlabelled off/on and disabled off/on toggles, a toggle with text, and a
switch with an explicit UIKit accessibility label. The two booleans select
inline versus expanded title and full-screen versus offset window. The
snapshot records the element fields where the view is an element. A hidden,
zero-sized app-owned label also records the direct property reads as JSON
under the `standalone-ax:` prefix, regardless of element activation. It does
not participate in the layout. The raw traits in this auxiliary record are
decimal strings to retain the full integer. The app samples on its main run
loop after launch so XCUITest can activate the app before the snapshot wait
finishes. It does not set an accessibility activation flag.

<!-- standalone-accessibility-source -->
```swift
// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI

private let fixtureInline = false
private let fixtureOffsetWindow = false

private struct FixtureContent: View {
    var body: some View {
        NavigationStack {
            List {
                Toggle(isOn: .constant(false)) { Color.red.frame(width: 20, height: 14) }
                Toggle(isOn: .constant(true)) { Color.red.frame(width: 20, height: 14) }
                Toggle(isOn: .constant(false)) { Color.red.frame(width: 20, height: 14) }.disabled(true)
                Toggle(isOn: .constant(true)) { Color.red.frame(width: 20, height: 14) }.disabled(true)
                Toggle(isOn: .constant(true)) { Text(verbatim: "Named option") }
                Toggle(isOn: .constant(true)) { Color.red.frame(width: 20, height: 14) }
            }
            .navigationTitle("Fixture")
            .navigationBarTitleDisplayMode(fixtureInline ? .inline : .large)
        }
        .environment(\.locale, Locale(identifier: "en_US"))
    }
}

@MainActor
private final class FixtureHost: UIHostingController<FixtureContent> {
    private let observation = UILabel(frame: .zero)
    private var sampler: Timer?

    override func viewDidLoad() {
        super.viewDidLoad()
        observation.isHidden = true
        observation.isAccessibilityElement = false
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if let window = view.window, observation.superview !== window {
            window.addSubview(observation)
        }
        sample()
        if sampler == nil {
            let timer = Timer(timeInterval: 0.1, target: self, selector: #selector(sample),
                              userInfo: nil, repeats: true)
            sampler = timer
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        sampler?.invalidate()
        sampler = nil
        observation.removeFromSuperview()
    }

    private func descendants(_ node: UIView) -> [UIView] {
        [node] + node.subviews.flatMap { descendants($0) }
    }

    private func rect(_ value: CGRect) -> [Any] {
        [Double(value.minX), Double(value.minY), Double(value.width), Double(value.height)].map { number -> Any in
            if number.isNaN { return "NaN" }
            if number.isInfinite { return number < 0 ? "-Infinity" : "+Infinity" }
            return number
        }
    }

    private func fields(_ node: UIView, window: UIWindow) -> [String: Any] {
        ["isElement": node.isAccessibilityElement,
         "label": node.accessibilityLabel as Any? ?? NSNull(),
         "value": node.accessibilityValue as Any? ?? NSNull(),
         "traits": String(node.accessibilityTraits.rawValue),
         "accessibilityFrame": rect(node.accessibilityFrame),
         "rootFrame": rect(node.convert(node.bounds, to: window)),
         "hidden": node.isHidden]
    }

    @objc private func sample() {
        guard let window = view.window else { return }
        let nodes = descendants(view)
        let switches = nodes.compactMap { $0 as? UISwitch }.sorted {
            $0.convert($0.bounds, to: window).minY < $1.convert($1.bounds, to: window).minY
        }
        if switches.count == 6, switches[5].accessibilityLabel != "Custom switch" {
            switches[5].accessibilityLabel = "Custom switch"
        }
        let titleFields = nodes.compactMap { $0 as? UILabel }.filter { $0.text == "Fixture" }.map { label in
            var result = fields(label, window: window)
            result["text"] = label.text as Any? ?? NSNull()
            result["pointSize"] = label.font.map { Double($0.pointSize) } as Any? ?? NSNull()
            return result
        }
        let switchFields = switches.map { control in
            var result = fields(control, window: window)
            result["isOn"] = control.isOn
            result["isEnabled"] = control.isEnabled
            return result
        }
        let document: [String: Any] = ["windowFrame": rect(window.frame),
                                       "titles": titleFields, "switches": switchFields]
        if let data = try? JSONSerialization.data(withJSONObject: document, options: [.sortedKeys]),
           let text = String(data: data, encoding: .utf8) {
            observation.text = "standalone-ax:" + text
        }
    }
}

@MainActor
final class FixtureSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        if fixtureOffsetWindow {
            window.frame = CGRect(x: 30, y: 100, width: 340, height: 650)
        }
        window.rootViewController = FixtureHost(rootView: FixtureContent())
        self.window = window
        window.makeKeyAndVisible()
    }
}

@MainActor
final class FixtureDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: "Fixture", sessionRole: session.role)
        configuration.delegateClass = FixtureSceneDelegate.self
        return configuration
    }
}

UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(FixtureDelegate.self))
```
<!-- end-standalone-accessibility-source -->

Generate the four launch-only fixtures from the source block with the existing
`minimal_scenario.create` helper, which supplies a project and manifest accepted
by the installed app-scenario runner. Run from this item's worktree:

```python
import plistlib
import sys
from pathlib import Path

sys.path.insert(0, str(Path("harness/tests").resolve()))
from minimal_scenario import create

memo = Path("docs/spec/NashiHost/SessionRequests.md").read_text()
source = memo.split("<!-- standalone-accessibility-source -->\n```swift\n", 1)[1].split("\n```\n<!-- end-standalone-accessibility-source -->", 1)[0] + "\n"
for inline in (False, True):
    for offset in (False, True):
        mode = "inline" if inline else "expanded"
        position = "offset" if offset else "full"
        app = Path(".build/app-scenarios") / f"first-screen-ax-{mode}-{position}"
        if not app.exists():
            create(app, launch_only=True)
        swift = source.replace("fixtureInline = false", f"fixtureInline = {str(inline).lower()}")
        swift = swift.replace("fixtureOffsetWindow = false", f"fixtureOffsetWindow = {str(offset).lower()}")
        (app / "src/Sources/MinimalApp/main.swift").write_text(swift)
        info = app / "src/OracleInfo.plist"
        plist = plistlib.loads(info.read_bytes())
        plist["UIApplicationSceneManifest"] = {"UIApplicationSupportsMultipleScenes": False}
        info.write_bytes(plistlib.dumps(plist))
```

The authorized app-scenario request for each generated name is
`harness/oracle-request --kind app-scenario --app <name> --fixture --steps 1`.
Retain the four response documents from the oracle. Check that the actual
window frame corresponds to the selected position, that all six switches
and each title are recorded, and that the app-owned marker records direct
fields for the same views as the final snapshot. Compare the expanded and
inline title fields, the enabled versus disabled and off versus on fields,
the text and explicit custom labels, and the root-relative versus
accessibility frames at both window origins. The marker's direct readings
also distinguish an inactive element's default property values from an
active element whose snapshot supplies its fields. No standalone response
has yet been obtained for these fixtures. The activation rule was recorded with a smaller app instead:
[AccessibilityBasics](../UIKit/AccessibilityBasics.md#under-an-accessibility-client).

## Viewer (version 1)

Nashi's own behavior (PROMPT.md §8.1, "GTK mode"). `nashi view [<session>]` opens a window on a running session
and returns when the window is closed or the app ends. `nashi run --window` launches, then starts `nashi view` on
its own and returns once the window shows the app; what that process says goes to `viewer.log` in the session
directory.

The window is the program `nashi-viewer-gtk`, built from `viewer-gtk/` at first use with `cc` (or `$CC`) and the
flags of `pkg-config "gtk4 >= 4.8"` into `.build/nashi-viewer/<digest of compiler, flags, version and sources>/`.
Without `pkg-config`, GTK's development files or a C compiler both commands exit with status 2 before anything is
launched, and say what to install. A failed compilation is status 3. Its one argument is the session directory;
it prints `ready` when the first picture is shown.

It is a client of the [live stream](#live-stream-version-1-additive-extension). It asks for the next picture as soon
as it has shown one, scaled to fit the window and centered. A drag of the left button is finger 0, sent with the time
(type 4); a press beside the picture starts none, and a drag that leaves it keeps its coordinates. Text the input
method commits is a key down and up, in parts of at most 1024 bytes; Backspace is U+0008, Return a newline and Tab a
tab. Ctrl+W and Ctrl+Q close the window and are not sent. The toolbar sends the appearance, orientation and clock
requests (Alt with the underlined letter does the same); a refusal is shown below the picture.

### The clock while a window is attached

`nashi clock mode <mode>` writes `clock-mode` (the mode's name) in the session directory, as a new file each time.
Each window holds a shared lock on `viewer.attached`; `viewer.lock` serializes attaching and detaching. The first
window records `viewer.clock`, `{"version": 1, "mode": <the mode before>, "specified": <inode and modification time
of clock-mode, or null>}`, and sets `realtime` unless a mode was asked for before. When the last one leaves, the mode
of the record is set again, unless `nashi clock mode` was run while a window was attached; a choice in the toolbar
does not outlast the windows. A session whose clock cannot be set (`--audio device`) is left as it is, with a line on
standard error.
