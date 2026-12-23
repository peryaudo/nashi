// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_destination_alpha_blend(_ r: Recorder) {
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
    let target = bitmap(32, 32)
    let layer = square(target)
    target.setFillColor(red: 0.5, green: 1, blue: 0.25, alpha: 1)
    target.fill(CGRect(x: 0, y: 0, width: 32, height: 32))
    target.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
    target.setAlpha(0.5)
    target.draw(layer, at: CGPoint(x: 2, y: 2))
    target.setAlpha(1)
    target.setBlendMode(.multiply)
    target.draw(layer, at: CGPoint(x: 18, y: 2))
    r.record("pixels", pixels(target, [(3, 27), (8, 27), (19, 27), (24, 27), (14, 27)]), as: .sample)
    withExtendedLifetime(target) {}
}
