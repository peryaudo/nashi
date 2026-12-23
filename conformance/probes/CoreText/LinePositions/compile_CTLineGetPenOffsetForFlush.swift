// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_compile_CTLineGetPenOffsetForFlush(_ r: Recorder) {
    let _: (CTLine, CGFloat, Double) -> Double = CTLineGetPenOffsetForFlush
    r.record("compiled", true)
}
