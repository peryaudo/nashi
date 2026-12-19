// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGMutablePath_addRects_transform(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: .zero)
    p.addRects([CGRect(x: 0, y: 0, width: 2, height: 3)], transform: .identity)
    r.record("compiled", true)
}
