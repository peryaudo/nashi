// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_quality_raw_values(_ r: Recorder) {
    let values: [CGInterpolationQuality] = [.default, .none, .low, .medium, .high]
    r.record("raw", values.map { $0.rawValue })
    r.record("roundTrip", values.map { CGInterpolationQuality(rawValue: $0.rawValue) == $0 })
}
