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
- `sample_offset_bounds` and `sample_translucent_child` now typecheck against
  the Nashi target recorder with `r.samples`. In `harness/probekit-view-samples`,
  `sample_offset_bounds` also linked with a main-actor entry point calling the
  unchanged public probe with its `Recorder`. The executable exited with status
  132 and printed `nashi: unimplemented API reached: UIView.init(frame:)`.
  Both await `UIKit/UIViewOnTarget` and `QuartzCore/LayerRender` for compared
  results.

During `UIKit/SessionTreeNonFiniteReport`, the same filtered conformance run
still reported `public 0/3 PASS (3 FAIL)`. All three probes fail at `import
UIKit` in the configured probe build. The session request tests use the built
UIKit target directly and pass.
