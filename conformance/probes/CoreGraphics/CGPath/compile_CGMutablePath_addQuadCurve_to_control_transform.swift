// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGMutablePath_addQuadCurve_to_control_transform(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: .zero)
    p.addQuadCurve(to: .zero, control: .zero, transform: .identity)
    r.record("compiled", true)
}
