// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGMutablePath_addArc_center_radius_startAngle_endAngle_clockwise_transform(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: .zero)
    p.addArc(center: .zero, radius: 2, startAngle: 0, endAngle: .pi, clockwise: false, transform: .identity)
    r.record("compiled", true)
}
