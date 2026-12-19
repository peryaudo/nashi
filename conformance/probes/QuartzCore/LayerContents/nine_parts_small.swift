// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_nine_parts_small(_ r: Recorder) {
    let width = 64
    let height = 64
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
    layer.frame = CGRect(x: 72, y: 48, width: 32, height: 16)
    layer.contentsScale = 1
    layer.contents = image
    host.layer.addSublayer(layer)
    // These points may lie on an edge when corner cells overlap.
    layer.contentsCenter = CGRect(x: 0.25, y: 0.25, width: 0.5, height: 0.5)
    r.samples("rgba", host, size: size, points: [CGPoint(x: 74.5, y: 50.5), CGPoint(x: 74.5, y: 58.5), CGPoint(x: 78.5, y: 50.5), CGPoint(x: 78.5, y: 58.5), CGPoint(x: 82.5, y: 50.5), CGPoint(x: 82.5, y: 58.5), CGPoint(x: 86.5, y: 50.5), CGPoint(x: 86.5, y: 58.5), CGPoint(x: 90.5, y: 50.5), CGPoint(x: 90.5, y: 58.5), CGPoint(x: 94.5, y: 50.5), CGPoint(x: 94.5, y: 58.5), CGPoint(x: 98.5, y: 50.5), CGPoint(x: 98.5, y: 58.5), CGPoint(x: 102.5, y: 50.5), CGPoint(x: 102.5, y: 58.5), CGPoint(x: 74.5, y: 50.5), CGPoint(x: 74.5, y: 54.5), CGPoint(x: 74.5, y: 58.5), CGPoint(x: 74.5, y: 62.5), CGPoint(x: 90.5, y: 50.5), CGPoint(x: 90.5, y: 54.5), CGPoint(x: 90.5, y: 58.5), CGPoint(x: 90.5, y: 62.5)])
}
