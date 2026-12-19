// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_compile_CGInterpolationQuality_rawValue(_ r: Recorder) {
    let _: (CGInterpolationQuality) -> Int32 = { $0.rawValue }
    r.record("compiles", true)
}
