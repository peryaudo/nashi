// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGMutablePath_addArc_tangent1End_tangent2End_radius_transform(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: .zero)
    p.addArc(tangent1End: CGPoint(x: 5, y: 0), tangent2End: CGPoint(x: 5, y: 5), radius: 1, transform: .identity)
    r.record("compiled", true)
}
