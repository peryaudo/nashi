// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_gray_every_mode_alpha_compositing(_ r: Recorder) {
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    let modes: [(String, CGBlendMode)] = [("copy", .copy), ("clear", .clear), ("sourceIn", .sourceIn), ("sourceOut", .sourceOut), ("sourceAtop", .sourceAtop), ("destinationOver", .destinationOver), ("destinationIn", .destinationIn), ("destinationOut", .destinationOut), ("destinationAtop", .destinationAtop), ("xor", .xor), ("plusDarker", .plusDarker), ("plusLighter", .plusLighter)]
    let pairs: [(CGFloat, CGFloat)] = [(0.8, 0.35), (0.2, 0.9)]
    for (name, mode) in modes {
        for (destination, source) in pairs {
            for destinationAlpha in [0.5, 1] as [CGFloat] {
                for sourceAlpha in [1, 0.6] as [CGFloat] {
                    let c = CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceGray(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    c.setFillColor(gray: destination, alpha: destinationAlpha)
                    c.fill(full)
                    c.setBlendMode(mode)
                    c.setFillColor(gray: source, alpha: sourceAlpha)
                    // The left column of this band is half covered.
                    c.fill(CGRect(x: 8.5, y: 0, width: 8, height: 24))
                    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                    let samples = [4, 8, 12].map { x in
                        (0..<2).map { Double(bytes[12 * c.bytesPerRow + x * 2 + $0]) / 255 }
                    }
                    r.record("\(name) destination \(Int(destination * 100)) \(Int(destinationAlpha * 100)) source \(Int(source * 100)) \(Int(sourceAlpha * 100))",
                             samples, as: .sample)
                }
            }
        }
    }
}
