// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFrameGetLines(_ r: Recorder) {
    let _: (CTFrame) -> CFArray = CTFrameGetLines
    r.record("compiled", true)
}
