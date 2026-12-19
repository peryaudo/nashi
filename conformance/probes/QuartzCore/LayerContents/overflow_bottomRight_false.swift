// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_overflow_bottomRight_false(_ r: Recorder) {
    let width = 64
    let height = 32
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
    layer.frame = CGRect(x: 72, y: 48, width: 32, height: 16)
    layer.contentsScale = 1
    layer.contents = image
    host.layer.addSublayer(layer)
    layer.contentsGravity = .bottomRight
    layer.masksToBounds = false
    r.samples("rgba", host, size: size, points: [CGPoint(x: 64.5, y: 44.5), CGPoint(x: 80.5, y: 44.5), CGPoint(x: 80.5, y: 52.5), CGPoint(x: 96.5, y: 60.5), CGPoint(x: 112.5, y: 68.5), CGPoint(x: 120.5, y: 72.5), CGPoint(x: 56.5, y: 36.5), CGPoint(x: 68.5, y: 52.5)])
}
