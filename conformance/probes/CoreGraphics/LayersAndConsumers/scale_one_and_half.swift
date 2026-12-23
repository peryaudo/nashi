// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_scale_one_and_half(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    func pixels(_ c: CGContext, _ points: [(Int, Int)]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return points.map { x, row in
            let offset = row * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    func square(_ source: CGContext) -> CGLayer {
        let layer = CGLayer(source, size: CGSize(width: 8, height: 8), auxiliaryInfo: nil)!
        let c = layer.context!
        c.setFillColor(red: 0, green: 0, blue: 1, alpha: 1)
        c.fill(CGRect(x: 0, y: 0, width: 4, height: 8))
        c.setFillColor(red: 1, green: 1, blue: 0, alpha: 1)
        c.fill(CGRect(x: 4, y: 0, width: 4, height: 8))
        return layer
    }
    // The content of square(), in a bitmap context, which can give it as an image.
    func squareImage() -> CGImage {
        let c = bitmap(8, 8)
        c.setFillColor(red: 0, green: 0, blue: 1, alpha: 1)
        c.fill(CGRect(x: 0, y: 0, width: 4, height: 8))
        c.setFillColor(red: 1, green: 1, blue: 0, alpha: 1)
        c.fill(CGRect(x: 4, y: 0, width: 4, height: 8))
        return c.makeImage()!
    }
    func compare(_ name: String, _ factor: CGFloat, _ points: [(Int, Int)]) {
        for (label, quality) in [("None", CGInterpolationQuality.none), ("Default", CGInterpolationQuality.default)] {
            let target = bitmap(32, 32)
            let layer = square(target)
            target.interpolationQuality = quality
            let rect = CGRect(x: 4, y: 4, width: 8 * factor, height: 8 * factor)
            r.record(name + label + "ContextHasImage", layer.context!.makeImage() != nil)
            target.draw(layer, in: rect)
            r.record(name + label + "Layer", pixels(target, points), as: .sample)
            target.clear(CGRect(x: 0, y: 0, width: 32, height: 32))
            target.draw(squareImage(), in: rect)
            r.record(name + label + "Image", pixels(target, points), as: .sample)
            withExtendedLifetime(target) {}
        }
    }
    compare("oneAndHalf", 1.5, [(4, 22), (8, 22), (9, 22), (10, 22), (11, 22), (15, 22), (16, 22)])
}
