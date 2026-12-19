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

func probe_CoreGraphics_CGAffineTransform_concatenation_rounding_0(_ r: Recorder) {
    let e: CGFloat = 1 + 0x1p-27
    let f: CGFloat = 1 + 0x1p-26
    let a = CGAffineTransform(e, -f, e, -f, e, -f)
    let b = CGAffineTransform(e, e, 1, 1, 0, 0)
    let t = a.concatenating(b)
    r.record("components", values(t))
    r.record("bits", bits(t))
}
