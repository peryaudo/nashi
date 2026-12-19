// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_inverse_translation_y_rounding(_ r: Recorder) {
    let t = CGAffineTransform(2, 3, -3, 7, -9, -11)
    let inverse = t.inverted()
    let components = [inverse.a, inverse.b, inverse.c, inverse.d, inverse.tx, inverse.ty].map { Double($0) }
    r.record("components", components)
    r.record("bits", components.map { String($0.bitPattern, radix: 16) })

    let x = -Double(t.tx)
    let y = -Double(t.ty)
    let b = Double(inverse.b)
    let d = Double(inverse.d)
    let first = x * b
    let second = y * d
    let candidates = [first + second, second.addingProduct(x, b), first.addingProduct(y, d)]
    r.record("tyCandidateBits", candidates.map { String($0.bitPattern, radix: 16) })
}
