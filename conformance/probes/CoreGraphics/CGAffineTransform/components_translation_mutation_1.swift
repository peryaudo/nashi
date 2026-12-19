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

private func values(_ c: CGAffineTransformComponents) -> [Double] {
    [c.scale.width, c.scale.height, c.horizontalShear, c.rotation, c.translation.dx, c.translation.dy].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_components_translation_mutation_1(_ r: Recorder) {
    var c = makeComponents(scale: CGSize(width: 2, height: 3), horizontalShear: 0.5, rotation: .pi/6, translation: CGVector(dx: 10, dy: 20))
    c.translation = CGVector(dx: -4, dy: 6)
    r.record("components", values(c))
}
