// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_copper_meadow_stretch(_ r: Recorder) {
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
    let target = bitmap(32, 32)
    let layer = split(target)
    target.interpolationQuality = .none
    let rect = CGRect(x: 2, y: 2, width: 15, height: 25)
    target.draw(layer, in: rect)
    let points = [(5, 16), (5, 17), (5, 18), (5, 19), (16, 10), (17, 10)]
    r.record("layer", pixels(target, points), as: .sample)
    target.clear(CGRect(x: 0, y: 0, width: 32, height: 32))
    let drawn = bitmap(6, 10)
    drawn.setFillColor(red: 0, green: 1, blue: 1, alpha: 1)
    drawn.fill(CGRect(x: 0, y: 0, width: 6, height: 5))
    drawn.setFillColor(red: 1, green: 0, blue: 1, alpha: 1)
    drawn.fill(CGRect(x: 0, y: 5, width: 6, height: 5))
    r.record("contextHasImage", layer.context!.makeImage() != nil)
    target.draw(drawn.makeImage()!, in: rect)
    r.record("image", pixels(target, points), as: .sample)
    withExtendedLifetime(target) {}
}
