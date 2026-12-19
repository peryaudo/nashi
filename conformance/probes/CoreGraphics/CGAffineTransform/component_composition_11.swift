// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

// The full initializer call is ambiguous on the simulator. Omit translation
// to select the defaulted initializer, then assign the same translation.
private func makeComponents(scale: CGSize, horizontalShear: CGFloat, rotation: CGFloat, translation: CGVector) -> CGAffineTransformComponents {
    var c = CGAffineTransformComponents(scale: scale, horizontalShear: horizontalShear, rotation: rotation)
    c.translation = translation
    return c
}

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_component_composition_11(_ r: Recorder) {
    r.record("matrix", values(CGAffineTransform(makeComponents(scale: CGSize(width: 2, height: 3), horizontalShear: 0.5, rotation: .pi/6, translation: CGVector(dx: 10, dy: 20)))))
}
