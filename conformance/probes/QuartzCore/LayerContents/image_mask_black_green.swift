// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_image_mask_black_green(_ r: Recorder) {
    let bytes = Data(repeating: 64, count: 16 * 16)
    let provider = CGDataProvider(data: bytes as CFData)!
    let image = CGImage(maskWidth: 16, height: 16, bitsPerComponent: 8,
                        bitsPerPixel: 8, bytesPerRow: 16, provider: provider,
                        decode: nil, shouldInterpolate: true)!
    let layer = CALayer()
    layer.bounds = CGRect(x: 0, y: 0, width: 48, height: 48)
    layer.contentsScale = 1
    layer.contents = image
    let context = CGContext(data: nil, width: 48, height: 48, bitsPerComponent: 8,
                            bytesPerRow: 48 * 4, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.clear(layer.bounds)
    context.translateBy(x: 0, y: CGFloat(context.height))
    context.scaleBy(x: 1, y: -1)
    layer.backgroundColor = CGColor(red: 0, green: 0, blue: 0, alpha: 1)
    context.setFillColor(CGColor(red: 0, green: 1, blue: 0, alpha: 1))
    layer.render(in: context)
    let points: [(Int, Int)] = [(12, 12), (36, 36)]
    let data = context.data!.assumingMemoryBound(to: UInt8.self)
    let samples = points.map { x, y in
        let offset = y * context.bytesPerRow + x * 4
        return (0..<4).map { Double(data[offset + $0]) / 255 }
    }
    r.record("rgba", samples, as: .sample)
    withExtendedLifetime(context) {}

}
