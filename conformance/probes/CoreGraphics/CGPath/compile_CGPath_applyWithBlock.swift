// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGPath_applyWithBlock(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: .zero)
    func forward(_ path: CGPath, _ block: (UnsafePointer<CGPathElement>) -> Void) { path.applyWithBlock(block) }
    forward(p) { _ in }
    r.record("compiled", true)
}
