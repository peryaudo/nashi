// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_destination_clip_rotation(_ r: Recorder) {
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
    let target = bitmap(48, 48)
    let layer = marked(target, 8, 12)
    target.clip(to: CGRect(x: 0, y: 0, width: 48, height: 26))
    target.translateBy(x: 24, y: 16)
    target.rotate(by: .pi / 2)
    target.draw(layer, at: .zero)
    r.record("pixels", pixels(target, [(21, 29), (15, 29), (13, 29), (21, 23), (15, 23), (13, 24), (30, 29)]), as: .sample)
    withExtendedLifetime(target) {}
}
