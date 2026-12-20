// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CFAttributedString_hashValue(_ r: Recorder) {
    let _: (CFAttributedString) -> Int = { $0.hashValue }
    r.record("compiled", true)
}
