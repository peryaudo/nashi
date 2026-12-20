// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFramesetterSuggestFrameSizeWithConstraints(_ r: Recorder) {
    let _: (CTFramesetter, CFRange, CFDictionary?, CGSize, UnsafeMutablePointer<CFRange>?) -> CGSize = CTFramesetterSuggestFrameSizeWithConstraints
    r.record("compiled", true)
}
