// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGMutablePath_addRelativeArc_center_radius_startAngle_delta_transform(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: .zero)
    p.addRelativeArc(center: .zero, radius: 2, startAngle: 0, delta: .pi, transform: .identity)
    r.record("compiled", true)
}
