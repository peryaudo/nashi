// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTLine_equal(_ r: Recorder) {
    let _: (CTLine, CTLine) -> Bool = { $0 == $1 }
    r.record("compiled", true)
}
