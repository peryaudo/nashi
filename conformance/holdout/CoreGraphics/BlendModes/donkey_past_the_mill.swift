// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_donkey_past_the_mill(_ r: Recorder) {
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    let modes: [(String, CGBlendMode)] = [("multiply", .multiply), ("sourceAtop", .sourceAtop), ("hue", .hue)]
    for (name, mode) in modes {
        for destinationAlpha in [0.1, 0.4, 0.9] as [CGFloat] {
            for sourceAlpha in [0.8, 0.3] as [CGFloat] {
                for globalAlpha in [0.7] as [CGFloat] {
                    let c = CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceGray(),
                                      bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)!
                    c.setFillColor(gray: 0.3, alpha: destinationAlpha)
                    c.fill(full)
                    c.setBlendMode(mode)
                    c.setAlpha(globalAlpha)
                    c.beginTransparencyLayer(auxiliaryInfo: nil)
                    c.setFillColor(gray: 0.9, alpha: sourceAlpha)
                    c.fill(CGRect(x: 8, y: 0, width: 8, height: 24))
                    c.endTransparencyLayer()
                    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                    // Stored byte outside and inside the source band.
                    let samples = [4, 12].map { column in
                        Double(bytes[12 * c.bytesPerRow + column]) / 255
                    }
                    r.record("\(name) destination \(Int(destinationAlpha * 100)) source \(Int(sourceAlpha * 100)) global \(Int(globalAlpha * 100))", samples, as: .sample)
                }
            }
        }
    }
}
