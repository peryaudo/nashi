// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_compile_type_CGInterpolationQuality(_ r: Recorder) {
    let _: Any.Type = CGInterpolationQuality.self
    r.record("compiles", true)
}
