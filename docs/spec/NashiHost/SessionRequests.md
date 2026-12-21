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
Geometry and appearance components are emitted as floating-point numbers. A
non-finite component prevents a successful tree response.
The error payload is `session tree contains non-finite FIELD (VALUE) in CLASS at PATH`,
where CLASS is the view's concrete class name and PATH is the list of zero-based
child indices from the key window (for example, `[]` for the window and `[1, 0]`
for the first child of its second subview). Views are checked in depth-first
preorder, with bounds and transform checked before derived frame geometry.
FIELD names the affected snapshot field, including `frame`, `bounds`,
`transform`, and `alpha`. VALUE is the first non-finite component of that
field in serialization order, spelled `inf`, `-inf`, or `nan`. Components
are neither replaced nor clamped.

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
its existing touch injection path (docs/spec/UIKit/TouchEvents.md). UIKit rejects
text requests with `session has no text input provider`.
`UIKit/TextInput` will supply first-responder focus and key input, including
`UIKeyInput` and `UITextField`. Its public oracle observations are retained in
`docs/spec/UIKit/TouchEvents.md`.

The live minimal-app scenario records the launch through XCUITest and compares
its tree with the Linux target. The explicit NashiHost provider replay test
checks that the tap and Unicode text requests reach a running host app. The
UIKit launch fixture test checks that a text request fails with the diagnostic
above. UIKit focus, editing, and external text delivery await `UIKit/TextInput`.
