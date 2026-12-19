// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_nine_parts_crop(_ r: Recorder) {
    let width = 32
    let height = 32
    let colors: [[UInt8]] = [[255, 0, 0, 255], [0, 255, 0, 255], [0, 0, 255, 255], [255, 255, 0, 255], [0, 102, 51, 255], [0, 255, 255, 255], [255, 0, 255, 255], [102, 102, 102, 255], [255, 102, 0, 255]]
    var bytes = [UInt8]()
    for y in 0..<height {
        for x in 0..<width {
            let index = (y < height / 4 ? 0 : y < height * 3 / 4 ? 1 : 2) * 3 + (x < width / 4 ? 0 : x < width * 3 / 4 ? 1 : 2)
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
    let size = CGSize(width: 176, height: 112)
    let host = UIView(frame: CGRect(origin: .zero, size: size))
    let layer = CALayer()
    layer.frame = CGRect(x: 40, y: 16, width: 96, height: 80)
    layer.contentsScale = 1
    layer.contents = image
    host.layer.addSublayer(layer)
    layer.contentsRect = CGRect(x: 0, y: 0, width: 0.5, height: 0.5)
    layer.contentsCenter = CGRect(x: 0.5, y: 0.5, width: 0.5, height: 0.5)
    r.samples("rgba", host, size: size, points: [CGPoint(x: 44.5, y: 20.5), CGPoint(x: 44.5, y: 44.5), CGPoint(x: 44.5, y: 48.5), CGPoint(x: 44.5, y: 68.5), CGPoint(x: 44.5, y: 76.5), CGPoint(x: 44.5, y: 84.5), CGPoint(x: 44.5, y: 92.5), CGPoint(x: 72.5, y: 20.5), CGPoint(x: 72.5, y: 44.5), CGPoint(x: 72.5, y: 48.5), CGPoint(x: 72.5, y: 68.5), CGPoint(x: 72.5, y: 76.5), CGPoint(x: 72.5, y: 84.5), CGPoint(x: 72.5, y: 92.5), CGPoint(x: 76.5, y: 20.5), CGPoint(x: 76.5, y: 44.5), CGPoint(x: 76.5, y: 48.5), CGPoint(x: 76.5, y: 68.5), CGPoint(x: 76.5, y: 76.5), CGPoint(x: 76.5, y: 84.5), CGPoint(x: 76.5, y: 92.5), CGPoint(x: 100.5, y: 20.5), CGPoint(x: 100.5, y: 44.5), CGPoint(x: 100.5, y: 48.5), CGPoint(x: 100.5, y: 68.5), CGPoint(x: 100.5, y: 76.5), CGPoint(x: 100.5, y: 84.5), CGPoint(x: 100.5, y: 92.5), CGPoint(x: 116.5, y: 20.5), CGPoint(x: 116.5, y: 44.5), CGPoint(x: 116.5, y: 48.5), CGPoint(x: 116.5, y: 68.5), CGPoint(x: 116.5, y: 76.5), CGPoint(x: 116.5, y: 84.5), CGPoint(x: 116.5, y: 92.5), CGPoint(x: 124.5, y: 20.5), CGPoint(x: 124.5, y: 44.5), CGPoint(x: 124.5, y: 48.5), CGPoint(x: 124.5, y: 68.5), CGPoint(x: 124.5, y: 76.5), CGPoint(x: 124.5, y: 84.5), CGPoint(x: 124.5, y: 92.5), CGPoint(x: 132.5, y: 20.5), CGPoint(x: 132.5, y: 44.5), CGPoint(x: 132.5, y: 48.5), CGPoint(x: 132.5, y: 68.5), CGPoint(x: 132.5, y: 76.5), CGPoint(x: 132.5, y: 84.5), CGPoint(x: 132.5, y: 92.5)])
}
