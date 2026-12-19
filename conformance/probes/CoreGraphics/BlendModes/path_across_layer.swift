// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_path_across_layer(_ r: Recorder) {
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
    let c = bitmap()
    c.addRect(center)
    c.beginTransparencyLayer(auxiliaryInfo: nil)
    let inside = c.isPathEmpty
    c.addRect(CGRect(x: 0, y: 0, width: 8, height: 24))
    c.endTransparencyLayer()
    r.record("emptyInside", inside)
    r.record("emptyAfter", c.isPathEmpty)
    c.setFillColor(red: 0.2, green: 0.9, blue: 0.6, alpha: 1)
    c.fillPath()
    r.record("samples", samples(c), as: .sample)
}
