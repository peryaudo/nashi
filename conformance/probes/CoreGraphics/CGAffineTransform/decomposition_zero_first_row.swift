// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_decomposition_zero_first_row(_ r: Recorder) {
    let t = CGAffineTransform(0, 0, 3, 4, 5, 6)
    let c = t.decomposed()
    let recomposed = CGAffineTransform(c)
    r.record("components", [c.scale.width, c.scale.height, c.horizontalShear, c.rotation, c.translation.dx, c.translation.dy].map { Double($0) })
    r.record("matrix", [recomposed.a, recomposed.b, recomposed.c, recomposed.d, recomposed.tx, recomposed.ty].map { Double($0) })
    r.record("recomposedEquals", recomposed == t)
}
