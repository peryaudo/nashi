// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_context_format_gray_alpha(_ r: Recorder) {
    func describe(_ name: String, _ c: CGContext) {
        r.record(name + "Dimensions", [c.width, c.height, c.bytesPerRow, c.bitsPerComponent, c.bitsPerPixel])
        r.record(name + "BitmapInfo", Int(c.bitmapInfo.rawValue))
        r.record(name + "AlphaInfo", Int(c.alphaInfo.rawValue))
        r.record(name + "SpaceModel", c.colorSpace.map { Int($0.model.rawValue) })
        r.record(name + "Components", c.colorSpace?.numberOfComponents)
        r.record(name + "HasData", c.data != nil)
    }
    let gray = CGContext(data: nil, width: 40, height: 40, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
    let mask = CGContext(data: nil, width: 40, height: 40, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)!
    let size = CGSize(width: 13, height: 7)
    describe("gray", CGLayer(gray, size: size, auxiliaryInfo: nil)!.context!)
    describe("mask", CGLayer(mask, size: size, auxiliaryInfo: nil)!.context!)
    let layer = CGLayer(mask, size: size, auxiliaryInfo: nil)!
    let inner = layer.context!
    inner.fill(CGRect(x: 0, y: 0, width: 5, height: 7))
    inner.setFillColor(red: 1, green: 0, blue: 0, alpha: 0.5)
    inner.fill(CGRect(x: 5, y: 0, width: 4, height: 7))
    let target = CGContext(data: nil, width: 24, height: 16, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    target.setFillColor(red: 0.25, green: 0.5, blue: 1, alpha: 1)
    target.draw(layer, at: CGPoint(x: 4, y: 4))
    let bytes = target.data!.assumingMemoryBound(to: UInt8.self)
    // Under the opaque fill, under the half fill, outside both, and outside the layer.
    r.record("drawnMask", [(6, 8), (10, 8), (15, 8), (20, 8)].map { x, row in
        (0..<4).map { Double(bytes[row * target.bytesPerRow + x * 4 + $0]) / 255 }
    }, as: .sample)
    withExtendedLifetime(target) {}
    withExtendedLifetime((gray, mask)) {}
}
