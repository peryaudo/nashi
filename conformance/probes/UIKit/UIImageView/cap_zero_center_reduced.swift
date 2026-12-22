// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_cap_zero_center_reduced(_ r: Recorder) {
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
    let source = make(16, 12) { x, y in [UInt8(15 + x * 15), UInt8(10 + y * 20), UInt8((x + y) % 2 * 200), 255] }
    let insets: [(String, UIEdgeInsets)] = [
        ("middle", UIEdgeInsets(top: 6, left: 8, bottom: 6, right: 8)),
        ("uneven", UIEdgeInsets(top: 3, left: 4, bottom: 9, right: 12))
    ]
    let sizes: [CGSize] = [CGSize(width: 12, height: 9), CGSize(width: 7, height: 5), CGSize(width: 3, height: 3)]
    for (name, inset) in insets {
        for mode: UIImage.ResizingMode in [.stretch, .tile] {
            for size in sizes {
                let v = UIImageView(frame: CGRect(origin: .zero, size: size))
                v.image = source.resizableImage(withCapInsets: inset, resizingMode: mode)
                let width = Int(size.width), height = Int(size.height)
                var points: [CGPoint] = []
                for x in 0..<width { points.append(CGPoint(x: x, y: height / 2)) }
                for y in 0..<height { points.append(CGPoint(x: width / 2, y: y)) }
                let key = "\(name)_\(mode.rawValue)_\(width)x\(height)"
                r.samples(key, v, size: size, points: points)
            }
        }
    }
}
