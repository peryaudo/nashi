// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_LayerRender_lantern_cedar_meadow(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 20, y: 20, width: 48, height: 48)
    layer.anchorPoint = CGPoint(x: 0.75, y: 0.75)
    layer.position = CGPoint(x: 120, y: 120)
    layer.setAffineTransform(CGAffineTransform(scaleX: 1.5, y: 1.5))
    layer.backgroundColor = CGColor(red: 0, green: 0, blue: 1, alpha: 1)
    let child = CALayer()
    child.frame = CGRect(x: 32, y: 32, width: 20, height: 20)
    child.backgroundColor = CGColor(red: 1, green: 0, blue: 0, alpha: 1)
    layer.addSublayer(child)

    let context = CGContext(data: nil, width: 160, height: 160, bitsPerComponent: 8,
                            bytesPerRow: 640, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.clear(CGRect(x: 0, y: 0, width: 160, height: 160))
    layer.render(in: context)
    let data = context.data!.assumingMemoryBound(to: UInt8.self)
    let samples = [6, 26, 40, 60, 74, 92, 114, 132, 150].map { p in
        let offset = (159 - p) * context.bytesPerRow + p * 4
        return (0..<4).map { Double(data[offset + $0]) / 255 }
    }
    r.record("rgba", samples, as: .sample)
    withExtendedLifetime(context) {}
}
