// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_pebble_cove_drift(_ r: Recorder) {
    let a = CGAffineTransform(a: 2, b: 3, c: -4, d: 5, tx: 7, ty: -11)
    let b = CGAffineTransform(a: 13, b: -17, c: 19, d: 23, tx: -29, ty: 31)
    let c = CGAffineTransform(scaleX: -0.5, y: 4)
    r.record("components", values(a.concatenating(b).concatenating(c)))
}
