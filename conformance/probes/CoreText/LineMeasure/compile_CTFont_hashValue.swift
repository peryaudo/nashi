// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFont_hashValue(_ r: Recorder) {
    let _: (CTFont) -> Int = { $0.hashValue }
    r.record("compiled", true)
}
