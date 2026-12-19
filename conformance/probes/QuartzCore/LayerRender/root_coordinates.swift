// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_LayerRender_root_coordinates(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 16, y: 16, width: 40, height: 40)
    layer.anchorPoint = CGPoint(x: 0.25, y: 0.25)
    layer.position = CGPoint(x: 84, y: 84)
    layer.setAffineTransform(CGAffineTransform(scaleX: 2, y: 2))
    layer.backgroundColor = CGColor(red: 1, green: 0, blue: 0, alpha: 1)
    let child = CALayer()
    child.frame = CGRect(x: 24, y: 24, width: 16, height: 16)
    child.backgroundColor = CGColor(red: 0, green: 1, blue: 0, alpha: 1)
    layer.addSublayer(child)

    let context = CGContext(data: nil, width: 160, height: 160, bitsPerComponent: 8,
                            bytesPerRow: 640, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.clear(CGRect(x: 0, y: 0, width: 160, height: 160))
    layer.render(in: context)
    // These points are in context coordinates, with y increasing upwards.
    let points = [4, 12, 30, 48, 60, 70, 90, 120, 150]
    let data = context.data!.assumingMemoryBound(to: UInt8.self)
    let samples = points.map { p in
        let offset = (159 - p) * context.bytesPerRow + p * 4
        return (0..<4).map { Double(data[offset + $0]) / 255 }
    }
    r.record("rgba", samples, as: .sample)
    withExtendedLifetime(context) {}
}
