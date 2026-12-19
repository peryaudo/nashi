// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_ivory_island_tide(_ r: Recorder) {
    let t = CGAffineTransform(a: 2, b: 0, c: 0, d: -3, tx: 5, ty: 11)
    let added = CGAffineTransform(rotationAngle: .pi / 8)
    r.record("result", values(t.rotated(by: .pi / 8)))
    r.record("prepend", values(added.concatenating(t)))
    r.record("append", values(t.concatenating(added)))
}
