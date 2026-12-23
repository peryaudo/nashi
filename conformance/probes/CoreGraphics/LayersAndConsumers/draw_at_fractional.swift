// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_draw_at_fractional(_ r: Recorder) {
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
    for (name, quality) in [("none", CGInterpolationQuality.none), ("standard", CGInterpolationQuality.default)] {
        let target = bitmap(24, 24)
        target.interpolationQuality = quality
        let layer = square(target)
        target.draw(layer, at: CGPoint(x: 4.3, y: 4.5))
        r.record(name, pixels(target, [(3, 16), (4, 16), (5, 16), (8, 16), (12, 16), (6, 11), (6, 12), (6, 19), (6, 20)]), as: .sample)
        withExtendedLifetime(target) {}
    }
}
