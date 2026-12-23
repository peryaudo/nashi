// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_new_layer_contents(_ r: Recorder) {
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
    let rgb = bitmap(16, 16)
    let gray = CGContext(data: nil, width: 16, height: 16, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
    for (name, source) in [("rgb", rgb), ("gray", gray)] {
        let layer = CGLayer(source, size: CGSize(width: 8, height: 8), auxiliaryInfo: nil)!
        let target = bitmap(16, 16)
        target.setFillColor(red: 0, green: 0.5, blue: 1, alpha: 1)
        target.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
        target.draw(layer, at: CGPoint(x: 4, y: 4))
        r.record(name, pixels(target, [(8, 8), (1, 1)]), as: .sample)
        withExtendedLifetime(target) {}
    }
    withExtendedLifetime((rgb, gray)) {}
}
