// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_equality_adjacent_1(_ r: Recorder) {
    let a = CGAffineTransform(a: 2, b: 3, c: -4, d: 5, tx: 7, ty: -11)
    var b = a
    b.b = b.b.nextUp
    r.record("equal", a == b)
}
