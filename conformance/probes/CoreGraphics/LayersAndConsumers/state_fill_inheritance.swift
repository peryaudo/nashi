// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_state_fill_inheritance(_ r: Recorder) {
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
    let source = bitmap(16, 16)
    source.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
    source.setAlpha(0.5)
    source.setBlendMode(.multiply)
    let layer = CGLayer(source, size: CGSize(width: 8, height: 8), auxiliaryInfo: nil)!
    layer.context!.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
    let target = bitmap(16, 16)
    target.draw(layer, at: .zero)
    r.record("pixel", pixels(target, [(4, 12)]), as: .sample)
    withExtendedLifetime((source, target)) {}
}
