// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFrameGetVisibleStringRange(_ r: Recorder) {
    let _: (CTFrame) -> CFRange = CTFrameGetVisibleStringRange
    r.record("compiled", true)
}
