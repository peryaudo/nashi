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

## Running UIKit apps

UIApplicationMain installs a request source on the main queue when the launcher
supplies a session directory. A request observes the current key window after
laying it out. The transport and PNG encoder are shared with NashiHost's explicit providers
and built below UIKit without depending on UIKit.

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

The type-based accessibility serialization has been removed. The current
target does not declare `UIAccessibilityTraits` or the public accessibility
properties on UIView. Tree responses omit the accessibility field until the
actual accessible element state can be read from the view. The oracle's
app recording remains unchanged and still requires that field.
After removing the synthesized fields, `make build` again exited 0 with zero
errors and warnings. The requested clone-and-replay command exited 1 at
`tree[0].children[2]`, reporting `key "accessibility" is missing`.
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

## Input requests (version 1 additive extension)

Request bytes 3 (tap) and 4 (type) are followed by a four-byte unsigned
big-endian payload length and that many UTF-8 bytes. Payloads must contain
1 through 1,048,576 bytes. Tap payloads contain two finite decimal point
coordinates separated by a comma, in key-window coordinates. Text payloads
contain the text to deliver to the focused input. A successful input response
has an empty payload. An invalid payload, unavailable provider or rejected
input returns a failure diagnostic using the same response header.

`nashi tap x,y` and `nashi type text` select the session as observation commands
do. The explicit NashiHost server can supply tap and text providers returning
whether delivery succeeded. UIKit handles a tap in the key window through
its existing touch injection path (docs/spec/UIKit/TouchEvents.md). UIKit delivers text to the key window’s focused `UIKeyInput` via `insertText(_:)`.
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
uses the same point payload as tap. UIKit hit-tests the point and looks for a
key-input view along its ancestor chain, requests first-responder focus, and
checks that it acquired focus. Explicit host servers use their tap provider to
handle focus requests.

For element selectors, the launcher reads request 5, visits visible nodes in
preorder, matches the selector exactly and uses the center of the matching
rootFrame. Ambiguity produces a diagnostic listing candidate centers. `--nth`
selects a one-based candidate. The launcher accepts `--count` with a positive
integer, `--long` with finite positive seconds, and `type --submit`. Counts
above one, long taps and submission report unimplemented (exit 4) before
sending any input until the corresponding delivery paths exist.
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
