// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_labeled_initializer_1(_ r: Recorder) {
    let t = CGAffineTransform(a: 0, b: -0.0, c: 0, d: 0, tx: 0, ty: 0)
    r.record("components", values(t))
}
