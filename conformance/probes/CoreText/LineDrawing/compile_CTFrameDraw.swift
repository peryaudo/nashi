// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_compile_CTFrameDraw(_ r: Recorder) {
    let _: (CTFrame, CGContext) -> Void = CTFrameDraw
    r.record("compiled", true)
}
