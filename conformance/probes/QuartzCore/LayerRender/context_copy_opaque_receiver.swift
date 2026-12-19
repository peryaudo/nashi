// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_LayerRender_context_copy_opaque_receiver(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 0, y: 0, width: 64, height: 32)
    layer.backgroundColor = CGColor(red: 1, green: 1, blue: 0, alpha: 1)

    let first = CALayer()
    first.frame = CGRect(x: 8, y: 8, width: 32, height: 16)
    first.backgroundColor = CGColor(red: 1, green: 0, blue: 0, alpha: 1)
    first.opacity = 0.25
    let second = CALayer()
    second.frame = CGRect(x: 24, y: 8, width: 32, height: 16)
    second.backgroundColor = CGColor(red: 0, green: 1, blue: 0, alpha: 0.5)
    layer.addSublayer(first)
    layer.addSublayer(second)

    let context = CGContext(data: nil, width: 80, height: 32, bitsPerComponent: 8,
                            bytesPerRow: 320, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.setFillColor(CGColor(red: 0, green: 0, blue: 1, alpha: 1))
    context.fill(CGRect(x: 0, y: 0, width: 80, height: 32))
    context.setBlendMode(.copy)
    layer.render(in: context)

    let data = context.data!.assumingMemoryBound(to: UInt8.self)
    // Parent alone, first child, overlap, second child, parent alone, outside.
    let samples = [3, 16, 32, 48, 60, 72].map { x in
        let offset = 16 * context.bytesPerRow + x * 4
        return (0..<4).map { Double(data[offset + $0]) / 255 }
    }
    r.record("rgba", samples, as: .sample)
    withExtendedLifetime(context) {}
}
