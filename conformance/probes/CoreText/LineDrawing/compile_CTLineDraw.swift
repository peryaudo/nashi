// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_compile_CTLineDraw(_ r: Recorder) {
    let _: (CTLine, CGContext) -> Void = CTLineDraw
    r.record("compiled", true)
}
