// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_translated_order_0(_ r: Recorder) {
    let t = CGAffineTransform(rotationAngle: .pi / 4)
    let added = CGAffineTransform(translationX: 3, y: -7)
    r.record("result", values(t.translatedBy(x: 3, y: -7)))
    r.record("prepend", values(added.concatenating(t)))
    r.record("append", values(t.concatenating(added)))
}
