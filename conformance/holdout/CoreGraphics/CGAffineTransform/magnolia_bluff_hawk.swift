// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ c: CGAffineTransformComponents) -> [Double] {
    [c.scale.width, c.scale.height, c.horizontalShear, c.rotation, c.translation.dx, c.translation.dy].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_magnolia_bluff_hawk(_ r: Recorder) {
    let t = CGAffineTransform(2, 3, 4, 6, 7, -4)
    let c = t.decomposed()
    r.record("components", values(c))
    r.record("recomposedEquals", CGAffineTransform(c) == t)
}
