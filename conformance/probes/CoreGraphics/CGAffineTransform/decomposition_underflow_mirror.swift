// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_decomposition_underflow_mirror(_ r: Recorder) {
    let t = CGAffineTransform(scaleX: 1e-200, y: -1e-200)
    let determinant = Double(t.a) * Double(t.d) - Double(t.b) * Double(t.c)
    let c = t.decomposed()
    let numbers = [c.scale.width, c.scale.height, c.horizontalShear, c.rotation, c.translation.dx, c.translation.dy].map { Double($0) }
    r.record("determinantBits", String(determinant.bitPattern, radix: 16))
    r.record("components", numbers)
    r.record("componentBits", numbers.map { String($0.bitPattern, radix: 16) })
}
