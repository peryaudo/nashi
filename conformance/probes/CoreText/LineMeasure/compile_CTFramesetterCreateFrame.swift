// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFramesetterCreateFrame(_ r: Recorder) {
    let _: (CTFramesetter, CFRange, CGPath, CFDictionary?) -> CTFrame = CTFramesetterCreateFrame
    r.record("compiled", true)
}
