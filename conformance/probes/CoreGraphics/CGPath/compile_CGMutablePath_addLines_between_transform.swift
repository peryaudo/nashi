// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGMutablePath_addLines_between_transform(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: .zero)
    p.addLines(between: [.zero, CGPoint(x: 2, y: 3)], transform: .identity)
    r.record("compiled", true)
}
