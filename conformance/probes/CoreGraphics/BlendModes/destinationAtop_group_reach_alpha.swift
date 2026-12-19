// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_destinationAtop_group_reach_alpha(_ r: Recorder) {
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
    for paint in [false, true] {
        let c = bitmap()
        c.setFillColor(red: 0.8, green: 0.1, blue: 0.4, alpha: 1)
        c.fill(full)
        c.clip(to: CGRect(x: 0, y: 0, width: 16, height: 24))
        c.setBlendMode(.destinationAtop)
        c.setAlpha(0.5)
        c.beginTransparencyLayer(auxiliaryInfo: nil)
        if paint {
            c.setBlendMode(.normal)
            c.setFillColor(red: 0.2, green: 0.9, blue: 0.6, alpha: 0.6)
            c.fill(center)
        }
        c.endTransparencyLayer()
        results.append(samples(c))
    }
    r.record("samples", results, as: .sample)
}
