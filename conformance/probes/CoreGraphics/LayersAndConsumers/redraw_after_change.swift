// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_redraw_after_change(_ r: Recorder) {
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
    let target = bitmap(32, 16)
    let layer = CGLayer(target, size: CGSize(width: 8, height: 8), auxiliaryInfo: nil)!
    let c = layer.context!
    c.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
    c.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
    target.draw(layer, at: .zero)
    c.setFillColor(red: 0, green: 0, blue: 1, alpha: 1)
    c.fill(CGRect(x: 0, y: 0, width: 4, height: 8))
    target.draw(layer, at: CGPoint(x: 16, y: 0))
    r.record("pixels", pixels(target, [(2, 12), (6, 12), (18, 12), (22, 12)]), as: .sample)
    withExtendedLifetime(target) {}
}
