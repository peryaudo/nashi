// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_axis_topLeft_true(_ r: Recorder) {
    let width = 32
    let height = 16
    let colors: [[UInt8]] = [[255, 0, 0, 255], [0, 255, 0, 255], [0, 0, 255, 255], [255, 255, 0, 255], [0, 255, 255, 255], [255, 0, 255, 255], [102, 102, 102, 255], [255, 102, 0, 255]]
    var bytes = [UInt8]()
    for y in 0..<height {
        for x in 0..<width {
            let index = (y / (height / 2)) * 4 + x / (width / 4)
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
    layer.bounds = CGRect(x: 0, y: 0, width: 96, height: 80)
    layer.contentsScale = 1
    layer.contents = image
    let context = CGContext(data: nil, width: 96, height: 80, bitsPerComponent: 8,
                            bytesPerRow: 96 * 4, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.clear(layer.bounds)
    context.translateBy(x: 0, y: CGFloat(context.height))
    context.scaleBy(x: 1, y: -1)
    layer.contentsGravity = .topLeft
    layer.render(in: context)
    let points: [(Int, Int)] = [(4, 4), (12, 12), (20, 20), (36, 20), (60, 60), (84, 60), (4, 68), (12, 76)]
    let data = context.data!.assumingMemoryBound(to: UInt8.self)
    let samples = points.map { x, y in
        let offset = y * context.bytesPerRow + x * 4
        return (0..<4).map { Double(data[offset + $0]) / 255 }
    }
    r.record("rgba", samples, as: .sample)
    withExtendedLifetime(context) {}

}
