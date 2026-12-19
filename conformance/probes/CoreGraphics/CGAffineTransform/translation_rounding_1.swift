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

func probe_CoreGraphics_CGAffineTransform_translation_rounding_1(_ r: Recorder) {
    let e: CGFloat = 1 + 0x1p-27
    let f: CGFloat = 1 + 0x1p-26
    let t = CGAffineTransform(-f, -f, e, e, 0, 0)
    let result = t.translatedBy(x: 1, y: e)
    r.record("components", values(result))
    r.record("bits", bits(result))
}
