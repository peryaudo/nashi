// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_golden_pond_reed(_ r: Recorder) {
    let t = CGAffineTransform(scaleX: 3, y: 0)
    let inverse = t.inverted()
    r.record("components", values(inverse))
}
