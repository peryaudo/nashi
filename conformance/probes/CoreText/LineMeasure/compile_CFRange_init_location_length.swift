// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CFRange_init_location_length(_ r: Recorder) {
    let _: (CFIndex, CFIndex) -> CFRange = CFRange.init(location:length:)
    r.record("compiled", true)
}
