// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_alpha_only_layer_end_clip_compositing(_ r: Recorder) {
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    let modes: [(String, CGBlendMode)] = [("clear", .clear), ("sourceIn", .sourceIn), ("sourceOut", .sourceOut), ("sourceAtop", .sourceAtop), ("destinationOver", .destinationOver), ("destinationIn", .destinationIn), ("destinationOut", .destinationOut), ("destinationAtop", .destinationAtop), ("xor", .xor), ("plusDarker", .plusDarker), ("plusLighter", .plusLighter)]
    for (name, mode) in modes {
        for destinationAlpha in [0.25, 0.5, 0.75] as [CGFloat] {
            for sourceAlpha in [1, 0.6] as [CGFloat] {
                let c = CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: CGColorSpaceCreateDeviceGray(),
                                  bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)!
                c.setFillColor(gray: 0.8, alpha: destinationAlpha)
                c.fill(full)
                // Antialiased clip with half-covered left and right columns.
                c.clip(to: CGRect(x: 8.5, y: 0, width: 8, height: 24))
                c.setBlendMode(mode)
                c.beginTransparencyLayer(auxiliaryInfo: nil)
                c.setFillColor(gray: 0.35, alpha: sourceAlpha)
                c.fill(CGRect(x: 8, y: 0, width: 8, height: 24))
                c.endTransparencyLayer()
                let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                // Stored byte outside, at both half-covered columns and inside.
                let samples = [4, 8, 12, 16].map { column in
                    Double(bytes[12 * c.bytesPerRow + column]) / 255
                }
                r.record("\(name) destination \(Int(destinationAlpha * 100)) source \(Int(sourceAlpha * 100))", samples, as: .sample)
            }
        }
    }
}
