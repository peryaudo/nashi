// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGPathElementType_rawValue(_ r: Recorder) {
    let _: Int32 = CGPathElementType.moveToPoint.rawValue
    r.record("compiled", true)
}
