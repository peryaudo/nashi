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

The target declares the view and layer properties read by a structural snapshot
in `Sources/UIKit/UIView.swift` and `Sources/QuartzCore/CALayer.swift`, using
the signatures from their respective API inventories. Their accessors trap
until the model implementations are supplied by `UIKit/UIViewOnTarget` and
`QuartzCore/CALayerOnTarget`. The structural recorder is built for the target and shares the oracle snapshot schema.
The public `nested_views` source typechecks and links with the Nashi compiler
and target ProbeKit, and its direct execution reaches the `UIView.init(frame:)`
unimplemented trap. The sample probes await target bitmap
rendering and sampling support. At the baseline before UIKit was available,
`make conform FILTER=UIKit/Snapshot` reported 0/3 PASS (3 FAIL), all build errors
at the UIKit import.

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

The oracle goldens for both sample probes contain a single `sample` record named `rgba`,
with five RGBA arrays in the requested order and no screenshots:

- `sample_translucent_child`: samples (36, 12) and (44, 16) in the resized root are
  `[0.498039, 0, 0.501961, 1]`. The other three samples at (36, 35), (8, 12), and
  (57, 40) are `[1, 0, 0, 1]`. The blending and the asymmetric positions show the
  translucent child at its expected top-left coordinates after resizing the root.
- `sample_offset_bounds`: the first sample at (30, 12) is `[0, 1, 0, 1]` and the
  remaining four are `[0.4, 0.2, 0.101961, 0.501961]`. The opaque child at (36, 20)
  in the root's bounds coordinate system is sampled relative to the bounds origin
  (11, 13). The background components are premultiplied by alpha.
