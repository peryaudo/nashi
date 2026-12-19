<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/Snapshot

This area exercises ProbeKit's structural snapshot of a detached UIKit view tree
in the simulator. The schema is specified in [ProbeKit's README](../../../conformance/ProbeKit/README.md).
The view class and its public hierarchy API are documented at
https://developer.apple.com/documentation/uikit/uiview.

The public `nested_views` probe records one snapshot of a root `UIView` with a
child and grandchild. The requested size differs from the root's initial size.
The descendants have distinct frames, colors, visibility and layer values so the
record can distinguish the nodes and their nesting. The oracle result is the
source of the recorded values. `UIView` is registered in the public class list.

The oracle golden `UIKit/Snapshot/nested_views.json` records:

- One `snapshot` record named `tree`, with three `UIView` nodes in a chain.
  The root frame and bounds are `[0, 0, 100, 80]` after resizing.
- The child frame is `[12, 8, 54, 40]`; the grandchild frame is
  `[5, 7, 20, 16]` and its `rootFrame` is `[17, 15, 20, 16]`.
- The root has white background and red tint. The child has blue background
  and inherits red tint. The grandchild has green background and black tint.
- The child has alpha and layer opacity 0.75 and corner radius 4. The
  grandchild is hidden, with alpha and layer opacity 1. The layer positions
  are `[50, 40]`, `[39, 28]`, and `[15, 15]`, respectively. All three layer
  transforms are the 16-component identity and each layer's bounds match its view.

The target's UIKit source set does not yet supply the snapshot API. This probe
awaits UIKit and the target snapshot support described in ProbeKit's README.
`make conform FILTER=UIKit/Snapshot` reports 0/1 PASS (1 FAIL), with a build
error at the UIKit import because that module is unavailable on the target.

## View samples

ProbeKit's sampling API uses the layout procedure of `snapshot` and the layer rendering API
documented at https://developer.apple.com/documentation/quartzcore/calayer/render(in:).
It records premultiplied RGBA bitmap bytes using the convention in
[BitmapContext](../CoreGraphics/BitmapContext.md#how-the-probes-record) and the sample tolerance
of PROMPT.md §7.3. The input and output schema is in the ProbeKit README.

The public `sample_translucent_child` probe records ordered samples inside and outside a
half-transparent blue subview of a red root. The root grows from 20 by 18 to 64 by 48 points,
and the subview is wholly outside the initial root. The asymmetric positions distinguish
vertical orientation and exercise the resized extent.

The public `sample_offset_bounds` probe records samples from a root with a half-transparent
background color and a bounds origin of (11, 13). An opaque green subview provides a position
marker. The samples distinguish premultiplied from straight color components and test whether
sample coordinates account for the bounds origin and vertical orientation.

Both sample probes await their simulator goldens. Their observed RGBA values, including the
stored alpha and coordinate behavior, remain to be established by those oracle results.
