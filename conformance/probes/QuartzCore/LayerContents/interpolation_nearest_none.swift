// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_interpolation_nearest_none(_ r: Recorder) {
    let width = 2
    let height = 1
    let colors: [[UInt8]] = [[0, 0, 0, 255], [255, 255, 255, 255]]
    var bytes = [UInt8]()
    for y in 0..<height {
        for x in 0..<width {
            let index = x % 2
            bytes.append(contentsOf: colors[index])
        }
    }
    let provider = CGDataProvider(data: Data(bytes) as CFData)!
    let image = CGImage(width: width, height: height, bitsPerComponent: 8,
                        bitsPerPixel: 32, bytesPerRow: width * 4,
                        space: CGColorSpaceCreateDeviceRGB(),
                        bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                        provider: provider, decode: nil, shouldInterpolate: true,
                        intent: .defaultIntent)!
    let layer = CALayer()
    layer.bounds = CGRect(x: 0, y: 0, width: 64, height: 32)
    layer.contentsScale = 1
    layer.contents = image
    let context = CGContext(data: nil, width: 64, height: 32, bitsPerComponent: 8,
                            bytesPerRow: 64 * 4, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.clear(layer.bounds)
    context.translateBy(x: 0, y: CGFloat(context.height))
    context.scaleBy(x: 1, y: -1)
    layer.magnificationFilter = .nearest
    context.interpolationQuality = .none
    layer.render(in: context)
    let points: [(Int, Int)] = [(4, 16), (12, 16), (20, 16), (28, 16), (36, 16), (44, 16), (52, 16), (60, 16)]
    let data = context.data!.assumingMemoryBound(to: UInt8.self)
    let samples = points.map { x, y in
        let offset = y * context.bytesPerRow + x * 4
        return (0..<4).map { Double(data[offset + $0]) / 255 }
    }
    r.record("rgba", samples, as: .sample)
    withExtendedLifetime(context) {}

}
