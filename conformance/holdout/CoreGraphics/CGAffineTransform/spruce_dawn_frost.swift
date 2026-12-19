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

func probe_CoreGraphics_CGAffineTransform_spruce_dawn_frost(_ r: Recorder) {
    let t = CGAffineTransform(translationX: -8, y: 12)
    let inverse = t.inverted()
    r.record("components", values(inverse))
    r.record("bits", bits(inverse))
}
