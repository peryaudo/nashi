// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_reduction_mixed_alpha(_ r: Recorder) {
    func bitmap(width: Int, height: Int, pixel: (Int, Int) -> [UInt8]) -> UIImage {
        var bytes: [UInt8] = []
        for y in 0..<height {
            for x in 0..<width {
                bytes += pixel(x, y)
            }
        }
        let cg = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                         bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                         bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                         provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                         shouldInterpolate: true, intent: .defaultIntent)!
        return UIImage(cgImage: cg)
    }
    func samples(_ key: String, image: UIImage, size: CGSize, points: [CGPoint]) {
        let v = UIImageView(frame: CGRect(origin: .zero, size: size))
        v.image = image
        v.contentMode = .scaleToFill
        r.samples(key, v, size: size, points: points)
    }
    // Red varies on the shrinking axis, green on the growing axis, and blue on both.
    // Transposing the bitmap and sample coordinates exercises the opposite scale direction.
    func pattern(_ u: Int, _ v: Int) -> [UInt8] {
        let red: UInt8 = u % 4 == 0 ? 255 : 0
        let green: UInt8 = v < 5 ? 0 : 255
        return [red, green, min(red, green), 255]
    }
    let horizontal = bitmap(width: 32, height: 16) { x, y in pattern(x, y) }
    let vertical = bitmap(width: 16, height: 32) { x, y in pattern(y, x) }
    let points = (7...11).flatMap { y in
        (1...11).map { x in CGPoint(x: x, y: y) }
    }
    samples("shrinkXGrowY", image: horizontal, size: CGSize(width: 13, height: 29), points: points)
    samples("growXShrinkY", image: vertical, size: CGSize(width: 29, height: 13),
            points: points.map { CGPoint(x: $0.y, y: $0.x) })

    let edge = bitmap(width: 32, height: 16) { x, _ in
        x < 13 ? [0, 0, 0, 0] : [255, 80, 0, 255]
    }
    // Near the transition from translucent red to opaque blue, negative filter
    // weights can affect alpha differently from red even with valid premultiplied input.
    let coloredBands = bitmap(width: 32, height: 16) { x, _ in
        if x < 6 { return [0, 0, 0, 0] }
        if x < 18 { return [128, 0, 0, 128] }
        return [0, 0, 255, 255]
    }
    let reducedSize = CGSize(width: 11, height: 6)
    let reducedPoints = (0..<11).map { CGPoint(x: $0, y: 3) }
    samples("transparentOpaqueEdge", image: edge, size: reducedSize, points: reducedPoints)
    samples("translucentColoredBands", image: coloredBands, size: reducedSize, points: reducedPoints)
}
