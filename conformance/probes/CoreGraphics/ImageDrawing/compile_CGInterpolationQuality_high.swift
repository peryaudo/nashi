// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_compile_CGInterpolationQuality_high(_ r: Recorder) {
    let _: CGInterpolationQuality = .high
    r.record("compiles", true)
}
