// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

private func bits(_ t: CGAffineTransform) -> [String] {
    values(t).map { String($0.bitPattern, radix: 16) }
}

func probe_CoreGraphics_CGAffineTransform_inverse_0(_ r: Recorder) {
    let t = CGAffineTransform(a: 2, b: 3, c: -4, d: 5, tx: 7, ty: -11)
    let inverse = t.inverted()
    r.record("components", values(inverse))
    r.record("bits", bits(inverse))
}
