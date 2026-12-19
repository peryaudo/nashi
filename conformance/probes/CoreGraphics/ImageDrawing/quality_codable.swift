// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_quality_codable(_ r: Recorder) {
    let type: Any.Type = [CGInterpolationQuality].self
    r.record("encodable", type is any Encodable.Type)
    r.record("decodable", type is any Decodable.Type)
}
