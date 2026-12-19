<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/SolidColorViews

In `harness/probekit-view-samples`, all 398 public probes typechecked together
with the Nashi target compiler and its rebuilt ProbeKit. The target now declares
`UIView.center`, `UIView.insertSubview(_:at:)`, `UIView.sendSubviewToBack(_:)`
and `CALayer.anchorPoint` with unimplemented API traps.

The area's official-toolchain conformance run reported 0/398 PASS because
UIKit is unavailable in that build. The area awaits `UIKit/UIViewOnTarget` and
`QuartzCore/LayerRender` for compared target results and
`UIKit/SolidColorViewsOnTarget` to route the conformance run to the target.
