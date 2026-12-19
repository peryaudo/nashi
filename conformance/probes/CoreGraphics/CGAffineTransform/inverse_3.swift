// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_inverse_3(_ r: Recorder) {
    let t = CGAffineTransform(scaleX: 1e-200, y: 1e-200)
    let inverse = t.inverted()
    r.record("components", values(inverse))
}
