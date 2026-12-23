// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_harbor_thistle_offset(_ r: Recorder) {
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
    func split(_ source: CGContext) -> CGLayer {
        let layer = CGLayer(source, size: CGSize(width: 6, height: 10), auxiliaryInfo: nil)!
        let c = layer.context!
        c.setFillColor(red: 0, green: 1, blue: 1, alpha: 1)
        c.fill(CGRect(x: 0, y: 0, width: 6, height: 5))
        c.setFillColor(red: 1, green: 0, blue: 1, alpha: 1)
        c.fill(CGRect(x: 0, y: 5, width: 6, height: 5))
        return layer
    }
    let target = bitmap(24, 24)
    target.draw(split(target), at: CGPoint(x: 6.75, y: 3.6))
    r.record("pixels", pixels(target, [(6, 17), (7, 17), (12, 17), (9, 6), (9, 7), (9, 15), (9, 16), (9, 20)]), as: .sample)
    withExtendedLifetime(target) {}
}
