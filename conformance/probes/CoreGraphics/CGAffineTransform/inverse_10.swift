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

func probe_CoreGraphics_CGAffineTransform_inverse_10(_ r: Recorder) {
    let t = CGAffineTransform(3, 0, 0, 11, 5, 0)
    let inverse = t.inverted()
    r.record("components", values(inverse))
    r.record("bits", bits(inverse))
}
