// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFrameGetLineOrigins(_ r: Recorder) {
    let _: (CTFrame, CFRange, UnsafeMutablePointer<CGPoint>) -> Void = CTFrameGetLineOrigins
    r.record("compiled", true)
}
