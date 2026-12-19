<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/Snapshot

After adding the declaration-only view and layer APIs in
`UIKit/SnapshotDeclarations`, `make conform FILTER=UIKit/Snapshot` reported
`public 0/3 PASS (3 FAIL)` with build errors at `import UIKit`. The area is
still built with the official toolchain until its target support is ready.
The following probes remain unskipped:

- `nested_views` typechecks and links against the Nashi target recorder. Running
  it directly with the target toolchain reaches the `UIView.init(frame:)`
  unimplemented API trap. It awaits `QuartzCore/CALayerOnTarget` and
  `UIKit/UIViewOnTarget`.
- `sample_offset_bounds` and `sample_translucent_child` additionally await
  `harness/probekit-view-samples` and `QuartzCore/LayerRender`.
