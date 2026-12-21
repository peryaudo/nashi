// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_LayerRender_geometry_descendant_affine_translation_finite(_ r: Recorder) {
    let values: [CGFloat] = [16777216, -16777216, 2147483648, -2147483648, 1099511627776, -1099511627776]
    for (index, value) in values.enumerated() {
        for radius in [CGFloat(0), CGFloat(8)] {
            for masks in [false, true] {
                let root = CALayer()
                root.bounds = CGRect(x: 0, y: 0, width: 64, height: 64)
                let layer = CALayer()
                layer.bounds = CGRect(x: 8, y: 8, width: 32, height: 32)
                layer.position = CGPoint(x: 24, y: 24)
                layer.backgroundColor = CGColor(red: 1, green: 0, blue: 0, alpha: 1)
                layer.cornerRadius = radius
                layer.masksToBounds = masks
                root.addSublayer(layer)
                let child = CALayer()
                child.frame = CGRect(x: 0, y: 16, width: 56, height: 16)
                child.backgroundColor = CGColor(red: 0, green: 0, blue: 1, alpha: 1)
                layer.addSublayer(child)
                layer.setAffineTransform(CGAffineTransform(translationX: value, y: 0))

                let key = "\(index)_\(Int(radius))_\(masks)"
                let bounds = layer.bounds
                let position = layer.position
                let anchor = layer.anchorPoint
                let transform = layer.transform
                r.record("bounds_\(key)", [Double(bounds.origin.x), Double(bounds.origin.y),
                                           Double(bounds.size.width), Double(bounds.size.height)])
                r.record("position_\(key)", [Double(position.x), Double(position.y)])
                r.record("anchor_\(key)", [Double(anchor.x), Double(anchor.y)])
                r.record("transform_\(key)", [Double(transform.m11), Double(transform.m12),
                                              Double(transform.m21), Double(transform.m22),
                                              Double(transform.m41), Double(transform.m42)])
                r.record("masks_\(key)", layer.masksToBounds)
                let context = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8,
                                        bytesPerRow: 256, space: CGColorSpaceCreateDeviceRGB(),
                                        bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
                context.clear(CGRect(x: 0, y: 0, width: 64, height: 64))
                root.render(in: context)
                r.record("returned_\(key)", true)
                let points = [(2, 2), (12, 12), (24, 12), (4, 24), (24, 24),
                              (48, 24), (24, 36), (48, 48), (60, 60)]
                let data = context.data!.assumingMemoryBound(to: UInt8.self)
                let samples = points.map { x, y in
                    let offset = (63 - y) * context.bytesPerRow + x * 4
                    return (0..<4).map { Double(data[offset + $0]) / 255 }
                }
                r.record("rgba_\(key)", samples, as: .sample)
                withExtendedLifetime(context) {}
            }
        }
    }
}
