// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGPath_isRect(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: .zero)
    let _: Bool = p.isRect(nil)
    r.record("compiled", true)
}
