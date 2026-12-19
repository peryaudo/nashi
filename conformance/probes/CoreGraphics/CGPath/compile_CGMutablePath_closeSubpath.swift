// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGMutablePath_closeSubpath(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: .zero)
    p.closeSubpath()
    r.record("compiled", true)
}
