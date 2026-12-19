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

func probe_CoreGraphics_CGAffineTransform_lavender_dell_butterfly(_ r: Recorder) {
    let t = makeComponents(scale: CGSize(width: 2, height: 3), horizontalShear: -0.25, rotation: .pi/6, translation: CGVector(dx: 10, dy: 20))
    r.record("description", String(describing: t))
    r.record("interpolation", "\(t)")
}
