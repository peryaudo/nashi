// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_restore_inside_layer_further_restore(_ r: Recorder) {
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
    c.setFillColor(red: 0.8, green: 0.1, blue: 0.4, alpha: 1)
    c.fill(full)
    c.setFillColor(red: 0.1, green: 0.7, blue: 0.9, alpha: 1)
    c.setAlpha(0.8)
    c.translateBy(x: 0, y: 1)
    c.saveGState()
    c.setFillColor(red: 0.9, green: 0.5, blue: 0.1, alpha: 1)
    c.setAlpha(0.5)
    c.translateBy(x: 0, y: 2)
    c.beginTransparencyLayer(auxiliaryInfo: nil)
    c.setFillColor(red: 0.2, green: 0.9, blue: 0.6, alpha: 1)
    c.setAlpha(0.7)
    c.translateBy(x: 0, y: 3)
    c.fill(CGRect(x: 0, y: 0, width: 8, height: 24))
    c.restoreGState()
    r.record("translationAfterRestore", Double(c.ctm.ty))
    c.fill(center)
    c.endTransparencyLayer()
    r.record("translationAfterEnd", Double(c.ctm.ty))
    c.fill(CGRect(x: 16, y: 0, width: 8, height: 24))
    r.record("beforeFurtherRestore", samples(c), as: .sample)
    c.restoreGState()
    r.record("translationAfterFurtherRestore", Double(c.ctm.ty))
    c.fill(center)
    r.record("afterFurtherRestore", samples(c), as: .sample)
}
