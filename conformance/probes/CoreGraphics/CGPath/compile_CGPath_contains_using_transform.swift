// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGPath_contains_using_transform(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: .zero)
    let _: Bool = p.contains(.zero, using: .winding, transform: .identity)
    r.record("compiled", true)
}
