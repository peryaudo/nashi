// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_compile_CTLineGetStringIndexForPosition(_ r: Recorder) {
    let _: (CTLine, CGPoint) -> CFIndex = CTLineGetStringIndexForPosition
    r.record("compiled", true)
}
