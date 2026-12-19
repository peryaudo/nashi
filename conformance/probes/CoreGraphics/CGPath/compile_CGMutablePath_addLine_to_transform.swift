// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGMutablePath_addLine_to_transform(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: .zero)
    p.addLine(to: .zero, transform: .identity)
    r.record("compiled", true)
}
