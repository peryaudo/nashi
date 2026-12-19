// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_components_default_mutation(_ r: Recorder) {
    var c = CGAffineTransformComponents()
    c.translation = CGVector(dx: 2, dy: -3)
    r.record("components", [c.scale.width, c.scale.height, c.horizontalShear, c.rotation, c.translation.dx, c.translation.dy].map { Double($0) })
}
