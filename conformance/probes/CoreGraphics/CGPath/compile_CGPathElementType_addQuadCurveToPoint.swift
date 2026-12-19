// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGPathElementType_addQuadCurveToPoint(_ r: Recorder) {
    let _: CGPathElementType = .addQuadCurveToPoint
    r.record("compiled", true)
}
