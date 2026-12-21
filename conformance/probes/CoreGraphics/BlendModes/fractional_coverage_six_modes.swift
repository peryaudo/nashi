// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_fractional_coverage_six_modes(_ r: Recorder) {
    let modes: [(String, CGBlendMode)] = [
        ("sourceOut", .sourceOut),
        ("destinationAtop", .destinationAtop),
        ("plusLighter", .plusLighter),
        ("plusDarker", .plusDarker),
        ("colorDodge", .colorDodge),
        ("colorBurn", .colorBurn),
    ]
    for (name, mode) in modes {
        let c = CGContext(data: nil, width: 8, height: 8, bitsPerComponent: 8,
                          bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        c.setFillColor(red: 0.7, green: 0.5, blue: 0.85, alpha: 0.75)
        c.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        c.setBlendMode(mode)
        c.setAlpha(0.8)
        c.setFillColor(red: 0.9, green: 0.3, blue: 0.6, alpha: 1)
        c.fill(CGRect(x: 0.5, y: 2, width: 2, height: 4))

        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        // Both half-covered edges, a fully covered pixel, and the untouched backdrop.
        let samples = [0, 1, 2, 4].map { x in
            let offset = 4 * c.bytesPerRow + x * 4
            return (0..<4).map { channel in Double(bytes[offset + channel]) / 255 }
        }
        r.record(name, samples, as: .sample)
    }
}
