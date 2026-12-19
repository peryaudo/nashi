// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGPathElementType_addCurveToPoint(_ r: Recorder) {
    let _: CGPathElementType = .addCurveToPoint
    r.record("compiled", true)
}
