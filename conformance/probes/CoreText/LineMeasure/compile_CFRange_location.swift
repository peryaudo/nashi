// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CFRange_location(_ r: Recorder) {
    let _: (inout CFRange, CFIndex) -> Void = { $0.location = $1 }
    let _: (CFRange) -> CFIndex = { $0.location }
    r.record("compiled", true)
}
