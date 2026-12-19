// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_type_CGPathElement(_ r: Recorder) {
    let _: CGPathElement.Type = CGPathElement.self
    r.record("compiled", true)
}
