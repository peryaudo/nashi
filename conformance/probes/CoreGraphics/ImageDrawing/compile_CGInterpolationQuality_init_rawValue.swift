// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_compile_CGInterpolationQuality_init_rawValue(_ r: Recorder) {
    let _: (Int32) -> CGInterpolationQuality? = { CGInterpolationQuality(rawValue: $0) }
    r.record("compiles", true)
}
