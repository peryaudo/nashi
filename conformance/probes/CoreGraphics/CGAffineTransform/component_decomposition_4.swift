// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ c: CGAffineTransformComponents) -> [Double] {
    [c.scale.width, c.scale.height, c.horizontalShear, c.rotation, c.translation.dx, c.translation.dy].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_component_decomposition_4(_ r: Recorder) {
    r.record("components", values(CGAffineTransform(CGAffineTransformComponents(translation: CGVector(dx: 10, dy: 20))).decomposed()))
}
