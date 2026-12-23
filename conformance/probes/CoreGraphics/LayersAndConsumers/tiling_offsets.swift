// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_tiling_offsets(_ r: Recorder) {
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
    for (name, step) in [("integral", CGFloat(8)), ("fractional", CGFloat(8.25))] {
        let target = bitmap(32, 32)
        let layer = CGLayer(target, size: CGSize(width: 8, height: 8), auxiliaryInfo: nil)!
        layer.context!.setFillColor(red: 0, green: 0, blue: 1, alpha: 1)
        layer.context!.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        for index in 0..<3 {
            target.draw(layer, at: CGPoint(x: CGFloat(index) * step, y: 0))
        }
        r.record(name, pixels(target, [(3, 28), (7, 28), (8, 28), (16, 28), (23, 28), (24, 28), (25, 28)]), as: .sample)
        withExtendedLifetime(target) {}
    }
}
