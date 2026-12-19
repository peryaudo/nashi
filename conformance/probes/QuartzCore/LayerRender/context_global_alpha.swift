// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_LayerRender_context_global_alpha(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 0, y: 0, width: 64, height: 32)
    layer.opacity = 0.5
    let first = CALayer()
    first.frame = CGRect(x: 8, y: 8, width: 32, height: 16)
    first.backgroundColor = CGColor(red: 1, green: 0, blue: 0, alpha: 1)
    let second = CALayer()
    second.frame = CGRect(x: 24, y: 8, width: 32, height: 16)
    second.backgroundColor = CGColor(red: 0, green: 1, blue: 0, alpha: 1)
    layer.addSublayer(first)
    layer.addSublayer(second)

    let context = CGContext(data: nil, width: 64, height: 32, bitsPerComponent: 8,
                            bytesPerRow: 256, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.setFillColor(CGColor(red: 0, green: 0, blue: 1, alpha: 1))
    context.fill(layer.bounds)
    context.setAlpha(0.5)
    layer.render(in: context)
    let data = context.data!.assumingMemoryBound(to: UInt8.self)
    let samples = [3, 16, 32, 48, 60].map { x in
        let offset = 16 * context.bytesPerRow + x * 4
        return (0..<4).map { Double(data[offset + $0]) / 255 }
    }
    r.record("rgba", samples, as: .sample)
    withExtendedLifetime(context) {}
}
