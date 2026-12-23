// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_state_clip_shadow_stroke(_ r: Recorder) {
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
    let source = bitmap(32, 32)
    source.clip(to: CGRect(x: 0, y: 0, width: 4, height: 4))
    source.setShadow(offset: CGSize(width: 4, height: -4), blur: 0)
    source.setLineWidth(6)
    source.setStrokeColor(red: 0, green: 0, blue: 1, alpha: 1)
    let layer = CGLayer(source, size: CGSize(width: 24, height: 24), auxiliaryInfo: nil)!
    let inner = layer.context!
    r.record("clip", inner.boundingBoxOfClipPath, as: .geometry)
    inner.setStrokeColor(red: 0, green: 1, blue: 0, alpha: 1)
    inner.move(to: CGPoint(x: 2, y: 12))
    inner.addLine(to: CGPoint(x: 14, y: 12))
    inner.strokePath()
    let target = bitmap(32, 32)
    target.draw(layer, at: .zero)
    // Points at 0, 2 and 5 points above the line, and in the place of an inherited shadow.
    r.record("pixels", pixels(target, [(8, 19), (8, 17), (8, 14), (12, 23), (16, 20)]), as: .sample)
    withExtendedLifetime((source, target)) {}
}
