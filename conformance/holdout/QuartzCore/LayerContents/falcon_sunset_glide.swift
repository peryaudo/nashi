// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_falcon_sunset_glide(_ r: Recorder) {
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
    host.backgroundColor = .white
    layer.backgroundColor = CGColor(red: 0, green: 0, blue: 1, alpha: 1)
    layer.opacity = 0.75
    r.samples("rgba", host, size: size, points: [CGPoint(x: 52.5, y: 26.5), CGPoint(x: 76.5, y: 26.5), CGPoint(x: 100.5, y: 26.5), CGPoint(x: 124.5, y: 26.5), CGPoint(x: 52.5, y: 46.5), CGPoint(x: 76.5, y: 46.5), CGPoint(x: 100.5, y: 46.5), CGPoint(x: 124.5, y: 46.5), CGPoint(x: 52.5, y: 66.5), CGPoint(x: 76.5, y: 66.5), CGPoint(x: 100.5, y: 66.5), CGPoint(x: 124.5, y: 66.5), CGPoint(x: 52.5, y: 86.5), CGPoint(x: 76.5, y: 86.5), CGPoint(x: 100.5, y: 86.5), CGPoint(x: 124.5, y: 86.5)])
}
