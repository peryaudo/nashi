// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_pigeon_behind_railing(_ r: Recorder) {
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    let modes: [(String, CGBlendMode)] = [("screen", .screen), ("destinationAtop", .destinationAtop), ("hue", .hue)]
    for (name, mode) in modes {
        for destinationAlpha in [0.4, 0.9] as [CGFloat] {
            for sourceAlpha in [0.8, 0.3] as [CGFloat] {
                let c = CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: CGColorSpaceCreateDeviceGray(),
                                  bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)!
                c.setFillColor(gray: 0.3, alpha: destinationAlpha)
                c.fill(full)
                // Antialiased clip with half-covered left and right columns.
                c.clip(to: CGRect(x: 6.5, y: 0, width: 8, height: 24))
                c.setBlendMode(mode)
                c.beginTransparencyLayer(auxiliaryInfo: nil)
                c.setFillColor(gray: 0.9, alpha: sourceAlpha)
                c.fill(CGRect(x: 6, y: 0, width: 8, height: 24))
                c.endTransparencyLayer()
                let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                // Stored byte outside, at both half-covered columns and inside.
                let samples = [4, 6, 12, 14].map { column in
                    Double(bytes[12 * c.bytesPerRow + column]) / 255
                }
                r.record("\(name) destination \(Int(destinationAlpha * 100)) source \(Int(sourceAlpha * 100))", samples, as: .sample)
            }
        }
    }
}
