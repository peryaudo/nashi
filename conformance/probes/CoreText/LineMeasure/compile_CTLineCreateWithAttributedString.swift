// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTLineCreateWithAttributedString(_ r: Recorder) {
    let _: (CFAttributedString) -> CTLine = CTLineCreateWithAttributedString
    r.record("compiled", true)
}
