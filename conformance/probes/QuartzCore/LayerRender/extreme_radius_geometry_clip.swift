// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_LayerRender_extreme_radius_geometry_clip(_ r: Recorder) {
    func render(_ radius: CGFloat, scaled: Bool, shifted: Bool, wide: Bool, clip: Bool) -> [[Double]] {
        let layer = CALayer()
        let origin: CGFloat = shifted ? radius / 8 : 0
        layer.bounds = CGRect(x: origin - 20, y: -20, width: wide ? 80 : 40, height: 40)
        layer.cornerRadius = radius
        layer.masksToBounds = clip
        let child = CALayer()
        let extent: CGFloat = scaled ? radius * 4 : 64
        child.frame = CGRect(x: origin - extent, y: -extent, width: extent * 2, height: extent * 2)
        child.backgroundColor = CGColor(red: 0, green: 0, blue: 1, alpha: 1)
        layer.addSublayer(child)

        let context = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8,
                                bytesPerRow: 256, space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.clear(CGRect(x: 0, y: 0, width: 64, height: 64))
        context.translateBy(x: 32, y: 32)
        let scale: CGFloat = scaled ? 16 / radius : 1
        context.scaleBy(x: scale, y: scale)
        context.translateBy(x: -origin, y: 0)
        layer.render(in: context)
        let data = context.data!.assumingMemoryBound(to: UInt8.self)
        let points = [(32, 32), (8, 32), (56, 32), (32, 8), (32, 56),
                      (20, 20), (44, 20), (20, 44), (44, 44), (8, 8), (56, 56)]
        let samples = points.map { x, y in
            let offset = (63 - y) * context.bytesPerRow + x * 4
            return (0..<4).map { Double(data[offset + $0]) / 255 }
        }
        return withExtendedLifetime(context) { samples }
    }

    for exponent in [27, 30, 32, 35, 40] {
        let radius = CGFloat(UInt64(1) << exponent)
        for (shifted, wide) in [(false, false), (true, false), (false, true)] {
            for scaled in [false, true] {
                let key = "\(exponent)_\(shifted)_\(wide)_\(scaled)"
                r.record("rgba_\(key)", render(radius, scaled: scaled, shifted: shifted, wide: wide, clip: true), as: .sample)
                r.record("unmasked_\(key)", render(radius, scaled: scaled, shifted: shifted, wide: wide, clip: false), as: .sample)
            }
        }
    }
}
