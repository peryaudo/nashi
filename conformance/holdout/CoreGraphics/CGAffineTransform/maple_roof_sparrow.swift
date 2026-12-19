// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_maple_roof_sparrow(_ r: Recorder) {
    let a = CGAffineTransform(a: 2, b: 3, c: -4, d: 5, tx: 7, ty: -11)
    let b = CGAffineTransform(a: -9, b: 12, c: 7, d: -5, tx: 15, ty: -8)
    let c = CGAffineTransform(scaleX: 0.25, y: -2)
    r.record("components", values(a.concatenating(b)))
}
