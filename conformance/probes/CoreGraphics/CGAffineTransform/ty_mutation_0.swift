// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_ty_mutation_0(_ r: Recorder) {
    var t = CGAffineTransform(a: 2, b: 3, c: -4, d: 5, tx: 7, ty: -11)
    t.ty = -3.5
    r.record("components", values(t))
}
