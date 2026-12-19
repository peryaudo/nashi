// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_scaled_negative_identity_bits(_ r: Recorder) {
    let result = CGAffineTransform.identity.scaledBy(x: -1, y: -1)
    let numbers = [result.a, result.b, result.c, result.d, result.tx, result.ty].map { Double($0) }
    r.record("components", numbers)
    r.record("bits", numbers.map { String($0.bitPattern, radix: 16) })
    let angle = Double(result.decomposed().rotation)
    r.record("rotation", angle)
    r.record("rotationBits", String(angle.bitPattern, radix: 16))
}
