// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFramesetter_hashValue(_ r: Recorder) {
    let _: (CTFramesetter) -> Int = { $0.hashValue }
    r.record("compiled", true)
}
