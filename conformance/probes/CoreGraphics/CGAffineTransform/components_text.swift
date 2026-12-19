// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_components_text(_ r: Recorder) {
    let t = CGAffineTransformComponents(scale: CGSize(width: 2, height: 3), horizontalShear: 0.5, rotation: .pi/6, translation: CGVector(dx: 10, dy: 20))
    r.record("description", String(describing: t))
    r.record("interpolation", "\(t)")
}
