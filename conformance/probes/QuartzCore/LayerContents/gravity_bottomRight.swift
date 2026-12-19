// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_gravity_bottomRight(_ r: Recorder) {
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
    let size = CGSize(width: 176, height: 112)
    let host = UIView(frame: CGRect(origin: .zero, size: size))
    let layer = CALayer()
    layer.frame = CGRect(x: 40, y: 16, width: 96, height: 80)
    layer.contentsScale = 1
    layer.contents = image
    host.layer.addSublayer(layer)
    layer.contentsGravity = .bottomRight
    r.samples("rgba", host, size: size, points: [CGPoint(x: 108.5, y: 20.5), CGPoint(x: 108.5, y: 28.5), CGPoint(x: 116.5, y: 20.5), CGPoint(x: 116.5, y: 28.5), CGPoint(x: 124.5, y: 20.5), CGPoint(x: 124.5, y: 28.5), CGPoint(x: 132.5, y: 20.5), CGPoint(x: 132.5, y: 28.5), CGPoint(x: 108.5, y: 84.5), CGPoint(x: 108.5, y: 92.5), CGPoint(x: 116.5, y: 84.5), CGPoint(x: 116.5, y: 92.5), CGPoint(x: 124.5, y: 84.5), CGPoint(x: 124.5, y: 92.5), CGPoint(x: 132.5, y: 84.5), CGPoint(x: 132.5, y: 92.5), CGPoint(x: 88.5, y: 40.5)])
}
