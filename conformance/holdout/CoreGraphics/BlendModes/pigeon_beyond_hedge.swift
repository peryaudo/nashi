// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_pigeon_beyond_hedge(_ r: Recorder) {
    func bitmap(_ format: CGImageAlphaInfo = .premultipliedLast) -> CGContext {
        CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                  space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: format.rawValue)!
    }
    func samples(_ c: CGContext, _ xs: [Int] = [4, 12, 20]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return xs.map { x in
            let offset = 12 * c.bytesPerRow + x * 4
            return (0..<4).map { channel in Double(bytes[offset + channel]) / 255 }
        }
    }
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    let center = CGRect(x: 8, y: 0, width: 8, height: 24)
    var results: [[[Double]]] = []
    let opacities: [CGFloat] = [1, 0.7]
    for opacity in opacities {
        let c = bitmap()
        c.setFillColor(red: 0.25, green: 0.7, blue: 0.85, alpha: 0.4)
        c.fill(full)
        c.setBlendMode(.destinationAtop)
        c.beginTransparencyLayer(auxiliaryInfo: nil)
        c.setBlendMode(.normal)
        c.setFillColor(red: 0.85, green: 0.35, blue: 0.15, alpha: opacity)
        c.fill(center)
        c.endTransparencyLayer()
        results.append(samples(c))
    }
    r.record("samples", results, as: .sample)
}
