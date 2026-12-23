// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_draw_in_degenerate_rect(_ r: Recorder) {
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
    func marked(_ source: CGContext, _ width: Int, _ height: Int) -> CGLayer {
        let layer = CGLayer(source, size: CGSize(width: width, height: height), auxiliaryInfo: nil)!
        let c = layer.context!
        c.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
        c.fill(CGRect(x: 0, y: 0, width: width / 2, height: height / 2))
        c.setFillColor(red: 0, green: 1, blue: 0, alpha: 1)
        c.fill(CGRect(x: 0, y: height - 2, width: width, height: 2))
        return layer
    }
    let rects: [(String, CGRect)] = [
        ("negativeWidth", CGRect(x: 20, y: 4, width: -8, height: 12)),
        ("negativeHeight", CGRect(x: 4, y: 20, width: 8, height: -12)),
        ("zeroWidth", CGRect(x: 8, y: 4, width: 0, height: 12)),
    ]
    for (name, rect) in rects {
        let target = bitmap(32, 32)
        target.draw(marked(target, 8, 12), in: rect)
        r.record(name, pixels(target, [(5, 26), (13, 26), (21, 26), (5, 17), (13, 17), (21, 17), (8, 22)]), as: .sample)
        withExtendedLifetime(target) {}
    }
}
