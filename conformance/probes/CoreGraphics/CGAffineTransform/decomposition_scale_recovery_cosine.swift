// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_decomposition_scale_recovery_cosine(_ r: Recorder) {
    let t = CGAffineTransform(3, 1, 0, 2, 0, 0)
    let c = t.decomposed()
    let numbers = [c.scale.width, c.scale.height, c.horizontalShear, c.rotation, c.translation.dx, c.translation.dy].map { Double($0) }
    r.record("components", numbers)
    r.record("componentBits", numbers.map { String($0.bitPattern, radix: 16) })
}
