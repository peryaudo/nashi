// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_quality_state(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    
    let values: [CGInterpolationQuality] = [.default, .none, .low, .medium, .high]
    r.record("initial", c.interpolationQuality.rawValue)
    r.record("set", values.map { value in c.interpolationQuality = value; return c.interpolationQuality.rawValue })
    if let unknown = CGInterpolationQuality(rawValue: 1000) { c.interpolationQuality = unknown; r.record("unknown", c.interpolationQuality.rawValue) }
}
