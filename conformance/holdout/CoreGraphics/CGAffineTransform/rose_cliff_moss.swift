// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_rose_cliff_moss(_ r: Recorder) {
    let t = CGAffineTransform(2, -3, 4, -6, -7, 9)
    let inverse = t.inverted()
    r.record("components", values(inverse))
}
