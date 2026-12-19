// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGPath_apply_info_function(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: .zero)
    let callback: CGPathApplierFunction = { _, _ in }
    p.apply(info: nil, function: callback)
    r.record("compiled", true)
}
