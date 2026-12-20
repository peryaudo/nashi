// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CFRangeMake(_ r: Recorder) {
    let _: (CFIndex, CFIndex) -> CFRange = CFRangeMake
    r.record("compiled", true)
}
