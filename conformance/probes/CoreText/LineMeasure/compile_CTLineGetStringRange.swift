// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTLineGetStringRange(_ r: Recorder) {
    let _: (CTLine) -> CFRange = CTLineGetStringRange
    r.record("compiled", true)
}
