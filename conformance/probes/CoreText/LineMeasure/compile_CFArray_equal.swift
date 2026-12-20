// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CFArray_equal(_ r: Recorder) {
    let _: (CFArray, CFArray) -> Bool = { $0 == $1 }
    r.record("compiled", true)
}
