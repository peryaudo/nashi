// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_labeled_initializer_2(_ r: Recorder) {
    let t = CGAffineTransform(a: -1, b: 0.5, c: 0.25, d: -2, tx: 3, ty: 4)
    r.record("components", values(t))
}
