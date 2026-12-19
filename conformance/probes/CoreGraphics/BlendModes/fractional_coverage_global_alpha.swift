// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_fractional_coverage_global_alpha(_ r: Recorder) {
    let modes: [(String, CGBlendMode)] = [
        ("clear", .clear),
        ("copy", .copy),
        ("sourceIn", .sourceIn),
        ("destinationIn", .destinationIn),
    ]
    let alphas: [CGFloat] = [0.5, 1]
    for (name, mode) in modes {
        var results: [[[Double]]] = []
        for alpha in alphas {
            let c = CGContext(data: nil, width: 8, height: 8, bitsPerComponent: 8,
                              bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.setFillColor(red: 0.8, green: 0.1, blue: 0.4, alpha: 0.5)
            c.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
            c.setBlendMode(mode)
            c.setAlpha(alpha)
            c.setFillColor(red: 0.2, green: 0.9, blue: 0.6, alpha: 0.6)
            c.fill(CGRect(x: 0.5, y: 2, width: 2, height: 4))

            let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
            // Left edge, interior, right edge, and untouched destination.
            let samples = [0, 1, 2, 4].map { x in
                let offset = 4 * c.bytesPerRow + x * 4
                return (0..<4).map { channel in Double(bytes[offset + channel]) / 255 }
            }
            results.append(samples)
        }
        r.record(name, results, as: .sample)
    }
}
