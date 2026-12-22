// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_meadow_falcon_anvil(_ r: Recorder) {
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
    let length = 24
    let canvas = CGSize(width: 4, height: 8)
    let points = (0..<4).map { CGPoint(x: $0, y: 4) }
    for target: CGFloat in [1.4, 1.9] {
        for (base, mark) in [(64, 255)] as [(UInt8, UInt8)] {
            for position in 0..<length {
                let image = make(length, 16, interpolate: true) { x, y in
                    let gray = x == position ? mark : base
                    return [gray, gray, gray, 255]
                }
                let root = UIView(frame: CGRect(origin: .zero, size: canvas))
                root.backgroundColor = .clear
                let v = UIImageView(frame: CGRect(origin: .zero, size: CGSize(width: target, height: 8)))
                v.image = image
                root.addSubview(v)
                let key = "\(Double(target))_\(base)_\(mark)_\(position)"
                r.samples(key, root, size: canvas, points: points)
            }
        }
    }
}
