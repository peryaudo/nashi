// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_orchard_gate_copper(_ r: Recorder) {
    let t = CGAffineTransform(a: -3, b: 7, c: 5, d: -2, tx: 13, ty: 9)
    r.record("components", values(t))
}
