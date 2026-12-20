// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CFRange_init(_ r: Recorder) {
    let _: () -> CFRange = CFRange.init
    r.record("compiled", true)
}
