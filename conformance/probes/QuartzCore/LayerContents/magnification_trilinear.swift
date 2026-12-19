// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_magnification_trilinear(_ r: Recorder) {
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
    let size = CGSize(width: 176, height: 112)
    let host = UIView(frame: CGRect(origin: .zero, size: size))
    let layer = CALayer()
    layer.frame = CGRect(x: 40, y: 16, width: 64, height: 32)
    layer.contentsScale = 1
    layer.contents = image
    host.layer.addSublayer(layer)
    layer.magnificationFilter = .trilinear
    let points = (0..<64).map { CGPoint(x: CGFloat(40 + $0) + 0.5, y: 32.5) }
    r.samples("rgba", host, size: size, points: points)
}
