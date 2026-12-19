// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_draw_assigned_image(_ r: Recorder) {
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
    class PartialDrawingLayer: CALayer {
        var calls = 0
        override func draw(in ctx: CGContext) {
            calls += 1
            ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
            ctx.fill(bounds)
        }
    }
    let size = CGSize(width: 96, height: 80)
    let host = UIView(frame: CGRect(origin: .zero, size: size))
    let layer = PartialDrawingLayer()
    layer.frame = host.bounds
    layer.contents = image
    host.layer.addSublayer(layer)
    r.samples("rgba", host, size: size, points: [CGPoint(x: 12.5, y: 20.5), CGPoint(x: 36.5, y: 60.5)])
    r.record("calls", layer.calls)
}
