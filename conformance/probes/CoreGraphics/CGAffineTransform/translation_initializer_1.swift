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

func probe_CoreGraphics_CGAffineTransform_translation_initializer_1(_ r: Recorder) {
    let t = CGAffineTransform(translationX: 0, y: -0.0)
    r.record("components", values(t))
    r.record("bits", bits(t))
}
