// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_willow_ember_carryover(_ r: Recorder) {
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
    let source = bitmap(20, 20)
    source.setFillColor(red: 0, green: 0.5, blue: 1, alpha: 0.75)
    source.clip(to: CGRect(x: 0, y: 0, width: 3, height: 3))
    let layer = CGLayer(source, size: CGSize(width: 10, height: 10), auxiliaryInfo: nil)!
    layer.context!.fill(CGRect(x: 0, y: 0, width: 10, height: 10))
    let target = bitmap(20, 20)
    target.draw(layer, at: .zero)
    r.record("pixels", pixels(target, [(1, 18), (7, 12)]), as: .sample)
    withExtendedLifetime((source, target)) {}
}
