// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_destination_shadow(_ r: Recorder) {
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
    let target = bitmap(48, 48)
    let layer = CGLayer(target, size: CGSize(width: 24, height: 24), auxiliaryInfo: nil)!
    let c = layer.context!
    c.setFillColor(red: 1, green: 0, blue: 0, alpha: 0.5)
    c.fill(CGRect(x: 0, y: 8, width: 16, height: 16))
    c.fill(CGRect(x: 8, y: 0, width: 16, height: 16))
    target.setShadow(offset: CGSize(width: 16, height: -16), blur: 0, color: CGColor(red: 0, green: 0, blue: 0, alpha: 1))
    target.draw(layer, at: CGPoint(x: 4, y: 20))
    // The shapes' places, then points of the shadow alone: under one shape and under both.
    r.record("pixels", pixels(target, [(8, 8), (16, 16), (24, 36), (32, 32), (40, 40), (22, 42)]), as: .sample)
    withExtendedLifetime(target) {}
}
