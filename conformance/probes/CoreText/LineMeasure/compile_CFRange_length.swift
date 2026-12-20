// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CFRange_length(_ r: Recorder) {
    let _: (inout CFRange, CFIndex) -> Void = { $0.length = $1 }
    let _: (CFRange) -> CFIndex = { $0.length }
    r.record("compiled", true)
}
