// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_type_CGPathElementType(_ r: Recorder) {
    let _: CGPathElementType.Type = CGPathElementType.self
    r.record("compiled", true)
}
