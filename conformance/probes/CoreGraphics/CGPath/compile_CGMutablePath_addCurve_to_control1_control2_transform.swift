// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGMutablePath_addCurve_to_control1_control2_transform(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: .zero)
    p.addCurve(to: .zero, control1: .zero, control2: .zero, transform: .identity)
    r.record("compiled", true)
}
