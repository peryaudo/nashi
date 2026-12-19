// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_quality_descriptions(_ r: Recorder) {
    let values: [CGInterpolationQuality] = [.default, .none, .low, .medium, .high]
    r.record("description", values.map { String(describing: $0) })
    r.record("debug", values.map { String(reflecting: $0) })
}
