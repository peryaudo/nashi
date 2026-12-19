// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_quality_transparency_layer(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.interpolationQuality = .none
    c.interpolationQuality = .low
    c.beginTransparencyLayer(auxiliaryInfo: nil)
    r.record("inside", c.interpolationQuality.rawValue)
    c.endTransparencyLayer()
    r.record("after", c.interpolationQuality.rawValue)
}
