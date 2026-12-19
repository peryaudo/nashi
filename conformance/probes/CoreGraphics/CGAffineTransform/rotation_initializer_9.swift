// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

private func bits(_ t: CGAffineTransform) -> [String] {
    values(t).map { String($0.bitPattern, radix: 16) }
}

func probe_CoreGraphics_CGAffineTransform_rotation_initializer_9(_ r: Recorder) {
    let t = CGAffineTransform(rotationAngle: -.pi / 2)
    r.record("components", values(t))
    r.record("bits", bits(t))
}
