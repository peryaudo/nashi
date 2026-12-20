// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFrameGetStringRange(_ r: Recorder) {
    let _: (CTFrame) -> CFRange = CTFrameGetStringRange
    r.record("compiled", true)
}
