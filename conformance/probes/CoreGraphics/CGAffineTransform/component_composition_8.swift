// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_component_composition_8(_ r: Recorder) {
    r.record("matrix", values(CGAffineTransform(CGAffineTransformComponents(horizontalShear: 0.5, rotation: .pi/6))))
}
