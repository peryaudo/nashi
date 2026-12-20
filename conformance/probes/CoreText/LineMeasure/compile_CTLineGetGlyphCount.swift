// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTLineGetGlyphCount(_ r: Recorder) {
    let _: (CTLine) -> CFIndex = CTLineGetGlyphCount
    r.record("compiled", true)
}
