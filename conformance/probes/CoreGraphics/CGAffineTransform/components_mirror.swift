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

func probe_CoreGraphics_CGAffineTransform_components_mirror(_ r: Recorder) {
    let mirror = Mirror(reflecting: makeComponents(scale: CGSize(width: 2, height: 3), horizontalShear: 0.5, rotation: .pi/6, translation: CGVector(dx: 10, dy: 20)))
    let types: [Any.Type] = [CGSize.self, CGFloat.self, CGFloat.self, CGVector.self]
    r.record("labels", mirror.children.map { $0.label ?? "" })
    r.record("style", String(describing: mirror.displayStyle))
    r.record("subjectMatches", mirror.subjectType == CGAffineTransformComponents.self)
    r.record("typesMatch", zip(mirror.children, types).map { type(of: $0.0.value) == $0.1 })
}
