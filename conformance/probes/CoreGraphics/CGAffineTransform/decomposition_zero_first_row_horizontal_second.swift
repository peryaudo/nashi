// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_decomposition_zero_first_row_horizontal_second(_ r: Recorder) {
    let t = CGAffineTransform(0, 0, 3, 0, 0, 0)
    let c = t.decomposed()
    let numbers = [c.scale.width, c.scale.height, c.horizontalShear, c.rotation, c.translation.dx, c.translation.dy].map { Double($0) }
    r.record("components", numbers)
    r.record("componentBits", numbers.map { String($0.bitPattern, radix: 16) })
}
