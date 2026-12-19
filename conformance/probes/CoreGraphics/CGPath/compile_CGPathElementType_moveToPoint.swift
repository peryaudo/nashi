// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGPathElementType_moveToPoint(_ r: Recorder) {
    let _: CGPathElementType = .moveToPoint
    r.record("compiled", true)
}
