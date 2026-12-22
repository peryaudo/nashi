// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_reduction_one_pixel_columns(_ r: Recorder) {
    func make(_ w: Int, _ h: Int, scale: CGFloat = 1, interpolate: Bool = false,
              _ color: (Int, Int) -> [UInt8]) -> UIImage {
        var bytes: [UInt8] = []
        for y in 0..<h {
            for x in 0..<w { bytes += color(x, y) }
        }
        let cg = CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4,
                         space: CGColorSpace(name: CGColorSpace.sRGB)!,
                         bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                         provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                         shouldInterpolate: interpolate, intent: .defaultIntent)!
        return UIImage(cgImage: cg, scale: scale, orientation: .up)
    }
    let targets: [CGSize] = [CGSize(width: 1, height: 1), CGSize(width: 1, height: 8)]
    for length in [32] {
        for (base, mark) in [(0, 255), (128, 0), (128, 255)] as [(UInt8, UInt8)] {
            for position in 0..<length {
                let image = make(length, 16, interpolate: true) { x, y in
                    let gray = x == position ? mark : base
                    return [gray, gray, gray, 255]
                }
                for size in targets {
                    let v = UIImageView(frame: CGRect(origin: .zero, size: size))
                    v.image = image
                    var points: [CGPoint] = []
                    for y in 0..<Int(size.height) {
                        for x in 0..<Int(size.width) { points.append(CGPoint(x: x, y: y)) }
                    }
                    let key = "\(length)_\(base)_\(mark)_\(position)_\(Int(size.width))x\(Int(size.height))"
                    r.samples(key, v, size: size, points: points)
                }
            }
        }
    }
}
