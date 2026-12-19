// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_quality_codable(_ r: Recorder) {
    let values: [CGInterpolationQuality] = [.default, .none, .low, .medium, .high]
    let data = try! JSONEncoder().encode(values)
    r.record("json", String(data: data, encoding: .utf8)!)
    r.record("roundTrip", (try! JSONDecoder().decode([CGInterpolationQuality].self, from: data)) == values)
}
