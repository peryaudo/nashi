// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFramesetter_equal(_ r: Recorder) {
    let _: (CTFramesetter, CTFramesetter) -> Bool = { $0 == $1 }
    r.record("compiled", true)
}
