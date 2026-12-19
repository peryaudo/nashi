// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_olive_orchard_basket(_ r: Recorder) {
    let a = CGAffineTransform(a: 2, b: 3, c: -4, d: 5, tx: 7, ty: -11)
    var b = a
    b.a = b.a.nextDown
    r.record("equal", a == b)
}
