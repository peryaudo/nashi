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

The target's UIKit source set does not yet supply the snapshot API. This probe
awaits UIKit and the target snapshot support described in ProbeKit's README.
