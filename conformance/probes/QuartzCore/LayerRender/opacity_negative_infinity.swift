// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_LayerRender_opacity_negative_infinity(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 0, y: 0, width: 40, height: 32)
    layer.backgroundColor = CGColor(red: 1, green: 0, blue: 0, alpha: 1)
    let child = CALayer()
    child.frame = CGRect(x: 16, y: 8, width: 16, height: 16)
    child.backgroundColor = CGColor(red: 0, green: 1, blue: 0, alpha: 1)
    layer.addSublayer(child)
    layer.opacity = 0.5
    layer.opacity = -.infinity
    r.record("stored", Double(layer.opacity))

    let context = CGContext(data: nil, width: 48, height: 32, bitsPerComponent: 8,
                            bytesPerRow: 192, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.clear(CGRect(x: 0, y: 0, width: 48, height: 32))
    layer.render(in: context)
    let data = context.data!.assumingMemoryBound(to: UInt8.self)
    let samples = [8, 24, 44].map { x in
        let offset = 16 * context.bytesPerRow + x * 4
        return (0..<4).map { Double(data[offset + $0]) / 255 }
    }
    r.record("rgba", samples, as: .sample)
    withExtendedLifetime(context) {}
}
