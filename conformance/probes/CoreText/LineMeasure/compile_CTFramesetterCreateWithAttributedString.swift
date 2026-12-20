// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFramesetterCreateWithAttributedString(_ r: Recorder) {
    let _: (CFAttributedString) -> CTFramesetter = CTFramesetterCreateWithAttributedString
    r.record("compiled", true)
}
