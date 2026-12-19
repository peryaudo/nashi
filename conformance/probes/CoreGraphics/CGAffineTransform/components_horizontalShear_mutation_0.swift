// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ c: CGAffineTransformComponents) -> [Double] {
    [c.scale.width, c.scale.height, c.horizontalShear, c.rotation, c.translation.dx, c.translation.dy].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_components_horizontalShear_mutation_0(_ r: Recorder) {
    var c = CGAffineTransformComponents()
    c.horizontalShear = -0.75
    r.record("components", values(c))
}
