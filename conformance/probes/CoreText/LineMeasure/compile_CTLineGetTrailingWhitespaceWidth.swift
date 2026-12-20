// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTLineGetTrailingWhitespaceWidth(_ r: Recorder) {
    let _: (CTLine) -> Double = CTLineGetTrailingWhitespaceWidth
    r.record("compiled", true)
}
